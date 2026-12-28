# Verification and package integrity

Current release **v0.14.3 · MCP 1.35.1 · 31 tools**.

## Windows x64 compatibility

On one interactive Windows host, standalone Codex 0.180.0 and Claude Code 2.1.358 and their Orca 1.4.324 sessions completed real state calls. Claude used 0.14.3 for TestApp inspection and verified semantic interaction on both paths. Standalone Codex also verified the candidate interaction. Orca Codex completed the interaction on 0.14.2 and verified loaded identity and state after upgrade. Concurrent read-only waits and rejection of foreign references passed in mixed-version Orca sessions.

No claim covers simultaneous global input, crash recovery during writes, WSL, unattended, locked, signed-out or remote desktops. See [verification details](https://github.com/Zerk0n/Desktop-Control/blob/v0.14.3/docs/VERIFICATION.md).

### SHA-256

- Plugin inventory (417 files) `bffdc29abceae36bbd75df0787239ccba5637d49e6d51dbea48580c9b3355aa1`
- Managed server DLL `6cb558d1c5587fd21e65fdf008f711865bf1df72349793f7839cab8ed2008660`

Development checkpoint `7709ec4389ca6219f87b1cf9791ea7cafb8563d7` produced this payload. All 84 source inputs matched. The release reuses 756 passing unit tests and 112 passing integration tests plus the separately passed human-confirmed privacy test. Claude rejected an explicitly denied mutation and returned generic text for a stale window. Codex interrupted a wait and recovered with no held input. The public Git installation was not repeated for this release.

## Historical 0.14.2 maintenance evidence

The development source checkpoint `437e642c646700146af03067dc096b95f24002c6` produced the tagged Windows x64 payload. Its inventory SHA-256 is `DFF712B64D11656628B002846D7854A9F61466A0A9168485A052A754B72260B9`; managed DLL SHA-256 is `D4C3927A1107B7FA56E24966A85AC1D8A16622AC9EE270DBF9AAEE154F16C8FD`. The complete inventory, source-input parity, plugin/MCP manifests, bundled skill, 31-tool catalog and harmless state call passed package validation. The portable diagnostic requires unsupported `server/discover` to return `-32601` before legacy initialize; the retained 0.14.1 package fails that check and 0.14.2 passes it. Focused protocol regression passed. One broader Windows fixture run did not establish its separate foreground fixture; it was not counted as a protocol failure or a complete Windows pass.

On the tested Windows host, a normal Codex chat exposed all 31 tools and invoked installed `desktop.get_state`; observed Codex-owned processes loaded the validated 0.14.2 DLL. The user's second computer was unavailable. No cross-machine or universal Windows compatibility is claimed. The currently working local installation was not replaced for this public release.

## Historical 0.14.0 verification

| Evidence layer | Result and scope |
| --- | --- |
| Source | Focused observation/recovery/catalog and security tests; selected Windows regression fixtures. This was not a universal compatibility suite. |
| Installed Codex consumer | Model-visible WPF and WinForms images, Run terminal images after independently matched postconditions, truthful dense UIA/search limits, stale-reference refusal and private-control withholding. |
| Separate installed processes | Explicit DENY and Stop with disposable fixture data. These were not direct Codex-consumer Stop/DENY tests. |
| Public payload | All 417 inventoried files and both integrity markers match the accepted candidate; a fresh tag clone passed package and exact source-input parity checks. |
| Official CLI lifecycle | Isolated Git-marketplace registration and selection, local repoint/install, repeated add and protected-setting checks. Refresh of the 0.14.0 payload hit the CLI's 30-second clone deadline. |

These results establish scoped evidence. They do not prove that every application, Windows version, DPI configuration, dynamic provider or outcome is supported. A later observation also does not rewrite an uncertain action's historical receipt.

## Historical v0.14.0 release identity

- Public release commit: `cd29f970715b9ef292000551f63258c9ef40f4cd`
- Annotated tag: [`v0.14.0`](https://github.com/Zerk0n/Desktop-Control/tree/v0.14.0)
- Accepted development source checkpoint: `6adff7f2ce75451dfe1265b7c4ce3be86fa984e4`
- [Inventory](../plugins/codex-desktop-control/artifact-inventory.json) SHA-256: `6df2e7030cf0c3bbc72edb35c817cf7e63fb82e8203840c767792007314353b0`
- Managed runtime DLL SHA-256: `af480282108d56e5e7f147438907a93206b04da6b184f02ac1fe3ac5c93662cd`

The inventory records payload lengths and SHA-256 hashes; [artifact-complete.json](../plugins/codex-desktop-control/artifact-complete.json) binds the inventory. Check the full file set, paths and hashes before executing a candidate. An executable filename or version string alone is insufficient. Integrity parity does not establish publisher authenticity; acquire the tagged distribution from the intended repository.

## Repository versus plugin

The strict plugin inventory covers only `plugins/codex-desktop-control/`. Root README, documentation, `.github/` and `assets/brand/` are repository presentation, outside that payload. They do not alter MCP registration or require a version bump. A later presentation commit does not change the immutable v0.14.0 tag.

Future releases must stage only a validated plugin payload and marketplace entry into their owned paths, then review intentional changes to current-version text. Do not mirror or replace the repository root. [Presentation ownership](PRESENTATION.md) defines the maintained assets and verification procedure.
