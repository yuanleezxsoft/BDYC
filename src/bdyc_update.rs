//! 宝东远程 32 位极简版：静默自动更新
//!
//! 官方 `updater` 把更新源前缀与签名公钥都绑死在 rustdesk 官方仓库
//! （见 `updater::artifact::verified_update_artifact_from_release_page_url`），
//! 无法指向自有 Release，因此这里直接读 GitHub Releases API 完成检查与升级。
//!
//! 设计要点：
//! - 不占用主界面任何按钮，安装版启动后延迟检查，之后每 6 小时一次；
//! - 只认 tag 形如 `win32-v1.5.4` 的发布，且需带「安装版」exe 资产；
//! - 发现新版后弹系统确认框，确认后静默运行安装包（Inno Setup /SILENT）并退出自身。

use std::io::Write;
use std::sync::atomic::{AtomicBool, Ordering};
use std::time::Duration;

use hbb_common::{bail, log, ResultType};

/// 发布仓库（公开仓库，Release API 可匿名读取）
const REPO: &str = "yuanleezxsoft/BDYC";
/// 启动后延迟检查，避开程序初始化
const START_DELAY: Duration = Duration::from_secs(90);
/// 检查间隔
const CHECK_INTERVAL: Duration = Duration::from_secs(6 * 60 * 60);
/// 安装包资产名特征
const INSTALLER_HINT: &str = "安装版";

static STARTED: AtomicBool = AtomicBool::new(false);

/// 启动后台检查线程（幂等）
pub fn start() {
    if STARTED.swap(true, Ordering::SeqCst) {
        return;
    }
    std::thread::spawn(|| {
        std::thread::sleep(START_DELAY);
        loop {
            match check_once() {
                // 已拉起安装程序并退出进程，不再继续循环
                Ok(true) => return,
                Ok(false) => {}
                Err(e) => log::debug!("宝东远程自动更新检查失败: {e:#}"),
            }
            std::thread::sleep(CHECK_INTERVAL);
        }
    });
}

/// 检查一次；返回 true 表示已启动安装程序
fn check_once() -> ResultType<bool> {
    let Some((tag, url)) = fetch_latest()? else {
        return Ok(false);
    };
    let Some(latest) = parse_version(&tag) else {
        return Ok(false);
    };
    let Some(current) = parse_version(crate::VERSION) else {
        return Ok(false);
    };
    if latest <= current {
        return Ok(false);
    }
    log::info!("发现新版本 {tag}（当前 {}），准备更新", crate::VERSION);
    if !confirm(&tag) {
        return Ok(false);
    }
    install(&url)?;
    Ok(true)
}

/// 取版本最高、带安装包资产的 win32 发布：(tag, 下载地址)
fn fetch_latest() -> ResultType<Option<(String, String)>> {
    let url = format!("https://api.github.com/repos/{REPO}/releases?per_page=30");
    let client = crate::hbbs_http::http_client::create_http_client_with_url(&url);
    let resp = client
        .get(&url)
        .header("Accept", "application/vnd.github+json")
        .timeout(Duration::from_secs(20))
        .send()?;
    if !resp.status().is_success() {
        bail!("GitHub API 返回 {}", resp.status());
    }
    let items: Vec<serde_json::Value> = resp.json()?;

    let mut best: Option<(String, (u64, u64, u64), String)> = None;
    for it in items {
        if it.get("draft").and_then(|v| v.as_bool()).unwrap_or(false) {
            continue;
        }
        let Some(tag) = it.get("tag_name").and_then(|v| v.as_str()) else {
            continue;
        };
        if !tag.to_ascii_lowercase().starts_with("win32-") {
            continue;
        }
        let Some(ver) = parse_version(tag) else {
            continue;
        };
        let Some(asset) = it
            .get("assets")
            .and_then(|v| v.as_array())
            .and_then(|arr| {
                arr.iter().find(|a| {
                    let name = a.get("name").and_then(|v| v.as_str()).unwrap_or("");
                    name.contains(INSTALLER_HINT) && name.to_ascii_lowercase().ends_with(".exe")
                })
            })
        else {
            continue;
        };
        let Some(dl) = asset.get("browser_download_url").and_then(|v| v.as_str()) else {
            continue;
        };
        if best.as_ref().map(|b| ver > b.1).unwrap_or(true) {
            best = Some((tag.to_owned(), ver, dl.to_owned()));
        }
    }
    Ok(best.map(|(tag, _, url)| (tag, url)))
}

/// 下载安装包并以静默模式升级
fn install(url: &str) -> ResultType<()> {
    let path = std::env::temp_dir().join("bdyc_update_setup.exe");
    let client = crate::hbbs_http::http_client::create_http_client_with_url(url);
    let mut resp = client.get(url).timeout(Duration::from_secs(900)).send()?;
    if !resp.status().is_success() {
        bail!("更新包下载失败 {}", resp.status());
    }
    {
        let mut f = std::fs::File::create(&path)?;
        std::io::copy(&mut resp, &mut f)?;
        f.flush()?;
    }
    log::info!("更新包已下载: {:?}", path);

    // Inno Setup 静默参数：关闭占用文件的程序并重启
    std::process::Command::new(&path)
        .args([
            "/SILENT",
            "/CLOSEAPPLICATIONS",
            "/RESTARTAPPLICATIONS",
            "/NORESTART",
            "/SUPPRESSMSGBOXES",
        ])
        .spawn()?;

    // 主动退出，避免占用待替换的 exe
    std::process::exit(0);
}

/// 弹出系统确认框（无界面常驻入口，仅升级前征询）
fn confirm(tag: &str) -> bool {
    use winapi::um::winuser::{
        MessageBoxW, IDYES, MB_ICONQUESTION, MB_SETFOREGROUND, MB_TOPMOST, MB_YESNO,
    };
    let text = format!(
        "发现新版本 {}（当前 v{}）。\n\n是否立即更新？更新期间远程连接会短暂中断。",
        tag.trim_start_matches("win32-"),
        crate::VERSION
    );
    let text = to_wide(&text);
    let title = to_wide("宝东远程 - 更新");
    unsafe {
        MessageBoxW(
            std::ptr::null_mut(),
            text.as_ptr(),
            title.as_ptr(),
            MB_YESNO | MB_ICONQUESTION | MB_TOPMOST | MB_SETFOREGROUND,
        ) == IDYES
    }
}

fn to_wide(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(std::iter::once(0)).collect()
}

/// 解析版本号，支持 `win32-v1.5.4` / `v1.5.4` / `1.5.4`
fn parse_version(tag: &str) -> Option<(u64, u64, u64)> {
    let s = tag.rsplit('v').next().unwrap_or(tag);
    let mut parts = s.split('.').map(|p| {
        let digits: String = p.chars().take_while(|c| c.is_ascii_digit()).collect();
        digits.parse::<u64>().ok()
    });
    let major = parts.next().flatten()?;
    let minor = parts.next().flatten().unwrap_or(0);
    let patch = parts.next().flatten().unwrap_or(0);
    Some((major, minor, patch))
}

#[cfg(test)]
mod tests {
    use super::parse_version;

    #[test]
    fn parse_version_variants() {
        assert_eq!(parse_version("win32-v1.5.4"), Some((1, 5, 4)));
        assert_eq!(parse_version("v1.5.4"), Some((1, 5, 4)));
        assert_eq!(parse_version("1.5.4"), Some((1, 5, 4)));
        assert_eq!(parse_version("win32-v1.6"), Some((1, 6, 0)));
    }
}
