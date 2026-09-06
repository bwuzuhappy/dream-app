$ErrorActionPreference = 'Stop'

$jdkHome = 'C:\Program Files\Microsoft\jdk-17.0.20.101-hotspot'
$androidHome = 'C:\platform-tool'
$cmdToolsDir = Join-Path $androidHome 'cmdline-tools'
$sdkManager = Join-Path $cmdToolsDir 'latest\bin\sdkmanager.bat'

if (-not (Test-Path $jdkHome)) {
    throw "Missing JDK 17 at $jdkHome"
}

if (-not (Test-Path $sdkManager)) {
    New-Item -ItemType Directory -Path $cmdToolsDir -Force | Out-Null
    $zip = Join-Path $env:TEMP 'cmdline-tools.zip'
    Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/commandlinetools-win-13114758_latest.zip' -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath $cmdToolsDir -Force
    if (Test-Path (Join-Path $cmdToolsDir 'cmdline-tools')) {
        Rename-Item -Path (Join-Path $cmdToolsDir 'cmdline-tools') -NewName 'latest'
    }
}

$env:JAVA_HOME = $jdkHome
$env:ANDROID_HOME = $androidHome
$env:ANDROID_SDK_ROOT = $androidHome
[Environment]::SetEnvironmentVariable('JAVA_HOME', $jdkHome, 'User')
[Environment]::SetEnvironmentVariable('ANDROID_HOME', $androidHome, 'User')
[Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', $androidHome, 'User')

$sdkManager = Join-Path $cmdToolsDir 'latest\bin\sdkmanager.bat'
if (Test-Path $sdkManager) {
    $cmdAccept = 'echo y | "' + $sdkManager + '" --sdk_root=' + $androidHome + ' --licenses'
    cmd /c $cmdAccept

    & $sdkManager --sdk_root=$androidHome 'platform-tools' 'platforms;android-35' 'build-tools;35.0.0'
}

cd 'C:\Users\InkindiS\Desktop\dream-app'
flutter config --jdk-dir "$jdkHome"
flutter config --android-sdk "$androidHome"
flutter doctor -v
flutter devices
flutter run -d 144131561R017807
