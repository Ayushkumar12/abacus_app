@echo off
set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
set "ANDROID_HOME=C:\Users\Administrator\AppData\Local\Android\Sdk"
set "PATH=C:\src\flutter\bin;%JAVA_HOME%\bin;%ANDROID_HOME%\platform-tools;%PATH%"

echo ======================================================
echo JAVA_HOME: %JAVA_HOME%
echo ANDROID_HOME: %ANDROID_HOME%
echo ======================================================

echo [1/3] Setting Android SDK config...
call C:\src\flutter\bin\flutter.bat config --android-sdk "%ANDROID_HOME%"

echo [2/3] Fetching dependencies...
call C:\src\flutter\bin\flutter.bat pub get

echo [3/3] Building APK (Release)...
call C:\src\flutter\bin\flutter.bat build apk --release

echo ======================================================
echo Build process finished!
echo ======================================================
