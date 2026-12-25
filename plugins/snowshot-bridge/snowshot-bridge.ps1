param(
    [switch]$ProbeOnly,
    [string]$OverrideDir = ''
)

$ErrorActionPreference = 'Stop'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[Console]::InputEncoding = $utf8NoBom
[Console]::OutputEncoding = $utf8NoBom

function Decode-Text([string]$escaped) {
    return [regex]::Unescape($escaped)
}

function Write-Result([hashtable]$payload) {
    $json = $payload | ConvertTo-Json -Compress -Depth 6
    [Console]::Out.WriteLine($json)
    [Console]::Out.Flush()
}

$Msg = @{
    probe_ok           = Decode-Text 'SnowShot MCP \u5df2\u5c31\u7eea'
    probe_not_running  = Decode-Text '\u5df2\u627e\u5230 SnowShot\uff0c\u4f46\u4e3b\u7a0b\u5e8f\u672a\u8fd0\u884c\u6216\u672a\u5f00\u542f MCP\uff08\u8bf7\u5728 SnowShot \u8bbe\u7f6e\u4e2d\u5f00\u542f MCP\uff09'
    not_found          = Decode-Text '\u672a\u627e\u5230 SnowShot\uff08snow-shot-mcp.exe\uff09\uff0c\u8bf7\u5148\u5b89\u88c5 SnowShot \u6216\u5728\u6269\u5c55\u8bbe\u7f6e\u4e2d\u586b\u5199\u5b89\u88c5\u76ee\u5f55'
    mcp_unavailable    = Decode-Text 'SnowShot \u672a\u8fd0\u884c\u6216\u672a\u5f00\u542f MCP\uff0c\u8bf7\u5148\u542f\u52a8 SnowShot \u5e76\u5728\u8bbe\u7f6e\u4e2d\u5f00\u542f MCP'
    empty_input        = Decode-Text '\u672a\u6536\u5230\u6709\u6548\u52a8\u4f5c\u8bf7\u6c42'
    unknown_action     = Decode-Text '\u4e0d\u652f\u6301\u7684 SnowShot \u52a8\u4f5c\uff1a'
    mcp_timeout        = Decode-Text 'SnowShot MCP \u54cd\u5e94\u8d85\u65f6\uff0c\u8bf7\u786e\u8ba4 SnowShot \u6b63\u5e38\u8fd0\u884c\u4e14\u5df2\u5f00\u542f MCP'
    region_ok          = Decode-Text '\u5df2\u5f00\u542f SnowShot \u533a\u57df\u667a\u80fd\u622a\u56fe'
    window_copy_ok     = Decode-Text '\u5df2\u622a\u53d6\u5f53\u524d\u7a97\u53e3\u5e76\u590d\u5236\u5230\u526a\u8d34\u677f'
    fullscreen_save_ok = Decode-Text '\u5df2\u4fdd\u5b58\u5168\u5c4f\u622a\u56fe\uff08\u683c\u5f0f\uff1a'
    scrolling_ok       = Decode-Text '\u5df2\u5f00\u542f SnowShot \u6eda\u52a8\u957f\u622a\u56fe\u4f1a\u8bdd'
    scrolling_hint     = Decode-Text '\u5df2\u5f00\u542f\u622a\u56fe\u4f1a\u8bdd\uff0c\u8bf7\u6846\u9009\u533a\u57df\u540e\u5728\u5de5\u5177\u680f\u70b9\u51fb\u300c\u6eda\u52a8\u622a\u56fe\u300d\u5f00\u59cb\u957f\u622a\u56fe'
    ocr_text_ok        = Decode-Text '\u5df2\u5b8c\u6210\u622a\u56fe\u6587\u5b57\u8bc6\u522b\uff08OCR\uff09'
    ocr_text_hint      = Decode-Text '\u5df2\u5f00\u542f\u622a\u56fe\u4f1a\u8bdd\uff0c\u8bf7\u5b8c\u6210\u9009\u533a\u540e\u4f7f\u7528 SnowShot OCR \u6587\u5b57\u8bc6\u522b'
    ocr_md_ok          = Decode-Text '\u5df2\u5b8c\u6210\u8868\u683c / Markdown \u8bc6\u522b'
    ocr_md_hint        = Decode-Text '\u5df2\u5f00\u542f\u622a\u56fe\u4f1a\u8bdd\uff0c\u8bf7\u5b8c\u6210\u9009\u533a\u540e\u4f7f\u7528 SnowShot \u8868\u683c / Markdown \u8bc6\u522b'
    translate_ok       = Decode-Text '\u5df2\u542f\u52a8 SnowShot \u622a\u56fe\u7ffb\u8bd1'
    translate_hint     = Decode-Text '\u5df2\u5f00\u542f\u622a\u56fe\u4f1a\u8bdd\uff0c\u8bf7\u5b8c\u6210\u9009\u533a\u540e\u5728\u5de5\u5177\u680f\u70b9\u51fb\u300c\u7ffb\u8bd1\u300d'
    pin_ok             = Decode-Text '\u5df2\u5c06\u526a\u8d34\u677f\u5185\u5bb9\u7f6e\u9876\u8d34\u56fe'
    history_ok         = Decode-Text '\u5df2\u6253\u5f00 SnowShot \u622a\u56fe\u5386\u53f2'
    failed_prefix      = Decode-Text 'SnowShot \u8c03\u7528\u5931\u8d25\uff1a'
    close_paren        = Decode-Text '\uff09'
}

