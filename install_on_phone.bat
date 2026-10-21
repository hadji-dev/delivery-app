@echo off
rem Installs the already-built app (app-debug.apk) on the phone
rem connected by USB. Just double-click this file.
rem (To build a new version after changing the code, run "flutter run" instead.)

set ADB=%LOCALAPPDATA%\Android\sdk\platform-tools\adb.exe
set APK=%~dp0build\app\outputs\flutter-apk\app-debug.apk

if not exist "%APK%" (
  echo The app has not been built yet. Run "flutter build apk --debug" first.
  pause
  exit /b 1
)

echo Plug in your phone, unlock it and allow USB debugging if asked...
"%ADB%" wait-for-device
echo Installing QuickDelivery...
"%ADB%" install -r "%APK%"

if errorlevel 1 (
  echo.
  echo Install FAILED. Check the cable, unlock the phone and try again.
) else (
  echo.
  echo Done! Open "QuickDelivery" on your phone.
)
pause
