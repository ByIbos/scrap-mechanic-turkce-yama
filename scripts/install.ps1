<#
    Scrap Mechanic - Turkish Language Pack
    Installer

    Do not run this file directly. Use install.bat in the parent folder.
#>

$ErrorActionPreference = 'Stop'
$Root  = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Files = Join-Path $Root 'files'

# Same content is written to all three folders so the patch works no matter
# which language Steam is set to.
$TargetLanguages = @('Turkish', 'English', 'Polish')

$Copies = @(
    @{ Source = 'Data_Turkish';      Target = 'Data\Gui\Language' },
    @{ Source = 'Survival_Turkish';  Target = 'Survival\Gui\Language' },
    @{ Source = 'Challenge_Turkish'; Target = 'ChallengeData\Gui\Language' }
)

function Write-Head($text) { Write-Host ''; Write-Host $text -ForegroundColor Cyan }
function Write-Ok($text)   { Write-Host "  $text" -ForegroundColor Green }
function Write-Warn($text) { Write-Host "  $text" -ForegroundColor Yellow }
function Write-Err($text)  { Write-Host "  $text" -ForegroundColor Red }

function Test-GameFolder($path) {
    if ([string]::IsNullOrWhiteSpace($path)) { return $false }
    return Test-Path (Join-Path $path 'Release\ScrapMechanic.exe')
}

