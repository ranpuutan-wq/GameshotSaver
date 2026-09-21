#define MyAppName "GameshotSaver"
#define MyAppExe  "GameshotSaver.exe"


; ★ MSBuild/PS から渡す /DMyPubDir="..." を優先。無ければ既定パスにフォールバック
#ifdef MyPubDir
  #define PubDir MyPubDir
#else
  #define PubDir SourcePath + "bin\Release\net8.0-windows\win-x64\publish"
#endif

#define OutDir    SourcePath + "dist"
#define MyAppVer  GetVersionNumbersString(PubDir + "\" + MyAppExe)

  
#ifnexist PubDir + "\" + MyAppExe
  #error "Publish フォルダに EXE がありません: " + PubDir + "\" + MyAppExe
#endif

[Languages]
Name: "japanese"; MessagesFile: "compiler:Languages\Japanese.isl"

[Setup]
; AppId はアプリの識別子。変更すると別アプリ扱いになるので固定すること
AppId={{F2D2A6A8-4841-4C47-817E-8B1F055291DA}
AppName={#MyAppName}
; バージョン表示は内部に保持（行末コメントは値に含まれてしまうため別行に書く）
AppVersion={#MyAppVer}
; アプリ一覧の表示名（既定は「名前 バージョン x.x」で冗長なため名前のみ。バージョンは別欄に出る）
UninstallDisplayName={#MyAppName}

; ★現在ユーザーを基本に。必要ならダイアログで全ユーザーも選べる
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

; ★ユーザー用インストール先（昇格なしなら %LOCALAPPDATA%\Programs\）
DefaultDirName={autopf}\{#MyAppName}

; ★前回の Program Files を引き継がない
UsePreviousAppDir=no
UsePreviousPrivileges=no

DefaultGroupName={#MyAppName}
OutputDir={#OutDir}
OutputBaseFilename={#MyAppName}Setup
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
Compression=lzma
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\{#MyAppExe}
LanguageDetectionMethod=uilanguage
ShowLanguageDialog=no

[Files]
Source: "{#PubDir}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion; Excludes: "*.pdb;*.xml"

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"

[Run]
Filename: "{app}\{#MyAppExe}"; Description: "インストール後に起動"; Flags: nowait postinstall skipifsilent
