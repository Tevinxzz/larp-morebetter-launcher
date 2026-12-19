# LARP More Better Launcher (PT-BR)
# Launcher para o LARP More Better com a mesma cara do launcher do VODKA: usa o CSS e a fonte do VODKA
# (GPL-3.0-or-later, github.com/skuza-oss/vodka; cópia da licença em ui\vodka\LICENSE-GPL3.txt).
# Este arquivo, ui\index.html e ui\app.js são distribuídos sob a mesma licença.
#
# O que ele lê e grava (só isso):
#   options.ini                  opções do launcher do More Better (lista aceita = $spec de bin\launch.ps1)
#   launcher.ini (linha 1)       console: s (Series S) ou x (Series X)
#   data\7952987A\settings.ini   opções do jogo / F10 (lista aceita = "; Values:" de bin\settings-template.ini),
#                                gravado pelas funções do próprio More Better (bin\gamesettings.ps1)
#   launcher-morebetter\launcher-config.json   perfis e preferências deste launcher
# Antes de gravar: confere se o jogo e o launcher original estão fechados, valida cada valor, mostra antes/depois
# e faz backup em optimization\backups\launcher-mb-<data>-<hora>\.
#
#   -SelfTest   não abre janela: lê tudo, valida os valores atuais e imprime um resumo.
#   -NoWindow   serve a página sem abrir o Edge (mostra o endereço).
param([switch]$SelfTest, [switch]$NoWindow, [string]$TestSet = '', [int]$HostPid = 0)

$ErrorActionPreference = 'Stop'
$Here = $PSScriptRoot
$Root = Split-Path -Parent $Here
$Bin = Join-Path $Root 'bin'
$OptionsIni = Join-Path $Root 'options.ini'
$LauncherIni = Join-Path $Root 'launcher.ini'
$LaunchPs1 = Join-Path $Bin 'launch.ps1'
$TemplateIni = Join-Path $Bin 'settings-template.ini'
$GameIni = Join-Path $Root 'data\7952987A\settings.ini'
$ConfigPath = Join-Path $Here 'launcher-config.json'
$BackupRoot = Join-Path $Root 'optimization\backups'
# Versão deste launcher; as atualizações dele vêm das releases do repositório abaixo.
$LauncherVersion = '1.0.0'
$LauncherRepo = 'Tevinxzz/larp-morebetter-launcher'
try { $old = Join-Path $Root 'LARP-MoreBetter-Launcher.exe.old'; if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -Force -ErrorAction Stop } } catch { }
$AddonIds = '9PN4LLBR8RCH,9PLVSSH8849X'

# Funções do próprio More Better para ler/gravar o settings.ini do jogo (com trava e no formato do jogo).
. (Join-Path $Bin 'gamesettings.ps1')

# ---------------------------------------------------------------- catálogo de opções
function Read-PsLiterals([string]$s) {
    $out = New-Object System.Collections.Generic.List[string]
    $i = 0
    while ($i -lt $s.Length -and $out.Count -lt 3) {
        $c = $s[$i]
        if ($c -eq "'") {
            $sb = New-Object System.Text.StringBuilder
            $i++
            while ($i -lt $s.Length) {
                if ($s[$i] -eq "'") {
                    if ($i + 1 -lt $s.Length -and $s[$i + 1] -eq "'") { [void]$sb.Append("'"); $i += 2; continue }
                    break
                }
                [void]$sb.Append($s[$i]); $i++
            }
            $out.Add($sb.ToString()); $i++
        } elseif ($c -eq '"') {
            $j = $s.IndexOf('"', $i + 1)
            $out.Add(($s.Substring($i + 1, $j - $i - 1) -replace '\$hex', '[0-9a-f]{16}'))
            $i = $j + 1
        } else { $i++ }
    }
    , $out
}

function Get-PatternItems([string]$pattern) {
    $r = [pscustomobject]@{ Items = @(); Open = $false }
    if ($pattern -notmatch '^\^\((.*)\)\$$') { $r.Open = $true; return $r }
    $inner = $Matches[1]
    $toks = New-Object System.Collections.Generic.List[string]
    $depth = 0; $cur = ''
    foreach ($ch in $inner.ToCharArray()) {
        if ($ch -eq '(' -or $ch -eq '[') { $depth++ }
        elseif ($ch -eq ')' -or $ch -eq ']') { $depth-- }
        if ($ch -eq '|' -and $depth -eq 0) { $toks.Add($cur); $cur = ''; continue }
        $cur += $ch
    }
    $toks.Add($cur)
    $items = @()
    foreach ($t in $toks) {
        if ($t -match '^([A-Za-z0-9_#+-]|\\\.)+$') { $items += ($t -replace '\\\.', '.') } else { $r.Open = $true }
    }
    $r.Items = $items
    $r
}

