@echo off
title Installazione GearRack
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText('%~f0',[Text.Encoding]::UTF8); $i=$t.IndexOf('::PS'+'BEGIN'); & ([scriptblock]::Create($t.Substring($i+9))) -Cartella '%~dp0' -Forza '%~1'; if ($global:GR_OK) { exit 0 } else { exit 1 }"
if errorlevel 1 goto errore
echo.
echo Questa finestra si chiude da sola tra 10 secondi...
timeout /t 10 /nobreak
exit /b 0
:errore
echo.
pause
exit /b 1
::PSBEGIN
param([string]$Cartella, [string]$Forza)
$ErrorActionPreference = 'Continue'
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host '  Installazione automatica GearRack per Rhino 8 e 9' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ''

# ---- 1) pacchetto .yak piu' recente accanto al file bat
$cartella = $Cartella.TrimEnd('\')
$yaks = @(Get-ChildItem -LiteralPath $cartella -Filter 'GearRack-*.yak' -ErrorAction SilentlyContinue)
if ($yaks.Count -eq 0) {
    Write-Host "[ERRORE] Nessun file GearRack-*.yak in: $cartella" -ForegroundColor Red
    Write-Host 'Metti questo file .bat nella stessa cartella del pacchetto .yak.'
    return
}
$rx = '^GearRack-(\d+(\.\d+)*)\.yak$'
$yak = $yaks | Sort-Object { [version]($_.Name -replace $rx, '$1') } -Descending | Select-Object -First 1
$ver = $yak.Name -replace $rx, '$1'
if ($yaks.Count -gt 1) { Write-Host ("Trovati {0} pacchetti: uso il piu' recente." -f $yaks.Count) }
Write-Host "Pacchetto : $($yak.FullName)"
Write-Host "Versione  : $ver"
Write-Host ''

# ---- 2) cerca TUTTE le installazioni di Rhino (registro + cartelle abituali)
$dirs = New-Object System.Collections.Generic.List[string]
if ($Forza) { $dirs.Add($Forza) }
foreach ($r in 'HKLM:\SOFTWARE\McNeel', 'HKLM:\SOFTWARE\WOW6432Node\McNeel', 'HKCU:\SOFTWARE\McNeel') {
    if (Test-Path $r) {
        Get-ChildItem $r -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
            $k = $_
            foreach ($n in $k.GetValueNames()) {
                $v = $k.GetValue($n)
                if (($v -is [string]) -and ($v -match '^[A-Za-z]:\\')) { $dirs.Add($v) }
            }
        }
    }
}
$exes = @{}
function Aggiungi($p) {
    if ($p -and (Test-Path -LiteralPath $p -PathType Leaf)) { $exes[$p.ToLower()] = $p }
}
foreach ($d in $dirs) {
    $b = $d.TrimEnd('\')
    if ($b -match 'Rhino\.exe$') { Aggiungi $b; continue }
    Aggiungi (Join-Path $b 'Rhino.exe')
    Aggiungi (Join-Path $b 'System\Rhino.exe')
}
foreach ($drv in (Get-PSDrive -PSProvider FileSystem)) {
    foreach ($m in 'Program Files\Rhino*\System\Rhino.exe', 'Rhino*\System\Rhino.exe', 'Rhino\*\System\Rhino.exe') {
        Get-ChildItem -Path ($drv.Root + $m) -ErrorAction SilentlyContinue | ForEach-Object { Aggiungi $_.FullName }
    }
}
$trovati = @()
foreach ($p in $exes.Values) {
    $fi = [Diagnostics.FileVersionInfo]::GetVersionInfo($p)
    $trovati += [pscustomobject]@{
        Exe = $p; Dir = (Split-Path $p -Parent); Major = $fi.FileMajorPart
        Versione = $fi.ProductVersion; Yak = (Join-Path (Split-Path $p -Parent) 'Yak.exe')
    }
}
$trovati = @($trovati | Sort-Object Major, Exe)
if ($trovati.Count -eq 0) {
    Write-Host '[ERRORE] Nessuna installazione di Rhino trovata.' -ForegroundColor Red
    Write-Host 'Riesegui indicando la cartella System, ad esempio:'
    Write-Host '   installa_GearRack.bat "D:\Rhino\RHINO 8\System"'
    return
}
Write-Host ("Installazioni di Rhino trovate: {0}" -f $trovati.Count)
$i = 0
foreach ($t in $trovati) {
    $i++
    $nota = if ($t.Major -ge 8) { 'compatibile' } else { 'NON compatibile: serve Rhino 8 o successivo' }
    Write-Host ("  {0}) Rhino {1} ({2})  {3}  [{4}]" -f $i, $t.Major, $t.Versione, $t.Dir, $nota)
}
Write-Host ''
$scelta = $null
while (-not $scelta) {
    if ($trovati.Count -eq 1) {
        $scelta = $trovati[0]
        Read-Host 'Trovata una sola installazione. Premi Invio per continuare'
        break
    }
    $n = Read-Host ("Su quale installazione vuoi installare il plug-in? [1-{0}]" -f $trovati.Count)
    if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $trovati.Count) {
        $scelta = $trovati[[int]$n - 1]
    } else {
        Write-Host 'Scelta non valida, riprova.' -ForegroundColor Yellow
    }
}
if ($scelta.Major -lt 8) {
    Write-Host ("[ATTENZIONE] Il pacchetto serve Rhino 8 o successivo, hai scelto Rhino {0}: Yak potrebbe rifiutarlo." -f $scelta.Major) -ForegroundColor Yellow
    $c = Read-Host 'Continuare comunque? [S/N]'
    if ($c -notmatch '^[sSyY]') { Write-Host 'Annullato.'; return }
}
if (-not (Test-Path -LiteralPath $scelta.Yak)) {
    Write-Host "[ERRORE] Yak.exe non trovato in: $($scelta.Dir)" -ForegroundColor Red
    return
}
Write-Host "Uso Rhino : $($scelta.Dir)"
Write-Host ''

