Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"

; ---------------------------------------------------------------------------
; Strawberry Music Player - unofficial community build
; Per-user installer: no administrator rights required.
; ---------------------------------------------------------------------------

!define APPNAME    "Strawberry Music Player"
!define APPVERSION "1.2.31"
!define PUBLISHER  "Unofficial community build"
!define EXENAME    "strawberry.exe"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\StrawberryMusicPlayer"

; Source of the files to package. Point this at the prepared application
; directory (the same one that goes into the portable zip).
!define PAYLOAD "payload"

Name "${APPNAME} ${APPVERSION}"
OutFile "StrawberrySetup-1.2.31-win64.exe"
InstallDir "$LOCALAPPDATA\Programs\Strawberry"
InstallDirRegKey HKCU "Software\StrawberryMusicPlayer" "InstallDir"
RequestExecutionLevel user
BrandingText "${APPNAME} ${APPVERSION} (${PUBLISHER})"
ShowInstDetails show
ShowUninstDetails show

!define MUI_ABORTWARNING
!define MUI_ICON   "strawberry.ico"
!define MUI_UNICON "strawberry.ico"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "SimpChinese"
!insertmacro MUI_LANGUAGE "English"

LangString MSG_PORTABLE ${LANG_SIMPCHINESE} "这是非官方社区构建版，已用自签名证书签名。自签名证书不受公开信任，未导入证书前 SmartScreen 仍可能提示，点「仍要运行」即可。"
LangString MSG_PORTABLE ${LANG_ENGLISH}      "Unofficial community build, code-signed with a self-signed certificate. That certificate is not publicly trusted, so SmartScreen may still prompt until you import it; choose Run anyway."

Section "Install" SecInstall

  SetOutPath "$INSTDIR"
  File /r "${PAYLOAD}\*.*"

  CreateDirectory "$SMPROGRAMS\${APPNAME}"
  CreateShortCut  "$SMPROGRAMS\${APPNAME}\${APPNAME}.lnk" "$INSTDIR\${EXENAME}"
  CreateShortCut  "$DESKTOP\${APPNAME}.lnk"              "$INSTDIR\${EXENAME}"

  WriteUninstaller "$INSTDIR\uninstall.exe"

  WriteRegStr HKCU "Software\StrawberryMusicPlayer" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName"     "${APPNAME} ${APPVERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion"  "${APPVERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher"       "${PUBLISHER}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon"     "$INSTDIR\${EXENAME},0"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" "$\"$INSTDIR\uninstall.exe$\""
  WriteRegStr HKCU "${UNINSTALL_KEY}" "NoModify"        "1"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "NoRepair"        "1"

  DetailPrint "$(MSG_PORTABLE)"

SectionEnd

Section "Uninstall" SecUninstall

  ; Stop a running instance first.
  nsExec::ExecToLog 'taskkill /IM ${EXENAME} /F'
  Pop $0
  Sleep 1000

  Delete "$DESKTOP\${APPNAME}.lnk"
  RMDir  /r "$SMPROGRAMS\${APPNAME}"

  ; User settings and the music collection database are deliberately left in
  ; place so a reinstall keeps the library. They live outside the install
  ; directory; see the README for how to remove them.
  RMDir /r "$INSTDIR"

  DeleteRegKey HKCU "Software\StrawberryMusicPlayer"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"

SectionEnd