function Resolve-McpInDir([string]$dir) {
    if ([string]::IsNullOrWhiteSpace($dir)) { return $null }
    $trimmed = $dir.Trim().Trim('"')
    if ([string]::IsNullOrWhiteSpace($trimmed)) { return $null }
    if (Test-Path -LiteralPath $trimmed -PathType Leaf) {
        if ([System.IO.Path]::GetFileName($trimmed).Equals('snow-shot-mcp.exe', [System.StringComparison]::OrdinalIgnoreCase)) {
            return $trimmed
        }
        $parent = Split-Path -Path $trimmed -Parent
        if ($parent) { $trimmed = $parent } else { return $null }
    }
    foreach ($rel in @('snow-shot-mcp.exe', 'bin\snow-shot-mcp.exe')) {
        $candidate = Join-Path $trimmed $rel
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            return $candidate
        }
    }
    return $null
}

function Find-SnowShotMcp([string]$configuredDir, [string]$override) {
    if (-not [string]::IsNullOrWhiteSpace($override)) {
        return Resolve-McpInDir $override
    }

    $candidates = New-Object System.Collections.Generic.List[string]
    if (-not [string]::IsNullOrWhiteSpace($configuredDir)) {
        $candidates.Add($configuredDir)
    }
    if (-not [string]::IsNullOrWhiteSpace($env:SNOWSHOT_DIR)) {
        $candidates.Add($env:SNOWSHOT_DIR)
    }

    $defaults = @(
        'D:\SnowShot\bin',
        'D:\SnowShot',
        (Join-Path $env:LOCALAPPDATA 'SnowShot\bin'),
        (Join-Path $env:LOCALAPPDATA 'SnowShot')
    )
    if ($env:ProgramFiles) {
        $defaults += (Join-Path $env:ProgramFiles 'SnowShot\bin')
        $defaults += (Join-Path $env:ProgramFiles 'SnowShot')
    }
    $pf86 = ${env:ProgramFiles(x86)}
    if ($pf86) {
        $defaults += (Join-Path $pf86 'SnowShot\bin')
        $defaults += (Join-Path $pf86 'SnowShot')
    }
    foreach ($d in $defaults) {
        if (-not [string]::IsNullOrWhiteSpace($d)) {
            $candidates.Add($d)
        }
    }

    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($dir in $candidates) {
        if (-not $seen.Add($dir)) { continue }
        $found = Resolve-McpInDir $dir
        if ($found) { return $found }
    }
    $candidates.Clear()

    $uninstallRoots = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($root in $uninstallRoots) {
        try {
            $entries = Get-ItemProperty -Path $root -ErrorAction SilentlyContinue |
                Where-Object { $_.DisplayName -and $_.DisplayName -match 'Snow\s*Shot' }
            foreach ($entry in $entries) {
                if (-not [string]::IsNullOrWhiteSpace($entry.InstallLocation)) {
                    $candidates.Add($entry.InstallLocation)
                }
                if (-not [string]::IsNullOrWhiteSpace($entry.DisplayIcon)) {
                    $iconPath = ($entry.DisplayIcon -split ',')[0].Trim().Trim('"')
                    $iconDir = Split-Path -Path $iconPath -Parent
                    if (-not [string]::IsNullOrWhiteSpace($iconDir)) {
                        $candidates.Add($iconDir)
                    }
                }
            }
        } catch {
            # Ignore inaccessible registry hives
        }
    }

    foreach ($dir in $candidates) {
        if (-not $seen.Add($dir)) { continue }
        $found = Resolve-McpInDir $dir
        if ($found) { return $found }
    }
    return $null
}

