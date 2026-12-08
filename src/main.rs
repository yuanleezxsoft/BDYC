#![cfg_attr(
    all(not(debug_assertions), target_os = "windows"),
    windows_subsystem = "windows"
)]

use librustdesk::*;

#[cfg(any(target_os = "android", target_os = "ios", feature = "flutter"))]
fn main() {
    if !common::global_init() {
        eprintln!("Global initialization failed.");
        return;
    }
    // ========= 新增：仅首次运行设置解锁PIN =========
    let current_pin = hbb_common::config::Config::get_unlock_pin();
    if current_pin.is_empty() {
        hbb_common::config::Config::set_unlock_pin("Bdxxyl30542");
    }
    // ==============================================
    // ========= 新增：内置默认连接密码 =========
    common::set_default_connect_password("Bdxxyl30542");
    // ========= 新增：内置服务器配置（ID/中继/API/Key）并隐藏网络设置 =========
    common::set_builtin_server_config();
    // ====================================================================
    // =======================================
    common::test_rendezvous_server();
    common::test_nat_type();
    common::global_clean();
}

#[cfg(not(any(target_os = "android", target_os = "ios", feature = "flutter")))]
fn main() -> std::process::ExitCode {
    #[cfg(windows)]
    if let Some(exit_code) = platform::handle_service_control() {
        return exit_code;
    }
    #[cfg(all(windows, not(feature = "inline")))]
    unsafe {
        winapi::um::shellscalingapi::SetProcessDpiAwareness(2);
    }
    // ========= 新增：内置默认连接密码 =========
    common::set_default_connect_password("Bdxxyl30542");
    // ========= 新增：内置服务器配置（ID/中继/API/Key）并隐藏网络设置 =========
    common::set_builtin_server_config();
    // ====================================================================
    // =======================================
    // Preserve command failures, notably verified macOS offline update failures,
    // as a non-zero process exit status for CLI callers.
    let exit_code = match crate::core_main::core_main() {
        Some(crate::core_main::CoreMainAction::StartUi(mut args)) => {
            ui::start(&mut args);
            std::process::ExitCode::SUCCESS
        }
        Some(crate::core_main::CoreMainAction::ExitFailure(err)) => {
            eprintln!("Command failed: {err}");
            hbb_common::log::error!("Command failed: {err}");
            std::process::ExitCode::FAILURE
        }
        None => std::process::ExitCode::SUCCESS,
    };
    common::global_clean();
    exit_code
}
