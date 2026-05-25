@echo off
echo ====================================
echo  النظام المحاسبي - إعداد المشروع
echo ====================================
echo.

REM التأكد من وجود Flutter
where flutter >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [خطأ] Flutter غير مثبت. قم بتثبيته من: https://flutter.dev
    exit /b 1
)

echo [1/4] تنظيف المشروع...
call flutter clean >nul 2>&1

echo [2/4] تحميل الحزم...
call flutter pub get >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [خطأ] فشل تحميل الحزم
    exit /b 1
)

echo [3/4] إنشاء ملفات المنصات...
call flutter create --platforms=android,windows . 2>nul

echo [4/4] بناء التطبيق...
echo.
echo لبناء APK للاندرويد:
echo   flutter build apk --release
echo.
echo لبناء EXE للويندوز:
echo   flutter build windows --release
echo.
echo ====================================
echo  تم الإعداد بنجاح!
echo ====================================

pause
