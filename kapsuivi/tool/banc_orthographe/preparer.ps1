# Prépare le banc d'essai : télécharge le dictionnaire Dicollecte (classique)
# et installe les dépendances Python dans un environnement local (.venv).
# Usage : powershell -File tool/banc_orthographe/preparer.ps1
$ErrorActionPreference = 'Stop'
$ici = Split-Path -Parent $MyInvocation.MyCommand.Path
$dico = Join-Path $ici 'dico'
New-Item -ItemType Directory -Force -Path $dico | Out-Null

$base = 'https://codeberg.org/api/v1/repos/dicollage/dictionnaires/raw/dictionaries'
foreach ($f in 'fr-classique.aff', 'fr-classique.dic') {
    $cible = Join-Path $dico $f
    if (-not (Test-Path $cible)) {
        Write-Host "Téléchargement de $f"
        Invoke-WebRequest "$base/$f" -OutFile $cible
    }
}
# Licence et notice du dictionnaire (MPL 2.0).
foreach ($f in 'LICENSE', 'README_dict_fr.txt') {
    $cible = Join-Path $dico $f
    if (-not (Test-Path $cible)) {
        Invoke-WebRequest "https://codeberg.org/api/v1/repos/dicollage/dictionnaires/raw/$f" -OutFile $cible
    }
}

$venv = Join-Path $ici '.venv'
if (-not (Test-Path $venv)) { python -m venv $venv }
& (Join-Path $venv 'Scripts\python.exe') -m pip install --quiet --upgrade pip
& (Join-Path $venv 'Scripts\python.exe') -m pip install --quiet spylls psutil
Write-Host 'Prêt.'
