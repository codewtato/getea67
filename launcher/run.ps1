# Launch the title through VIctory-NVIDIA (trustno1, exact working 7 FPS profile for RTX 2060 SUPER 8GB / 16GB RAM).
#
#   .\run.ps1                         -> VIctory-NVIDIA (trustno1), Series S @ 720p (default)
#   .\run.ps1 -SkipIntro              -> auto-press Enter through initial screens & hold Enter to skip opening cutscene into gameplay
#   .\run.ps1 -RenderHeight 540       -> Series S @ 540p (half scale, ~7 FPS)
#   .\run.ps1 -Quality                -> quality preset (RELAY=1, CARD_STEPS=0, TEXTURE_NO_WAIT=0)
#   .\run.ps1 -Warm                   -> pre-translate every shader in shaders.rpf + compile booked pipelines
param(
    [ValidateSet('trustno1', 'nvidia8gb', 'fxceless', 'zslayer', 'dexnom')] [string] $Runtime = 'trustno1',
    [ValidateSet('series-s', 'series-x')] [string] $Console = 'series-s',
    [ValidateSet('2160', '1440', '1080', '720', '540', '480', '400')] [string] $RenderHeight = '540',
    [string] $Resolution = '1920x1080',
    [int] $DropMips = 1,
    [switch] $SkipIntro,
    [switch] $Quality,
    [switch] $Turbo,
    [switch] $Warm,
    [switch] $Warp,
    [switch] $Water,
    [switch] $Borderless,
    [switch] $NoOverlay,
    [switch] $Plain
)

$root  = 'C:\Games\Rockstar\Grand Theft Auto Vi'
$game  = "$root\RockstarGamesInc.28872443D20A7_k2ss7vbb13xte"
$exe   = @{
    trustno1  = "$root\_ports\VIctory-NVIDIA\target\diag\victory.exe"
    nvidia8gb = "$root\_ports\victory-nvidia-8gb\target\release\victory.exe"
    fxceless  = "$root\_ports\fxceless-victory-fork\target\diag\victory.exe"
    zslayer   = "$root\_ports\zslayer-pc-port-runtime\target\diag\victory.exe"
    dexnom    = "$root\_ports\dexnom-victory\target\release\victory.exe"
}[$Runtime]
if (!(Test-Path $exe)) { throw "Runtime not built: $exe" }

Remove-Item Env:VICTORY_* -ErrorAction SilentlyContinue
$env:VICTORY_GAME_DIR  = $game
$env:VICTORY_CACHE_DIR = "$root\_victory\$Runtime\cache"
$env:VICTORY_DATA_DIR  = "$root\_victory\$Runtime\data"
New-Item -ItemType Directory -Force $env:VICTORY_CACHE_DIR, $env:VICTORY_DATA_DIR | Out-Null
$env:VICTORY_LOG       = 'info'
$env:VICTORY_TELEMETRY = '0'

# --- Skip Intro / Menus automation (VICTORY_KEYS) -----------------------------
if ($SkipIntro) {
    # Press and hold Enter (A button on Xbox pad) for 2.5s every 3s from 15s to 165s:
    # automatically advances boot/legal/start screens and holds A to skip the opening cutscene straight into gameplay.
    $keys = @(for ($t = 15; $t -lt 165; $t += 3) { "$t-$($t + 2.5):Enter" }) + '165-166:Enter'
    $env:VICTORY_KEYS = $keys -join ','
}

