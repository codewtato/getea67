# Launch the title through Belobug-NVIDIA, Op-lite/victory-scarlett (NVIDIA RTX), or VIctory-NVIDIA (getea67 backup).
# By default loads Jason's Save (_victory\jason_save\data); pass -PrisonSave to use the previous Prison save (_victory\belobug\data).
param(
    [ValidateSet('belobug', 'scarlett', 'trustno1', 'nvidia8gb', 'fxceless', 'zslayer', 'dexnom')] [string] $Runtime = 'belobug',
    [ValidateSet('series-s', 'series-x')] [string] $Console = 'series-s',
    [ValidateSet('2160', '1440', '1080', '720', '540', '480', '432', '400', '360')] [string] $RenderHeight = '540',
    [string] $Resolution = '1920x1080',
    [int] $DropMips = 1,
    [switch] $PrisonSave,
    [switch] $Diag,
    [switch] $FastSync,
    [switch] $Hooks,
    [switch] $ProbeRays,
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
$belobugRelease = "$root\_ports\VIctory-Belobug-AMD\target\release\victory.exe"
$belobugDiag    = "$root\_ports\VIctory-Belobug-AMD\target\diag\victory.exe"
$exe   = @{
    belobug   = if (!$Diag -and (Test-Path $belobugRelease)) { $belobugRelease } else { $belobugDiag }
    scarlett  = "$root\_ports\victory-scarlett\target\diag\victory.exe"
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
$env:VICTORY_DATA_DIR  = if ($PrisonSave) { "$root\_victory\belobug\data" } else { "$root\_victory\jason_save\data" }
New-Item -ItemType Directory -Force $env:VICTORY_CACHE_DIR, $env:VICTORY_DATA_DIR | Out-Null
$env:VICTORY_LOG       = 'info'
$env:VICTORY_TELEMETRY = '0'

if ($SkipIntro) {
    $keys = @(for ($t = 15; $t -lt 165; $t += 3) { "$t-$($t + 2.5):Enter" }) + '165-166:Enter'
    $env:VICTORY_KEYS = $keys -join ','
    $env:VICTORY_AUTO_INPUT = 'd>=15,rep(A,1,d<10),w3,d>=20,w1,rep(A,1,d>=35),w1.5,Down,w7,Down,w0.6,A,w1.5,A,w0.7,Down,w0.5,A,w0.7,Down,w0.5,A'
}

if ($Runtime -eq 'belobug' -and !$Plain) {
    # Belobug/VIctory-Belobug-AMD adapted for NVIDIA RTX 2060 SUPER 8GB / 16GB RAM:
    # - Restores 100% solid shader, wall & face loading (PORT_DESCRIPTORS=0, PIPELINE_WAIT_MS=1000, INPLACE=0)
    # - Removes the artificial VICTORY_TEXTURE_BUDGET_MB=1800 deadlock that refused 1,217 texture passes while 2.9 GB VRAM was free!
    #   Uses dynamic DXGI VRAM room (VICTORY_CARD_ROOM_FOR_TARGETS_MB=1100 + VICTORY_TEXTURE_ROOM_PERCENT=92 > 88% vram_keep sweep)
    # - Keeps the proven 16 GB RAM trims (SEND_SPARE_MB=64, WINDOW_KB=256, WINDOW_BUDGET_MB=2048) that dropped Shared GPU Memory to 5.2 GB!
    $outHeight = if ($Console -eq 'series-x') { 2160 } else { 1080 }
    $rh = [math]::Min([int]$RenderHeight, $outHeight)
    if ($Console -eq 'series-s' -and $rh -ge 1080) { $rh = 720 }
    $scale = ($rh / $outHeight).ToString('0.####', [Globalization.CultureInfo]::InvariantCulture)

    $env:VICTORY_RENDER_SCALE        = $scale
    $env:VICTORY_UPSCALER            = '6'
    $env:VICTORY_DYNAMIC_SLOTS       = '524288'
    $env:VICTORY_BVH_MISS            = '1'

    # Belobug Renderer Ports + Scarlett CPU frame-time ports (Zen 3 Ryzen 5 5600G + RTX 2060 SUPER):
    $env:VICTORY_PORT_CONSTANTS      = '1'
    $env:VICTORY_PORT_DESCRIPTORS    = if ($FastSync) { '1' } else { '0' }
    if ($FastSync) {
        $env:VICTORY_PORT_DESCRIPTORS_EVERY = '1'
        $env:VICTORY_PORT_DESCRIPTORS_CHECK = '128'
    }
    $env:VICTORY_PORT_CBV            = '0'
    $env:VICTORY_PORT_GUARD          = '1'
    $env:VICTORY_PORT_JOURNAL        = '1'

    # Scarlett CPU recording & submission optimizations ported into Belobug-NVIDIA:
    $env:VICTORY_TABLE_MEMO          = '1'
    $env:VICTORY_TABLE_MEMO_SLOTS    = '1'
    $env:VICTORY_LIST_HOLD           = '1'
    $env:VICTORY_REFRESH_PAGES       = '1'
    $env:VICTORY_NARROW_WRITES       = '1'
    $env:VICTORY_REFRESH_ONCE        = '1'
    $env:VICTORY_PREPARE_WIDE        = '1'
    $env:VICTORY_ASK_EARLY           = '2'
    $env:VICTORY_HEAP_SYNC_EARLY     = '2'

    # Time-based indoor lighting settle:
    $env:VICTORY_AMBIENT             = '1.2'
    $env:VICTORY_AMBIENT_SETTLE      = '120,3'
    $env:VICTORY_AMBIENT_SHADE       = '0.35,0.4'
    $env:VICTORY_AMBIENT_AIR         = '1.5'

    # Dynamic 8 GB VRAM texture budget (allows ~4.5 GB of world/wall/skin textures and evicts smoothly at 88% = 6.37 GB):
    $env:VICTORY_LEVELS_ON_DEMAND          = '0'
    $env:VICTORY_CARD_ROOM_FOR_TARGETS_MB  = '1100'
    $env:VICTORY_TEXTURE_ROOM_PERCENT      = '92'

    # 16 GB RAM / 7.4 GB Shared GPU Memory trims (proven at 5.2 GB Shared GPU Memory):
    $env:VICTORY_WINDOW_KB           = '256'
    $env:VICTORY_WINDOW_TAILS        = '1'
    $env:VICTORY_WINDOW_BUDGET_MB    = '2048'
    $env:VICTORY_VIEW_COPIES_MB      = '64'
    $env:VICTORY_SEND_SPARE_MB       = '64'
    $env:VICTORY_RESIDENCY           = '1'
    $env:VICTORY_RESIDENCY_LIMITED   = '1'
    $env:VICTORY_CARD_BUFFERS_MIN_MB = '1'
    $env:VICTORY_CARD_BUFFERS_MB     = '512'
    $env:VICTORY_KEEP_SNAPSHOTS_MB   = '64'

    # Belobug + Scarlett proven switches (tuned for 6-core / 12-thread Ryzen 5 5600G):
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
    $env:VICTORY_CARD_AWAKE          = '0'
    $env:VICTORY_SHOW_AFTER          = '1'
    $env:VICTORY_D3D12_DRED          = 'light'
    $env:VICTORY_THIN                = '0'
    $env:VICTORY_JOIN_PARTS          = '6'
    $env:VICTORY_UPLOAD_AHEAD        = '1'
    $env:VICTORY_PIPELINE_WAIT_MS    = '1000'
    $env:VICTORY_PIPELINE_BOOK       = '1'

    $rtList = "$root\_ports\VIctory-Belobug-AMD\scripts\rt_off_hashes.txt"
    if (Test-Path $rtList) {
        $env:VICTORY_SKIP_PIPELINES = (Get-Content $rtList -Raw).Trim()
    }
}
elseif ($Runtime -eq 'scarlett' -and !$Plain) {
    # Op-lite/victory-scarlett (50bd954) adapted for NVIDIA RTX 2060 SUPER 8GB / 16GB RAM:
    # - Removes VICTORY_TEXTURE_BUDGET_MB=1800 deadlock & VICTORY_TEXTURE_RAM_CAPS=1 throttling so walls + skins BOTH load fast!
    # - Uses dynamic DXGI VRAM room (CARD_ROOM_FOR_TARGETS_MB=1100 + TEXTURE_ROOM_PERCENT=92) + PAGE_POOL=1 (-1.2 GB texture VRAM)
    # - Keeps proven 16 GB RAM trims (WINDOW_UNMAP=1, WINDOW_COVERED=1, SEND_SPARE_MB=64, LIST_POOL_IDLE_S=10 -> 1.25 GB free RAM, 0 crashes!)
    $outHeight = if ($Console -eq 'series-x') { 2160 } else { 1080 }
    $rh = [math]::Min([int]$RenderHeight, $outHeight)
    if ($Console -eq 'series-s' -and $rh -ge 1080) { $rh = 720 }
    $scale = ($rh / $outHeight).ToString('0.####', [Globalization.CultureInfo]::InvariantCulture)

    $env:VICTORY_RENDER_SCALE        = $scale
    $env:VICTORY_OWN_UPSCALER        = '1'
    $env:VICTORY_NO_WATCHDOG         = '1'
    $env:VICTORY_DYNAMIC_SLOTS       = '524288'
    $env:VICTORY_BVH_MISS            = '1'

    # Indoor lighting & character faces / pipelines:
    $env:VICTORY_AMBIENT             = '1.2'
    $env:VICTORY_AMBIENT_SHADE       = '0.35,0.4'
    $env:VICTORY_AMBIENT_AIR         = '1.5'
    $env:VICTORY_BAKE_TEXTURES_MS    = '10000'
    $env:VICTORY_PIPELINE_WAIT_MS    = '500'
    $env:VICTORY_PIPELINE_BOOK       = '1'

    # Scarlett high-FPS descriptor & table memoization:
    $env:VICTORY_TABLE_MEMO          = '1'
    $env:VICTORY_LIST_HOLD           = '1'
    $env:VICTORY_LIST_ALIAS_EXACT    = '1'

    # Dynamic 8 GB VRAM texture budget + Page Pool (no artificial 1800 MB cap, no soft-cap throttling):
    $env:VICTORY_LEVELS_ON_DEMAND          = '0'
    $env:VICTORY_CARD_ROOM_FOR_TARGETS_MB  = '1100'
    $env:VICTORY_TEXTURE_ROOM_PERCENT      = '92'
    $env:VICTORY_PAGE_POOL                 = '1'
    $env:VICTORY_POOL_DISCARD              = '1'
    $env:VICTORY_FILL_TITLE                = '1'
    $env:VICTORY_PARTIAL_DELTA             = '1'
    $env:VICTORY_BAKE_DELTA                = '1'
    $env:VICTORY_MAP_LOCK_FINE             = '1'
    $env:VICTORY_POOL_CAP                  = '1'
    $env:VICTORY_TEXTURE_RAM_CAPS          = '0'

    # 16 GB RAM trims (proven 1,255 MB free RAM and 5,256 MB Shared GPU Memory):
    $env:VICTORY_WINDOW_KB           = '256'
    $env:VICTORY_WINDOW_TAILS        = '1'
    $env:VICTORY_WINDOW_COVERED      = '1'
    $env:VICTORY_WINDOW_UNMAP        = '1'
    $env:VICTORY_SEND_SPARE_MB       = '64'
    $env:VICTORY_LIST_POOL_IDLE_S    = '10'
    $env:VICTORY_STAGING_REST_MS     = '500'
    $env:VICTORY_STAGING_PACK        = '1'
    $env:VICTORY_CARD_BUFFERS_MIN_MB = '1'
    $env:VICTORY_CARD_BUFFERS_MB     = '512'
    $env:VICTORY_KEEP_SNAPSHOTS_MB   = '64'

    # Scarlett play-scarlett.ps1 switches:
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
    $env:VICTORY_CARD_AWAKE          = '0'
    $env:VICTORY_SHOW_AFTER          = '1'
    $env:VICTORY_D3D12_DRED          = 'light'
    $env:VICTORY_THIN                = '0'
    $env:VICTORY_JOIN_PARTS          = '8'
    $env:VICTORY_UPLOAD_AHEAD        = '1'

    if ($Hooks) {
        $env:VICTORY_GPU_ONLY        = '1'
        $env:VICTORY_KNOWN_WRITES    = '1'
    }
    if ($ProbeRays) {
        $env:VICTORY_ACTIVATE_RAYS   = '1'
        $env:VICTORY_RT_RESOLVE      = '1'
    } else {
        $rtList = "$root\_ports\victory-scarlett\scripts\rt_off_hashes.txt"
        if (Test-Path $rtList) {
            $env:VICTORY_SKIP_PIPELINES = (Get-Content $rtList -Raw).Trim()
        }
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

    $env:VICTORY_PIPELINE_WAIT_MS    = '1000'
    $env:VICTORY_PIPELINE_BOOK       = '1'
    $env:VICTORY_SHOW_AFTER          = '1'

    $env:VICTORY_WINDOW_KB           = '256'
    $env:VICTORY_WINDOW_TAILS        = '1'
    $env:VICTORY_CARD_ROOM_FOR_TARGETS_MB = '1100'
    $env:VICTORY_TEXTURE_ROOM_PERCENT     = '92'
    $env:VICTORY_CARD_BUFFERS_MIN_MB = '1'
    $env:VICTORY_CARD_BUFFERS_MB     = '512'
    $env:VICTORY_SEND_KEPT_MB        = '64'
    $env:VICTORY_KEEP_SNAPSHOTS_MB   = '64'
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
    $env:VICTORY_CARD_AWAKE          = '0'
    $env:VICTORY_D3D12_DRED          = 'light'
    $env:VICTORY_THIN                = '0'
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
Write-Host "Runtime: $Runtime  Console: $Console  Scale: $($env:VICTORY_RENDER_SCALE)  Saves: $($env:VICTORY_DATA_DIR)  Log: $log"
$runArgs = @('run', "`"$game\game_scarlett_master.exe`"", '--execute', '--console', $Console)
if ($Runtime -eq 'nvidia8gb') { $runArgs += '--no-telemetry' }
Start-Process $exe -NoNewWindow -Wait -RedirectStandardError $log -ArgumentList $runArgs
$crash = Get-ChildItem $env:VICTORY_DATA_DIR -Recurse -Filter crashes.log -ErrorAction SilentlyContinue | Select -First 1
if ($crash) { Write-Warning "crashes.log: $($crash.FullName)"; Get-Content $crash.FullName -Tail 20 }
Write-Host "Log: $log"
