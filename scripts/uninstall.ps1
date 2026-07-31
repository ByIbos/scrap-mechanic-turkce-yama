<#
    Scrap Mechanic - Turkish Language Pack
    Uninstaller

    Do not run this file directly. Use uninstall.bat in the parent folder.
#>

$ErrorActionPreference = 'Stop'
$Root   = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Backup = Join-Path $Root 'backup'

$TargetLanguages = @('Turkish', 'English', 'Polish')
$Copies = @(
    @{ Backup = 'Data_Gui_Language';          Target = 'Data\Gui\Language' },
    @{ Backup = 'Survival_Gui_Language';      Target = 'Survival\Gui\Language' },
    @{ Backup = 'ChallengeData_Gui_Language'; Target = 'ChallengeData\Gui\Language' }
)

function Write-Ok($t)   { Write-Host "  $t" -ForegroundColor Green }
function Write-Warn($t) { Write-Host "  $t" -ForegroundColor Yellow }
function Write-Err($t)  { Write-Host "  $t" -ForegroundColor Red }

function Test-GameFolder($path) {
    if ([string]::IsNullOrWhiteSpace($path)) { return $false }
    return Test-Path (Join-Path $path 'Release\ScrapMechanic.exe')
}

Clear-Host
Write-Host '============================================================'
Write-Host '  Scrap Mechanic - Turkish Language Pack'
Write-Host '  Uninstaller'
Write-Host '============================================================'
Write-Host ''

if (-not (Test-Path $Backup)) {
    Write-Warn 'No backup folder found.'
    Write-Host ''
    Write-Host '  Restore the original files through Steam instead:'
    Write-Host ''
    Write-Host '    Steam > right-click Scrap Mechanic > Properties >'
    Write-Host '    Installed Files > Verify integrity of game files'
    Write-Host ''
    Write-Host '  Saved worlds and blueprints are not affected.'
    Write-Host ''
    Read-Host 'Press Enter to exit'
    exit 0
}

Write-Host '  Enter the folder that contains Release\ScrapMechanic.exe'
Write-Host '  Example:  D:\SteamLibrary\steamapps\common\Scrap Mechanic'
Write-Host ''
$game = (Read-Host '  Game folder').Trim().Trim('"')

if (-not (Test-GameFolder $game)) {
    Write-Host ''
    Write-Err 'That folder does not contain Release\ScrapMechanic.exe'
    Read-Host 'Press Enter to exit'
    exit 1
}

if (Get-Process 'ScrapMechanic' -ErrorAction SilentlyContinue) {
    Write-Host ''
    Write-Warn 'Scrap Mechanic is running. Close it before continuing.'
    Read-Host '  Press Enter once the game is closed'
}

Write-Host ''
Write-Host 'Restoring...' -ForegroundColor Cyan

$restored = 0
foreach ($c in $Copies) {
    foreach ($lang in $TargetLanguages) {
        $src = Join-Path $Backup "$($c.Backup)\$lang"
        if (-not (Test-Path $src)) { continue }
        $dst = Join-Path $game "$($c.Target)\$lang"
        if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
        Copy-Item $src -Destination $dst -Recurse -Force
        foreach ($f in (Get-ChildItem $dst -Recurse -File)) { $f.LastWriteTime = Get-Date }
        $restored++
    }
    Write-Ok "$($c.Target)"
}

foreach ($pair in @(
    @{ File = 'languages.json';          Target = 'Data\Gui\Language\languages.json' },
    @{ File = 'ManualFontDataInput.xml'; Target = 'Data\Gui\Fonts\ManualFontDataInput.xml' })) {
    $src = Join-Path $Backup $pair.File
    if (Test-Path $src) {
        $dst = Join-Path $game $pair.Target
        Copy-Item $src -Destination $dst -Force
        (Get-Item $dst).LastWriteTime = Get-Date
        Write-Ok $pair.File
    }
}

Write-Host ''
Write-Host '============================================================' -ForegroundColor Green
Write-Host "  Done - $restored language folders restored" -ForegroundColor Green
Write-Host '============================================================' -ForegroundColor Green
Write-Host ''
Write-Host '  If anything still looks wrong, verify the game files'
Write-Host '  through Steam to be sure.'
Write-Host ''
Read-Host 'Press Enter to exit'
exit 0
