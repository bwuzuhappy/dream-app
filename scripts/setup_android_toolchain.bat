@echo off
setlocal enableextensions

set JDK_HOME=C:\Program Files\Microsoft\jdk-17.0.20.101-hotspot
set ANDROID_HOME=C:\platform-tool
set ANDROID_SDK_ROOT=C:\platform-tool

if not exist "%JDK_HOME%" (
  echo Missing JDK 17 at %JDK_HOME%
  exit /b 1
)

if not exist "%ANDROID_HOME%\cmdline-tools\latest\bin\sdkmanager.bat" (
  if not exist "%ANDROID_HOME%\cmdline-tools" mkdir "%ANDROID_HOME%\cmdline-tools"
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$zip = Join-Path $env:TEMP 'cmdline-tools.zip'; Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/commandlinetools-win-13114758_latest.zip' -OutFile $zip; Expand-Archive -Path $zip -DestinationPath '%ANDROID_HOME%\cmdline-tools' -Force; if (Test-Path '%ANDROID_HOME%\cmdline-tools\cmdline-tools') { Rename-Item -Path '%ANDROID_HOME%\cmdline-tools\cmdline-tools' -NewName 'latest' }"
)

set JAVA_HOME=%JDK_HOME%
set PATH=%JAVA_HOME%\bin;%PATH%
set ANDROID_HOME=%ANDROID_HOME%
set ANDROID_SDK_ROOT=%ANDROID_SDK_ROOT%

if exist "%ANDROID_HOME%\cmdline-tools\latest\bin\sdkmanager.bat" (
  echo y | "%ANDROID_HOME%\cmdline-tools\latest\bin\sdkmanager.bat" --sdk_root=%ANDROID_HOME% --licenses
  "%ANDROID_HOME%\cmdline-tools\latest\bin\sdkmanager.bat" --sdk_root=%ANDROID_HOME% platform-tools platforms;android-35 build-tools;35.0.0
)

cd /d "C:\Users\InkindiS\Desktop\dream-app"
flutter config --jdk-dir "%JDK_HOME%"
flutter config --android-sdk "%ANDROID_HOME%"
flutter doctor -v
flutter devices
flutter run -d 144131561R017807
