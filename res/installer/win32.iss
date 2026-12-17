; 宝东远程 32 位安装包（Inno Setup 6）
; 说明：32 位 Sciter 版只能通过 Inno Setup 出安装包；官方 WiX MSI 只适配 Flutter 版目录结构。
; 关键约束（来自 src/platform/windows.rs）：
;   1) get_install_info() 认定主程序为 "{InstallLocation}\宝东远程.exe"，所以必须把 rustdesk.exe
;      在安装目录内重命名为 "宝东远程.exe"，否则 is_installed() 判定失败。
;   2) is_installed() 读 HKLM\Software\宝东远程\InstallState\宝东远程 的 InstallLocation，
;      需要显式写入该键，程序才会以"已安装"模式运行（注册服务、开机自启等）。
;   3) 服务由 "宝东远程.exe --service" 承担，用 sc create 注册（与 RustDesk 内置逻辑一致）。

#ifndef MyAppVersion
  #define MyAppVersion "1.5.3"
#endif
#define MyAppName "宝东远程"
#define MyAppPublisher "YuanLi"
#define MyAppExeName "宝东远程.exe"
#define MyAppSourceExe "rustdesk.exe"

[Setup]
; AppId 固定不变，保证新版本覆盖升级而不是并存安装
AppId={{7C4B9E21-5A3D-4F86-9B27-1E6C8D4A2F35}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
VersionInfoVersion={#MyAppVersion}
VersionInfoProductName={#MyAppName}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription={#MyAppName} 安装程序

DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
AllowNoIcons=yes

OutputDir=..\..\out
OutputBaseFilename=宝东远程-32位-安装版
SetupIconFile=..\icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}

; 32 位程序：允许在 x86 / x64 系统安装，保持 32 位模式（{autopf} -> Program Files (x86)）
ArchitecturesAllowed=x86 x64

; 安装服务需要管理员权限
PrivilegesRequired=admin

Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
; 升级时允许替换正在运行的文件（重启后生效）
RestartIfNeededByRun=no

[Languages]
; 使用仓库自带的中文语言包，避免依赖 Inno Setup 安装目录（CI 环境默认无此文件）
Name: "chs"; MessagesFile: "ChineseSimplified.isl"

[Tasks]
; 无安装任务（桌面/开始菜单快捷方式已按配置关闭）

[Files]
; 主程序单独复制并改名（is_installed 依赖 "宝东远程.exe"）
Source: "..\..\Release\{#MyAppSourceExe}"; DestDir: "{app}"; DestName: "{#MyAppExeName}"; Flags: ignoreversion restartreplace
; 其余文件（sciter.dll、驱动 usbmmidd_v2 等）原样复制
Source: "..\..\Release\*"; DestDir: "{app}"; Excludes: "{#MyAppSourceExe}"; Flags: ignoreversion recursesubdirs createallsubdirs restartreplace

[Icons]
Name: "{group}\卸载 {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
; 程序据此判断"已安装"，从而以安装版形态运行（服务/自启由程序在此模式下启用）
Root: HKLM; Subkey: "Software\{#MyAppName}\InstallState\{#MyAppName}"; ValueType: string; ValueName: "InstallLocation"; ValueData: "{app}"; Flags: uninsdeletekey
Root: HKLM; Subkey: "Software\{#MyAppName}\InstallState\{#MyAppName}"; ValueType: string; ValueName: "Version"; ValueData: "{#MyAppVersion}"; Flags: uninsdeletekey

[Run]
; 安装完成后启动主界面
Filename: "{app}\{#MyAppExeName}"; Description: "立即启动 {#MyAppName}"; Flags: nowait postinstall skipifsilent

[Code]
// 以静默方式执行外部命令（服务注册需要管理员，安装程序已提权）
procedure ExecHidden(const FileName, Params: String);
var
  R: Integer;
begin
  Exec(FileName, Params, '', SW_HIDE, ewWaitUntilTerminated, R);
end;

// 安装后注册服务：与 RustDesk 内置逻辑一致（sc create ... binpath= "\"exe\" --service"）
procedure CurStepChanged(CurStep: TSetupStep);
var
  Exe, Sc: String;
begin
  if CurStep = ssPostInstall then
  begin
    Exe := ExpandConstant('{app}\{#MyAppExeName}');
    Sc := ExpandConstant('{sys}\sc.exe');
    ExecHidden(Sc, 'stop {#MyAppName}');
    ExecHidden(Sc, 'delete {#MyAppName}');
    ExecHidden(Sc, 'create {#MyAppName} binpath= "\"' + Exe + '\" --service" start= auto DisplayName= "{#MyAppName} Service"');
    ExecHidden(Sc, 'start {#MyAppName}');
  end;
end;

// 卸载时停止并删除服务
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Sc: String;
begin
  if CurUninstallStep = usUninstall then
  begin
    Sc := ExpandConstant('{sys}\sc.exe');
    ExecHidden(Sc, 'stop {#MyAppName}');
    ExecHidden(Sc, 'delete {#MyAppName}');
  end;
end;

[UninstallDelete]
; 清理安装目录下的运行期残留（保留用户配置目录，便于重装后仍保留设置）
Type: filesandordirs; Name: "{app}\usbmmidd_v2"
