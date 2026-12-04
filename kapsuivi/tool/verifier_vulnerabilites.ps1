# Veille des vulnerabilites des dependances (spec securite-cles, tache 1.1).
# A lancer chaque mois (voir le rappel dans .kiro/specs/securite-cles/tasks.md).
#
#   powershell -File tool\verifier_vulnerabilites.ps1
#
# 1. osv-scanner lit pubspec.lock et signale les failles connues (base OSV).
#    Installation (une fois) : winget install Google.OSVScanner
#    ou https://google.github.io/osv-scanner/installation/
# 2. flutter pub outdated liste les dependances en retard.
# 3. Rappel : consulter le catalogue KEV de la CISA (failles exploitees), en
#    particulier Android Framework et Skia / libpng.
#    https://www.cisa.gov/known-exploited-vulnerabilities-catalog

$ErrorActionPreference = 'Continue'
Set-Location (Split-Path -Parent $PSScriptRoot)

Write-Host "=== 1. osv-scanner (pubspec.lock) ===" -ForegroundColor Cyan
if (Get-Command osv-scanner -ErrorAction SilentlyContinue) {
    osv-scanner scan source --lockfile pubspec.lock
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Des vulnerabilites sont signalees : a examiner." -ForegroundColor Yellow
    }
} else {
    Write-Host "osv-scanner n'est pas installe : winget install Google.OSVScanner" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== 2. flutter pub outdated ===" -ForegroundColor Cyan
flutter pub outdated

Write-Host ""
Write-Host "=== 3. Rappel ===" -ForegroundColor Cyan
Write-Host "Consulter le catalogue KEV de la CISA :"
Write-Host "https://www.cisa.gov/known-exploited-vulnerabilities-catalog"