$aperti = @(Get-Process -Name Rhino -ErrorAction SilentlyContinue)
if ($aperti.Count -gt 0) {
    Write-Host '[ATTENZIONE] Rhino e'' aperto: lo chiudo prima dell''installazione.' -ForegroundColor Yellow
    Write-Host 'Se ci sono file non salvati, Rhino chiedera'' se salvarli: rispondi nella sua finestra.'
    foreach ($p in $aperti) { try { [void]$p.CloseMainWindow() } catch {} }
    $limite = (Get-Date).AddSeconds(90)
    while ((Get-Process -Name Rhino -ErrorAction SilentlyContinue) -and ((Get-Date) -lt $limite)) {
        Start-Sleep -Seconds 1
    }
    if (Get-Process -Name Rhino -ErrorAction SilentlyContinue) {
        $f = Read-Host 'Rhino non si e'' chiuso. Forzare la chiusura (i dati non salvati si perdono)? [S/N]'
        if ($f -match '^[sSyY]') {
            Get-Process -Name Rhino -ErrorAction SilentlyContinue | Stop-Process -Force
            Start-Sleep -Seconds 2
        }
    }
    if (Get-Process -Name Rhino -ErrorAction SilentlyContinue) {
        Write-Host '[ERRORE] Rhino e'' ancora aperto: installazione annullata.' -ForegroundColor Red
        return
    }
    Write-Host '[OK] Rhino chiuso.' -ForegroundColor Green
    Write-Host ''
}

# ---- 3) rimuove la versione vecchia e installa la nuova
Write-Host 'Rimozione delle versioni precedenti...'
$yakexe = $scelta.Yak
& $yakexe uninstall GearRack 2>&1 | Out-Null
Write-Host "Installazione di $($yak.Name) ..."
& $yakexe install $yak.FullName
if ($LASTEXITCODE -ne 0) {
    Write-Host '[ERRORE] Yak ha restituito un errore (vedi sopra).' -ForegroundColor Red
    return
}

