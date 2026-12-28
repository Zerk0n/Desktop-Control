param(
    [Parameter(Mandatory)][string]$PluginRoot,
    [ValidateRange(1,60)][int]$TimeoutSeconds=10,
    [ValidateRange(1,2147483647)][int]$ServerProcessId,
    [string[]]$ClientTools,
    [ValidateSet('not_checked','present','missing')][string]$Registration='not_checked',
    [ValidateSet('not_checked','orca_launch','authorization','ownership','desktop_session')][string]$ClientFailure='not_checked'
)
$ErrorActionPreference='Stop'
# Standalone portable diagnostic: never changes registration, policy or host settings.
$report=[ordered]@{ package='not_checked'; startup='not_checked'; discovery='not_checked'; initialization='not_checked'; catalog='not_checked'; invocation='not_checked'; version=$null; tools=0; codexSessionVisibility='not_observable_from_shell'; registration='not_checked'; failure=$null }
$process=$null
$report.registration=$Registration
$report.reportedClientFailure=$ClientFailure
$report.clientExposure='not_checked'
$report.liveExecutable='not_checked'
$report.windowsSession='not_checked'
try {
    $plugin=(Resolve-Path -LiteralPath $PluginRoot).Path
    $manifest=Get-Content -LiteralPath (Join-Path $plugin 'plugin.json') -Raw | ConvertFrom-Json
    if ($manifest.name -ne 'codex-desktop-control') { throw 'WRONG_PLUGIN' }
    $inventory=Get-Content -LiteralPath (Join-Path $plugin 'artifact-inventory.json') -Raw | ConvertFrom-Json
    $complete=Get-Content -LiteralPath (Join-Path $plugin 'artifact-complete.json') -Raw | ConvertFrom-Json
    if ($complete.inventorySha256 -ne (Get-FileHash (Join-Path $plugin 'artifact-inventory.json')).Hash -or $complete.fileCount -ne $inventory.files.Count) { throw 'INVENTORY_INVALID' }
    foreach ($file in $inventory.files) {
        $path=[IO.Path]::GetFullPath((Join-Path $plugin $file.path))
        if (!$path.StartsWith($plugin.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase) -or $file.path -match '(^|[/\\])\.\.([/\\]|$)' -or $file.path.Contains(':')) { throw 'INVENTORY_PATH_INVALID' }
        if ((Get-FileHash -LiteralPath $path).Hash -ne $file.sha256) { throw 'PAYLOAD_HASH_MISMATCH' }
    }
    $report.package='verified'
    $start=[Diagnostics.ProcessStartInfo]::new((Join-Path $plugin 'bin/win-x64/CodexDesktopControl.Mcp.exe'),'--stdio')
    $start.WorkingDirectory=$plugin
    $start.UseShellExecute=$false; $start.CreateNoWindow=$true
    $start.RedirectStandardInput=$true; $start.RedirectStandardOutput=$true; $start.RedirectStandardError=$true
    $process=[Diagnostics.Process]::Start($start)
    $stderr=$process.StandardError.ReadToEndAsync()
    $report.startup='started'
    function Exchange($request) {
        $process.StandardInput.WriteLine(($request | ConvertTo-Json -Depth 8 -Compress)); $process.StandardInput.Flush()
        $line=$process.StandardOutput.ReadLineAsync().WaitAsync([TimeSpan]::FromSeconds($TimeoutSeconds)).GetAwaiter().GetResult()
        if (!$line) { throw 'TRANSPORT_CLOSED' }
        $response=$line | ConvertFrom-Json
        if ($response.id -ne $request.id -or $response.error) { throw 'PROTOCOL_RESPONSE_INVALID' }
        return $response.result
    }
    # Codex probes legacy servers before initialize. An empty successful result
    # used to pass this diagnostic while preventing host tool registration.
    $process.StandardInput.WriteLine('{"jsonrpc":"2.0","id":"health-discover","method":"server/discover"}'); $process.StandardInput.Flush()
    $discoveryLine=$process.StandardOutput.ReadLineAsync().WaitAsync([TimeSpan]::FromSeconds($TimeoutSeconds)).GetAwaiter().GetResult()
    if (!$discoveryLine) { throw 'TRANSPORT_CLOSED' }
    $discovery=$discoveryLine | ConvertFrom-Json
    if ($discovery.jsonrpc -ne '2.0' -or $discovery.id -cne 'health-discover' -or $discovery.error.code -ne -32601 -or $null -ne $discovery.result) { throw 'DISCOVERY_RESPONSE_INVALID' }
    $report.discovery='verified'
    $identity=Exchange @{jsonrpc='2.0';id=1;method='initialize';params=@{protocolVersion='2024-11-05';capabilities=@{};clientInfo=@{name='desktop-control-health';version='1'}}}
    if ($identity.serverInfo.name -ne 'codex-desktop-control' -or $identity.serverInfo.version -ne $manifest.version) { throw 'SERVER_IDENTITY_MISMATCH' }
    $report.initialization='verified'; $report.version=$identity.serverInfo.version
    $process.StandardInput.WriteLine('{"jsonrpc":"2.0","method":"notifications/initialized"}'); $process.StandardInput.Flush()
    $catalog=Exchange @{jsonrpc='2.0';id=2;method='tools/list'}
    $contract=Get-Content (Join-Path $plugin 'contracts/mcp-tools.v1.json') -Raw | ConvertFrom-Json
    if (@(Compare-Object @($contract.tools.name | Sort-Object) @($catalog.tools.name | Sort-Object)).Count) { throw 'CATALOG_MISMATCH' }
    $report.tools=@($catalog.tools).Count; $report.catalog='verified'
    $state=Exchange @{jsonrpc='2.0';id=3;method='tools/call';params=@{name='desktop.get_state';arguments=@{}}}
    if (!$state.structuredContent.ok) { throw 'STATE_CALL_REFUSED' }
    $report.invocation='verified'
    if ($PSBoundParameters.ContainsKey('ClientTools')) {
        $names=@($ClientTools -creplace '^mcp__desktop[-_]control__','' -creplace '^desktop_','desktop.')
        $report.clientExposure=if (Compare-Object @($contract.tools.name) $names -CaseSensitive) {'mismatch'} else {'verified'}
    }
    if ($ServerProcessId) {
        $live=Get-Process -Id $ServerProcessId -ErrorAction SilentlyContinue
        $report.liveExecutable=if (!$live -or !$live.Path) {'unavailable'} elseif ($live.Path -eq $start.FileName) {'matched'} else {'mismatch'}
        if ($live) {
            $report.windowsSession=if ($live.SessionId -eq 0 -or $live.SessionId -ne [Diagnostics.Process]::GetCurrentProcess().SessionId) {'mismatch'} else {'same_as_probe'}
        }
    }
    if ($Registration -eq 'missing') { throw 'CLIENT_REGISTRATION_MISSING' }
    if ($report.liveExecutable -in 'unavailable','mismatch') { throw 'CLIENT_RUNTIME_MISMATCH' }
    if ($report.windowsSession -eq 'mismatch') { throw 'WINDOWS_SESSION_MISMATCH' }
    if ($report.clientExposure -eq 'mismatch') { throw 'CLIENT_EXPOSURE_MISMATCH' }
    if ($ClientFailure -ne 'not_checked') { throw ('CLIENT_'+$ClientFailure.ToUpperInvariant()) }
} catch {
    # Never publish exception text, stderr, configuration or desktop content.
    $report.failure=if ($_.Exception.Message -match '^[A-Z_]+$') {$_.Exception.Message} else {'DIAGNOSTIC_STAGE_FAILED'}
} finally {
    if ($process) { $process.StandardInput.Close(); if (!$process.WaitForExit(5000)) { $report.failure='OWNED_PROBE_DID_NOT_EXIT'; }; $process.Dispose() }
}
$report | ConvertTo-Json
if ($report.failure) { exit 1 }
