# Script untuk mengunggah Firestore Rules ke Firebase Console (project: belanjadigital)
$ErrorActionPreference = "Stop"

if (-not (Get-Command firebase -ErrorAction SilentlyContinue)) {
    Write-Host "Firebase CLI belum terpasang." -ForegroundColor Red
    Write-Host "Pasang dengan: npm install -g firebase-tools" -ForegroundColor Yellow
    exit 1
}

Write-Host "Memastikan login Firebase CLI..." -ForegroundColor Cyan
firebase login --reauth

Write-Host "Mengirim firestore.rules ke project belanjadigital..." -ForegroundColor Cyan
firebase deploy --only firestore:rules --project belanjadigital

Write-Host "Selesai! Rules sudah aktif di Firebase Console." -ForegroundColor Green