# Reads Steam's library folder list so the game is found on any drive.
function Find-GameFolder {
    $steam = $null
    foreach ($key in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam')) {
        try {
            $v = (Get-ItemProperty -Path $key -ErrorAction Stop)
            if ($v.SteamPath)     { $steam = $v.SteamPath }
            elseif ($v.InstallPath) { $steam = $v.InstallPath }
            if ($steam) { break }
        } catch { }
    }

    $libraries = New-Object System.Collections.Generic.List[string]
    if ($steam) {
        $steam = $steam.Replace('/', '\')
        $libraries.Add($steam)
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            foreach ($m in [regex]::Matches((Get-Content $vdf -Raw), '"path"\s*"([^"]+)"')) {
                $libraries.Add($m.Groups[1].Value.Replace('\\', '\'))
            }
        }
    }

    foreach ($drive in (Get-PSDrive -PSProvider FileSystem | Select-Object -ExpandProperty Root)) {
        $libraries.Add((Join-Path $drive 'SteamLibrary'))
        $libraries.Add((Join-Path $drive 'Program Files (x86)\Steam'))
    }

    foreach ($lib in $libraries) {
        $candidate = Join-Path $lib 'steamapps\common\Scrap Mechanic'
        if (Test-GameFolder $candidate) { return $candidate }
    }
    return $null
}

<#
    The game keeps a pre-parsed copy of every language file in Cache\Data and
    decides whether to re-read a file by looking at its last write time.
    Copy-Item preserves that timestamp, so without this step the game keeps
    serving the old cached strings and nothing changes on screen.
#>
function Reset-Timestamps($path) {
    $now = Get-Date
    $count = 0
    foreach ($file in (Get-ChildItem $path -Recurse -File)) {
        $file.LastWriteTime = $now
        $count++
    }
    return $count
}

function Backup-Original($game) {
    $backup = Join-Path $Root 'backup'
    if (Test-Path $backup) {
        Write-Warn 'Backup already exists, skipping.'
        return
    }
    New-Item -ItemType Directory -Path $backup -Force | Out-Null

    foreach ($c in $Copies) {
        $langRoot = Join-Path $game $c.Target
        if (-not (Test-Path $langRoot)) { continue }
        foreach ($lang in $TargetLanguages) {
            $src = Join-Path $langRoot $lang
            if (Test-Path $src) {
                $dst = Join-Path $backup ($c.Target.Replace('\', '_') + "\$lang")
                New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null
                Copy-Item $src -Destination $dst -Recurse -Force
            }
        }
    }
    foreach ($extra in @('Data\Gui\Language\languages.json', 'Data\Gui\Fonts\ManualFontDataInput.xml')) {
        $src = Join-Path $game $extra
        if (Test-Path $src) { Copy-Item $src -Destination (Join-Path $backup (Split-Path $extra -Leaf)) -Force }
    }
    Write-Ok 'Original files backed up to backup\'
}

function Install-Patch($game) {
    $written = 0

    foreach ($c in $Copies) {
        $source = Join-Path $Files $c.Source
        if (-not (Test-Path $source)) { Write-Warn "$($c.Source) missing, skipped."; continue }

        $langRoot = Join-Path $game $c.Target
        if (-not (Test-Path $langRoot)) { Write-Warn "$($c.Target) missing, skipped."; continue }

        foreach ($lang in $TargetLanguages) {
            $dst = Join-Path $langRoot $lang
            if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
            Copy-Item $source -Destination $dst -Recurse -Force
            $written += Reset-Timestamps $dst
        }
        Write-Ok "$($c.Source) -> $($c.Target)"
    }

    # Maps Steam's "turkish" locale to the Turkish folder.
    $lj = Join-Path $Files 'languages.json'
    if (Test-Path $lj) {
        $dst = Join-Path $game 'Data\Gui\Language\languages.json'
        Copy-Item $lj -Destination $dst -Force
        (Get-Item $dst).LastWriteTime = Get-Date
        Write-Ok 'languages.json  -> turkish mapped to Turkish folder'
    }

    # Widens the font atlas character range so Turkish glyphs are rendered.
    $lf = Join-Path $Files 'ManualFontDataInput.xml'
    if (Test-Path $lf) {
        $dst = Join-Path $game 'Data\Gui\Fonts\ManualFontDataInput.xml'
        Copy-Item $lf -Destination $dst -Force
        (Get-Item $dst).LastWriteTime = Get-Date
        Write-Ok 'ManualFontDataInput.xml -> font character range widened'
    }

    return $written
}

# ----------------------------------------------------------------------------

Clear-Host
Write-Host '============================================================'
Write-Host '  Scrap Mechanic - Turkish Language Pack'
Write-Host '  Installer'
Write-Host '============================================================'

if (-not (Test-Path $Files)) {
    Write-Err "'files' folder not found next to install.bat."
    Write-Err 'Extract the whole archive before running the installer.'
    Read-Host 'Press Enter to exit'
    exit 1
}

Write-Head 'Locating the game...'
$detected = Find-GameFolder
if ($detected) {
    Write-Ok "Found: $detected"
    Write-Host ''
    Write-Host '  Press Enter to use this path, or type a different one.'
} else {
    Write-Warn 'Could not detect the game automatically.'
    Write-Host ''
    Write-Host '  Enter the folder that contains Release\ScrapMechanic.exe'
    Write-Host '  Example:  D:\SteamLibrary\steamapps\common\Scrap Mechanic'
}

Write-Host ''
$typed = (Read-Host '  Game folder').Trim().Trim('"')
$game  = if ($typed) { $typed } else { $detected }

if (-not (Test-GameFolder $game)) {
    Write-Host ''
    Write-Err 'That folder does not contain Release\ScrapMechanic.exe'
    Write-Err 'Example: D:\SteamLibrary\steamapps\common\Scrap Mechanic'
    Write-Host ''
    Write-Host '  Tip: in Steam, right-click the game > Manage > Browse local files.'
    Write-Host ''
    Read-Host 'Press Enter to exit'
    exit 1
}

if (Get-Process 'ScrapMechanic' -ErrorAction SilentlyContinue) {
    Write-Host ''
    Write-Warn 'Scrap Mechanic is running. Close it before continuing.'
    Read-Host '  Press Enter once the game is closed'
}

Write-Head '[1/2] Backing up original files...'
try { Backup-Original $game } catch { Write-Warn "Backup failed ($($_.Exception.Message)). Continuing." }

Write-Head '[2/2] Installing...'
try {
    $n = Install-Patch $game
} catch {
    Write-Host ''
    Write-Err $_.Exception.Message
    Read-Host 'Press Enter to exit'
    exit 1
}

Write-Host ''
Write-Host '============================================================' -ForegroundColor Green
Write-Host "  Done - $n files written" -ForegroundColor Green
Write-Host '============================================================' -ForegroundColor Green
Write-Host ''
Write-Host '  Start the game. It will be in Turkish regardless of your'
Write-Host '  Steam language setting.'
Write-Host ''
Write-Host '  Do not delete the Cache folder by hand. The game verifies its'
Write-Host '  own data files and may refuse to load a world if you do.'
Write-Host ''
Write-Host '  To uninstall: run uninstall.bat'
Write-Host ''
Read-Host 'Press Enter to exit'
exit 0
