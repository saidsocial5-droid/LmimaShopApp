; =====================================================================
;  LMIMA SHOP - مثبّت ويندوز (Inno Setup 6)
;
;  البناء (من جذر المستودع، بعد dotnet publish إلى out\app):
;    dotnet publish LmimaShopApp/LmimaShopApp.csproj -c Release -r win-x64 --self-contained true -o out/app
;    iscc /DMyAppVersion=3.4.2 LmimaShopApp.iss
;  الناتج: out\LmimaShopSetup.exe
;
;  ملاحظات التصميم:
;  - البرنامج مستقل (self-contained): لا يحتاج تثبيت .NET على حاسوب المحل.
;  - مجلد البرنامج قابل للكتابة لمستخدمي الحاسوب (users-modify) لأن البرنامج يحفظ
;    settings.json وصور المنتجات بجانبه، ولكي يعمل التحديث التلقائي بدون طلب صلاحيات المدير.
;  - بيانات المتجر لا تُحذف أبداً عند إلغاء التثبيت أو التحديث (المثبّت يحذف ملفاته فقط).
;  - قاعدة بيانات MySQL ليست جزءاً من المثبّت: يجب أن يكون خادم MySQL 8 مثبتاً.
; =====================================================================

#ifndef MyAppVersion
  #define MyAppVersion "0.0.0"
#endif
; رقم إصدار رقمي فقط (بدون -ci.N) لخصائص ملف المثبّت
#define MyNumericVersion Copy(MyAppVersion, 1, Pos("-", MyAppVersion + "-") - 1)
#define MyAppName "LMIMA SHOP"
#define MyAppExe "LmimaShopApp.exe"
#define MySource "out\app"

