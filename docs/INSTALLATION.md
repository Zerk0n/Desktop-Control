# Installation and updates

## Codex first installation

Use the tagged Windows x64 distribution with a Codex build that supports plugin marketplaces. Close owning Codex sessions normally from an external terminal:

```powershell
codex plugin marketplace add https://github.com/Zerk0n/Desktop-Control.git --ref v0.14.3
codex plugin add codex-desktop-control@desktop-control-local
```

Reopen Codex and check the plugin, skill, tool exposure, selected package and responding runtime. Registration alone is not runtime identity. The `desktop-control` skill describes exact target and approval checks.

To check the tagged package independently, run `pwsh -NoProfile -File .\scripts\test-desktop-control-health.ps1 -PluginRoot .\plugins\codex-desktop-control` from the complete checkout. It validates inventory, host-style MCP discovery, initialization, the 31-tool catalog and a harmless state call. It does not establish that a particular Codex chat loaded the tools; confirm that separately in a new chat.

Enablement is user-scoped across projects where Codex supports it; trusted project overrides can narrow or disable it. If settings are needed, review and merge only the necessary fields from the [bundled first-install fragment](../plugins/codex-desktop-control/config/user-plugin.toml). Never replace your `config.toml` with that fragment. Host approvals and local application policy remain independent.

## Claude Code on Windows

