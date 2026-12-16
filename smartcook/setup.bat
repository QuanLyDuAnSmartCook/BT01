@echo off
chcp 65001 >nul
echo === SmartCook - Cai dat lan dau ===
where flutter >nul 2>nul || (echo Chua tim thay Flutter. Hay cai Flutter SDK va them vao PATH. & pause & exit /b 1)
call flutter create --platforms=android,web --project-name smartcook --org vn.edu.hutech .
if errorlevel 1 (echo flutter create bi loi. & pause & exit /b 1)
call flutter pub get
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tool\patch_android.ps1"
echo.
echo Xong! Mo thu muc nay bang Android Studio (File ^> Open), chon may ao Android roi bam Run.
pause