if ($Runtime -eq 'trustno1' -and !$Plain) {
    # Exact working profile from run 015314.log (6.8 - 7.0 FPS, 59,758 textures uploaded, good lighting & shaders)
    $outHeight = if ($Console -eq 'series-x') { 2160 } else { 1080 }
    $rh = [math]::Min([int]$RenderHeight, $outHeight)
    if ($Console -eq 'series-s' -and $rh -ge 1080) { $rh = 720 }
    $scale = ($rh / $outHeight).ToString('0.####', [Globalization.CultureInfo]::InvariantCulture)

    $env:VICTORY_ADAPTER             = '2060'
    $env:VICTORY_RENDER_SCALE        = $scale
    $env:VICTORY_OWN_UPSCALER        = '1'
    $env:VICTORY_NO_WATCHDOG         = '1'
    $env:VICTORY_COMPOSE             = '1'
    $env:VICTORY_DYNAMIC_SLOTS       = '524288'
    $env:VICTORY_BVH_MISS            = '1'
    $env:VICTORY_NAN_SCRUB           = '1'

    # Lighting & shadows (Estimate mode with 1-frame adaptation from black loading screens + NaN air scrub)
    $env:VICTORY_AMBIENT             = '1.2'
    $env:VICTORY_AMBIENT_SHADE       = '0.35,0.4'
    $env:VICTORY_AMBIENT_AIR         = '1.5'
    $env:VICTORY_AMBIENT_MOST        = '2'

    $env:VICTORY_PIPELINE_WAIT_MS    = '10000'
    $env:VICTORY_PIPELINE_BOOK       = '1'
    $env:VICTORY_SHOW_AFTER          = '1'

    # Memory & Shared GPU Memory caps for 16 GB RAM / 8 GB VRAM (prevents 0x8007000E at 7,462 MB shared GPU memory limit):
    # - VICTORY_WINDOW_KB=512 + VICTORY_WINDOW_TAILS=1 cuts windows outside buffers from 4,248 MB down to ~1,700 MB (as in 015314.log)
    # - VICTORY_TEXTURE_BUDGET_MB=2200 matches the 2,265 MB alive textures of 015314.log (all 59k prison & skin textures fit without spilling into shared RAM)
    $env:VICTORY_WINDOW_KB           = '512'
    $env:VICTORY_WINDOW_TAILS        = '1'
    $env:VICTORY_TEXTURE_BUDGET_MB   = '2200'
    $env:VICTORY_CARD_BUFFERS_MIN_MB = '1'
    $env:VICTORY_CARD_BUFFERS_MB     = '640'
    $env:VICTORY_SEND_KEPT_MB        = '128'
    $env:VICTORY_KEEP_SNAPSHOTS_MB   = '64'
    $env:VICTORY_INPLACE_MB          = '1536'
    $env:VICTORY_RAM_TRIM_MB         = '1500'

    # Exact speed switches from 015314.log (scripts\play-nvidia.ps1):
    # - Default uses CARD_STEPS=2 (7.0 FPS in 015314.log); -Quality uses CARD_STEPS=0, RELAY=1, TEXTURE_NO_WAIT=0
    $env:VICTORY_TEXTURE_NO_WAIT     = if ($Quality) { '0' } else { '1' }
    $env:VICTORY_RELAY               = if ($Quality) { '1' } else { '2' }
    $env:VICTORY_CARD_STEPS          = if ($Quality) { '0' } else { '2' }
    $env:VICTORY_WIDE_BACK           = '1'
    $env:VICTORY_CARD_REHASH_RUNS    = '1'
    $env:VICTORY_JOIN_COPIES         = '1'
    $env:VICTORY_INDIRECT_WINDOW     = '1'
    $env:VICTORY_RELAY_COPY          = '1'
    $env:VICTORY_INDIRECT_BATCH      = '2'
    $env:VICTORY_MAP_THREADS         = '1'
    $env:VICTORY_TITLE_PRIORITIES    = '0'
    $env:VICTORY_CARD_AWAKE          = '1'
    $env:VICTORY_D3D12_DRED          = 'light'
    $env:VICTORY_THIN                = '1'
    $env:VICTORY_JOIN_PARTS          = '8'
    $env:VICTORY_UPLOAD_AHEAD        = '1'

    $rtList = "$root\_ports\VIctory-NVIDIA\scripts\rt_off_hashes.txt"
    if (Test-Path $rtList) {
        $env:VICTORY_SKIP_PIPELINES = (Get-Content $rtList -Raw).Trim()
    }
}
elseif ($Runtime -eq 'nvidia8gb' -and !$Plain) {
    $env:VICTORY_RESOLUTION               = '1920x1080'
    $env:VICTORY_RENDER_SCALE             = ([math]::Min([int]$RenderHeight, 1080) / 1080).ToString('0.####', [Globalization.CultureInfo]::InvariantCulture)
    $env:VICTORY_OWN_UPSCALER             = '1'
    $env:VICTORY_NO_WATCHDOG              = '1'
    $env:VICTORY_AMBIENT                  = '1.8'
    $env:VICTORY_AMBIENT_SHADE            = '0.35,0.4'
    $env:VICTORY_AMBIENT_AIR              = '2.2'
    $env:VICTORY_LEVELS_ON_DEMAND         = '0'
    $env:VICTORY_HELD_LEVELS              = '1'
    $env:VICTORY_CARD_ROOM_FOR_TARGETS_MB = '0'
    $env:VICTORY_TEXTURE_ROOM_PERCENT     = '95'
    $env:VICTORY_TEXTURE_DROP_MIPS        = "$DropMips"
    $env:VICTORY_TEXTURE_NO_WAIT          = if ($Quality) { '0' } else { '1' }
    $env:VICTORY_RELAY                    = if ($Quality) { '1' } else { '2' }
    $env:VICTORY_WIDE_BACK                = '1'
    $env:VICTORY_CARD_REHASH_RUNS         = '1'
    $env:VICTORY_WIDE_MERGE               = '1'
    $env:VICTORY_JOIN_COPIES              = '1'
    $env:VICTORY_INDIRECT_WINDOW          = '1'
    $env:VICTORY_RELAY_COPY               = '1'
    $env:VICTORY_CARD_STEPS               = if ($Turbo)   { '2' } else { '0' }
    $env:VICTORY_INDIRECT_BATCH           = '2'
    $env:VICTORY_MAP_THREADS              = '1'
    $env:VICTORY_CARD_AWAKE               = '0'
    $env:VICTORY_SHOW_AFTER               = '1'
    $env:VICTORY_THIN                     = '1'
    $env:VICTORY_JOIN_PARTS               = '8'
    $env:VICTORY_UPLOAD_AHEAD             = '1'
    $env:VICTORY_CARD_BUFFERS_MIN_KB      = '1024'
    $env:VICTORY_CARD_BUFFERS_MB          = '640'
    $env:VICTORY_LATE_WAIT_LISTS          = '256'
    $env:VICTORY_PIPELINE_BOOK            = '1'
    $env:VICTORY_PIPELINE_WAIT_MS         = '10000'
}

