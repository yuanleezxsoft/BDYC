#!/usr/bin/env python3
"""发布 GitHub Release 并上传资产。

旧的 softprops/action-gh-release@v1 在上传中文文件名时有编码 bug，
会把「宝东远程-32位-安装版.exe」吞成「-32.-.exe」并返回 404。
这里直接用 GitHub REST API，上传时用 name 查询参数并对 UTF-8 文件名做
百分号编码，确保中文资产名完整、可下载。

用法：
  GH_TOKEN=xxx GITHUB_REPOSITORY=owner/repo RELEASE_TAG=win64-v1.5.4 \
  VERSION=1.5.4 python3 publish_release.py file1 file2 ...
"""

import json
import os
import sys
import urllib.parse
import urllib.request

# Windows 控制台默认 cp1252，print 中文会抛 UnicodeEncodeError，
# 强制把 stdout/stderr 切成 UTF-8，兼容中文 Release 说明与日志。
for _stream in (sys.stdout, sys.stderr):
    try:
        _stream.reconfigure(encoding="utf-8")
    except Exception:
        pass

API = "https://api.github.com"
UA = "bdyc-release/1.0"


def api_request(url, method="GET", payload=None, headers=None, timeout=120):
    hdr = {
        "Authorization": "Bearer " + os.environ["GH_TOKEN"],
        "Accept": "application/vnd.github+json",
        "User-Agent": UA,
    }
    if headers:
        hdr.update(headers)
    body = json.dumps(payload).encode("utf-8") if payload is not None else None
    req = urllib.request.Request(url, data=body, method=method, headers=hdr)
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        raw = resp.read()
        return json.loads(raw) if raw else None


def main():
    token = os.environ.get("GH_TOKEN")
    repo = os.environ.get("GITHUB_REPOSITORY")
    tag = os.environ.get("RELEASE_TAG")
    version = os.environ.get("VERSION", "")
    if not token or not repo or not tag:
        print("缺少 GH_TOKEN / GITHUB_REPOSITORY / RELEASE_TAG", file=sys.stderr)
        sys.exit(1)

    files = [a for a in sys.argv[1:] if os.path.isfile(a)]
    if not files:
        print("没有找到要上传的资产", file=sys.stderr)
        sys.exit(1)

    base = f"{API}/repos/{repo}"

    # 删除可能残留的旧 Release（含乱码资产），保留 tag
    try:
        old = api_request(f"{base}/releases/tags/{urllib.parse.quote(tag)}")
        api_request(f"{base}/releases/{old['id']}", method="DELETE")
        print(f"已删除旧 Release: {tag}")
    except Exception as exc:  # 404 = 不存在，属正常
        print(f"无旧 Release 可删: {exc}")

    # 新建 Release
    release = api_request(
        f"{base}/releases",
        method="POST",
        payload={
            "tag_name": tag,
            "name": f"宝东远程 64位正常版 v{version}",
            "body": (
                f"宝东远程 64 位正常版 v{version}\n\n"
                "- 内置服务器与密钥，隐藏网络设置\n"
                "- Flutter 正常版完整界面\n"
                "- 静默自动更新\n\n"
                "资产说明（GitHub 会剥离资产名中的中文，故下载后为英文名）：\n"
                f"- BDYC-{version}-x64-install.exe = 64位安装版（带界面安装包）\n"
                f"- BDYC-{version}-x64-portable.exe = 64位便携版（自解压，重命名为 *-install.exe 可触发安装）\n"
                f"- BDYC-{version}-x64.zip = 64位完整目录"
            ),
            "prerelease": True,
            "draft": False,
        },
    )
    upload_url = release["upload_url"].split("{", 1)[0]
    print(f"已创建 Release: {release.get('html_url')}")

    # 逐个上传。GitHub Releases 的 asset 名不支持中文（服务端会剥离非 ASCII），
    # 因此把中文产物名映射成稳定的 ASCII 名上传，中文说明写在 Release 正文里。
    def ascii_asset_name(name):
        n = os.path.basename(name)
        low = n.lower()
        if "安装" in n:
            return f"BDYC-{version}-x64-install.exe"
        if "便携" in n:
            return f"BDYC-{version}-x64-portable.exe"
        if low.endswith(".zip"):
            return f"BDYC-{version}-x64.zip"
        # 兜底：非 ASCII 字符替换为下划线
        safe = "".join(c if ord(c) < 128 else "_" for c in n)
        return safe or "asset.bin"

    for path in files:
        name = ascii_asset_name(path)
        url = upload_url + "?name=" + urllib.parse.quote(name)
        with open(path, "rb") as fh:
            data = fh.read()
        req = urllib.request.Request(
            url,
            data=data,
            method="POST",
            headers={
                "Authorization": "Bearer " + token,
                "Accept": "application/vnd.github+json",
                "Content-Type": "application/octet-stream",
                "Content-Length": str(len(data)),
                "User-Agent": UA,
            },
        )
        with urllib.request.urlopen(req, timeout=900) as resp:
            out = json.loads(resp.read())
        print(f"已上传资产: {name} -> {out.get('name')} ({out.get('size')} bytes)")

    print("发布完成:", release.get("html_url"))


if __name__ == "__main__":
    main()