function Send-JsonRpcLine($proc, [string]$line) {
    $bytes = $utf8NoBom.GetBytes($line + "`n")
    $proc.StandardInput.BaseStream.Write($bytes, 0, $bytes.Length)
    $proc.StandardInput.BaseStream.Flush()
}

function Read-JsonRpcResponse($proc, [int]$expectedId, [int]$timeoutMs) {
    $deadline = [DateTime]::UtcNow.AddMilliseconds($timeoutMs)
    while ($true) {
        $remaining = [int]([Math]::Max(0, ($deadline - [DateTime]::UtcNow).TotalMilliseconds))
        if ($remaining -le 0) {
            throw 'TIMEOUT'
        }
        $readTask = $proc.StandardOutput.ReadLineAsync()
        if (-not $readTask.Wait($remaining)) {
            throw 'TIMEOUT'
        }
        $line = $readTask.Result
        if ($null -eq $line) {
            throw 'EOF'
        }
        $trimmed = $line.Trim()
        if ([string]::IsNullOrEmpty($trimmed)) { continue }
        try {
            $parsed = $trimmed | ConvertFrom-Json
        } catch {
            continue
        }
        if ($null -ne $parsed.id -and [int]$parsed.id -eq $expectedId) {
            return $parsed
        }
    }
}

function Get-StructuredContent($rpcResponse) {
    if ($null -eq $rpcResponse -or $null -eq $rpcResponse.result) { return $null }
    if ($null -ne $rpcResponse.result.structuredContent) {
        return $rpcResponse.result.structuredContent
    }
    if ($null -ne $rpcResponse.result.content) {
        foreach ($item in $rpcResponse.result.content) {
            if ($item.type -eq 'text' -and -not [string]::IsNullOrWhiteSpace($item.text)) {
                try {
                    return ($item.text | ConvertFrom-Json)
                } catch {
                    # Non-JSON text payload
                }
            }
        }
    }
    return $null
}

function Get-McpErrorInfo($rpcResponse) {
    if ($null -eq $rpcResponse) {
        return @{ code = 'empty'; message = $Msg.mcp_unavailable }
    }
    if ($null -ne $rpcResponse.error) {
        $code = if ($rpcResponse.error.code) { [string]$rpcResponse.error.code } else { 'rpc_error' }
        $message = if ($rpcResponse.error.message) { [string]$rpcResponse.error.message } else { $Msg.mcp_unavailable }
        return @{ code = $code; message = $message }
    }
    $sc = Get-StructuredContent $rpcResponse
    if ($null -ne $sc -and $null -ne $sc.error) {
        $code = if ($sc.error.code) { [string]$sc.error.code } else { 'tool_error' }
        $message = if ($sc.error.message) { [string]$sc.error.message } else { $Msg.mcp_unavailable }
        return @{ code = $code; message = $message }
    }
    if ($null -ne $rpcResponse.result -and $rpcResponse.result.isError -eq $true) {
        $text = ''
        if ($null -ne $rpcResponse.result.content) {
            $first = $rpcResponse.result.content | Where-Object { $_.type -eq 'text' } | Select-Object -First 1
            if ($first) { $text = [string]$first.text }
        }
        return @{ code = 'tool_error'; message = if ($text) { $text } else { $Msg.mcp_unavailable } }
    }
    return $null
}

