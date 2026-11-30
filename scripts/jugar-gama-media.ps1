# Starts VIctory with the settings that played best on a mid-range PC: Ryzen 5 5600G, RTX 2060 SUPER 8 GB,
# 16 GB RAM, Windows 11 (see README.md). Called by Jugar-gama-media.cmd; every step can be
# run on its own:
#   -Action play       play (the default)
#   -Action preload    translate the shaders and build the pipelines earlier runs drew with, then play
#   -Action litedrive  play with the game's own settings lighter for driving fast (put back at the end)
#   -Action logs       open the logs folder
#   -Action check      only check that everything is in place
# Nothing here downloads anything by itself: victory.exe asks before it downloads NVIDIA's DLSS or AMD's FSR 3
# files (from NVIDIA's and AMD's own GitHub), answer Y or N there.
param(
    [ValidateSet('play', 'preload', 'litedrive', 'logs', 'check')] [string] $Action = 'play',
    [string] $Game
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $PSScriptRoot
$cfg = Join-Path $here 'jugar-gama-media.txt'

function Find-Victory {
    foreach ($p in @("$here\victory.exe", "$here\target\release\victory.exe")) { if (Test-Path $p) { return (Resolve-Path $p).Path } }
    return $null
}

function Find-Game {
    if ($Game -and (Test-Path $Game)) { return (Resolve-Path $Game).Path }
    if (Test-Path $cfg) {
        $saved = (Get-Content $cfg -TotalCount 1).Trim()
        if ($saved -and (Test-Path $saved)) { return $saved }
    }
    if ($env:VICTORY_GAME_DIR -and (Test-Path "$env:VICTORY_GAME_DIR\game_scarlett_master.exe")) { return "$env:VICTORY_GAME_DIR\game_scarlett_master.exe" }
    foreach ($p in @("$here\game_scarlett_master.exe", "$here\..\game_scarlett_master.exe")) { if (Test-Path $p) { return (Resolve-Path $p).Path } }
    $found = Get-ChildItem (Split-Path -Parent $here) -Filter game_scarlett_master.exe -Recurse -Depth 3 -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { return $found.FullName }
    Write-Host ''
    Write-Host 'No encontre game_scarlett_master.exe (el ejecutable del juego).'
    $typed = (Read-Host 'Pega la ruta completa de game_scarlett_master.exe (o de su carpeta)').Trim('" ')
    if (Test-Path "$typed\game_scarlett_master.exe") { $typed = "$typed\game_scarlett_master.exe" }
    if (-not (Test-Path $typed)) { throw "No existe: $typed" }
    return (Resolve-Path $typed).Path
}

$exe = Find-Victory
if (-not $exe) {
    Write-Host 'Falta victory.exe. Ponelo al lado de este .cmd, o compilalo en esta carpeta con:'
    Write-Host '    cargo build --release -p victory'
    Write-Host '(necesita Rust: https://rustup.rs; la version la fija rust-toolchain.toml)'
    exit 1
}
$home_ = if ($env:VICTORY_HOME) { $env:VICTORY_HOME } else { "$env:LOCALAPPDATA\victory" }
if ($Action -eq 'logs') {
    New-Item -ItemType Directory -Force "$home_\logs" | Out-Null
    Start-Process explorer "$home_\logs"
    exit 0
}
$gameExe = Find-Game
Set-Content $cfg $gameExe -Encoding UTF8
Write-Host "victory.exe: $exe"
Write-Host "Juego:       $gameExe"
Write-Host "Logs:        $home_\logs"
if ($Action -eq 'check') { Write-Host 'Todo en su lugar.'; exit 0 }

# The shader cache is made per build of victory.exe and per these switches: a mark of the build that last preloaded.
$mark = "$home_\jugar-gama-media.precarga"
$build = (Get-Item $exe).LastWriteTimeUtc.ToString('o')
$preloaded = (Test-Path $mark) -and ((Get-Content $mark -TotalCount 1) -eq $build)
$preload = $Action -eq 'preload'
if (-not $preload -and -not $preloaded) {
    Write-Host ''
    Write-Host 'Este victory.exe todavia no preparo los shaders (primera vez, o victory.exe cambio).'
    Write-Host 'Sin la precarga el juego traduce shaders mientras jugas: tirones y arboles o pasto que faltan un rato.'
    Write-Host 'La primera precarga es larga (en un 5600G: shaders unos minutos y pipelines hasta ~30 minutos);'
    Write-Host 'las siguientes, solo lo que cambio. Despues el juego arranca solo.'
    $answer = Read-Host 'Precargar ahora? [S/n]'
    $preload = $answer -notmatch '^[nN]'
}

$set = @(
    # Series S profile inside, DLSS off at the start (F1 can turn it on; what F1 saves goes over these).
    '--series-s', '--dlss', 'off',
    # The title's 32-bit graphics heap used by the card where it is instead of copied (renderer port #1):
    # median 8.2 -> 9.6 fps, p90 9.2 -> 12.0 on the 2060 SUPER.
    '--set', 'VICTORY_PORT_CONSTANTS=1',
    # Wave64 compute programs translated on 32-lane NVIDIA cards too: trees and grass back (the trees'
    # instance culling). Part of the shader cache's key: the first start with it translates every shader.
    '--set', 'VICTORY_LDS_WRITE_ONLY_OK=1',
    # A descriptor write of no placed texture skips the heap's span lock (same result, less waiting).
    '--set', 'VICTORY_SPANS_QUICK=1',
    # Textures up to 88 % of the card's budget, none let in over it (8 GB cards ran out of memory otherwise).
    '--set', 'VICTORY_TEXTURE_ROOM_PERCENT=88',
    '--set', 'VICTORY_TEXTURE_FIRST_UPLOAD_MB=0',
    # The copies that would stay in the PC's memory are the title's own memory instead (trustno1 PR #916,
    # off upstream): about 740 MB of RAM back on 16 GB, frames over 0.5 s 17 -> 8.5 %. At most 1.5 GB pinned.
    '--set', 'VICTORY_INPLACE=3', '--set', 'VICTORY_INPLACE_VIEW=2', '--set', 'VICTORY_INPLACE_MB=1536',
    # Borderless fullscreen (independent flip on Windows 11).
    '--set', 'VICTORY_FULLSCREEN=1',
    # Textures catch up when a scene's first backlog is due, the character bake waits for its sources, the early
    # pass gets 40 ms (LightYearZh/VIctory-NVIDIA-8GB's -Tune8GB) and uploads get 80 ms a pass (didgori/VIctory-Lite).
    '--set', 'VICTORY_TEXTURE_CATCHUP=1', '--set', 'VICTORY_BAKE_TEXTURES_MS=10000',
    '--set', 'VICTORY_EARLY_TEXTURES_MS=40', '--set', 'VICTORY_TEXTURE_STAGE_MS=80',
    # Fast reads: 4 DirectStorage workers above normal instead of one per processor below it. Driving into new map on
    # the 5600G, a read waited 746 ms for a worker in the hitches; with this: median 5.4 -> 7.2 fps, frames over 1 s
    # 9.7 -> 3.3 %.
    '--set', 'VICTORY_DSTORAGE_PRIORITY=1', '--set', 'VICTORY_DSTORAGE_WORKERS=4'
)
if ($preload) {
    $set += '--preload'
    # Only the pipelines earlier runs drew with, once there is such a list (the whole recipe book took 29 minutes on
    # the 5600G). Without one (a first start) everything is warmed: with nothing warmed the world was invisible
    # while thousands of pipelines were made in play, and a 16 GB PC ran out of memory doing it.
    if (Test-Path "$home_\cache\pipelines\early-pipelines.txt") { $set += '--set', 'VICTORY_PRELOAD_USED=1' }
}

# -Action litedrive: the save's settings.xml lighter for this run (fewer, smaller things far away, less
# grass, fewer texture upgrades a frame), put back when the game ends. A backup a closed window left
# behind is the true original and is put back first.
$dataDir = if ($env:VICTORY_DATA_DIR) { $env:VICTORY_DATA_DIR } else { "$env:LOCALAPPDATA\VIctory\data" }
$settingsXml = Get-ChildItem $dataDir -Recurse -Filter settings.xml -ErrorAction SilentlyContinue |
    Where-Object { $_.DirectoryName -like '*\storage\settings' } | Select-Object -First 1
$backup = if ($settingsXml) { "$($settingsXml.FullName).litedrive-backup" } else { $null }
if ($backup -and (Test-Path $backup)) { Move-Item $backup $settingsXml.FullName -Force }
if ($Action -eq 'litedrive') {
    if ($settingsXml) {
        Copy-Item $settingsXml.FullName $backup
        $text = [IO.File]::ReadAllText($backup)
        $lite = [ordered]@{ lodScale = '0.400000'; grassLod = '0.200000'; smallCullThreshold = '3.000000'; maxTexUpgradesPerFrame = '2'; decorationResolutionShift = '2' }
        foreach ($k in $lite.Keys) { $text = [regex]::Replace($text, "(<$k value="")[^""]*("")", "`${1}$($lite[$k])`${2}") }
        [IO.File]::WriteAllText($settingsXml.FullName, $text, (New-Object Text.UTF8Encoding $false))
        Write-Host 'Manejo liviano: lodScale 0.40, grassLod 0.20, smallCullThreshold 3, maxTexUpgradesPerFrame 2, decorationResolutionShift 2 (solo esta partida)'
    } else {
        Write-Host 'Manejo liviano: todavia no hay settings.xml (juga una vez primero); sigue sin cambios.'
    }
    $set += '--set', 'VICTORY_PLACED_ORDER=1'
}

Write-Host ''
Write-Host 'F1 = menu (consola, resolucion, DLSS, generacion de cuadros FSR 3 2x), F3 = estadisticas.'
Write-Host 'Para salir cerra la ventana del juego, no esta consola.'
try {
    & $exe play $gameExe @set
    # (The game's exit code says nothing here: closing its window ends it too. The preload runs before the game.)
    if ($preload) { New-Item -ItemType Directory -Force $home_ | Out-Null; Set-Content $mark $build }
} finally {
    if ($backup -and (Test-Path $backup)) { Move-Item $backup $settingsXml.FullName -Force; Write-Host 'Manejo liviano: settings.xml del juego restaurado.' }
}
