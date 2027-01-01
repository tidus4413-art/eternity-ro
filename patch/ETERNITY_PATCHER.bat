@echo off
chcp 65001 >nul
title Eternity - Mise a jour
color 0A

set "PATCHURL=https://tidus4413-art.github.io/eternity-ro/patch"
set "PALETTESURL=https://github.com/tidus4413-art/eternity-ro/releases/download/palettes-v1/palettes.grf"
set "PALETTESSIZE=127345427"
set "CLIENTDIR=%~dp0"
if "%CLIENTDIR:~-1%"=="\" set "CLIENTDIR=%CLIENTDIR:~0,-1%"

echo ============================================
echo         ETERNITY - MISE A JOUR
echo ============================================
echo.
echo Dossier du client : %CLIENTDIR%
echo Serveur de patch  : %PATCHURL%
echo.

echo [1/5] Verification de la connexion...
curl -s -f -o "%TEMP%\eternity_patchlist.txt" "%PATCHURL%/patchlist.txt"
if errorlevel 1 (
    echo.
    echo [!] Impossible de joindre le serveur de patch.
    echo     Le jeu va se lancer sans mise a jour.
    echo.
    goto LANCER
)

echo [2/5] Comparaison des fichiers...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$url='%PATCHURL%'; $dir='%CLIENTDIR%'; $tmp='%TEMP%\eternity_patchlist.txt';" ^
  "$n=0;" ^
  "Get-Content $tmp | Where-Object { $_ -notmatch '^#' -and $_.Trim() -ne '' } | ForEach-Object {" ^
  "  $p=$_ -split ' ',3; $taille=$p[0]; $hash=$p[1]; $rel=$p[2];" ^
  "  if ($rel -eq 'ETERNITY_PATCHER.bat') { return };" ^
  "  $cible=Join-Path $dir $rel;" ^
  "  $ok=$false;" ^
  "  if (Test-Path $cible) {" ^
  "    if ((Get-Item $cible).Length -eq [int64]$taille) {" ^
  "      $h=(Get-FileHash -Algorithm MD5 $cible).Hash.ToLower();" ^
  "      if ($h -eq $hash) { $ok=$true }" ^
  "    }" ^
  "  }" ^
  "  if (-not $ok) {" ^
  "    $dest=Join-Path $dir $rel;" ^
  "    $parent=Split-Path $dest -Parent;" ^
  "    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null };" ^
  "    Write-Host ('   Telechargement : ' + $rel);" ^
  "    Invoke-WebRequest -Uri ($url + '/' + $rel) -OutFile $dest -UseBasicParsing;" ^
  "    $n++;" ^
  "  }" ^
  "}; Write-Host ('   ' + $n + ' fichier(s) mis a jour.');"

if errorlevel 1 (
    echo.
    echo [!] Une erreur est survenue pendant la mise a jour.
    echo     Le jeu va se lancer quand meme.
    echo.
)

echo.
echo [3/5] Palettes de classes 4e...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$dir='%CLIENTDIR%'; $url='%PALETTESURL%'; $taille=[int64]%PALETTESSIZE%;" ^
  "$grf=Join-Path $dir 'palettes.grf'; $ok=$false;" ^
  "if (Test-Path $grf) { if ((Get-Item $grf).Length -eq $taille) { $ok=$true } };" ^
  "if ($ok) { Write-Host '   palettes.grf deja present.' } else {" ^
  "  Write-Host '   Telechargement de palettes.grf (121 Mo), patiente...';" ^
  "  try { Invoke-WebRequest -Uri $url -OutFile $grf -UseBasicParsing; Write-Host '   palettes.grf installe.' }" ^
  "  catch { Write-Host '   [!] Echec du telechargement de palettes.grf.'; exit 1 }" ^
  "};" ^
  "$ini=Join-Path $dir 'DATA.INI';" ^
  "if (Test-Path $ini) {" ^
  "  $lignes=Get-Content $ini;" ^
  "  if (-not ($lignes -match '^\s*2\s*=\s*palettes\.grf\s*$')) {" ^
  "    $lignes += '2=palettes.grf';" ^
  "    Set-Content -Path $ini -Value $lignes -Encoding ASCII;" ^
  "    Write-Host '   DATA.INI complete avec 2=palettes.grf.';" ^
  "  } else { Write-Host '   DATA.INI deja correct.' }" ^
  "} else { Write-Host '   [!] DATA.INI introuvable, ligne non ajoutee.' }"

echo.
echo [4/5] Mise a jour du patcher...
curl -s -f -o "%TEMP%\ETERNITY_PATCHER.new" "%PATCHURL%/ETERNITY_PATCHER.bat"
if errorlevel 1 (
    echo   [!] Telechargement impossible, patcher inchange.
) else (
    echo   Nouveau patcher recupere, il sera pose apres la fermeture.
    start "" /b cmd /c "ping -n 5 127.0.0.1 >nul & move /y ""%TEMP%\ETERNITY_PATCHER.new"" ""%CLIENTDIR%\ETERNITY_PATCHER.bat"" >nul"
)

echo.
echo [5/5] Lancement du jeu...
start "" "%CLIENTDIR%\Ragexe.exe"
exit /b 0

:LANCER
echo [5/5] Lancement du jeu...
start "" "%CLIENTDIR%\Ragexe.exe"
exit /b 0
