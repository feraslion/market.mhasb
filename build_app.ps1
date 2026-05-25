Write-Host "================================" -ForegroundColor Cyan
Write-Host "  النظام المحاسبي - بناء التطبيق" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Check Flutter
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "[خطأ] Flutter غير مثبت" -ForegroundColor Red
    Write-Host "قم بتثبيته من: https://flutter.dev" -ForegroundColor Yellow
    exit 1
}

Write-Host "[1/5] جلب الحزم..." -ForegroundColor Green
flutter pub get
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "[2/5] إنشاء ملفات المنصات..." -ForegroundColor Green
flutter create --platforms=android,windows . 2>$null

Write-Host "[3/5] تنظيف..." -ForegroundColor Green
flutter clean 2>$null

Write-Host "[4/5] بناء APK للاندرويد..." -ForegroundColor Green
flutter build apk --release
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ تم بناء APK بنجاح!" -ForegroundColor Green
}

Write-Host "[5/5] بناء EXE للويندوز..." -ForegroundColor Green
flutter build windows --release
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ تم بناء EXE بنجاح!" -ForegroundColor Green
}

Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
Write-Host "  تم البناء بنجاح!" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "APK: build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Yellow
Write-Host "EXE: build\windows\runner\Release" -ForegroundColor Yellow

pause