# ---- 4) elimina cartelle di versioni vecchie rimaste
$pkg = Join-Path $env:APPDATA ("McNeel\Rhinoceros\packages\{0}.0\GearRack" -f $scelta.Major)
if (Test-Path $pkg) {
    Get-ChildItem -LiteralPath $pkg -Directory | Where-Object { $_.Name -ne $ver } | ForEach-Object {
        Write-Host "Elimino vecchia versione: $($_.Name)"
        Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
}
$scriptPy = Join-Path $pkg "$ver\gear_rack_rhino.py"
if (-not (Test-Path -LiteralPath $scriptPy)) {
    Write-Host "[ERRORE] File non trovato dopo l'installazione: $scriptPy" -ForegroundColor Red
    return
}
Write-Host "[OK] Installato in: $pkg\$ver" -ForegroundColor Green

# ---- 5) avviatore (launcher) permanente
$utf8 = New-Object Text.UTF8Encoding($false)
$ui = Join-Path $env:APPDATA ("McNeel\Rhinoceros\{0}.0\GearRack" -f $scelta.Major)
New-Item -ItemType Directory -Force -Path $ui | Out-Null
$avv = Join-Path $ui 'avvia_gearrack.py'
$launcher = @'
# -*- coding: utf-8 -*-
# Avviatore GearRack: usa sempre la versione piu' recente del pacchetto.
import io, os, sys
import Rhino

def _ver(n):
    try:
        return tuple(int(x) for x in n.split("."))
    except Exception:
        return (0,)

if os.name == "nt":
    base = os.environ.get("APPDATA") or os.path.expanduser("~")
else:
    base = os.path.join(os.path.expanduser("~"), "Library", "Application Support")
radice = os.path.join(base, "McNeel", "Rhinoceros", "packages")
try:
    rv = "%d.0" % int(Rhino.RhinoApp.ExeVersion)
except Exception:
    rv = "8.0"
script = None
for cartella in [rv] + sorted(os.listdir(radice) if os.path.isdir(radice) else [], reverse=True):
    pkg = os.path.join(radice, cartella, "GearRack")
    if os.path.isdir(pkg):
        for v in sorted(os.listdir(pkg), key=_ver, reverse=True):
            cand = os.path.join(pkg, v, "gear_rack_rhino.py")
            if os.path.isfile(cand):
                script = cand
                break
    if script:
        break
if not script:
    print("GearRack: pacchetto non trovato in " + radice)
else:
    data = io.open(script, encoding="utf-8").read()
    if sys.version_info[0] < 3:
        data = data.encode("utf-8")
    exec(compile(data, script, "exec"), {"__name__": "__main__", "__file__": script})
'@
[IO.File]::WriteAllText($avv, $launcher, $utf8)
Write-Host "[OK] Avviatore: $avv" -ForegroundColor Green

# ---- 5b) menu e barra: GearRack.rui (nome fisso) scritto ADESSO, a Rhino chiuso.
#          Sostituirlo a Rhino aperto lascia nella barra un menu che non fa nulla.
$ruiSrc = Join-Path $pkg "$ver\GearRack.rui"
if (Test-Path -LiteralPath $ruiSrc) {
    Get-ChildItem -LiteralPath $ui -Filter 'GearRack*.rui' -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    $rt = [IO.File]::ReadAllText($ruiSrc, [Text.Encoding]::UTF8)
    $macro = '<script>! -_RunPythonScript "' + [Security.SecurityElement]::Escape($avv) + '"</script>'
    $rt = $rt.Replace('<script>! _GearRack</script>', $macro)
    [IO.File]::WriteAllText((Join-Path $ui 'GearRack.rui'), $rt, $utf8)
    Write-Host "[OK] Menu: $(Join-Path $ui 'GearRack.rui')" -ForegroundColor Green
} else {
    Write-Host "[ATTENZIONE] GearRack.rui non trovato nel pacchetto: il menu lo crea GearRack al primo avvio." -ForegroundColor Yellow
}
Write-Host ''

# ---- 6) primo avvio
Write-Host 'Installazione completata.'
Write-Host ''
$r = Read-Host 'Avviare ora Rhino per verificare il funzionamento? [S/N]'
if ($r -match '^[sSyY]') {
    $arg = '/runscript="-_RunPythonScript ""{0}"""' -f $scriptPy
    Start-Process -FilePath $scelta.Exe -ArgumentList $arg
    Write-Host ''
    Write-Host "Rhino in avvio con GearRack v$ver."
    Write-Host "Se la finestra non compare, digita in Rhino:  _RunPythonScript"
    Write-Host "e scegli il file: $scriptPy"
} else {
    Write-Host ''
    Write-Host 'Avvio manuale: in Rhino digita  _RunPythonScript  e scegli:'
    Write-Host "   $scriptPy"
    Write-Host ''
    Write-Host 'Oppure usa l''avviatore (punta sempre alla versione piu'' recente):'
    Write-Host "   $avv"
}
Write-Host ''
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host "  GearRack v$ver installato correttamente." -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan
$global:GR_OK = $true