[Setup]
; لا تغيّر AppId أبداً: هو ما يجعل كل إصدار جديد يُثبَّت فوق القديم بدل نسخة ثانية
AppId={{6F1C2B7E-4E0A-4C7B-9F43-1D5A8E2C9B31}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher=LMIMA SHOP
AppPublisherURL=https://github.com/saidsocial5-droid/LmimaShopApp
AppUpdatesURL=https://github.com/saidsocial5-droid/LmimaShopApp/releases
VersionInfoVersion={#MyNumericVersion}
VersionInfoProductVersion={#MyNumericVersion}
DefaultDirName={autopf}\LmimaShop
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
UsePreviousAppDir=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir=out
OutputBaseFilename=LmimaShopSetup
SetupIconFile=LmimaShopApp\Assets\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExe}
UninstallDisplayName={#MyAppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; يغلق البرنامج إن كان مفتوحاً أثناء التثبيت/التحديث ثم يعيد تشغيله
CloseApplications=yes
RestartApplications=yes
CloseApplicationsFilter=*.exe,*.dll

#define ArabicIsl AddBackslash(CompilerPath) + "Languages\Arabic.isl"
[Languages]
#if FileExists(ArabicIsl)
Name: "arabic"; MessagesFile: "compiler:Languages\Arabic.isl"
#endif
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
DesktopIcon=إنشاء اختصار على سطح المكتب
StartWithWindows=تشغيل البرنامج تلقائياً عند تشغيل الحاسوب
Firewall=السماح لتطبيق الهاتف بالاتصال بالبرنامج (جدار الحماية)
Shortcuts=الاختصارات والإعدادات:
LaunchApp=تشغيل برنامج LMIMA SHOP
ImportTitle=استيراد بيانات نسخة سابقة
ImportDesc=إن كان البرنامج يعمل من مجلد آخر على هذا الحاسوب، اختر ذلك المجلد لنقل إعداداته
ImportInfo=اختر المجلد الذي يوجد فيه LmimaShopApp.exe القديم. ستُنسخ الإعدادات (settings.json) وصور المنتجات وملفات المزامنة إلى التثبيت الجديد إن لم تكن موجودة فيه. قاعدة البيانات لا تتأثر.%n%nاترك الحقل فارغاً إن كان هذا أول تثبيت.
ImportLabel=مجلد النسخة السابقة (اختياري):
ImportBadDir=لا يوجد LmimaShopApp.exe في هذا المجلد. اختر المجلد الصحيح أو اترك الحقل فارغاً.

[Tasks]
Name: "desktopicon"; Description: "{cm:DesktopIcon}"; GroupDescription: "{cm:Shortcuts}"
Name: "autostart"; Description: "{cm:StartWithWindows}"; GroupDescription: "{cm:Shortcuts}"
Name: "firewall"; Description: "{cm:Firewall}"; GroupDescription: "{cm:Shortcuts}"

[Dirs]
; مجلد البرنامج قابل للكتابة: الإعدادات والصور بجانب البرنامج + التحديث التلقائي بدون صلاحيات المدير
Name: "{app}"; Permissions: users-modify

[Files]
Source: "{#MySource}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Excludes: "settings.json,appsettings.json,LmimaShop.apk,LmimaShop.apk.json,ProductImages\*,Logs\*,MobileSync\*,GoogleDrive_Sync\*,*.pdb"
Source: "schema.sql"; DestDir: "{app}\Database"; Flags: ignoreversion
Source: "V1_DeltaSync.sql"; DestDir: "{app}\Database"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"; Tasks: desktopicon

[Registry]
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "LmimaShopApp"; ValueData: """{app}\{#MyAppExe}"""; Flags: uninsdeletevalue; Tasks: autostart

[Run]
; قاعدة جدار حماية مرتبطة بالبرنامج نفسه (تغطي 8080 و 8081)، تُحذف أولاً لتجنب التكرار
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""LMIMA SHOP"""; Flags: runhidden; Tasks: firewall
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""LMIMA SHOP"" dir=in action=allow program=""{app}\{#MyAppExe}"" enable=yes profile=any"; Flags: runhidden; Tasks: firewall
Filename: "{app}\{#MyAppExe}"; Description: "{cm:LaunchApp}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""LMIMA SHOP"""; Flags: runhidden; RunOnceId: "DelFirewall"

[Code]
var
  ImportPage: TInputDirWizardPage;

procedure InitializeWizard;
begin
  ImportPage := CreateInputDirPage(wpSelectDir, CustomMessage('ImportTitle'), CustomMessage('ImportDesc'),
    CustomMessage('ImportInfo'), False, '');
  ImportPage.Add(CustomMessage('ImportLabel'));
  ImportPage.Values[0] := '';
end;

{ الصفحة تظهر فقط في التثبيت الأول، لا عند التحديث فوق نسخة مثبتة }
function ShouldSkipPage(PageID: Integer): Boolean;
begin
  Result := (PageID = ImportPage.ID) and FileExists(ExpandConstant('{app}\{#MyAppExe}'));
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Dir: String;
begin
  Result := True;
  if CurPageID = ImportPage.ID then
  begin
    Dir := Trim(ImportPage.Values[0]);
    if (Dir <> '') and not FileExists(AddBackslash(Dir) + '{#MyAppExe}') then
    begin
      MsgBox(CustomMessage('ImportBadDir'), mbError, MB_OK);
      Result := False;
    end;
  end;
end;

{ نسخ مجلد كامل دون الكتابة فوق ملفات موجودة }
procedure CopyDirNoOverwrite(const Src, Dst: String);
var
  FR: TFindRec;
begin
  if not DirExists(Src) then exit;
  ForceDirectories(Dst);
  if FindFirst(AddBackslash(Src) + '*', FR) then
  try
    repeat
      if (FR.Name <> '.') and (FR.Name <> '..') then
      begin
        if (FR.Attributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
          CopyDirNoOverwrite(AddBackslash(Src) + FR.Name, AddBackslash(Dst) + FR.Name)
        else if not FileExists(AddBackslash(Dst) + FR.Name) then
          FileCopy(AddBackslash(Src) + FR.Name, AddBackslash(Dst) + FR.Name, True);
      end;
    until not FindNext(FR);
  finally
    FindClose(FR);
  end;
end;

procedure ImportPreviousData;
var
  Src, Dst: String;
begin
  Src := Trim(ImportPage.Values[0]);
  if (Src = '') or not FileExists(AddBackslash(Src) + '{#MyAppExe}') then exit;
  Src := AddBackslash(Src);
  Dst := AddBackslash(ExpandConstant('{app}'));
  if CompareText(Src, Dst) = 0 then exit;

  Log('Importing shop data from ' + Src);
  if not FileExists(Dst + 'settings.json') then FileCopy(Src + 'settings.json', Dst + 'settings.json', True);
  if not FileExists(Dst + 'appsettings.json') then FileCopy(Src + 'appsettings.json', Dst + 'appsettings.json', True);
  if not FileExists(Dst + 'LmimaShop.apk') then
  begin
    FileCopy(Src + 'LmimaShop.apk', Dst + 'LmimaShop.apk', True);
    FileCopy(Src + 'LmimaShop.apk.json', Dst + 'LmimaShop.apk.json', True);
  end;
  CopyDirNoOverwrite(Src + 'ProductImages', Dst + 'ProductImages');
  CopyDirNoOverwrite(Src + 'MobileSync', Dst + 'MobileSync');
  CopyDirNoOverwrite(Src + 'GoogleDrive_Sync', Dst + 'GoogleDrive_Sync');
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    ImportPreviousData;
end;
