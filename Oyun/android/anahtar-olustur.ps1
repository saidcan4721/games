# Metropol — Google Play yükleme anahtarı oluşturma
# Bu betiği bir kez çalıştır. Şifreyi sen belirlersin; anahtar yalnızca bu bilgisayarda kalır.
# ÖNEMLİ: Oluşan metropol-upload.jks dosyasını ve şifreni güvenli bir yere yedekle (USB bellek, şifre yöneticisi).
# Kaybedersen Play Console'dan "yükleme anahtarını sıfırla" talebi açman gerekir.

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$keytool = "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"
if (Test-Path metropol-upload.jks) { Write-Host "metropol-upload.jks zaten var, yenisi oluşturulmadı." -ForegroundColor Yellow; exit 1 }

$sec = Read-Host "Anahtar için bir şifre belirle (en az 8 karakter)" -AsSecureString
$sec2 = Read-Host "Şifreyi tekrar gir" -AsSecureString
$p1 = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
$p2 = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec2))
if ($p1 -ne $p2) { throw "Şifreler aynı değil." }
if ($p1.Length -lt 8) { throw "Şifre en az 8 karakter olmalı." }
$ad = Read-Host "Ad Soyad (sertifikada görünür)"

& $keytool -genkeypair -v -keystore metropol-upload.jks -alias metropol -keyalg RSA -keysize 2048 -validity 10000 `
  -storepass $p1 -keypass $p1 -dname "CN=$ad, C=TR"
if ($LASTEXITCODE -ne 0) { throw "keytool başarısız oldu." }

@"
storeFile=metropol-upload.jks
storePassword=$p1
keyAlias=metropol
keyPassword=$p1
"@ | Out-File -Encoding ascii keystore.properties

Write-Host ""
Write-Host "Tamam! metropol-upload.jks ve keystore.properties oluşturuldu." -ForegroundColor Green
Write-Host "Bu iki dosyayı yedekle; git'e girmezler." -ForegroundColor Green