function Format-FriendlyError($errInfo) {
    if ($null -eq $errInfo) { return $Msg.mcp_unavailable }
    $code = [string]$errInfo.code
    $message = [string]$errInfo.message
    if ($code -eq 'unavailable' -or $message -match 'not running|MCP is disabled|enable MCP') {
        return $Msg.mcp_unavailable
    }
    if ($message -eq 'TIMEOUT') {
        return $Msg.mcp_timeout
    }
    if ($message.Length -gt 200) {
        $message = $message.Substring(0, 200)
    }
    return ($Msg.failed_prefix + $message)
}

function Extract-SessionInfo($rpcResponse) {
    $sc = Get-StructuredContent $rpcResponse
    if ($null -eq $sc) { return $null }
    $sid = $null
    $rev = $null
    if ($sc.session_id) { $sid = [string]$sc.session_id }
    elseif ($sc.sessionId) { $sid = [string]$sc.sessionId }
    elseif ($sc.session -and $sc.session.session_id) { $sid = [string]$sc.session.session_id }
    elseif ($sc.session -and $sc.session.id) { $sid = [string]$sc.session.id }

    if ($null -ne $sc.revision) { $rev = [int64]$sc.revision }
    elseif ($null -ne $sc.expected_revision) { $rev = [int64]$sc.expected_revision }
    elseif ($sc.state -and $null -ne $sc.state.revision) { $rev = [int64]$sc.state.revision }
    elseif ($sc.session -and $null -ne $sc.session.revision) { $rev = [int64]$sc.session.revision }

    if (-not [string]::IsNullOrWhiteSpace($sid) -and $null -ne $rev) {
        return @{ session_id = $sid; revision = $rev }
    }
    return $null
}

function Start-SnowShotSession([string]$exePath, [bool]$launchIfStopped) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $exePath
    if ($launchIfStopped) {
        $psi.Arguments = '--launch-app'
    }
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = $utf8NoBom
    $psi.StandardErrorEncoding = $utf8NoBom
    $proc = [System.Diagnostics.Process]::Start($psi)
    return $proc
}

function Stop-SnowShotSession($proc) {
    if ($null -eq $proc) { return }
    try {
        if (-not $proc.HasExited) {
            try { $proc.StandardInput.Close() } catch {}
            $null = $proc.WaitForExit(250)
        }
        if (-not $proc.HasExited) {
            $proc.Kill()
            $null = $proc.WaitForExit(1000)
        }
    } catch {
        # Best-effort cleanup
    } finally {
        try { $proc.Dispose() } catch {}
    }
}

function Invoke-McpSession([string]$exePath, [bool]$launchIfStopped, [scriptblock]$callback) {
    $proc = $null
    try {
        $proc = Start-SnowShotSession -exePath $exePath -launchIfStopped $launchIfStopped
        $initReq = @{
            jsonrpc = '2.0'
            id      = 1
            method  = 'initialize'
            params  = @{
                protocolVersion = '2024-11-05'
                capabilities    = @{}
                clientInfo      = @{
                    name    = 'windowbridge-snowshot-bridge'
                    version = '1.0.0'
                }
            }
        } | ConvertTo-Json -Compress -Depth 6
        Send-JsonRpcLine $proc $initReq
        $null = Read-JsonRpcResponse -proc $proc -expectedId 1 -timeoutMs 6000
        Send-JsonRpcLine $proc '{"jsonrpc":"2.0","method":"notifications/initialized"}'

        $script:NextRpcId = 2
        $callTool = {
            param([string]$toolName, [hashtable]$arguments, [int]$timeoutMs = 10000)
            $id = $script:NextRpcId
            $script:NextRpcId = $id + 1
            $req = @{
                jsonrpc = '2.0'
                id      = $id
                method  = 'tools/call'
                params  = @{
                    name      = $toolName
                    arguments = $arguments
                }
            } | ConvertTo-Json -Compress -Depth 8
            Send-JsonRpcLine $proc $req
            return (Read-JsonRpcResponse -proc $proc -expectedId $id -timeoutMs $timeoutMs)
        }

        return (& $callback $callTool)
    } finally {
        Stop-SnowShotSession $proc
    }
}

