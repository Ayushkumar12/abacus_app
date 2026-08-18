$ErrorActionPreference = "Continue"

$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:ANDROID_HOME = "C:\Users\Administrator\AppData\Local\Android\Sdk"
$env:ANDROID_SDK_ROOT = "C:\Users\Administrator\AppData\Local\Android\Sdk"
$env:FLUTTER_ROOT = "C:\src\flutter"
$env:PATH = "C:\src\flutter\bin;$($env:JAVA_HOME)\bin;$($env:ANDROID_HOME)\platform-tools;$($env:PATH)"

Write-Host "======================================================"
Write-Host "JAVA_HOME: $env:JAVA_HOME"
Write-Host "ANDROID_HOME: $env:ANDROID_HOME"
Write-Host "FLUTTER_ROOT: $env:FLUTTER_ROOT"
Write-Host "======================================================"

$dartExe = "C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe"
$flutterToolsPkg = "C:\src\flutter\packages\flutter_tools\.dart_tool\package_config.json"
$flutterToolsDart = "C:\src\flutter\packages\flutter_tools\bin\flutter_tools.dart"

Write-Host "[1/3] Running flutter config --android-sdk..."
& $dartExe --packages=$flutterToolsPkg $flutterToolsDart config --android-sdk $env:ANDROID_HOME

Write-Host "[2/3] Running flutter pub get..."
& $dartExe --packages=$flutterToolsPkg $flutterToolsDart pub get

Write-Host "[3/3] Running flutter build apk --release..."
& $dartExe --packages=$flutterToolsPkg $flutterToolsDart build apk --release

Write-Host "======================================================"
Write-Host "Build script finished!"
Write-Host "======================================================"