Download the [v0.14.3 ZIP](https://github.com/Zerk0n/Desktop-Control/archive/refs/tags/v0.14.3.zip), extract the whole archive and open PowerShell 7 in the folder containing this repository's README. Check the [inventory hash](VERIFICATION.md) before running binaries. Use native Windows Claude Code in a trusted folder. Inspect `claude mcp get desktop-control` first. If registered, use the update procedure below.

```powershell
$ErrorActionPreference = 'Stop'
$plugin = (Resolve-Path .\plugins\codex-desktop-control).Path
$base = Join-Path $env:LOCALAPPDATA CodexDesktopControl
$target = Join-Path $base 'consumers\0.14.3'
$data = Join-Path $base claude-data
$skill = Join-Path $HOME '.claude\skills\desktop-control'
if (Test-Path $target) { throw 'Check the existing version first' }
if (Test-Path $skill) { throw 'Review the existing skill first' }
[IO.Directory]::CreateDirectory((Split-Path $target)) | Out-Null
Copy-Item -LiteralPath $plugin -Destination $target -Recurse
pwsh -NoProfile -File .\scripts\test-desktop-control-health.ps1 -PluginRoot $target
if ($LASTEXITCODE) { throw 'Package check failed' }
[IO.Directory]::CreateDirectory($data) | Out-Null
claude mcp add --scope user --transport stdio desktop-control -e "PLUGIN_ROOT=$target" -e "PLUGIN_DATA=$data" -- "$target\bin\win-x64\CodexDesktopControl.Mcp.exe" --stdio
if ($LASTEXITCODE) { throw 'Registration failed' }
[IO.Directory]::CreateDirectory((Split-Path $skill)) | Out-Null
Copy-Item -LiteralPath "$target\skills\desktop-control" -Destination $skill -Recurse
```

This registers a user-wide server and installs the skill separately. Keep the executable and policy paths absolute. Keep Claude's data outside the checkout and separate from Codex. New policy starts at ASK. Only change standing decisions through protected local confirmation.

For an update, record the old command, paths and scope. Close owning sessions normally and back up the previous skill outside the skills directory. Stage and check the new version in a fresh directory before removing the old registration. For a user registration run `claude mcp remove desktop-control -s user`, then repeat the add and skill copy with the new target and the same data directory. Retain the previous target and skill for rollback.

## Orca on Windows

- **Orca Codex** — Follow the Codex marketplace steps for the profile used by the intended Orca account. Check the selected source there even if the cache is shared. Avoid registering a second stdio server.
- **Orca Claude** — Use the Claude Code setup under the same Windows user and Claude profile as the Orca provider. Verify both the user registration and skill in a new structured chat.

Start a fresh native Windows chat for each provider. Ask it to discover Desktop Control and call only `desktop.get_state`. Check the completed tool event, loaded version and all 31 names, including `desktop.activate_ui` and `desktop.configure_approvals`. Lazy discovery may require tool search. Claude uses names such as `mcp__desktop-control__desktop_get_state`. A terminal run inside Orca does not verify its managed chats.

## Troubleshooting

The portable probe checks the package separately from the client. From PowerShell, pass `-ServerProcessId` for the actual client-owned MCP process to compare its path and Windows session. Pass `-ClientTools $names` with the observed Desktop Control catalog only, using logical or MCP-prefixed names. The optional `-Registration` and `-ClientFailure` fields record operator observations about registration, Orca launch, desktop session, authorization or ownership. The probe cannot infer those from a successful subprocess. Never share raw desktop output or private configuration.

## Existing Codex installations

Inspect registration first:

```powershell
codex plugin list --json
codex plugin marketplace list --json
```

A marketplace name cannot be added from a second source. To repoint an existing registration, close owning sessions normally, remove **only the marketplace source**, then add the reviewed source/ref and select the plugin:

```powershell
codex plugin marketplace remove desktop-control-local
codex plugin marketplace add https://github.com/Zerk0n/Desktop-Control.git --ref v0.14.3
codex plugin add codex-desktop-control@desktop-control-local
```

Do not use `plugin remove` as an upgrade step. Isolated CLI testing showed it changed protected plugin settings that a later `plugin add` did not restore. Do not overwrite user configuration or application policy, kill active Codex/MCP processes, reset input ownership, or manipulate the cache manually.

## Updates and rollback

For a Git-backed source:

```powershell
codex plugin marketplace upgrade desktop-control-local
```

This refreshes the tracked Git snapshot. A tag-pinned marketplace stays pinned; it does not move to a new release automatically. To adopt another release, review that release, close owning sessions normally and repoint to its explicit ref. Local-directory marketplace refresh is unsupported.

Keep a complete, validated previous payload and ref. To roll back, close owning sessions, repoint the marketplace to that known version and reselect the plugin. Reopen Codex and verify the actual serving payload. Repointing is not an automatic rollback system. The tested managed local installation retained validated 0.14.2; its working-host rollback was not exercised during promotion.

For existing managed local installations, the development checkout provides the stable `scripts/update-user-plugin.ps1`:

```powershell
pwsh ./scripts/update-user-plugin.ps1 -MarketplaceRoot <validated-marketplace-root> -CheckOnly
pwsh ./scripts/update-user-plugin.ps1 -MarketplaceRoot <validated-marketplace-root> -WaitForExit
```

Run externally, then quit owning Codex sessions normally. The updater guards ownership, exact payload selection, protected configuration, repeated invocation and retained rollback. These maintenance scripts belong to the separate development checkout and are not present in this binary distribution. No per-upgrade generated script or automatic background replacement is required.

## When Git marketplace refresh times out

The tested Codex 0.166.0-alpha.6 hit a 30-second clone deadline refreshing a previous payload, including a serialized retry. Initial Git marketplace registration and plugin installation from its verified snapshot succeeded. Never bypass the deadline or treat a failed refresh as a new runtime.

Use an independently acquired, complete versioned local checkout as the fallback. Keep it at a stable path, preserve a validated previous version, inspect its inventory, and register that local marketplace using the same normal-exit procedure. For example, after independently verifying a checkout at `C:\Tools\Desktop-Control-0.14.3`:

```powershell
codex plugin marketplace add C:\Tools\Desktop-Control-0.14.3
codex plugin add codex-desktop-control@desktop-control-local
```

Existing sources still require the explicit repointing step above. Do not merge a download into the live cache or delete the last valid snapshot after a failed refresh.

## Configuration preservation

The historical promotion changed whole-file Codex configuration bytes without retaining the original text. Its complete diff remains unknown; effective Desktop Control policy and approvals were verified unchanged. No guessed values are restored.

New maintenance checks protect plugin permissions and unrelated settings while permitting the intended marketplace section to change. Explicit first-install enablement is treated separately. Ambiguous multiline TOML fails closed for manual review. See [verification](VERIFICATION.md) for evidence boundaries.