# --- ProbeOnly mode (never launches SnowShot or capture overlays) ---
if ($ProbeOnly) {
    $exe = Find-SnowShotMcp -configuredDir '' -override $OverrideDir
    if (-not $exe) {
        Write-Result @{
            ok         = $false
            found      = $false
            reachable  = $false
            executable = ''
            toast      = $Msg.not_found
        }
        exit 0
    }
    try {
        $probeResp = Invoke-McpSession -exePath $exe -launchIfStopped $false -callback {
            param($call)
            return (& $call 'snow_shot_mcp_status' @{} 5000)
        }
        $sc = Get-StructuredContent $probeResp
        $reachable = $false
        if ($null -ne $sc -and $sc.reachable -eq $true) {
            $reachable = $true
        }
        Write-Result @{
            ok         = $true
            found      = $true
            reachable  = $reachable
            executable = $exe
            toast      = if ($reachable) { $Msg.probe_ok } else { $Msg.probe_not_running }
        }
        exit 0
    } catch {
        $reason = $_.Exception.Message
        Write-Result @{
            ok         = $false
            found      = $true
            reachable  = $false
            executable = $exe
            toast      = if ($reason -eq 'TIMEOUT') { $Msg.mcp_timeout } else { $Msg.probe_not_running }
        }
        exit 0
    }
}

# --- Normal extension action mode ---
$rawInput = ''
try {
    $rawInput = [Console]::In.ReadToEnd()
} catch {
    Write-Result @{ toast = $Msg.empty_input }
    exit 0
}

if ([string]::IsNullOrWhiteSpace($rawInput)) {
    Write-Result @{ toast = $Msg.empty_input }
    exit 0
}

$ctx = $null
try {
    $ctx = $rawInput | ConvertFrom-Json
} catch {
    Write-Result @{ toast = $Msg.empty_input }
    exit 0
}

$actionId = if ($ctx.action_id) { [string]$ctx.action_id } else { '' }
$settings = $ctx.settings
$configuredDir = ''
$saveFormat = 'png'
$launchIfStopped = $true

if ($null -ne $settings) {
    if ($null -ne $settings.snowshot_dir) {
        $configuredDir = [string]$settings.snowshot_dir
    }
    if ($null -ne $settings.save_format) {
        $fmt = ([string]$settings.save_format).Trim().ToLowerInvariant()
        if ($fmt -in @('png', 'jpeg', 'webp')) {
            $saveFormat = $fmt
        }
    }
    if ($null -ne $settings.launch_if_stopped) {
        $launchIfStopped = [bool]$settings.launch_if_stopped
    }
}

$exePath = Find-SnowShotMcp -configuredDir $configuredDir -override $OverrideDir
if (-not $exePath) {
    Write-Result @{ toast = $Msg.not_found }
    exit 0
}