function Read-LauncherSpec {
    $lines = [IO.File]::ReadAllLines($LaunchPs1)
    $start = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^\$spec\s*=\s*\[ordered\]@\{') { $start = $i; break } }
    if ($start -lt 0) { throw 'Não achei a lista de opções ($spec) em bin\launch.ps1.' }
    $list = New-Object System.Collections.Generic.List[object]
    for ($i = $start + 1; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($l -match '^\}') { break }
        if ($l -notmatch '^\s+([a-z0-9_]+)\s*=\s*@\((.*)\)\s*$') { continue }
        $key = $Matches[1]
        $lit = Read-PsLiterals $Matches[2]
        if ($lit.Count -lt 3) { continue }
        $pi = Get-PatternItems $lit[1]
        $list.Add([pscustomobject]@{
            Src = 'opt'; Key = $key; Default = $lit[0]; Pattern = $lit[1]; Hint = $lit[2]
            Items = $pi.Items; Open = $pi.Open; Label = $key; About = $lit[2]; Section = 'launcher'
        })
    }
    , $list
}

function Read-GameSpec {
    $rows = Read-GameSettingsFile $TemplateIni
    $list = New-Object System.Collections.Generic.List[object]
    foreach ($r in $rows) {
        $items = @(); $open = $false; $min = $null; $max = $null
        foreach ($it in $r.Items) {
            $t = $it.Trim()
            if ($t -match '^(-?[0-9.]+) to (-?[0-9.]+)$') { $min = [double]$Matches[1]; $max = [double]$Matches[2]; $open = $true; continue }
            if ($t -match '^a |^an |path|folder') { $open = $true; continue }
            $items += $t
        }
        $list.Add([pscustomobject]@{
            Src = 'game'; Key = $r.Key; Default = 'default'; Pattern = ''; Hint = ($r.Items -join ', ')
            Items = $items; Open = $open; Min = $min; Max = $max; Label = $r.Label; About = (($r.About + ' ' + $r.When).Trim()); Section = $r.Section
        })
    }
    , $list
}

function Read-OptionsFile {
    $v = @{}
    if (Test-Path -LiteralPath $OptionsIni) {
        foreach ($l in [IO.File]::ReadAllLines($OptionsIni)) {
            if ($l -match '^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$') { $v[$Matches[1]] = $Matches[2] }
        }
    }
    $v
}
function Read-GameFile {
    $v = @{}
    foreach ($r in (Read-GameSettingsFile $GameIni)) { $v[$r.Key] = (($r.Value -replace '[;#].*$', '').Trim()) }
    $v
}
function Read-Console {
    if (Test-Path -LiteralPath $LauncherIni) {
        $first = @([IO.File]::ReadAllLines($LauncherIni))[0]
        if ($first -and $first.Trim() -eq 's') { return 's' }
        if ($first -and $first.Trim() -eq 'x') { return 'x' }
    }
    $o = Read-OptionsFile
    if ($o['_console'] -eq 's') { return 's' }
    'x'
}

function Test-OptionValue($opt, [string]$value) {
    if ($null -eq $value -or $value.Trim() -eq '') { return $false }
    $value = $value.Trim()
    if ($opt.Src -eq 'opt') { return [regex]::IsMatch($value, $opt.Pattern, 'IgnoreCase') }
    foreach ($it in $opt.Items) { if ($it -ieq $value) { return $true } }
    if ($null -ne $opt.Min) {
        $d = 0.0
        if ([double]::TryParse($value, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { return ($d -ge $opt.Min -and $d -le $opt.Max) }
        return $false
    }
    if ($opt.Open) { return ($value -notmatch '[\r\n]') }
    $false
}

# ---------------------------------------------------------------- nomes em português e páginas
$PtLabels = @{
    'opt:resolution' = 'Tamanho da janela'; 'opt:frame_rate' = 'Limite de FPS (launcher)'; 'opt:borderless' = 'Sem bordas'
    'opt:vsync' = 'V-Sync'; 'opt:no_tearing' = 'Sem tearing'; 'opt:background_fps' = 'FPS em segundo plano'
    'opt:frame_pacing' = 'Ritmo dos quadros'; 'opt:pacing_fps' = 'FPS do ritmo'; 'opt:frame_warp' = 'Frame Warp'
    'opt:monitor' = 'Monitor'; 'opt:display_mode' = 'Modo de tela'; 'opt:max_refresh' = 'Taxa de atualização máx.'
    'opt:frame_cap' = 'Limite de quadros'; 'opt:stream_budget' = 'Orçamento de streaming (MB)'; 'opt:card_budget' = 'Orçamento da placa (MB)'
    'opt:kept_textures' = 'Texturas mantidas (MB)'; 'opt:vram_limit' = 'Limite de VRAM (launcher)'; 'opt:movies' = 'Vídeos de abertura'
    'opt:precompile' = 'Pré-compilar shaders'; 'opt:updates' = 'Atualizações'; 'opt:system_checks' = 'Checagens do sistema'
    'opt:launcher_language' = 'Idioma do launcher original'; 'opt:dlss_preset' = 'Preset do modelo DLSS'; 'opt:streamline' = 'Streamline (NVIDIA)'
    'opt:mfg_unlocker' = 'MFG Unlocker'; 'opt:nvapi_cvv' = 'NVAPI CVV'; 'opt:rt_ultra' = 'Ray tracing ultra'
    'opt:rt_experimental' = 'Ray tracing experimental'; 'opt:rt_q3_probes' = 'Sondas de RT'; 'opt:rr_rt_blend' = 'Mistura RR/RT'
    'opt:stream_pool_12g' = 'Pool de streaming 12 GB'; 'opt:weather_fix' = 'Correção do clima'; 'opt:hair_tile_shadows' = 'Sombras do cabelo'
    'opt:aniso_16' = 'Filtro anisotrópico 16x'; 'opt:view_distance' = 'Distância de visão'; 'opt:hdr' = 'HDR nativo'
    'opt:hdr_auto' = 'HDR automático do Windows'; 'opt:hdr_paper_white' = 'Brilho do HUD em HDR (nits)'; 'opt:hdr_tonemap' = 'Tonemap HDR (launcher)'
    'opt:hdr_max_nits' = 'Pico de brilho HDR'; 'opt:prompts' = 'Ícones dos botões'; 'opt:mixed_input' = 'Controle + teclado juntos'
    'opt:ds_triggers' = 'DualSense: gatilhos'; 'opt:ds_haptics' = 'DualSense: vibração háptica'; 'opt:ds_haptics_gain' = 'DualSense: força da háptica (dB)'
    'opt:ds_lightbar' = 'DualSense: barra de luz'; 'opt:ds_trigger_rumble' = 'DualSense: vibração do gatilho'; 'opt:ds_trigger_strength' = 'DualSense: força do gatilho'
    'opt:gpu_debug' = 'Detalhes de travamento da GPU'; 'opt:pipeline_wait' = 'Espera de pipelines'; 'opt:cpu_cores' = 'Núcleos da CPU'
    'opt:compile_threads' = 'Threads de compilação'; 'opt:fg_hudless' = 'Geração sem HUD'; 'opt:xess_fg' = 'Geração XeSS'
    'opt:shader_replace' = 'Substituir shaders'; 'opt:vram_priority' = 'Prioridade de VRAM'; 'opt:low_memory' = 'Modo pouca memória'
    'opt:memory_saver' = 'Economia de memória'; 'opt:lumasharpen' = 'LumaSharpen'; 'opt:vibrance' = 'Vibração de cor'
    'opt:vignette' = 'Vinheta'; 'opt:aim_vignette' = 'Vinheta ao mirar'; 'opt:dark_edges' = 'Bordas escuras'; 'opt:depth_of_field' = 'Profundidade de campo'
    'opt:lens_flare' = 'Reflexo de lente'; 'opt:letterbox' = 'Faixas pretas (cinema)'; 'opt:screen_overlay' = 'Efeitos sobre a tela'
    'opt:audio_gain' = 'Volume extra'; 'opt:audio_reverb' = 'Reverberação'; 'opt:audio_buffer' = 'Buffer de áudio'; 'opt:reflex2' = 'Reflex 2'
    'opt:antilag2' = 'AMD Anti-Lag 2'; 'opt:fg_target' = 'Alvo da geração'; 'opt:fg_min_fps' = 'FPS mínimo da geração'
    'opt:ui_half' = 'Interface em meia resolução'; 'opt:vehicle_camera' = 'Câmera do veículo'; 'opt:kbm_controls' = 'Controles de teclado e mouse'
    'opt:mouse_confine' = 'Prender o mouse na janela'; 'opt:pad_hides_cursor' = 'Controle esconde o cursor'; 'opt:dlss_nr' = 'DLSS Ray Reconstruction (NR)'
    'game:resolution' = 'Resolução do jogo'; 'game:frame_rate' = 'Limite de FPS'; 'game:upscaler' = 'Upscaler'
    'game:upscaler_mode' = 'Modo do upscaler'; 'game:upscaler_sharpening' = 'Nitidez'; 'game:frame_generation' = 'Geração de quadros'
    'game:frame_generator' = 'Gerador de quadros'; 'game:reflex' = 'NVIDIA Reflex'; 'game:texture_detail' = 'Detalhe das texturas'
    'game:vram_limit' = 'Limite de VRAM'; 'game:texture_bias' = 'Viés das texturas'; 'game:language' = 'Idioma do jogo'
    'game:overlay_style' = 'Menu F10'; 'game:hud_scale' = 'Tamanho do HUD'; 'game:hud_placement' = 'Posição do HUD'
    'game:exposure' = 'Exposição'; 'game:first_person' = 'Primeira pessoa'; 'game:motion_blur' = 'Desfoque de movimento'
    'game:global_illumination_quality' = 'Iluminação global'; 'game:directional_shadow_quality' = 'Sombras do sol'
    'game:local_shadow_quality' = 'Sombras locais'; 'game:lighting_quality' = 'Iluminação'; 'game:reflection_quality' = 'Reflexos'
    'game:water_quality' = 'Água'; 'game:texture_quality' = 'Qualidade das texturas'; 'game:particle_quality' = 'Partículas'
    'game:volumetrics_quality' = 'Volumétricos'; 'game:mirror_quality' = 'Espelhos'; 'game:graphics_quality_preset' = 'Preset gráfico do jogo'
    'game:desired_fps' = 'FPS desejado do jogo'; 'game:bvh_quality' = 'Qualidade do BVH (RT)'; 'game:gamma' = 'Gama'
    'game:hdr_tonemap' = 'Tonemap HDR'; 'game:hdr_peak_nits' = 'Pico HDR (nits)'; 'game:hdr_game_nits' = 'Brilho do jogo HDR (nits)'
    'game:nvapi_cvv' = 'NVAPI CVV (jogo)'; 'game:rr_mode' = 'Modo do Ray Reconstruction'; 'game:rr_preset' = 'Preset do Ray Reconstruction'
    'game:ped_max_texture_quality' = 'Texturas de pessoas'; 'game:ped_prop_max_texture_quality' = 'Texturas de acessórios'
    'game:vehicle_max_texture_quality' = 'Texturas de veículos'; 'game:weapon_max_texture_quality' = 'Texturas de armas'
    'game:hair_gpu_memory_budget' = 'Memória do cabelo'; 'game:decoration_resolution_shift' = 'Resolução das decorações'
}

# Página "Jogar": as opções principais, como na tela Play do Vodka.
$QuickKeys = @(
    'game:resolution', 'game:upscaler', 'game:upscaler_mode', 'game:frame_generation', 'game:frame_generator', 'game:reflex',
    'game:frame_rate', 'game:upscaler_sharpening', 'game:texture_detail', 'game:global_illumination_quality',
    'opt:dlss_preset', 'opt:mfg_unlocker', 'opt:stream_budget', 'opt:card_budget', 'opt:kept_textures', 'opt:movies', 'game:language'
)
$Pages = [ordered]@{
    'jogar'     = 'Jogar'
    'graficos'  = 'Gráficos'
    'tela'      = 'Tela e FPS'
    'efeitos'   = 'HDR e efeitos'
    'memoria'   = 'Memória e VRAM'
    'controles' = 'Controles'
    'audio'     = 'Áudio'
    'avancado'  = 'Avançado'
    'perfis'    = 'Perfis e backups'
    'pc'        = 'Configuração do PC'
    'mods'      = 'Mods'
    'console'   = 'Console (logs)'
}
function Get-PageFor($o) {
    $id = "$($o.Src):$($o.Key)"
    if ($QuickKeys -contains $id) { return 'jogar' }
    $k = $o.Key
    if ($o.Src -eq 'opt' -and ($k -eq 'owned_addons' -or $k -like '_*' -or $k -like 'launcher_*')) { return $null }
    if ($k -in @('hud_scale', 'hud_placement', 'overlay_style', 'screen_overlay', 'language')) { return 'hud' }
    if ($k -match '^hdr' -or $k -in @('vignette', 'aim_vignette', 'dark_edges', 'depth_of_field', 'lens_flare', 'letterbox', 'screen_overlay', 'lumasharpen', 'vibrance', 'exposure', 'gamma', 'film_grain', 'chromatic_aberration') -or $k -like 'motion_blur*') { return 'efeitos' }
    if ($k -match '^ds_' -or $k -in @('prompts', 'mixed_input', 'input_mix', 'kbm_controls', 'mouse_confine', 'pad_hides_cursor', 'vehicle_camera', 'first_person')) { return 'controles' }
    if ($k -match '^audio_' -or $k -in @('apu_workers', 'dsp_thread', 'xma_pool', 'decoders')) { return 'audio' }
    if ($k -in @('resolution', 'frame_rate', 'frame_pacing', 'pacing_fps', 'frame_cap', 'max_refresh', 'monitor', 'display_mode', 'borderless', 'vsync', 'no_tearing', 'background_fps', 'sync_interval', 'desired_fps', 'frame_warp', 'reflex2', 'antilag2', 'xess_fg', 'scaling_mode', 'hud_scale', 'hud_placement', 'overlay_style', 'ui_half') -or $k -match '^fg_' -or $k -match '^nv_') { return 'tela' }
    if ($k -in @('stream_budget', 'card_budget', 'kept_textures', 'kept_auto_cap', 'vram_limit', 'vram_priority', 'memory_saver', 'low_memory', 'stream_pool_12g', 'texture_bias', 'hair_gpu_memory_budget', 'manual_mip_bias')) { return 'memoria' }
    if ($o.Src -eq 'game' -and $o.Section -ne 'layer') { return 'graficos' }
    if ($k -match '^(rt_|rr_|dlss_)' -or $k -in @('streamline', 'mfg_unlocker', 'weather_fix', 'hair_tile_shadows', 'aniso_16', 'view_distance', 'nvapi_cvv', 'tiled_shadows', 'dlss_unlocked')) { return 'graficos' }
    'avancado'
}

# ---------------------------------------------------------------- estado
$script:Catalog = New-Object System.Collections.Generic.List[object]
foreach ($o in (Read-LauncherSpec)) { $script:Catalog.Add($o) }
foreach ($o in (Read-GameSpec)) { $script:Catalog.Add($o) }
$script:ById = @{}
foreach ($o in $script:Catalog) { $script:ById["$($o.Src):$($o.Key)"] = $o }

function Get-CurrentValues {
    $optV = Read-OptionsFile; $gameV = Read-GameFile
    $cur = @{}
    foreach ($o in $script:Catalog) {
        $id = "$($o.Src):$($o.Key)"
        if ($o.Src -eq 'opt') { $cur[$id] = $(if ($optV.ContainsKey($o.Key)) { $optV[$o.Key] } else { $o.Default }) }
        else { $cur[$id] = $(if ($gameV.ContainsKey($o.Key)) { $gameV[$o.Key] } else { 'default' }) }
    }
    $cur['special:console'] = Read-Console
    $cur
}
$script:Current = Get-CurrentValues
$script:Pending = [ordered]@{}

function Get-LauncherConfig {
    $cfg = [pscustomobject]@{ profiles = [pscustomobject]@{}; minimizeOnPlay = $true; lastPage = 'jogar'; theme = 'brasa' }
    if (Test-Path -LiteralPath $ConfigPath) {
        try {
            $j = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($p in $j.PSObject.Properties) { $cfg | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value -Force }
        } catch { }
    }
    $cfg
}
function Save-LauncherConfig($cfg) {
    $json = $cfg | ConvertTo-Json -Depth 8
    [IO.File]::WriteAllText($ConfigPath, $json, (New-Object System.Text.UTF8Encoding($false)))
}
$script:Cfg = Get-LauncherConfig

function Test-GameRunning {
    [bool](Get-Process -Name 'larp', 'larp-znver5', 'larp-bench', 'larp-diag' -ErrorAction SilentlyContinue)
}
function Test-OriginalLauncherOpen {
    try {
        $p = Get-CimInstance Win32_Process -Filter "Name='powershell.exe' OR Name='pwsh.exe'" -ErrorAction Stop |
            Where-Object { $_.CommandLine -and $_.CommandLine -match 'bin\\launcher\.ps1' }
        return [bool]$p
    } catch { return $false }
}

function New-Backup([string]$tag) {
    $stamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
    $dir = Join-Path $BackupRoot "launcher-mb-$tag-$stamp"
    [void](New-Item -ItemType Directory -Force -Path $dir)
    foreach ($f in @($OptionsIni, $LauncherIni)) { if (Test-Path -LiteralPath $f) { Copy-Item -LiteralPath $f -Destination $dir } }
    if (Test-Path -LiteralPath $GameIni) { Copy-Item -LiteralPath $GameIni -Destination (Join-Path $dir 'settings.ini') }
    $dir
}

function Write-OptionsValues($values) {
    # Troca só a linha de cada chave (a última, como o launch.ps1 lê); chave sem linha vai para o fim.
    $lines = New-Object System.Collections.Generic.List[string]
    foreach ($l in [IO.File]::ReadAllLines($OptionsIni)) { $lines.Add($l) }
    foreach ($k in $values.Keys) {
        $at = -1
        for ($i = $lines.Count - 1; $i -ge 0; $i--) { if ($lines[$i] -match "^\s*$([regex]::Escape($k))\s*=") { $at = $i; break } }
        $line = "$k = $($values[$k])"
        if ($at -ge 0) { $lines[$at] = $line } else { $lines.Add($line) }
    }
    [IO.File]::WriteAllLines($OptionsIni, $lines, (New-Object System.Text.UTF8Encoding($false)))
}
function Write-ConsoleValue([string]$c) {
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path -LiteralPath $LauncherIni) { foreach ($l in [IO.File]::ReadAllLines($LauncherIni)) { $lines.Add($l) } }
    if ($lines.Count -eq 0) { $lines.Add($c) } else { $lines[0] = $c }
    [IO.File]::WriteAllLines($LauncherIni, $lines, (New-Object System.Text.UTF8Encoding($false)))
    Write-OptionsValues ([ordered]@{ '_console' = $c })
}

# Grava as mudanças pendentes. Devolve um texto com o resultado.
function Save-Pending {
    if ($script:Pending.Count -eq 0) { return 'Nada para gravar.' }
    if (Test-GameRunning) { throw 'O jogo está aberto. Feche o jogo antes de gravar (o F10 regrava o arquivo e desfaz a mudança).' }
    if (Test-OriginalLauncherOpen) { throw 'O launcher original do More Better (launcher.cmd) está aberto. Feche-o antes de gravar: ele regrava options.ini e launcher.ini.' }
    $bad = @()
    foreach ($id in $script:Pending.Keys) {
        if ($id -eq 'special:console') { if ($script:Pending[$id] -notin @('s', 'x')) { $bad += 'console' }; continue }
        $o = $script:ById[$id]
        if (-not $o -or -not (Test-OptionValue $o $script:Pending[$id])) { $bad += "$id = $($script:Pending[$id])" }
    }
    if ($bad.Count) { throw ("Valores não aceitos pelo More Better (nada foi gravado):`n" + ($bad -join "`n")) }
    $dir = New-Backup 'salvar'
    $optVals = [ordered]@{}; $gameVals = [ordered]@{}; $console = $null
    foreach ($id in $script:Pending.Keys) {
        $v = ([string]$script:Pending[$id]).Trim()
        if ($id -eq 'special:console') { $console = $v; continue }
        $o = $script:ById[$id]
        if ($o.Src -eq 'opt') { $optVals[$o.Key] = $v } else { $gameVals[$o.Key] = $v }
    }
    if ($optVals.Count) { Write-OptionsValues $optVals }
    if ($gameVals.Count) { Write-GameSettings $GameIni $gameVals }
    if ($console) { Write-ConsoleValue $console }
    # Relê e confere.
    $after = Get-CurrentValues
    $report = @(); $fail = @()
    foreach ($id in $script:Pending.Keys) {
        $want = ([string]$script:Pending[$id]).Trim()
        $got = [string]$after[$id]
        $before = [string]$script:Current[$id]
        if ($got -ieq $want) { $report += "$id : $before -> $got" } else { $fail += "$id : queria $want, ficou $got" }
    }
    $script:Current = $after
    $script:Pending.Clear()
    $msg = "Gravado e conferido.`n`n" + ($report -join "`n") + "`n`nBackup: $dir"
    if ($fail.Count) { $msg += "`n`nNÃO conferiu:`n" + ($fail -join "`n") }
    $msg
}

$PanelColors = @('black', 'plum', 'graphite', 'navy', 'petrol', 'forest', 'wine', 'violet', 'brown', 'midnight')
$PanelCorners = @('top-left', 'top-right', 'bottom-left', 'bottom-right')
$Themes = @('ember', 'obsidian', 'paper', 'zinc', 'chalk', 'ink')
# env.ini: o launch.ps1 do More Better apaga as variáveis LARP_* que não conhece e lê o env.ini por último
# ("NAME = value"). O launcher escreve só o bloco entre as marcas abaixo; o resto do arquivo fica intacto.
$EnvIni = Join-Path $Root 'env.ini'
$EnvMarkA = '# >>> LARP-MoreBetter-Launcher (gerado pelo launcher)'
$EnvMarkB = '# <<< LARP-MoreBetter-Launcher'
function Set-EnvIniBlock($values) {
    $lines = New-Object System.Collections.Generic.List[string]
    $inside = $false
    if (Test-Path -LiteralPath $EnvIni) {
        foreach ($l in [IO.File]::ReadAllLines($EnvIni)) {
            if ($l -eq $EnvMarkA) { $inside = $true; continue }
            if ($l -eq $EnvMarkB) { $inside = $false; continue }
            if (-not $inside) { $lines.Add($l) }
        }
    }
    while ($lines.Count -and -not $lines[$lines.Count - 1].Trim()) { $lines.RemoveAt($lines.Count - 1) }
    if ($values.Count) { $lines.Add(''); $lines.Add($EnvMarkA); foreach ($k in $values.Keys) { $lines.Add("$k = $($values[$k])") }; $lines.Add($EnvMarkB) }
    $new = ($lines -join "`r`n") + "`r`n"
    $old = $(if (Test-Path -LiteralPath $EnvIni) { [IO.File]::ReadAllText($EnvIni) } else { '' })
    if ($new -eq $old) { return }
    $bak = Join-Path $BackupRoot ("launcher-mb-envini-" + (Get-Date).ToString('yyyyMMdd-HHmmss'))
    if (Test-Path -LiteralPath $EnvIni) { New-Item -ItemType Directory -Force -Path $bak | Out-Null; Copy-Item -LiteralPath $EnvIni -Destination $bak }
    [IO.File]::WriteAllText($EnvIni, $new, (New-Object System.Text.UTF8Encoding($false)))
}
function Start-Game([switch]$Test) {
    $args2 = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$LaunchPs1`"", '-NoAutoPreset')
    if ($script:Current['special:console'] -eq 's') { $args2 += '-SeriesS' }
    $extra = Get-LookEnv
    if ($Test) { $extra['LARP_FRAME_GENERATION'] = 'off'; $extra['LARP_MFG_UNLOCKER'] = '0' }
    $script:Cfg | Add-Member -NotePropertyName stabilityTest -NotePropertyValue ([bool]$Test) -Force
    Save-LauncherConfig $script:Cfg
    Set-EnvIniBlock $extra
    Start-Process -FilePath 'powershell.exe' -ArgumentList $args2 -WorkingDirectory $Root
}

# Perfis do More Better (bin\presets\launcher\*.ini) como mudanças pendentes.
function Get-BuiltinPresetChanges([string]$file) {
    $want = @{}
    $resetOpt = $false; $resetGame = $false
    foreach ($l in [IO.File]::ReadAllLines($file)) {
        if ($l -notmatch '^\s*([A-Za-z0-9_.*]+)\s*=\s*(.*?)\s*$') { continue }
        $k = $Matches[1]; $v = $Matches[2]
        if ($k -eq 'launcher.*') { $resetOpt = $true; continue }
        if ($k -eq 'game.*') { $resetGame = $true; continue }
        if ($k -eq 'launcher._console') { $want['special:console'] = $v; continue }
        if ($k -like 'launcher.*') { $want["opt:$($k.Substring(9))"] = $v }
        elseif ($k -like 'game.*') { $want["game:$($k.Substring(5))"] = $v }
        elseif ($k -notlike 'bindings.*') { $want["game:$k"] = $v }
    }
    foreach ($o in $script:Catalog) {
        $id = "$($o.Src):$($o.Key)"
        if ($want.ContainsKey($id)) { continue }
        if (($o.Src -eq 'opt' -and $resetOpt -and $o.Key -notin @('owned_addons', 'launcher_language', 'monitor')) -or ($o.Src -eq 'game' -and $resetGame -and $o.Key -ne 'language')) { $want[$id] = $o.Default }
    }
    $want
}

# ---------------------------------------------------------------- runtimes, atualização, teclas, saves, sincronia com o F10
$StateDir = Join-Path $env:LOCALAPPDATA 'LARP-MoreBetter-Launcher'
$UpdateDir = Join-Path $StateDir 'updates'
$UpdateProgress = Join-Path $StateDir 'update-progress.json'
$RepoApis = @(
    'https://api.github.com/repos/larp-more-better/larp-more-better/releases?per_page=10',
    'https://git.gtahub.st/api/v1/repos/larp-more-better/larp-more-better/releases?limit=10'
)
# Arquivos do usuário que uma atualização nunca sobrescreve (options.ini só ganha as chaves novas).
$UpdateKeep = @('options.ini', 'launcher.ini', 'bindings.ini', 'game-dir.txt', 'env.ini', 'controls.ini')

function Get-InstalledVersion {
    try { $v = ((Get-Content -LiteralPath (Join-Path $Root 'BUILD.txt') -TotalCount 3) -match '^version=') -replace 'version=', ''; if ($v) { return ([string]$v).Trim() } } catch { }
    try { return ((Get-Content -LiteralPath (Join-Path $Bin 'version.json') -Raw | ConvertFrom-Json).version) } catch { }
    ''
}
function ConvertTo-VersionKey([string]$tag) {
    $n = @([regex]::Matches($tag, '\d+') | ForEach-Object { [int]$_.Value })
    while ($n.Count -lt 4) { $n += 0 }
    '{0:D5}.{1:D5}.{2:D5}.{3:D5}' -f $n[0], $n[1], $n[2], $n[3]
}
function Read-ShaSums([string]$text) {
    $h = @{}
    foreach ($l in ($text -split "`r?`n")) { if ($l -match '^([0-9a-fA-F]{64})\s+\*?(.+?)\s*$') { $h[$Matches[2].Replace('\', '/')] = $Matches[1].ToLowerInvariant() } }
    $h
}
function Get-Releases {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $err = ''
    foreach ($u in $RepoApis) {
        try {
            $r = Invoke-RestMethod -Uri $u -Headers @{ 'User-Agent' = 'larp-morebetter-launcher'; 'Accept' = 'application/json' } -TimeoutSec 15
            $list = foreach ($x in @($r)) {
                if ($x.draft) { continue }
                $zip = @($x.assets | Where-Object { $_.name -like '*-universal.zip' }) | Select-Object -First 1
                $sums = @($x.assets | Where-Object { $_.name -like '*SHA256SUMS.txt' }) | Select-Object -First 1
                if (-not $zip) { continue }
                [ordered]@{
                    tag = [string]$x.tag_name; name = [string]$x.name; date = ([datetime]$x.published_at).ToLocalTime().ToString('dd/MM/yyyy HH:mm')
                    prerelease = [bool]$x.prerelease; notes = [string]$x.body; page = [string]$x.html_url
                    zipUrl = [string]$zip.browser_download_url; zipName = [string]$zip.name; zipSize = [int64]$zip.size
                    sumsUrl = $(if ($sums) { [string]$sums.browser_download_url } else { '' }); source = $u
                }
            }
            return [ordered]@{ ok = $true; releases = @($list) }
        } catch { $err = $_.Exception.Message }
    }
    [ordered]@{ ok = $false; message = "Não consegui ler as versões no GitHub nem no espelho: $err"; releases = @() }
}
function Get-LocalModified {
    # Arquivos do pacote que estão diferentes do SHA256SUMS.txt instalado (mudados à mão): uma atualização os troca.
    $sumsFile = Join-Path $Root 'SHA256SUMS.txt'
    if (-not (Test-Path -LiteralPath $sumsFile)) { return @() }
    $sums = Read-ShaSums ([IO.File]::ReadAllText($sumsFile))
    $out = @()
    foreach ($k in $sums.Keys) {
        if ($k -notmatch '\.(ps1|cmd|ini|json|txt)$' -or ($UpdateKeep -contains $k)) { continue }
        $f = Join-Path $Root ($k -replace '/', '\')
        if (-not (Test-Path -LiteralPath $f)) { continue }
        if ((Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLowerInvariant() -ne $sums[$k]) { $out += $k }
    }
    $out
}
function Get-UpdateInfo {
    $installed = Get-InstalledVersion
    $rel = Get-Releases
    if (-not $rel.ok) { return [ordered]@{ ok = $false; installed = $installed; message = $rel.message } }
    $channel = $(if ($script:Cfg.updateChannel) { [string]$script:Cfg.updateChannel } else { 'stable' })
    $cands = @($rel.releases | Where-Object { $channel -eq 'experimental' -or -not $_.prerelease })
    $latest = $cands | Sort-Object { ConvertTo-VersionKey $_.tag } -Descending | Select-Object -First 1
    $newer = [bool]($latest -and (ConvertTo-VersionKey $latest.tag) -gt (ConvertTo-VersionKey $installed))
    $script:Cfg | Add-Member -NotePropertyName lastUpdateCheck -NotePropertyValue ((Get-Date).ToString('dd/MM/yyyy HH:mm')) -Force
    Save-LauncherConfig $script:Cfg
    [ordered]@{
        ok = $true; installed = $installed; latest = $latest; newer = $newer; releases = @($rel.releases | Select-Object -First 6)
        modified = @(Get-LocalModified); channel = $channel; lastCheck = $script:Cfg.lastUpdateCheck
    }
}

# A instalação roda num processo à parte (o launcher continua respondendo) e escreve o andamento em update-progress.json.
$UpdateWorker = {
    param($Root, $UpdateDir, $ProgressFile, $Release, $Keep, $BackupRoot)
    $ErrorActionPreference = 'Stop'
    function Say($step, $pct, $msg, $done = $false, $ok = $true) {
        $o = [ordered]@{ step = $step; pct = $pct; message = $msg; done = $done; ok = $ok; time = (Get-Date).ToString('HH:mm:ss') }
        [IO.File]::WriteAllText($ProgressFile, ($o | ConvertTo-Json -Compress))
    }
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        New-Item -ItemType Directory -Force -Path $UpdateDir | Out-Null
        $zip = Join-Path $UpdateDir $Release.zipName
        $wc = New-Object Net.WebClient
        $wc.Headers['User-Agent'] = 'larp-morebetter-launcher'
        $expected = ''
        if ($Release.sumsUrl) {
            Say 'sums' 2 'Lendo a soma SHA-256 oficial da versão…'
            $s = $wc.DownloadString($Release.sumsUrl)
            foreach ($l in ($s -split "`r?`n")) { if ($l -match '^([0-9a-fA-F]{64})\s+\*?(.+?)\s*$' -and $Matches[2] -eq $Release.zipName) { $expected = $Matches[1].ToLowerInvariant() } }
        }
        $have = (Test-Path -LiteralPath $zip) -and $expected -and ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant() -eq $expected)
        if (-not $have) {
            $tmp = "$zip.part"
            $req = [Net.HttpWebRequest]::Create($Release.zipUrl); $req.UserAgent = 'larp-morebetter-launcher'
            $resp = $req.GetResponse(); $total = $resp.ContentLength
            $in = $resp.GetResponseStream(); $out = [IO.File]::Create($tmp)
            $buf = New-Object byte[] 1048576; $got = 0; $last = [DateTime]::MinValue
            try {
                while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
                    $out.Write($buf, 0, $n); $got += $n
                    if (([DateTime]::Now - $last).TotalMilliseconds -gt 400) {
                        $last = [DateTime]::Now
                        $p = $(if ($total -gt 0) { [int](5 + 60 * $got / $total) } else { 30 })
                        Say 'download' $p ('Baixando {0}: {1:N0} de {2:N0} MB' -f $Release.tag, ($got / 1MB), ($total / 1MB))
                    }
                }
            } finally { $out.Close(); $in.Close(); $resp.Close() }
            Move-Item -LiteralPath $tmp -Destination $zip -Force
        }
        Say 'verify' 66 'Conferindo o SHA-256 do pacote…'
        $hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($expected -and $hash -ne $expected) { Remove-Item -LiteralPath $zip -Force; throw "O pacote baixado não confere com o SHA-256 oficial (esperado $expected, veio $hash). Nada foi instalado." }
        if (Get-Process -Name 'larp', 'larp-znver5', 'larp-bench', 'larp-diag' -ErrorAction SilentlyContinue) { throw 'O jogo está aberto. Feche o jogo e tente de novo. Nada foi instalado.' }
        Say 'extract' 70 'Extraindo…'
        $stage = Join-Path $UpdateDir ('stage-' + $Release.tag)
        if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip, $stage)
        $top = @(Get-ChildItem -LiteralPath $stage)
        $src = $(if ($top.Count -eq 1 -and $top[0].PSIsContainer) { $top[0].FullName } else { $stage })
        $files = @(Get-ChildItem -LiteralPath $src -Recurse -File)
        $stamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
        $bak = Join-Path $BackupRoot ("launcher-mb-update-$($Release.tag)-$stamp")
        New-Item -ItemType Directory -Force -Path $bak | Out-Null
        Say 'backup' 78 'Fazendo backup dos arquivos que vão mudar…'
        foreach ($f in $files) {
            $rel = $f.FullName.Substring($src.Length + 1)
            $dst = Join-Path $Root $rel
            if (Test-Path -LiteralPath $dst) {
                $b = Join-Path $bak $rel
                New-Item -ItemType Directory -Force -Path (Split-Path -Parent $b) | Out-Null
                Copy-Item -LiteralPath $dst -Destination $b -Force
            }
        }
        foreach ($k in @('options.ini', 'launcher.ini', 'bindings.ini')) { $p = Join-Path $Root $k; if (Test-Path -LiteralPath $p) { Copy-Item -LiteralPath $p -Destination (Join-Path $bak $k) -Force } }
        Say 'install' 86 'Instalando…'
        $i = 0
        foreach ($f in $files) {
            $rel = $f.FullName.Substring($src.Length + 1)
            if ($Keep -contains ($rel -replace '\\', '/')) { continue }
            $dst = Join-Path $Root $rel
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
            Copy-Item -LiteralPath $f.FullName -Destination $dst -Force
            $i++
        }
        # options.ini: as chaves novas da versão entram no fim, com o valor padrão dela; as suas ficam como estão.
        $newOpt = Join-Path $src 'options.ini'; $myOpt = Join-Path $Root 'options.ini'
        $added = @()
        if ((Test-Path -LiteralPath $newOpt) -and (Test-Path -LiteralPath $myOpt)) {
            $mine = @{}; foreach ($l in [IO.File]::ReadAllLines($myOpt)) { if ($l -match '^\s*;?\s*([A-Za-z0-9_]+)\s*=') { $mine[$Matches[1]] = 1 } }
            $lines = New-Object System.Collections.Generic.List[string]; foreach ($l in [IO.File]::ReadAllLines($myOpt)) { $lines.Add($l) }
            foreach ($l in [IO.File]::ReadAllLines($newOpt)) { if ($l -match '^\s*([A-Za-z0-9_]+)\s*=' -and -not $mine.ContainsKey($Matches[1])) { $lines.Add($l); $added += $Matches[1] } }
            if ($added.Count) { [IO.File]::WriteAllLines($myOpt, $lines, (New-Object System.Text.UTF8Encoding($false))) }
        }
        $oldSr = Join-Path $Root 'bin\shader-replace'
        $movedSr = $false
        if ((Test-Path -LiteralPath $oldSr) -and -not (Test-Path -LiteralPath (Join-Path $src 'bin\shader-replace'))) {
            Move-Item -LiteralPath $oldSr -Destination (Join-Path $bak 'bin-shader-replace-antigo')
            $movedSr = $true
        }
        Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
        $msg = "Atualizado para $($Release.tag): $i arquivos. Backup em $bak."
        if ($added.Count) { $msg += " Chaves novas no options.ini: $($added -join ', ')." }
        if ($movedSr) { $msg += ' A pasta antiga bin\shader-replace (que a versão nova não usa) foi movida para o backup.' }
        Say 'done' 100 $msg $true $true
    } catch {
        Say 'error' 100 $_.Exception.Message $true $false
    }
}
# Atualização do próprio launcher: release mais nova de $LauncherRepo, com o zip larp-morebetter-launcher-v*.zip e o SHA256SUMS.txt.
function Get-LauncherUpdate {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    try {
        $r = Invoke-RestMethod -Uri "https://api.github.com/repos/$LauncherRepo/releases?per_page=5" -Headers @{ 'User-Agent' = 'larp-morebetter-launcher'; 'Accept' = 'application/json' } -TimeoutSec 15
    } catch { return [ordered]@{ ok = $false; installed = $LauncherVersion; message = "Não consegui ler as releases do launcher: $($_.Exception.Message)" } }
    $list = foreach ($x in @($r)) {
        if ($x.draft -or $x.prerelease) { continue }
        $zip = @($x.assets | Where-Object { $_.name -like 'larp-morebetter-launcher-*.zip' }) | Select-Object -First 1
        $sums = @($x.assets | Where-Object { $_.name -like '*SHA256SUMS.txt' }) | Select-Object -First 1
        if (-not $zip) { continue }
        [ordered]@{ tag = [string]$x.tag_name; date = ([datetime]$x.published_at).ToLocalTime().ToString('dd/MM/yyyy HH:mm'); notes = [string]$x.body; page = [string]$x.html_url
            zipUrl = [string]$zip.browser_download_url; zipName = [string]$zip.name; zipSize = [int64]$zip.size; sumsUrl = $(if ($sums) { [string]$sums.browser_download_url } else { '' }); kind = 'launcher' }
    }
    $latest = @($list) | Sort-Object { ConvertTo-VersionKey $_.tag } -Descending | Select-Object -First 1
    [ordered]@{ ok = $true; installed = $LauncherVersion; latest = $latest; newer = [bool]($latest -and (ConvertTo-VersionKey $latest.tag) -gt (ConvertTo-VersionKey $LauncherVersion)); page = "https://github.com/$LauncherRepo/releases" }
}
$LauncherUpdateWorker = {
    param($Root, $UpdateDir, $ProgressFile, $Release, $BackupRoot)
    $ErrorActionPreference = 'Stop'
    function Say($pct, $msg, $done = $false, $ok = $true) { [IO.File]::WriteAllText($ProgressFile, ([ordered]@{ pct = $pct; message = $msg; done = $done; ok = $ok } | ConvertTo-Json -Compress)) }
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        New-Item -ItemType Directory -Force -Path $UpdateDir | Out-Null
        $wc = New-Object Net.WebClient; $wc.Headers['User-Agent'] = 'larp-morebetter-launcher'
        Say 10 "Baixando o launcher $($Release.tag)…"
        $zip = Join-Path $UpdateDir $Release.zipName
        $wc.DownloadFile($Release.zipUrl, $zip)
        if (-not $Release.sumsUrl) { throw 'A release não tem SHA256SUMS.txt. Nada foi instalado.' }
        $expected = ''
        foreach ($l in ($wc.DownloadString($Release.sumsUrl) -split "`r?`n")) { if ($l -match '^([0-9a-fA-F]{64})\s+\*?(.+?)\s*$' -and $Matches[2] -eq $Release.zipName) { $expected = $Matches[1].ToLowerInvariant() } }
        $hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
        if (-not $expected -or $hash -ne $expected) { Remove-Item -LiteralPath $zip -Force; throw 'O pacote do launcher não confere com o SHA-256 da release. Nada foi instalado.' }
        Say 50 'Fazendo backup do launcher atual…'
        $bak = Join-Path $BackupRoot ("launcher-mb-self-" + (Get-Date).ToString('yyyyMMdd-HHmmss'))
        New-Item -ItemType Directory -Force -Path $bak | Out-Null
        Copy-Item -LiteralPath (Join-Path $Root 'launcher-morebetter') -Destination $bak -Recurse
        $exe = Join-Path $Root 'LARP-MoreBetter-Launcher.exe'
        if (Test-Path -LiteralPath $exe) { Copy-Item -LiteralPath $exe -Destination $bak }
        Say 70 'Instalando…'
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $z = [IO.Compression.ZipFile]::OpenRead($zip)
        try {
            foreach ($e in $z.Entries) {
                if (-not $e.Name -or $e.FullName -match '\.\.' -or $e.FullName -like '*launcher-config.json') { continue }
                $t = Join-Path $Root ($e.FullName -replace '/', '\')
                if ($e.FullName -eq 'LARP-MoreBetter-Launcher.exe' -and (Test-Path -LiteralPath $t)) {
                    # O .exe está aberto: o Windows deixa renomear, não sobrescrever.
                    $old = "$t.old"; if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -Force }
                    Rename-Item -LiteralPath $t -NewName 'LARP-MoreBetter-Launcher.exe.old'
                }
                New-Item -ItemType Directory -Force -Path (Split-Path -Parent $t) | Out-Null
                [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $t, $true)
            }
        } finally { $z.Dispose() }
        Say 100 "Launcher atualizado para $($Release.tag). Feche e abra o launcher para usar a versão nova. Backup em $bak." $true $true
    } catch { Say 100 $_.Exception.Message $true $false }
}

function Start-UpdateInstall($release) {
    if ([string]$release.kind -eq 'launcher') {
        [void](New-Item -ItemType Directory -Force -Path $StateDir)
        [IO.File]::WriteAllText($UpdateProgress, '{"pct":1,"message":"Começando…","done":false,"ok":true}')
        $r = [ordered]@{}; foreach ($p in $release.PSObject.Properties) { $r[$p.Name] = $p.Value }
        $script:UpdateJob = Start-Job -ScriptBlock $LauncherUpdateWorker -ArgumentList $Root, $UpdateDir, $UpdateProgress, ([pscustomobject]$r), $BackupRoot
        return @{ ok = $true }
    }
    if (Test-GameRunning) { return @{ ok = $false; message = 'Feche o jogo antes de atualizar.' } }
    if (Test-OriginalLauncherOpen) { return @{ ok = $false; message = 'Feche o launcher original (launcher.cmd) antes de atualizar.' } }
    if ($script:UpdateJob -and $script:UpdateJob.State -eq 'Running') { return @{ ok = $true; message = 'Já está atualizando.' } }
    [void](New-Item -ItemType Directory -Force -Path $StateDir)
    [IO.File]::WriteAllText($UpdateProgress, '{"step":"start","pct":1,"message":"Começando…","done":false,"ok":true}')
    $r = [ordered]@{}; foreach ($p in $release.PSObject.Properties) { $r[$p.Name] = $p.Value }
    $script:UpdateJob = Start-Job -ScriptBlock $UpdateWorker -ArgumentList $Root, $UpdateDir, $UpdateProgress, ([pscustomobject]$r), $UpdateKeep, $BackupRoot
    @{ ok = $true }
}
function Get-UpdateProgress {
    if (-not (Test-Path -LiteralPath $UpdateProgress)) { return @{ step = 'idle' } }
    try { return (Get-Content -LiteralPath $UpdateProgress -Raw -Encoding UTF8 | ConvertFrom-Json) } catch { return @{ step = 'busy' } }
}

# Runtimes: os arquivos que o More Better carrega, com versão e conferência contra o SHA256SUMS.txt instalado.
$RuntimeGroups = [ordered]@{
    'NVIDIA DLSS' = @{ desc = 'Super Resolution, Ray Reconstruction e Frame Generation (nvngx). O DLSS 4 com geração 2x a 4x vem daqui.'; files = @('bin/dlss/nvngx_dlss.dll', 'bin/dlss/nvngx_dlssd.dll', 'bin/dlss/nvngx_dlssg.dll') }
    'NVIDIA Streamline' = @{ desc = 'Camada da NVIDIA que liga DLSS, geração de quadros e Reflex ao jogo.'; files = @('bin/streamline/sl.interposer.dll', 'bin/streamline/sl.common.dll', 'bin/streamline/sl.dlss.dll', 'bin/streamline/sl.dlss_g.dll', 'bin/streamline/sl.reflex.dll', 'bin/streamline/sl.pcl.dll', 'bin/streamline/nvngx_dlss.dll', 'bin/streamline/nvngx_dlssg.dll') }
    'MFG Unlocker' = @{ desc = 'Libera a geração de quadros DLSS nas RTX 20/30. Sem ele a RTX 3050 não gera quadros. Não vem no pacote do More Better.'; files = @('bin/mfg/MFGUnlocker.dll', 'bin/RTXMFG-Universal.json'); extra = $true }
    'AMD FidelityFX (FSR)' = @{ desc = 'FSR 3/4: upscaler e geração de quadros da AMD.'; files = @('bin/fsr/amd_fidelityfx_loader_dx12.dll', 'bin/fsr/amd_fidelityfx_upscaler_dx12.dll', 'bin/fsr/amd_fidelityfx_framegeneration_dx12.dll') }
    'Intel XeSS' = @{ desc = 'Geração de quadros XeSS (opção xess_fg). O More Better baixa do GitHub da Intel na primeira vez que xess_fg é ligado.'; files = @('bin/xess/libxess_fg.dll', 'bin/xess/libxell.dll'); optional = $true }
    'Direct3D 12 Agility SDK' = @{ desc = 'Versão do Direct3D 12 que o jogo usa, ao lado do larp.exe.'; files = @('bin/D3D12/D3D12Core.dll', 'bin/D3D12/d3d12SDKLayers.dll') }
    'SDL3' = @{ desc = 'Entrada de controles (DualSense e outros).'; files = @('bin/SDL3.dll') }
    'Motor (larp)' = @{ desc = 'O executável do More Better e as bibliotecas do Visual C++.'; files = @('bin/larp.exe', 'bin/larp-znver5.exe', 'bin/msvcp140.dll', 'bin/vcruntime140.dll', 'bin/vcruntime140_1.dll') }
}
function Get-Runtimes([bool]$verify) {
    $sumsFile = Join-Path $Root 'SHA256SUMS.txt'
    $sums = $(if (Test-Path -LiteralPath $sumsFile) { Read-ShaSums ([IO.File]::ReadAllText($sumsFile)) } else { @{} })
    foreach ($g in $RuntimeGroups.Keys) {
        $def = $RuntimeGroups[$g]
        $files = foreach ($rel in $def.files) {
            $f = Join-Path $Root ($rel -replace '/', '\')
            $exists = Test-Path -LiteralPath $f
            $ver = ''; $size = ''; $state = 'missing'
            if ($exists) {
                $it = Get-Item -LiteralPath $f
                $size = '{0:N1} MB' -f ($it.Length / 1MB)
                try { $vi = $it.VersionInfo; $ver = $(if ($vi.ProductVersion) { $vi.ProductVersion } else { $vi.FileVersion }); if ($ver) { $ver = ($ver -replace ',', '.' -replace '\s', '') } } catch { }
                $state = 'present'
                if ($verify -and $sums.ContainsKey($rel)) { $state = $(if ((Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLowerInvariant() -eq $sums[$rel]) { 'verified' } else { 'changed' }) }
                elseif (-not $sums.ContainsKey($rel)) { $state = 'extra' }
            }
            [ordered]@{ path = $rel; exists = $exists; version = $ver; size = $size; state = $state; inPackage = $sums.ContainsKey($rel) }
        }
        [ordered]@{ name = $g; desc = $def.desc; optional = [bool]$def.optional; extra = [bool]$def.extra; files = @($files) }
    }
}
# Repara um arquivo do pacote: tira de novo do zip da versão instalada (baixa o zip se ainda não estiver no cache).
function Repair-RuntimeFile([string]$rel) {
    if (Test-GameRunning) { return @{ ok = $false; message = 'Feche o jogo antes.' } }
    $sumsFile = Join-Path $Root 'SHA256SUMS.txt'
    $sums = Read-ShaSums ([IO.File]::ReadAllText($sumsFile))
    if (-not $sums.ContainsKey($rel)) { return @{ ok = $false; message = "$rel não faz parte do pacote do More Better." } }
    $ver = Get-InstalledVersion
    $zip = Get-ChildItem -LiteralPath $UpdateDir -Filter "larp-more-better-$ver-universal.zip" -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $zip) {
        $local = Join-Path (Split-Path -Parent $Root) "larp-more-better-$ver-universal.zip"
        if (Test-Path -LiteralPath $local) { $zip = Get-Item -LiteralPath $local }
    }
    if (-not $zip) { return @{ ok = $false; needDownload = $true; message = "O pacote $ver não está no cache. Use Atualizações > Reinstalar esta versão." } }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $z = [IO.Compression.ZipFile]::OpenRead($zip.FullName)
    try {
        $entry = $z.Entries | Where-Object { ($_.FullName -replace '^[^/]+/', '') -eq $rel } | Select-Object -First 1
        if (-not $entry) { return @{ ok = $false; message = "Não achei $rel no pacote." } }
        $dst = Join-Path $Root ($rel -replace '/', '\')
        $bak = Join-Path $BackupRoot ("launcher-mb-reparo-" + (Get-Date).ToString('yyyyMMdd-HHmmss'))
        if (Test-Path -LiteralPath $dst) { New-Item -ItemType Directory -Force -Path $bak | Out-Null; Copy-Item -LiteralPath $dst -Destination $bak }
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
        $tmp = "$dst.repair-tmp"
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $tmp, $true)
        if ((Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash.ToLowerInvariant() -ne $sums[$rel]) { Remove-Item -LiteralPath $tmp -Force; return @{ ok = $false; message = 'O arquivo do pacote não confere com o SHA256SUMS.txt.' } }
        Move-Item -LiteralPath $tmp -Destination $dst -Force
        return @{ ok = $true; message = "$rel restaurado do pacote $ver. O anterior ficou em $bak." }
    } finally { $z.Dispose() }
}

# Teclas (bindings.ini): lê as linhas `Nome = teclas` com o comentário de seção acima; grava só as linhas mudadas.
$BindingsIni = Join-Path $Root 'bindings.ini'
function Get-Bindings {
    $rows = New-Object System.Collections.Generic.List[object]; $group = 'Mouse e teclado'
    $lines = [IO.File]::ReadAllLines($BindingsIni)
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($l -match '^\s*#\s*Controller buttons') { $group = 'Botões do controle'; continue }
        if ($l -match '^\s*#\s*Actions by name') { $group = 'Ações por nome'; continue }
        if ($l -match '^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$') {
            $k = $Matches[1]; $v = $Matches[2]
            $rows.Add([ordered]@{ key = $k; value = $v; group = $group })
        }
    }
    $rows.ToArray()
}
function Save-Bindings($changes) {
    if (Test-GameRunning) { return @{ ok = $false; message = 'Feche o jogo antes (ele lê o bindings.ini ao iniciar e o F10 pode regravar).' } }
    $lines = New-Object System.Collections.Generic.List[string]; foreach ($l in [IO.File]::ReadAllLines($BindingsIni)) { $lines.Add($l) }
    $report = @()
    foreach ($p in $changes.PSObject.Properties) {
        $k = $p.Name; $v = ([string]$p.Value).Trim()
        if ($k -notmatch '^[A-Za-z0-9_]+$' -or $v -match '[\r\n#]' -or -not $v) { return @{ ok = $false; message = "Valor inválido para $k." } }
        $at = -1; for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match "^\s*$([regex]::Escape($k))\s*=\s*(.*?)\s*$") { $at = $i; $old = $Matches[1] } }
        if ($at -lt 0) { $lines.Add("$k = $v"); $report += "$k : (nova) -> $v" } elseif ($old -ne $v) { $lines[$at] = "$k = $v"; $report += "$k : $old -> $v" }
    }
    if (-not $report.Count) { return @{ ok = $true; message = 'Nada mudou.' } }
    $bak = Join-Path $BackupRoot ("launcher-mb-teclas-" + (Get-Date).ToString('yyyyMMdd-HHmmss'))
    New-Item -ItemType Directory -Force -Path $bak | Out-Null; Copy-Item -LiteralPath $BindingsIni -Destination $bak
    [IO.File]::WriteAllLines($BindingsIni, $lines, (New-Object System.Text.UTF8Encoding($false)))
    @{ ok = $true; message = "Teclas gravadas:`n" + ($report -join "`n") + "`n`nBackup: $bak" }
}

# Saves: só leitura, mais uma cópia de segurança a pedido (nunca apaga nem move).
function Get-Saves {
    $dirs = @(
        @{ name = 'More Better (pasta do jogo)'; path = (Join-Path $Root 'data\7952987A\saves') },
        @{ name = 'Vodka'; path = (Join-Path $env:APPDATA 'app.skuza.vodka\data\7952987A\saves') }
    )
    foreach ($d in $dirs) {
        $items = @(Get-ChildItem -LiteralPath $d.path -Recurse -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
        [ordered]@{
            name = $d.name; path = $d.path; exists = (Test-Path -LiteralPath $d.path); count = $items.Count
            newest = $(if ($items.Count) { $items[0].LastWriteTime.ToString('dd/MM/yyyy HH:mm') } else { '' })
            size = ('{0:N1} MB' -f (($items | Measure-Object Length -Sum).Sum / 1MB))
            files = @($items | Select-Object -First 12 | ForEach-Object { [ordered]@{ name = $_.FullName.Substring($d.path.Length + 1); date = $_.LastWriteTime.ToString('dd/MM/yyyy HH:mm'); size = ('{0:N0} KB' -f ($_.Length / 1KB)) } })
        }
    }
}
function Backup-Saves {
    $src = Join-Path $Root 'data\7952987A\saves'
    if (-not (Test-Path -LiteralPath $src)) { return @{ ok = $false; message = 'Pasta de saves não encontrada.' } }
    $dst = Join-Path $BackupRoot ("saves-" + (Get-Date).ToString('yyyyMMdd-HHmmss'))
    Copy-Item -LiteralPath $src -Destination $dst -Recurse
    @{ ok = $true; message = "Cópia dos saves feita em $dst (os originais não foram mexidos)." }
}

# Sincronia com o F10: quando o jogo regrava o settings.ini, a página recebe os valores novos.
$script:GameIniStamp = $(if (Test-Path -LiteralPath $GameIni) { (Get-Item -LiteralPath $GameIni).LastWriteTimeUtc.Ticks } else { 0 })
function Get-SyncState {
    $t = $(if (Test-Path -LiteralPath $GameIni) { (Get-Item -LiteralPath $GameIni).LastWriteTimeUtc.Ticks } else { 0 })
    if ($t -ne $script:GameIniStamp) {
        $script:GameIniStamp = $t
        $script:Current = Get-CurrentValues
        return [ordered]@{ changed = $true; current = $script:Current; at = (Get-Date).ToString('HH:mm:ss') }
    }
    [ordered]@{ changed = $false }
}


# ================================================================ v0.2
$HistoryFile = Join-Path $StateDir 'history.json'

# Resumo de uma partida a partir de um par play.log / play.log.err (o FPS real vem das linhas larp_gpu::host).
function Get-LogSummary([string]$errPath, [string]$logPath) {
    if (-not (Test-Path -LiteralPath $errPath)) { return $null }
    $it = Get-Item -LiteralPath $errPath
    $rows = New-Object System.Collections.Generic.List[object]
    $esc = [char]27
    $fs = [IO.File]::Open($errPath, 'Open', 'Read', 'ReadWrite, Delete')
    try { $sr = New-Object IO.StreamReader($fs, [Text.Encoding]::UTF8); $text = $sr.ReadToEnd() } finally { $fs.Close() }
    foreach ($l in $text.Split("`n")) {
        if ($l.IndexOf(' fps, ') -lt 0) { continue }
        $c = $l -replace "$esc\[[0-9;]*m", ''
        if ($c -match '^(\S+)\s.*larp_gpu::host:\s*([\d.]+) fps, ([\d.]+) ms/frame.*?, (\d+) draws/frame') {
            $rows.Add([pscustomobject]@{ t = $Matches[1]; fps = [double]$Matches[2]; draws = [int]$Matches[4] })
        }
    }
    $hitches = ([regex]::Matches($text, 'hitch: frame interval exceeded')).Count
    $play = @($rows | Where-Object { $_.draws -ge 500 })
    if (-not $play.Count) { return $null }
    $set = [ordered]@{}
    if ($logPath -and (Test-Path -LiteralPath $logPath)) {
        $log = [IO.File]::ReadAllText($logPath) -replace "$esc\[[0-9;]*m", ''
        $m = [regex]::Match($log, '(?m)^settings\s+.*?options set: (.*)$')
        if ($m.Success) {
            foreach ($k in @('resolution', 'upscaler', 'upscaler_mode', 'frame_generation', 'frame_generator', 'global_illumination', 'texture_quality', 'draw_distance')) {
                $v = [regex]::Match($m.Groups[1].Value, "(?:^|, )$k=([^,]+)"); if ($v.Success) { $set[$k] = $v.Groups[1].Value.Trim() }
            }
        }
        $fg = [regex]::Match($log, 'frame generation by (\S+) at the start, \d+ generated to each frame \((\d+)x\)')
        if ($fg.Success) { $set['fg_real'] = "$($fg.Groups[1].Value) $($fg.Groups[2].Value)x" }
        $set['mfg_unlocker'] = $(if ($log -match 'MFG Unlocker') { 'on' } else { 'off' })
    }
    $b = foreach ($x in @(@(500, 3000, 'Leve'), @(3000, 5000, 'Média'), @(5000, 7000, 'Pesada'), @(7000, [int]::MaxValue, 'Muito pesada'))) {
        $y = @($play | Where-Object { $_.draws -ge $x[0] -and $_.draws -lt $x[1] })
        [ordered]@{ name = $x[2]; count = $y.Count; fps = $(if ($y.Count) { [Math]::Round(($y | Measure-Object fps -Average).Average, 1) } else { $null }) }
    }
    $start = ([datetime]$rows[0].t).ToLocalTime(); $end = ([datetime]$rows[$rows.Count - 1].t).ToLocalTime()
    [ordered]@{
        id = "$($it.CreationTimeUtc.Ticks)-$($it.Length)"
        start = $start.ToString('yyyy-MM-dd HH:mm'); minutes = [Math]::Round(($end - $start).TotalMinutes)
        avg = [Math]::Round(($play | Measure-Object fps -Average).Average, 1)
        low = [Math]::Round(($play | Sort-Object fps | Select-Object -First ([Math]::Max(1, [int]($play.Count * 0.05))) | Measure-Object fps -Average).Average, 1)
        samples = $play.Count; hitches = $hitches; buckets = @($b); settings = $set; note = ''
    }
}
function Get-History {
    $list = New-Object System.Collections.Generic.List[object]
    if (Test-Path -LiteralPath $HistoryFile) { try { $j = Get-Content -LiteralPath $HistoryFile -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($h in $j) { $list.Add($h) } } catch { } }
    $ids = @($list | ForEach-Object { $_.id })
    $added = $false
    $live = Test-GameRunning
    foreach ($p in @(@('logs\play.log.err.prev', 'logs\play.log.prev'), @('logs\play.log.err', 'logs\play.log'))) {
        if ($live -and $p[0] -eq 'logs\play.log.err') { continue }  # partida em andamento entra quando o jogo fechar
        try {
            $s = Get-LogSummary (Join-Path $Root $p[0]) (Join-Path $Root $p[1])
            if ($s -and $ids -notcontains $s.id) { $list.Add([pscustomobject]$s); $added = $true }
        } catch { }
    }
    $sorted = [object[]]@($list | Sort-Object { $_.start } -Descending | Select-Object -First 200)
    if ($added) {
        [void](New-Item -ItemType Directory -Force -Path $StateDir)
        [IO.File]::WriteAllText($HistoryFile, (ConvertTo-Json -InputObject $sorted -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
    }
    $sorted
}
function Set-HistoryNote([string]$id, [string]$note) {
    $h = Get-History
    foreach ($x in $h) { if ($x.id -eq $id) { $x | Add-Member -NotePropertyName note -NotePropertyValue $note.Substring(0, [Math]::Min(200, $note.Length)) -Force } }
    [IO.File]::WriteAllText($HistoryFile, (ConvertTo-Json -InputObject @($h) -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
    @{ ok = $true }
}

# Quedas do Windows (tela azul / tela preta com reinício): evento 1001 do relatório de erros do sistema.
$BugNames = @{ '0x00000139' = 'KERNEL_SECURITY_CHECK_FAILURE'; '0x0000007e' = 'SYSTEM_THREAD_EXCEPTION_NOT_HANDLED'; '0x00000116' = 'VIDEO_TDR_FAILURE'; '0x00000117' = 'VIDEO_TDR_TIMEOUT'; '0x0000000a' = 'IRQL_NOT_LESS_OR_EQUAL'; '0x000000d1' = 'DRIVER_IRQL_NOT_LESS_OR_EQUAL'; '0x00000050' = 'PAGE_FAULT_IN_NONPAGED_AREA'; '0x0000001a' = 'MEMORY_MANAGEMENT'; '0x00000124' = 'WHEA_UNCORRECTABLE_ERROR'; '0x0000003b' = 'SYSTEM_SERVICE_EXCEPTION'; '0x00000119' = 'VIDEO_SCHEDULER_INTERNAL_ERROR'; '0x0000010e' = 'VIDEO_MEMORY_MANAGEMENT_INTERNAL' }
function Get-Crashes {
    $ev = @()
    try { $ev = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; Id = 1001; ProviderName = 'Microsoft-Windows-WER-SystemErrorReporting'; StartTime = (Get-Date).AddDays(-30) } -ErrorAction Stop) } catch { }
    $hist = @(Get-History)
    $dumps = @(Get-ChildItem -LiteralPath (Join-Path $env:SystemRoot 'Minidump') -Filter *.dmp -File -ErrorAction SilentlyContinue)
    $list = foreach ($e in $ev) {
        $code = ''
        $m = [regex]::Match([string]$e.Message, '0x[0-9a-fA-F]{8}')
        if ($m.Success) { $code = $m.Value.ToLowerInvariant() } elseif ($e.Properties.Count) { $code = ([string]$e.Properties[0].Value).ToLowerInvariant() }
        $arg1 = [regex]::Match([string]$e.Message, '0x[0-9a-fA-F]{8} \((0x[0-9a-fA-F]+)')
        # O jogo estava aberto? Uma partida do histórico que terminou até 15 min antes, ou um log gravado nesse intervalo.
        $t = $e.TimeCreated
        $game = $false; $mfg = ''
        foreach ($h in $hist) {
            $s = [datetime]::ParseExact([string]$h.start, 'yyyy-MM-dd HH:mm', [Globalization.CultureInfo]::InvariantCulture); $f = $s.AddMinutes([double]$h.minutes)
            if ($t -ge $s -and $t -le $f.AddMinutes(15)) { $game = $true; $mfg = [string]$h.settings.mfg_unlocker }
        }
        if (-not $game) {
            foreach ($l in @(Get-ChildItem -LiteralPath (Join-Path $Root 'logs') -Filter 'play*.log*' -File -ErrorAction SilentlyContinue)) {
                if ($l.LastWriteTime -le $t -and $l.LastWriteTime -ge $t.AddMinutes(-15)) { $game = $true }
            }
        }
        $dmp = @($dumps | Where-Object { [Math]::Abs(($_.LastWriteTime - $t).TotalMinutes) -lt 10 }) | Select-Object -First 1
        [ordered]@{ time = $t.ToString('dd/MM/yyyy HH:mm'); code = $code; name = [string]$BugNames[$code]; arg1 = $(if ($arg1.Success) { $arg1.Groups[1].Value } else { '' }); game = $game; mfg = $mfg; dump = $(if ($dmp) { $dmp.Name } else { '' }) }
    }
    $list = @($list)
    [ordered]@{
        crashes = $list; total = $list.Count; withGame = @($list | Where-Object { $_.game }).Count
        last7 = @($ev | Where-Object { $_.TimeCreated -ge (Get-Date).AddDays(-7) }).Count
        testActive = [bool]$script:Cfg.stabilityTest
    }
}

# Teste de estabilidade: uma partida sem geração de quadros e sem MFG Unlocker, pelo env.ini (o perfil não muda).
function Restore-AfterTest {
    if ($script:Cfg.stabilityTest -and -not (Test-GameRunning)) {
        $script:Cfg | Add-Member -NotePropertyName stabilityTest -NotePropertyValue $false -Force
        Save-LauncherConfig $script:Cfg
        Set-EnvIniBlock (Get-LookEnv)
    }
}
function Get-LookEnv {
    $e = [ordered]@{}
    if ($PanelColors -contains [string]$script:Cfg.panelColor) { $e['LARP_PANEL_COLOR'] = [string]$script:Cfg.panelColor }
    if ($PanelCorners -contains [string]$script:Cfg.panelCorner) { $e['LARP_PANEL_CORNER'] = [string]$script:Cfg.panelCorner }
    $e
}

# bin\shader-replace: mover para o backup e trazer de volta.
function Move-ShaderReplace([bool]$restore) {
    if (Test-GameRunning) { return @{ ok = $false; message = 'Feche o jogo antes.' } }
    $dir = Join-Path $Bin 'shader-replace'
    if (-not $restore) {
        if (-not (Test-Path -LiteralPath $dir)) { return @{ ok = $false; message = 'A pasta bin\shader-replace não existe.' } }
        $dst = Join-Path $BackupRoot ("shader-replace-" + (Get-Date).ToString('yyyyMMdd-HHmmss'))
        [void](New-Item -ItemType Directory -Force -Path $BackupRoot)
        Move-Item -LiteralPath $dir -Destination $dst
        return @{ ok = $true; message = "Pasta movida para $dst. Na próxima partida o jogo usa os shaders nativos." }
    }
    if (Test-Path -LiteralPath $dir) { return @{ ok = $false; message = 'A pasta bin\shader-replace já existe.' } }
    $src = @(Get-ChildItem -LiteralPath $BackupRoot -Directory -Filter 'shader-replace-*' -ErrorAction SilentlyContinue | Sort-Object Name -Descending) | Select-Object -First 1
    if (-not $src) { return @{ ok = $false; message = 'Nenhuma cópia da pasta em optimization\backups.' } }
    Move-Item -LiteralPath $src.FullName -Destination $dir
    @{ ok = $true; message = "Pasta trazida de volta de $($src.Name)." }
}
function Get-ShaderReplaceBackups { @(Get-ChildItem -LiteralPath $BackupRoot -Directory -Filter 'shader-replace-*' -ErrorAction SilentlyContinue | Sort-Object Name -Descending | ForEach-Object { $_.Name }) }

# Saves: listar as cópias de segurança e restaurar uma (com uma cópia nova dos saves atuais antes).
# Cópias feitas pelo launcher têm os saves na raiz; a cópia manual de 09/12 tem oficial\saves e acontese\saves.
function Get-SaveBackupRoot([string]$dir) {
    foreach ($s in @('oficial\saves', 'saves')) { $p = Join-Path $dir $s; if (Test-Path -LiteralPath $p) { return $p } }
    $dir
}
function Get-SaveBackups {
    @(Get-ChildItem -LiteralPath $BackupRoot -Directory -Filter 'saves-*' -ErrorAction SilentlyContinue | Sort-Object Name -Descending | ForEach-Object {
        $root = Get-SaveBackupRoot $_.FullName
        $files = @(Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue)
        $newest = @($files | Sort-Object LastWriteTime -Descending) | Select-Object -First 1
        [ordered]@{ name = $_.Name; made = $_.CreationTime.ToString('dd/MM/yyyy HH:mm'); count = $files.Count; newest = $(if ($newest) { $newest.LastWriteTime.ToString('dd/MM/yyyy HH:mm') } else { '' }); restorable = ($_.Name -match '^saves-\d{8}-\d{6}$' -and $files.Count -gt 0) }
    })
}
function Restore-Saves([string]$name) {
    if (Test-GameRunning) { return @{ ok = $false; message = 'Feche o jogo antes de restaurar saves.' } }
    if ($name -notmatch '^saves-\d{8}-\d{6}$') { return @{ ok = $false; message = 'Cópia inválida.' } }
    $src = Join-Path $BackupRoot $name
    if (-not (Test-Path -LiteralPath $src)) { return @{ ok = $false; message = 'Cópia não encontrada.' } }
    $src = Get-SaveBackupRoot $src
    $dst = Join-Path $Root 'data\7952987A\saves'
    $b = Backup-Saves
    if (-not $b.ok -and (Test-Path -LiteralPath $dst)) { return $b }
    $keep = Join-Path $BackupRoot ("saves-substituidos-" + (Get-Date).ToString('yyyyMMdd-HHmmss'))
    if (Test-Path -LiteralPath $dst) { Move-Item -LiteralPath $dst -Destination $keep }
    Copy-Item -LiteralPath $src -Destination $dst -Recurse
    @{ ok = $true; message = "Saves restaurados de $name. Os que estavam na pasta foram para $keep." }
}

# Relatório para suporte: logs e configuração num .zip, sem saves; o caminho do usuário vira %USERPROFILE%.
function New-SupportReport {
    $outDir = Join-Path $Root 'optimization\relatorios'
    [void](New-Item -ItemType Directory -Force -Path $outDir)
    $stamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
    $tmp = Join-Path $env:TEMP "larp-mb-report-$stamp"
    [void](New-Item -ItemType Directory -Force -Path $tmp)
    $esc = [char]27
    $files = @('BUILD.txt', 'options.ini', 'launcher.ini', 'env.ini', 'bindings.ini', 'data\7952987A\settings.ini', 'logs\launch.log', 'logs\system.log', 'logs\session.json') +
        @(Get-ChildItem -LiteralPath (Join-Path $Root 'logs') -Filter 'play*.log*' -File -ErrorAction SilentlyContinue | ForEach-Object { "logs\$($_.Name)" })
    foreach ($f in $files) {
        $p = Join-Path $Root $f
        if (-not (Test-Path -LiteralPath $p)) { continue }
        $t = Join-Path $tmp $f; [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $t))
        $fs = [IO.File]::Open($p, 'Open', 'Read', 'ReadWrite, Delete')
        try { $sr = New-Object IO.StreamReader($fs, [Text.Encoding]::UTF8); $text = $sr.ReadToEnd() } finally { $fs.Close() }
        $text = ($text -replace "$esc\[[0-9;]*m", '').Replace($env:USERPROFILE, '%USERPROFILE%').Replace($env:USERNAME, '%USERNAME%')
        [IO.File]::WriteAllText($t, $text, (New-Object System.Text.UTF8Encoding($false)))
    }
    $sys = New-Object System.Text.StringBuilder
    [void]$sys.AppendLine("Launcher v$LauncherVersion · More Better $(Get-InstalledVersion) · $(Get-Date -Format 'dd/MM/yyyy HH:mm')")
    foreach ($c in (Get-PcChecks)) { [void]$sys.AppendLine("[$($c.group)] $($c.name): $($c.value)".Replace($env:USERPROFILE, '%USERPROFILE%')) }
    $cr = Get-Crashes
    [void]$sys.AppendLine("`nQuedas do Windows (30 dias): $($cr.total), com o jogo aberto: $($cr.withGame)")
    foreach ($c in $cr.crashes) { [void]$sys.AppendLine("  $($c.time) $($c.code) $($c.name) arg1=$($c.arg1) jogo=$($c.game) mfg=$($c.mfg)") }
    [void]$sys.AppendLine("`nHistórico de partidas:")
    foreach ($h in @(Get-History | Select-Object -First 20)) { [void]$sys.AppendLine("  $($h.start) $($h.minutes) min · média $($h.avg) fps · 5% piores $($h.low) · $(($h.settings.PSObject.Properties | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ' ')") }
    [IO.File]::WriteAllText((Join-Path $tmp 'sistema.txt'), $sys.ToString(), (New-Object System.Text.UTF8Encoding($false)))
    $zip = Join-Path $outDir "relatorio-$stamp.zip"
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::CreateFromDirectory($tmp, $zip)
    Remove-Item -LiteralPath $tmp -Recurse -Force
    @{ ok = $true; path = $zip; message = "Relatório salvo em $zip. Não tem saves; o seu nome de usuário foi trocado por %USERNAME%." }
}

# Atalho na área de trabalho para o launcher.
function New-DesktopShortcut {
    $exe = Join-Path $Root 'LARP-MoreBetter-Launcher.exe'
    if (-not (Test-Path -LiteralPath $exe)) { return @{ ok = $false; message = 'LARP-MoreBetter-Launcher.exe não encontrado.' } }
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'LARP More Better.lnk'
    $sh = New-Object -ComObject WScript.Shell
    $s = $sh.CreateShortcut($lnk); $s.TargetPath = $exe; $s.WorkingDirectory = $Root; $s.IconLocation = "$exe,0"; $s.Description = 'LARP More Better Launcher'; $s.Save()
    @{ ok = $true; message = "Atalho criado: $lnk" }
}

function Invoke-ApiExtra([string]$path, $body) {
    switch ($path) {
        '/api/sync' { if (-not (Test-GameRunning)) { Restore-AfterTest }; return (Get-SyncState) }
        '/api/history' { return @{ items = @(Get-History) } }
        '/api/history/note' { return (Set-HistoryNote ([string]$body.id) ([string]$body.note)) }
        '/api/crashes' { return (Get-Crashes) }
        '/api/after-start' {
            # O jogo já leu o env.ini: o teste de estabilidade vale só para esta partida.
            if ($script:Cfg.stabilityTest) {
                $script:Cfg | Add-Member -NotePropertyName stabilityTest -NotePropertyValue $false -Force
                $script:Cfg | Add-Member -NotePropertyName lastTest -NotePropertyValue ((Get-Date).ToString('dd/MM/yyyy HH:mm')) -Force
                Save-LauncherConfig $script:Cfg
                Set-EnvIniBlock (Get-LookEnv)
            }
            return @{ ok = $true }
        }
        '/api/on-play' {
            if (@('close', 'minimize', 'keep') -contains [string]$body.mode) { $script:Cfg | Add-Member -NotePropertyName onPlay -NotePropertyValue ([string]$body.mode) -Force; Save-LauncherConfig $script:Cfg }
            return @{ ok = $true }
        }
        '/api/stability-test' {
            if (Test-GameRunning) { return @{ ok = $false; message = 'O jogo já está aberto.' } }
            Start-Game -Test
            return @{ ok = $true }
        }
        '/api/shader-replace' { $r = Move-ShaderReplace ([bool]$body.restore); $r['backups'] = @(Get-ShaderReplaceBackups); return $r }
        '/api/save-backups' { return @{ items = @(Get-SaveBackups) } }
        '/api/saves/restore' { return (Restore-Saves ([string]$body.name)) }
        '/api/report' { return (New-SupportReport) }
        '/api/shortcut' { return (New-DesktopShortcut) }
        '/api/look' {
            if ($Themes -contains [string]$body.theme) { $script:Cfg | Add-Member -NotePropertyName uiTheme -NotePropertyValue ([string]$body.theme) -Force }
            if ($null -ne $body.panelColor) { $script:Cfg | Add-Member -NotePropertyName panelColor -NotePropertyValue $(if ($PanelColors -contains [string]$body.panelColor) { [string]$body.panelColor } else { 'game' }) -Force }
            if ($null -ne $body.panelCorner) { $script:Cfg | Add-Member -NotePropertyName panelCorner -NotePropertyValue $(if ($PanelCorners -contains [string]$body.panelCorner) { [string]$body.panelCorner } else { 'game' }) -Force }
            Save-LauncherConfig $script:Cfg
            return @{ ok = $true }
        }
        '/api/save-editors' {
            $apps = @(
                @{ id = 'garage'; name = 'Save Garage'; exe = (Join-Path $env:LOCALAPPDATA 'Programs\Save Garage\Save Garage.exe') },
                @{ id = 'savelab'; name = 'GTA VI Save Lab'; exe = (Join-Path $env:LOCALAPPDATA 'Programs\GTA VI Save Lab\GTA VI Save Lab.exe') }
            )
            return @{ apps = @($apps | ForEach-Object { [ordered]@{ id = $_.id; name = $_.name; installed = (Test-Path -LiteralPath $_.exe) } }) }
        }
        '/api/save-editor/open' {
            if (Test-GameRunning) { return @{ ok = $false; message = 'Feche o jogo antes de editar o save: o jogo regrava o save ao sair.' } }
            $exe = switch ([string]$body.id) { 'garage' { Join-Path $env:LOCALAPPDATA 'Programs\Save Garage\Save Garage.exe' } 'savelab' { Join-Path $env:LOCALAPPDATA 'Programs\GTA VI Save Lab\GTA VI Save Lab.exe' } default { '' } }
            if (-not $exe -or -not (Test-Path -LiteralPath $exe)) { return @{ ok = $false; message = 'Editor não encontrado.' } }
            $b = Backup-Saves
            if (-not $b.ok) { return $b }
            Start-Process -FilePath $exe
            Start-Process explorer.exe -ArgumentList "`"$(Join-Path $Root 'data\7952987A\saves')`""
            return @{ ok = $true; message = "$($b.message)`n`nO editor abriu, junto com a pasta dos saves. Abra o save por lá. Se algo der errado, a cópia acima restaura tudo." }
        }
        '/api/mod/toggle' { return (Set-ModEnabled ([string]$body.name) ([bool]$body.on)) }
        '/api/mod/install' { return (Install-ModFiles) }
        '/api/kerosene' { return (Get-KeroseneState) }
        '/api/play-kerosene' {
            $k = Get-KeroseneState
            if ($k.present -and $k.on -ne [bool]$body.on) { $r = Set-ModEnabled 'Kerosene.asi' ([bool]$body.on); if (-not $r.ok) { return $r } }
            if (Test-GameRunning) { return @{ ok = $false; message = 'O jogo já está aberto.' } }
            Start-Game
            return @{ ok = $true; kerosene = (Get-KeroseneState) }
        }
        '/api/perf' { return (Get-LivePerf) }
        '/api/runtimes' { return @{ groups = @(Get-Runtimes ([bool]$body.verify)); sums = (Test-Path -LiteralPath (Join-Path $Root 'SHA256SUMS.txt')); version = (Get-InstalledVersion); shaderReplace = @(Get-ChildItem -LiteralPath (Join-Path $Bin 'shader-replace') -Filter *.dxil -File -ErrorAction SilentlyContinue).Count; shaderReplaceMode = [string]$script:Current['opt:shader_replace']; shaderBackups = @(Get-ShaderReplaceBackups); root = $Root } }
        '/api/runtimes/repair' { return (Repair-RuntimeFile ([string]$body.path)) }
        '/api/update/check' { return (Get-UpdateInfo) }
        '/api/launcher-update/check' { return (Get-LauncherUpdate) }
        '/api/update/install' { return (Start-UpdateInstall $body.release) }
        '/api/update/progress' { return (Get-UpdateProgress) }
        '/api/update/config' {
            foreach ($k in @('autoCheck', 'autoInstall')) { if ($null -ne $body.$k) { $script:Cfg | Add-Member -NotePropertyName $k -NotePropertyValue ([bool]$body.$k) -Force } }
            if ($body.channel -in @('stable', 'experimental')) { $script:Cfg | Add-Member -NotePropertyName updateChannel -NotePropertyValue ([string]$body.channel) -Force }
            Save-LauncherConfig $script:Cfg
            return @{ ok = $true }
        }
        '/api/bindings' { return @{ rows = (Get-Bindings); path = $BindingsIni } }
        '/api/bindings/save' { return (Save-Bindings $body.changes) }
        '/api/saves' { return @{ dirs = @(Get-Saves) } }
        '/api/saves/backup' { return (Backup-Saves) }
        '/api/open-url' {
            $u = [string]$body.url
            if ($u -match '^https://(github\.com|git\.gtahub\.st)/') { Start-Process $u }
            return @{ ok = $true }
        }
        '/api/open-path' {
            $p = [string]$body.path
            $full = [IO.Path]::GetFullPath($p)
            if ((Test-Path -LiteralPath $full) -and ($full.StartsWith($Root, 'OrdinalIgnoreCase') -or $full.StartsWith($env:APPDATA, 'OrdinalIgnoreCase'))) { Start-Process explorer.exe -ArgumentList "`"$full`"" }
            return @{ ok = $true }
        }
    }
    $null
}

# Desempenho ao vivo: lê o logs\play.log.err que o próprio More Better escreve (as mesmas medidas do painel F9),
# sem tocar no processo do jogo. Leitura incremental: só os bytes novos a cada consulta.
$script:Perf = @{ file = ''; offset = 0L; stamp = 0L; rows = (New-Object System.Collections.Generic.List[object]); fg = ''; tail = '' }
function Update-PerfRows {
    $f = Join-Path $Root 'logs\play.log.err'
    if (-not (Test-Path -LiteralPath $f)) { return }
    $it = Get-Item -LiteralPath $f
    if ($script:Perf.file -ne $f -or $it.Length -lt $script:Perf.offset -or $it.CreationTimeUtc.Ticks -ne $script:Perf.stamp) {
        $script:Perf.file = $f; $script:Perf.offset = 0L; $script:Perf.stamp = $it.CreationTimeUtc.Ticks; $script:Perf.rows.Clear(); $script:Perf.tail = ''
    }
    if ($it.Length -eq $script:Perf.offset) { return }
    $fs = [IO.File]::Open($f, 'Open', 'Read', 'ReadWrite, Delete')
    try {
        [void]$fs.Seek($script:Perf.offset, 'Begin')
        $len = [int][Math]::Min(16MB, $it.Length - $script:Perf.offset)
        $buf = New-Object byte[] $len
        $n = $fs.Read($buf, 0, $len)
        $script:Perf.offset += $n
        $text = $script:Perf.tail + [Text.Encoding]::UTF8.GetString($buf, 0, $n)
    } finally { $fs.Close() }
    $cut = $text.LastIndexOf("`n")
    if ($cut -lt 0) { $script:Perf.tail = $text; return }
    $script:Perf.tail = $text.Substring($cut + 1)
    $esc = [char]27
    foreach ($l in $text.Substring(0, $cut).Split("`n")) {
        if ($l.IndexOf(' fps, ') -lt 0) { continue }
        $c = $l -replace "$esc\[[0-9;]*m", ''
        if ($c -match '^(\S+)\s.*larp_gpu::host:\s*([\d.]+) fps, ([\d.]+) ms/frame.*?, (\d+) draws/frame') {
            $script:Perf.rows.Add([pscustomobject]@{ t = $Matches[1]; fps = [double]$Matches[2]; ms = [double]$Matches[3]; draws = [int]$Matches[4] })
        }
    }
}
function Get-LivePerf {
    Update-PerfRows
    $rows = $script:Perf.rows
    $running = Test-GameRunning
    $fg = ''
    $pl = Join-Path $Root 'logs\play.log'
    if (Test-Path -LiteralPath $pl) {
        $m = Select-String -LiteralPath $pl -Pattern 'frame generation by (\S+) at the start, (\d+) generated to each frame \((\d+)x\)' | Select-Object -Last 1
        if ($m) { $fg = "$($m.Matches[0].Groups[1].Value) $($m.Matches[0].Groups[3].Value)x" }
    }
    $play = @($rows | Where-Object { $_.draws -ge 500 })
    $buckets = foreach ($b in @(@(500, 3000, 'Leve'), @(3000, 5000, 'Média'), @(5000, 7000, 'Pesada'), @(7000, [int]::MaxValue, 'Muito pesada'))) {
        $x = @($play | Where-Object { $_.draws -ge $b[0] -and $_.draws -lt $b[1] })
        [ordered]@{ name = $b[2]; range = $(if ($b[1] -eq [int]::MaxValue) { "acima de $($b[0])" } else { "$($b[0])–$($b[1])" }); count = $x.Count; fps = $(if ($x.Count) { [Math]::Round(($x | Measure-Object fps -Average).Average, 1) } else { $null }) }
    }
    $last = $(if ($rows.Count) { $rows[$rows.Count - 1] } else { $null })
    $first = $(if ($rows.Count) { $rows[0] } else { $null })
    [ordered]@{
        running = $running; samples = @($rows | Select-Object -Last 90 | ForEach-Object { [ordered]@{ fps = $_.fps; ms = $_.ms; draws = $_.draws } })
        latest = $last; fg = $fg; total = $rows.Count; playCount = $play.Count
        avg = $(if ($play.Count) { [Math]::Round(($play | Measure-Object fps -Average).Average, 1) } else { $null })
        low = $(if ($play.Count) { [Math]::Round(($play | Sort-Object fps | Select-Object -First ([Math]::Max(1, [int]($play.Count * 0.05))) | Measure-Object fps -Average).Average, 1) } else { $null })
        buckets = @($buckets)
        started = $(if ($first) { ([datetime]$first.t).ToLocalTime().ToString('dd/MM HH:mm') } else { '' })
        updated = $(if ($last) { ([datetime]$last.t).ToLocalTime().ToString('HH:mm:ss') } else { '' })
    }
}

# ---------------------------------------------------------------- auto-teste sem janela
if ($TestSet) {
    # Só para teste numa cópia da pasta: grava id=valor sem janela.
    foreach ($kv in ($TestSet -split ";")) { $i = $kv.IndexOf('='); $script:Pending[$kv.Substring(0, $i)] = $kv.Substring($i + 1) }
    Save-Pending
    return
}
if ($SelfTest) {
    $optN = @($script:Catalog | Where-Object Src -eq 'opt').Count
    $gameN = @($script:Catalog | Where-Object Src -eq 'game').Count
    "Opções do launcher (launch.ps1): $optN"
    "Opções do jogo (settings-template.ini): $gameN"
    "Console atual: $($script:Current['special:console'])"
    $byPage = @{}
    foreach ($o in $script:Catalog) { $p = Get-PageFor $o; if ($p) { $byPage[$p] = 1 + [int]$byPage[$p] } }
    foreach ($k in $Pages.Keys) { if ($byPage[$k]) { '  {0,-10} {1}' -f $k, $byPage[$k] } }
    $invalid = foreach ($o in $script:Catalog) {
        $id = "$($o.Src):$($o.Key)"; $v = $script:Current[$id]
        if (-not (Test-OptionValue $o $v)) { "$id = '$v'" }
    }
    "Valores atuais fora da lista aceita: $(@($invalid).Count)"
    $invalid | Select-Object -First 30
    foreach ($q in $QuickKeys) { if (-not $script:ById[$q]) { "FALTA no catálogo: $q" } }
    foreach ($f in Get-ChildItem (Join-Path $Bin 'presets\launcher') -Filter *.ini) {
        $ch = Get-BuiltinPresetChanges $f.FullName
        $badp = @($ch.Keys | Where-Object { $_ -ne 'special:console' -and (-not $script:ById[$_] -or -not (Test-OptionValue $script:ById[$_] $ch[$_])) })
        "Preset '$($f.BaseName)': $($ch.Count) chaves, inválidas: $($badp -join ', ')"
    }
    return
}


# ---------------------------------------------------------------- interface (página local no estilo do Vodka)
# A interface é ui\index.html + ui\app.js, com o CSS e a fonte do launcher do Vodka (GPL-3.0, ver ui\vodka\).
# Este script serve a página só em 127.0.0.1 (com um código aleatório) e a abre numa janela de app do Edge.
# Fechar a janela encerra o launcher.

function Get-PtLabel($o) { $n = $PtLabels["$($o.Src):$($o.Key)"]; if ($n) { $n } else { $o.Label } }

function Get-BootData {
    $script:Current = Get-CurrentValues
    $cat = foreach ($o in $script:Catalog) {
        $page = Get-PageFor $o
        if (-not $page) { continue }
        [ordered]@{
            id = "$($o.Src):$($o.Key)"; src = $o.Src; key = $o.Key; label = (Get-PtLabel $o); about = $o.About
            hint = $o.Hint; items = @($o.Items); open = [bool]$o.Open; def = $o.Default; page = $page; section = $o.Section
        }
    }
    $presets = foreach ($f in Get-ChildItem (Join-Path $Bin 'presets\launcher') -Filter *.ini) {
        [ordered]@{ name = $f.BaseName; desc = (([IO.File]::ReadAllLines($f.FullName) | Select-Object -First 1) -replace '^;\s*', '') }
    }
    $profiles = [ordered]@{}
    foreach ($p in @($script:Cfg.profiles.PSObject.Properties)) {
        $h = [ordered]@{}; foreach ($pp in $p.Value.PSObject.Properties) { $h[$pp.Name] = [string]$pp.Value }
        $profiles[$p.Name] = $h
    }
    $ver = ''
    try { $ver = ((Get-Content -LiteralPath (Join-Path $Root 'BUILD.txt') -TotalCount 2) -match '^version=') -replace 'version=', '' } catch { }
    $gpu = ''
    try { $g = Get-CimInstance Win32_VideoController | Where-Object { $_.Name -match 'NVIDIA|AMD|Radeon|Arc' } | Select-Object -First 1; if ($g) { $gpu = $g.Name } } catch { }
    [ordered]@{
        catalog = @($cat); current = $script:Current; quick = $QuickKeys; presets = @($presets); profiles = $profiles
        backups = @(Get-BackupNames); version = $ver; gpu = $gpu; addonIds = $AddonIds
        minimizeOnPlay = [bool]$script:Cfg.minimizeOnPlay; status = (Get-Status)
        look = [ordered]@{ theme = $(if ($Themes -contains [string]$script:Cfg.uiTheme) { [string]$script:Cfg.uiTheme } else { 'ember' }); panelColor = $(if ($script:Cfg.panelColor) { [string]$script:Cfg.panelColor } else { 'game' }); panelCorner = $(if ($script:Cfg.panelCorner) { [string]$script:Cfg.panelCorner } else { 'game' }) }
        launcherVersion = $LauncherVersion
        onPlay = $(if (@('close', 'minimize', 'keep') -contains [string]$script:Cfg.onPlay) { [string]$script:Cfg.onPlay } else { 'close' })
        updates = [ordered]@{ autoCheck = ($script:Cfg.autoCheck -ne $false); channel = $(if ($script:Cfg.updateChannel) { [string]$script:Cfg.updateChannel } else { 'stable' }); lastCheck = [string]$script:Cfg.lastUpdateCheck }
    }
}
function Get-BackupNames { @(Get-ChildItem -LiteralPath $BackupRoot -Directory -Filter 'launcher-mb-*' -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 20 | ForEach-Object Name) }
function Get-Status {
    $playLog = Join-Path $Root 'logs\play.log'
    [ordered]@{
        # Com o jogo aberto, nada de consulta WMI (pesa no processador); a checagem só serve para salvar.
        gameRunning = ($g = Test-GameRunning); origLauncherOpen = $(if ($g) { $false } else { Test-OriginalLauncherOpen })
        lastPlay = $(if (Test-Path -LiteralPath $playLog) { (Get-Item -LiteralPath $playLog).LastWriteTime.ToString('dd/MM HH:mm') } else { '' })
    }
}

function Get-PcChecks {
    $list = New-Object System.Collections.Generic.List[object]
    function Add-C($group, $name, $value, $state) { $list.Add([ordered]@{ group = $group; name = $name; value = [string]$value; state = $state }) }
    try { foreach ($g in @(Get-CimInstance Win32_VideoController)) { Add-C 'Hardware' 'Placa de vídeo' "$($g.Name) · driver $($g.DriverVersion)" 'info' } } catch { }
    try {
        $vram = 0
        Get-ChildItem 'HKLM:\SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}' -ErrorAction SilentlyContinue | ForEach-Object {
            $q = (Get-ItemProperty -LiteralPath $_.PSPath -Name 'HardwareInformation.qwMemorySize' -ErrorAction SilentlyContinue).'HardwareInformation.qwMemorySize'
            if ($q -and [int64]$q -gt $vram) { $vram = [int64]$q }
        }
        if ($vram) { Add-C 'Hardware' 'Memória de vídeo' ('{0:N1} GB' -f ($vram / 1GB)) 'info' }
    } catch { }
    try {
        $os = Get-CimInstance Win32_OperatingSystem
        $tot = $os.TotalVisibleMemorySize / 1MB; $free = $os.FreePhysicalMemory / 1MB
        Add-C 'Hardware' 'Memória RAM' ('{0:N1} GB no total · {1:N1} GB livres agora' -f $tot, $free) $(if ($free -lt 2) { 'warn' } else { 'ok' })
    } catch { }
    try {
        $pf = @(Get-CimInstance Win32_PageFileUsage)
        Add-C 'Windows' 'Arquivo de paginação' $(if ($pf.Count) { ($pf | ForEach-Object { "$($_.Name) ($($_.AllocatedBaseSize) MB)" }) -join ', ' } else { 'nenhum' }) $(if ($pf.Count) { 'ok' } else { 'danger' })
    } catch { }
    try {
        $hags = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name HwSchMode -ErrorAction SilentlyContinue).HwSchMode
        Add-C 'Windows' 'Agendamento de GPU por hardware' $(if ($hags -eq 2) { 'Ligado' } else { 'Desligado' }) $(if ($hags -eq 2) { 'ok' } else { 'warn' })
    } catch { }
    try {
        $drive = (Get-Item -LiteralPath $Root).PSDrive
        Add-C 'Windows' "Espaço livre em $($drive.Name):" ('{0:N1} GB' -f ($drive.Free / 1GB)) $(if ($drive.Free -lt 30GB) { 'warn' } else { 'ok' })
    } catch { }
    foreach ($f in @('bin\larp.exe', 'bin\launch.ps1', 'bin\mfg\MFGUnlocker.dll', 'bin\RTXMFG-Universal.json', 'bin\settings-template.ini', 'options.ini', 'launcher.ini', 'bindings.ini', 'data\7952987A\settings.ini')) {
        $ok = Test-Path -LiteralPath (Join-Path $Root $f)
        Add-C 'Arquivos do More Better' $f $(if ($ok) { 'Encontrado' } else { 'Faltando' }) $(if ($ok) { 'ok' } else { 'danger' })
    }
    $gd = Join-Path $Root 'game-dir.txt'
    if (Test-Path -LiteralPath $gd) {
        $p = (Get-Content -LiteralPath $gd -TotalCount 1).Trim()
        Add-C 'Arquivos do More Better' 'Pasta do jogo (game-dir.txt)' $p $(if ($p -and (Test-Path -LiteralPath $p)) { 'ok' } else { 'danger' })
    }
    $s = Get-Status
    Add-C 'Agora' 'Jogo aberto' $(if ($s.gameRunning) { 'Sim' } else { 'Não' }) 'info'
    Add-C 'Agora' 'Launcher original (launcher.cmd) aberto' $(if ($s.origLauncherOpen) { 'Sim, feche antes de salvar aqui' } else { 'Não' }) $(if ($s.origLauncherOpen) { 'warn' } else { 'ok' })
    , $list
}
function Get-ModLists {
    foreach ($d in @('mods', 'plugins', 'scripts')) {
        $p = Join-Path $Root $d
        $items = foreach ($i in @(Get-ChildItem -LiteralPath $p -ErrorAction SilentlyContinue | Select-Object -First 80)) {
            [ordered]@{ name = $i.Name; dir = [bool]$i.PSIsContainer; size = $(if ($i.PSIsContainer) { '' } else { '{0:N0} KB' -f ($i.Length / 1KB) }); date = $i.LastWriteTime.ToString('dd/MM/yyyy HH:mm') }
        }
        [ordered]@{ folder = $d; exists = (Test-Path -LiteralPath $p); items = @($items) }
    }
}
# Mods: ligar/desligar um .asi/.dll pelo nome (renomeia para .off, reversível) e instalar arquivos escolhidos.
function Get-ModRoot { Join-Path $Root 'mods' }
function Set-ModEnabled([string]$name, [bool]$on) {
    if (Test-GameRunning) { return @{ ok = $false; message = 'Feche o jogo antes.' } }
    $n = [IO.Path]::GetFileName($name)
    $base = $n -replace '\.off$', ''
    if ($base -notmatch '\.(asi|dll)$') { return @{ ok = $false; message = 'Só arquivos .asi e .dll podem ser ligados e desligados.' } }
    $onPath = Join-Path (Get-ModRoot) $base; $offPath = "$onPath.off"
    if ($on -and (Test-Path -LiteralPath $offPath)) { Rename-Item -LiteralPath $offPath -NewName $base }
    elseif (-not $on -and (Test-Path -LiteralPath $onPath)) { Rename-Item -LiteralPath $onPath -NewName "$base.off" }
    @{ ok = $true; message = "$base $(if ($on) { 'ligado' } else { 'desligado (renomeado para .off)' })." }
}
function Install-ModFiles {
    if (Test-GameRunning) { return @{ ok = $false; message = 'Feche o jogo antes de instalar mods.' } }
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Title = 'Escolha o mod (.asi, .dll, .ini, .rpf, .ytd, .zip…)'; $dlg.Multiselect = $true
    $dlg.Filter = 'Mods|*.asi;*.dll;*.ini;*.rpf;*.ytd;*.ydr;*.yft;*.meta;*.xml;*.zip|Todos os arquivos|*.*'
    $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true; ShowInTaskbar = $false; WindowState = 'Minimized' }
    $owner.Show(); $r = $dlg.ShowDialog($owner); $owner.Close()
    if ($r -ne 'OK') { return @{ ok = $true; message = '' } }
    $dst = Get-ModRoot
    $bak = Join-Path $BackupRoot ("launcher-mb-mods-" + (Get-Date).ToString('yyyyMMdd-HHmmss'))
    $done = @()
    foreach ($f in $dlg.FileNames) {
        if ($f -match '\.zip$') {
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            $z = [IO.Compression.ZipFile]::OpenRead($f)
            try {
                foreach ($e in $z.Entries) {
                    if (-not $e.Name -or $e.FullName -match '\.\.') { continue }
                    $t = Join-Path $dst ($e.FullName -replace '/', '\')
                    if (Test-Path -LiteralPath $t) { $b = Join-Path $bak ($e.FullName -replace '/', '\'); New-Item -ItemType Directory -Force -Path (Split-Path -Parent $b) | Out-Null; Copy-Item -LiteralPath $t -Destination $b -Force }
                    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $t) | Out-Null
                    [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $t, $true); $done += $e.FullName
                }
            } finally { $z.Dispose() }
        } else {
            $t = Join-Path $dst ([IO.Path]::GetFileName($f))
            if (Test-Path -LiteralPath $t) { New-Item -ItemType Directory -Force -Path $bak | Out-Null; Copy-Item -LiteralPath $t -Destination $bak -Force }
            Copy-Item -LiteralPath $f -Destination $t -Force; $done += [IO.Path]::GetFileName($f)
        }
    }
    $msg = "Instalado em mods\: $($done -join ', ')."
    if (Test-Path -LiteralPath $bak) { $msg += " Arquivos substituídos foram guardados em $bak." }
    @{ ok = $true; message = $msg }
}
function Get-KeroseneState {
    $m = Get-ModRoot
    [ordered]@{ present = ((Test-Path -LiteralPath (Join-Path $m 'Kerosene.asi')) -or (Test-Path -LiteralPath (Join-Path $m 'Kerosene.asi.off'))); on = (Test-Path -LiteralPath (Join-Path $m 'Kerosene.asi')) }
}

function Get-LogText([string]$name) {
    if ($name -notmatch '^[A-Za-z0-9._-]+\.log(\.err)?(\.prev)?$') { return '' }
    $f = Join-Path (Join-Path $Root 'logs') $name
    if (-not (Test-Path -LiteralPath $f)) { return '' }
    $fs = [IO.File]::Open($f, 'Open', 'Read', 'ReadWrite')
    try { $len = $fs.Length; $take = [int][Math]::Min($len, 400KB); [void]$fs.Seek($len - $take, 'Begin'); $buf = New-Object byte[] $take; [void]$fs.Read($buf, 0, $take) } finally { $fs.Dispose() }
    $txt = [Text.Encoding]::UTF8.GetString($buf) -replace "$([char]27)\[[0-9;]*m", ''
    (($txt -split "`r?`n") | Select-Object -Last 4000) -join "`n"
}

function Invoke-Api([string]$path, $body, $query) {
    switch ($path) {
        '/api/boot' { return (Get-BootData) }
        '/api/status' { return (Get-Status) }
        '/api/check' {
            $o = $script:ById[[string]$body.id]
            if ([string]$body.id -eq 'special:console') { return @{ ok = ([string]$body.value -in @('s', 'x')) } }
            return @{ ok = [bool]($o -and (Test-OptionValue $o ([string]$body.value))) }
        }
        '/api/save' {
            $script:Current = Get-CurrentValues
            $script:Pending.Clear()
            foreach ($p in $body.changes.PSObject.Properties) { $script:Pending[$p.Name] = [string]$p.Value }
            try { $msg = Save-Pending; return @{ ok = $true; message = $msg; current = $script:Current; backups = @(Get-BackupNames) } }
            catch { $script:Pending.Clear(); return @{ ok = $false; message = $_.Exception.Message } }
        }
        '/api/play' {
            if (Test-GameRunning) { return @{ ok = $false; message = 'O jogo já está aberto.' } }
            Start-Game
            return @{ ok = $true }
        }
        '/api/preset' {
            $f = Join-Path $Bin ("presets\launcher\" + [IO.Path]::GetFileName([string]$body.name) + '.ini')
            if (-not (Test-Path -LiteralPath $f)) { return @{ ok = $false } }
            $ch = Get-BuiltinPresetChanges $f
            $out = [ordered]@{}; $skip = 0
            foreach ($k in $ch.Keys) {
                if ($k -eq 'special:console' -or ($script:ById[$k] -and (Test-OptionValue $script:ById[$k] $ch[$k]))) { $out[$k] = $ch[$k] } else { $skip++ }
            }
            return @{ ok = $true; changes = $out; skipped = $skip }
        }
        '/api/profile/save' {
            $n = ([string]$body.name).Trim()
            if (-not $n) { return @{ ok = $false } }
            $snap = [ordered]@{}; foreach ($p in $body.values.PSObject.Properties) { $snap[$p.Name] = [string]$p.Value }
            $script:Cfg.profiles | Add-Member -NotePropertyName $n -NotePropertyValue ([pscustomobject]$snap) -Force
            Save-LauncherConfig $script:Cfg
            return @{ ok = $true }
        }
        '/api/profile/delete' { $script:Cfg.profiles.PSObject.Properties.Remove([string]$body.name); Save-LauncherConfig $script:Cfg; return @{ ok = $true } }
        '/api/restore' {
            if (Test-GameRunning) { return @{ ok = $false; message = 'Feche o jogo antes.' } }
            if (Test-OriginalLauncherOpen) { return @{ ok = $false; message = 'Feche o launcher original (launcher.cmd) antes.' } }
            $name = [IO.Path]::GetFileName([string]$body.name)
            $dp = Join-Path $BackupRoot $name
            if ($name -notlike 'launcher-mb-*' -or -not (Test-Path -LiteralPath $dp)) { return @{ ok = $false; message = 'Backup não encontrado.' } }
            $nb = New-Backup 'antes-restaurar'
            foreach ($pair in @(@('options.ini', $OptionsIni), @('launcher.ini', $LauncherIni), @('settings.ini', $GameIni))) {
                $src = Join-Path $dp $pair[0]
                if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination $pair[1] -Force }
            }
            $script:Current = Get-CurrentValues
            return @{ ok = $true; message = "Restaurado. O estado anterior ficou em:`n$nb"; current = $script:Current; backups = @(Get-BackupNames) }
        }
        '/api/pc' { return @{ checks = (Get-PcChecks) } }
        '/api/mods' { return @{ folders = @(Get-ModLists) } }
        '/api/logs' { return @{ names = @(Get-ChildItem -LiteralPath (Join-Path $Root 'logs') -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '\.log(\.err)?(\.prev)?$' } | Sort-Object LastWriteTime -Descending | ForEach-Object Name) } }
        '/api/log' { return @{ text = (Get-LogText ([string]$body.name)) } }
        '/api/open' {
            $map = @{ logs = 'logs'; mods = 'mods'; plugins = 'plugins'; scripts = 'scripts'; backups = 'optimization\backups'; game = '' }
            $w = [string]$body.what
            if ($w -eq 'bindings') { Start-Process notepad.exe -ArgumentList "`"$(Join-Path $Root 'bindings.ini')`""; return @{ ok = $true } }
            if ($map.ContainsKey($w)) { $p = Join-Path $Root $map[$w]; if (Test-Path -LiteralPath $p) { Start-Process explorer.exe -ArgumentList "`"$p`"" } }
            return @{ ok = $true }
        }
        '/api/config' {
            if ($null -ne $body.minimizeOnPlay) { $script:Cfg.minimizeOnPlay = [bool]$body.minimizeOnPlay }
            Save-LauncherConfig $script:Cfg
            return @{ ok = $true }
        }
        '/api/quit' { $script:Quit = $true; return @{ ok = $true } }
    }
    Invoke-ApiExtra $path $body
}

$Mime = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript; charset=utf-8'; '.css' = 'text/css; charset=utf-8'; '.woff2' = 'font/woff2'; '.svg' = 'image/svg+xml'; '.png' = 'image/png'; '.txt' = 'text/plain; charset=utf-8' }
$UiDir = Join-Path $Here 'ui'
$Token = [Guid]::NewGuid().ToString('N')

function Send-Response($ctx, [int]$code, [string]$type, [byte[]]$bytes) {
    $r = $ctx.Response
    $r.StatusCode = $code; $r.ContentType = $type
    $r.Headers['Cache-Control'] = 'no-store'
    $r.ContentLength64 = $bytes.Length
    $r.OutputStream.Write($bytes, 0, $bytes.Length)
    $r.OutputStream.Close()
}
function Invoke-Request($ctx) {
    $req = $ctx.Request
    $path = $req.Url.AbsolutePath
    if ($path -like '/api/*') {
        if ($req.Headers['X-Token'] -ne $Token) { Send-Response $ctx 403 'text/plain' ([Text.Encoding]::UTF8.GetBytes('forbidden')); return }
        $body = $null
        if ($req.HasEntityBody) {
            $sr = New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8)
            $raw = $sr.ReadToEnd(); $sr.Close()
            if ($raw) { $body = $raw | ConvertFrom-Json }
        }
        if ($null -eq $body) { $body = [pscustomobject]@{} }
        try { $res = Invoke-Api $path $body $req.QueryString } catch { $res = @{ ok = $false; message = $_.Exception.Message } }
        if ($null -eq $res) { Send-Response $ctx 404 'text/plain' ([Text.Encoding]::UTF8.GetBytes('not found')); return }
        $json = ConvertTo-Json -InputObject $res -Depth 8 -Compress
        Send-Response $ctx 200 'application/json; charset=utf-8' ([Text.Encoding]::UTF8.GetBytes($json))
        return
    }
    if ($path -eq '/') { $path = '/index.html' }
    $rel = $path.TrimStart('/') -replace '/', '\'
    $full = [IO.Path]::GetFullPath((Join-Path $UiDir $rel))
    if (-not $full.StartsWith($UiDir, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $full -PathType Leaf)) {
        Send-Response $ctx 404 'text/plain' ([Text.Encoding]::UTF8.GetBytes('not found')); return
    }
    $bytes = [IO.File]::ReadAllBytes($full)
    if ($rel -eq 'index.html') { $bytes = [Text.Encoding]::UTF8.GetBytes(([Text.Encoding]::UTF8.GetString($bytes) -replace '__TOKEN__', $Token)) }
    $type = $Mime[[IO.Path]::GetExtension($full).ToLowerInvariant()]; if (-not $type) { $type = 'application/octet-stream' }
    Send-Response $ctx 200 $type $bytes
}

# Porta livre em 127.0.0.1.
$tcp = New-Object System.Net.Sockets.TcpListener([Net.IPAddress]::Loopback, 0); $tcp.Start(); $Port = $tcp.LocalEndpoint.Port; $tcp.Stop()
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:$Port/")
$listener.Start()
try { Restore-AfterTest } catch { }
$Url = "http://127.0.0.1:$Port/"
$script:Quit = $false

$edge = $null
$hostProc = $null
if ($HostPid) {
    # Aberto pelo LARP-MoreBetter-Launcher.exe (janela WebView2, como a do VODKA): ele lê o endereço daqui.
    $NoWindow = $true
    try { $hostProc = Get-Process -Id $HostPid -ErrorAction Stop } catch { exit 1 }
    [Console]::Out.WriteLine("URL: $Url"); [Console]::Out.Flush()
    # WebView2 que ficou para trás de uma janela anterior (queda do PC, fechamento forçado): só os do perfil deste launcher,
    # criados antes desta janela. Uma consulta só, na abertura, e nunca com o jogo aberto.
    if (-not (Test-GameRunning)) {
        try {
            $wvDir = Join-Path $env:LOCALAPPDATA 'LARP-MoreBetter-Launcher\webview2'
            Get-CimInstance Win32_Process -Filter "Name='msedgewebview2.exe'" -ErrorAction Stop |
                Where-Object { $_.CommandLine -and $_.CommandLine.Contains($wvDir) -and $_.CreationDate -lt $hostProc.StartTime } |
                ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
        } catch { }
    }
} elseif ($NoWindow) {
    "URL: $Url"
} else {
    $edgeExe = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    $profileDir = Join-Path $env:LOCALAPPDATA 'LARP-MoreBetter-Launcher\edge-app'
    if ($edgeExe) {
        $edge = Start-Process -FilePath $edgeExe -PassThru -ArgumentList @("--app=$Url", "--user-data-dir=`"$profileDir`"", '--window-size=1220,800', '--no-first-run', '--no-default-browser-check', '--disable-features=Translate,IntensiveWakeUpThrottling', '--disable-background-timer-throttling', '--disable-renderer-backgrounding', '--disable-extensions', '--disable-sync', '--disable-component-extensions-with-background-pages')
    } else {
        Start-Process $Url
    }
}

try {
    $pendingCtx = $listener.BeginGetContext($null, $null)
    $idle = [Diagnostics.Stopwatch]::StartNew(); $seen = $false
    while (-not $script:Quit) {
        if ($pendingCtx.AsyncWaitHandle.WaitOne(500)) {
            $ctx = $listener.EndGetContext($pendingCtx)
            $pendingCtx = $listener.BeginGetContext($null, $null)
            try { Invoke-Request $ctx } catch { try { $ctx.Response.Abort() } catch { } }
            $idle.Restart(); $seen = $true
        }
        # Janela fechada: o Edge do launcher saiu e a página parou de chamar /api/status (a cada 3 s).
        if ($hostProc) { if ($hostProc.HasExited) { break } else { continue } }
        if ($seen -and $idle.Elapsed.TotalSeconds -gt 10 -and (-not $edge -or $edge.HasExited)) { break }
        if (-not $seen -and $idle.Elapsed.TotalSeconds -gt 90) { break }
        if ($NoWindow -and $idle.Elapsed.TotalMinutes -gt 10) { break }
    }
} finally {
    $listener.Stop(); $listener.Close()
}