if ($Warp) { $env:VICTORY_D3D12_WARP = '1' }

Set-Location $PSScriptRoot

if ($Warm) {
    Write-Host "1/2 Pre-translating all game shaders into cache..."
    & $exe shaders
    Write-Host "2/2 Warming booked host pipelines..."
    & $exe warm --used
    return
}

$os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
if ($os) {
    $freeCommit = [math]::Round($os.FreeVirtualMemory / 1MB, 1)
    $freeRam    = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
    Write-Host "Free RAM: $freeRam GB   Free commit (RAM+pagefile): $freeCommit GB"
    $need = if ($Console -eq 'series-x') { 22 } else { 14 }
    if ($freeCommit -lt $need) {
        Write-Warning "Less than $need GB of free commit. Close apps (browser, Discord, launchers) or enlarge the pagefile, or the title may stop with error 1455."
    }
}

$log = Join-Path $PSScriptRoot ("{0}-{1}-{2:yyyyMMdd-HHmmss}.log" -f $Runtime, $Console, (Get-Date))
Write-Host "Runtime: $Runtime  Console: $Console  Scale: $($env:VICTORY_RENDER_SCALE)  SkipIntro: $SkipIntro  Log: $log"
$runArgs = @('run', "`"$game\game_scarlett_master.exe`"", '--execute', '--console', $Console)
if ($Runtime -eq 'nvidia8gb') { $runArgs += '--no-telemetry' }
Start-Process $exe -NoNewWindow -Wait -RedirectStandardError $log -ArgumentList $runArgs
$crash = Get-ChildItem $env:VICTORY_DATA_DIR -Recurse -Filter crashes.log -ErrorAction SilentlyContinue | Select -First 1
if ($crash) { Write-Warning "crashes.log: $($crash.FullName)"; Get-Content $crash.FullName -Tail 20 }
Write-Host "Log: $log"
