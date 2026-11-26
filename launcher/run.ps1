# Launch the title through Belobug/VIctory-Belobug-AMD (adapted for NVIDIA) or VIctory-NVIDIA (trustno1 / getea67 backup).
#
#   .\run.ps1                         -> Belobug-AMD on NVIDIA (Renderer Ports 1,2,5,6,7 + 540p)
#   .\run.ps1 -Runtime trustno1       -> VIctory-NVIDIA backup (codewtato/getea67)
#   .\run.ps1 -SkipIntro              -> auto-press Enter through initial screens & hold Enter to skip opening cutscene into gameplay
#   .\run.ps1 -Warm                   -> pre-translate every shader in shaders.rpf + compile booked pipelines
param(
    [ValidateSet('belobug', 'trustno1', 'nvidia8gb', 'fxceless', 'zslayer', 'dexnom')] [string] $Runtime = 'belobug',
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
    belobug   = "$root\_ports\VIctory-Belobug-AMD\target\diag\victory.exe"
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
    $keys = @(for ($t = 15; $t -lt 165; $t += 3) { "$t-$($t + 2.5):Enter" }) + '165-166:Enter'
    $env:VICTORY_KEYS = $keys -join ','
}

if ($Runtime -eq 'belobug' -and !$Plain) {
    # Belobug/VIctory-Belobug-AMD adapted for NVIDIA RTX 2060 SUPER 8GB / 16GB RAM:
    # Includes Renderer Ports 1, 2, 5, 6, 7 + prelude texture upload fix (5d6bd84) + time-based ambient settle (9576c45)
    $outHeight = if ($Console -eq 'series-x') { 2160 } else { 1080 }
    $rh = [math]::Min([int]$RenderHeight, $outHeight)
    if ($Console -eq 'series-s' -and $rh -ge 1080) { $rh = 720 }
    $scale = ($rh / $outHeight).ToString('0.####', [Globalization.CultureInfo]::InvariantCulture)

    $env:VICTORY_RENDER_SCALE        = $scale
    $env:VICTORY_UPSCALER            = '6'
    $env:VICTORY_DYNAMIC_SLOTS       = '524288'
    $env:VICTORY_BVH_MISS            = '1'

    # The 5 Belobug Renderer Ports (porting, not emulating):
    # - PORT_CONSTANTS=1: 174 MB constants heap read by GPU in place (no uploads, no fills)
    # - PORT_DESCRIPTORS=1: patches title descriptor stores to report slots directly instead of scanning 600k slots/frame
    # - PORT_CBV=1: shaders read constant buffers in place as raw bytes (~22,000 fills/frame -> 0)
    # - PORT_GUARD=1: shared write-guard lock + parallel refresh planning
    # - PORT_JOURNAL=1: 64-shard journal + heap records asked at title submit
    $env:VICTORY_PORT_CONSTANTS      = '1'
    $env:VICTORY_PORT_DESCRIPTORS    = '1'
    $env:VICTORY_PORT_CBV            = '1'
    $env:VICTORY_PORT_GUARD          = '1'
    $env:VICTORY_PORT_JOURNAL        = '1'

    # Time-based indoor lighting settle (9576c45: settles in milliseconds, not frames, so low FPS never delays indoor light!)
    $env:VICTORY_AMBIENT             = '1.2'
    $env:VICTORY_AMBIENT_SETTLE      = '120,3'
    $env:VICTORY_AMBIENT_SHADE       = '0.35,0.4'
    $env:VICTORY_AMBIENT_AIR         = '1.5'

    # 8 GB VRAM + 16 GB RAM caps (prevents 0x8007000E at 7,462 MB Shared GPU Memory limit):
    $env:VICTORY_WINDOW_KB           = '512'
    $env:VICTORY_WINDOW_TAILS        = '1'
    $env:VICTORY_TEXTURE_BUDGET_MB   = '2200'
    $env:VICTORY_CARD_BUFFERS_MIN_MB = '1'
    $env:VICTORY_CARD_BUFFERS_MB     = '640'
    $env:VICTORY_KEEP_SNAPSHOTS_MB   = '64'
    $env:VICTORY_INPLACE_MB          = '1536'

    # Belobug play.ps1 switches:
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
    $env:VICTORY_SHOW_AFTER          = '1'
    $env:VICTORY_D3D12_DRED          = 'light'
    $env:VICTORY_THIN                = '1'
    $env:VICTORY_JOIN_PARTS          = '8'
    $env:VICTORY_UPLOAD_AHEAD        = '1'
    $env:VICTORY_PIPELINE_WAIT_MS    = '10000'
    $env:VICTORY_PIPELINE_BOOK       = '1'

    $rtList = "$root\_ports\VIctory-Belobug-AMD\scripts\rt_off_hashes.txt"
    if (Test-Path $rtList) {
        $env:VICTORY_SKIP_PIPELINES = (Get-Content $rtList -Raw).Trim()
    }
}
elseif ($Runtime -eq 'trustno1' -and !$Plain) {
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

    $env:VICTORY_AMBIENT             = '1.2'
    $env:VICTORY_AMBIENT_SHADE       = '0.35,0.4'
    $env:VICTORY_AMBIENT_AIR         = '1.5'
    $env:VICTORY_AMBIENT_MOST        = '2'

    $env:VICTORY_PIPELINE_WAIT_MS    = '10000'
    $env:VICTORY_PIPELINE_BOOK       = '1'
    $env:VICTORY_SHOW_AFTER          = '1'

    $env:VICTORY_WINDOW_KB           = '512'
    $env:VICTORY_WINDOW_TAILS        = '1'
    $env:VICTORY_TEXTURE_BUDGET_MB   = '2200'
    $env:VICTORY_CARD_BUFFERS_MIN_MB = '1'
    $env:VICTORY_CARD_BUFFERS_MB     = '640'
    $env:VICTORY_SEND_KEPT_MB        = '128'
    $env:VICTORY_KEEP_SNAPSHOTS_MB   = '64'
    $env:VICTORY_INPLACE_MB          = '1536'
    $env:VICTORY_RAM_TRIM_MB         = '1500'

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