try {
    $toast = Invoke-McpSession -exePath $exePath -launchIfStopped $launchIfStopped -callback {
        param($call)
        switch ($actionId) {
            'region_capture' {
                $r = & $call 'snow_shot_screenshot_begin' @{
                    target          = 'all_displays'
                    presentation    = 'visible'
                    smart_selection = $true
                }
                $err = Get-McpErrorInfo $r
                if ($err) { return (Format-FriendlyError $err) }
                return $Msg.region_ok
            }
            'window_capture_copy' {
                $r = & $call 'snow_shot_screenshot_direct_capture' @{
                    target = 'focused_window'
                    output = 'copy'
                }
                $err = Get-McpErrorInfo $r
                if ($err) { return (Format-FriendlyError $err) }
                return $Msg.window_copy_ok
            }
            'fullscreen_capture_save' {
                $r = & $call 'snow_shot_screenshot_direct_capture' @{
                    target         = 'current_monitor'
                    output         = 'save'
                    automatic_path = $true
                    format         = $saveFormat
                }
                $err = Get-McpErrorInfo $r
                if ($err) { return (Format-FriendlyError $err) }
                return ($Msg.fullscreen_save_ok + $saveFormat.ToUpperInvariant() + $Msg.close_paren)
            }
            'scrolling_capture' {
                $r = & $call 'snow_shot_screenshot_begin' @{
                    target          = 'all_displays'
                    presentation    = 'visible'
                    smart_selection = $true
                }
                $err = Get-McpErrorInfo $r
                if ($err) { return (Format-FriendlyError $err) }
                $sess = Extract-SessionInfo $r
                if ($sess) {
                    $r2 = & $call 'snow_shot_screenshot_scrolling' @{
                        session_id        = $sess.session_id
                        expected_revision = $sess.revision
                        action            = 'start'
                    }
                    $err2 = Get-McpErrorInfo $r2
                    if (-not $err2) { return $Msg.scrolling_ok }
                }
                return $Msg.scrolling_hint
            }
            'ocr_text' {
                $r = & $call 'snow_shot_screenshot_begin' @{
                    target          = 'focused_window'
                    presentation    = 'visible'
                    smart_selection = $true
                }
                $err = Get-McpErrorInfo $r
                if ($err) { return (Format-FriendlyError $err) }
                $sess = Extract-SessionInfo $r
                if ($sess) {
                    $r2 = & $call 'snow_shot_screenshot_recognize' @{
                        session_id        = $sess.session_id
                        expected_revision = $sess.revision
                        kind              = 'text'
                    }
                    $err2 = Get-McpErrorInfo $r2
                    if (-not $err2) { return $Msg.ocr_text_ok }
                }
                return $Msg.ocr_text_hint
            }
            'ocr_markdown' {
                $r = & $call 'snow_shot_screenshot_begin' @{
                    target          = 'focused_window'
                    presentation    = 'visible'
                    smart_selection = $true
                }
                $err = Get-McpErrorInfo $r
                if ($err) { return (Format-FriendlyError $err) }
                $sess = Extract-SessionInfo $r
                if ($sess) {
                    $r2 = & $call 'snow_shot_screenshot_recognize' @{
                        session_id        = $sess.session_id
                        expected_revision = $sess.revision
                        kind              = 'markdown'
                    }
                    $err2 = Get-McpErrorInfo $r2
                    if (-not $err2) { return $Msg.ocr_md_ok }
                }
                return $Msg.ocr_md_hint
            }
            'translate_screenshot' {
                $r = & $call 'snow_shot_screenshot_begin' @{
                    target          = 'focused_window'
                    presentation    = 'visible'
                    smart_selection = $true
                }
                $err = Get-McpErrorInfo $r
                if ($err) { return (Format-FriendlyError $err) }
                $sess = Extract-SessionInfo $r
                if ($sess) {
                    $r2 = & $call 'snow_shot_screenshot_translate' @{
                        session_id        = $sess.session_id
                        expected_revision = $sess.revision
                    }
                    $err2 = Get-McpErrorInfo $r2
                    if (-not $err2) { return $Msg.translate_ok }
                }
                return $Msg.translate_hint
            }
            'pin_clipboard' {
                $r = & $call 'snow_shot_pinned_create' @{
                    source = @{ kind = 'clipboard' }
                }
                $err = Get-McpErrorInfo $r
                if ($err) { return (Format-FriendlyError $err) }
                return $Msg.pin_ok
            }
            'open_history' {
                $r = & $call 'snow_shot_app_action' @{
                    action = 'show_history'
                }
                $err = Get-McpErrorInfo $r
                if ($err) { return (Format-FriendlyError $err) }
                return $Msg.history_ok
            }
            default {
                return ($Msg.unknown_action + $actionId)
            }
        }
    }
    Write-Result @{ toast = [string]$toast }
    exit 0
} catch {
    $reason = $_.Exception.Message
    if ($reason -eq 'TIMEOUT') {
        Write-Result @{ toast = $Msg.mcp_timeout }
    } else {
        Write-Result @{ toast = (Format-FriendlyError @{ code = 'exception'; message = $reason }) }
    }
    exit 0
}
