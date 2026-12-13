# Phase 12 — native AI observation and tactical assist (development only)

Cumulative Phase 11 source. Two optional settings in `[TitanShift]`, both defaulting to 0: `TitanThreatAssist=1` and `TitanThreatDiagnostics=1`. No settings file is rewritten by this change. No new bindings, idle animation edits, graphics hooks, asset patches or loader changes.

## Implemented

- Native target observation uses the documented character pointers at +0xB10 and +0xB18, comparing pointer values without dereferencing the target. These are observed target links, not proof of active attacking behavior. Candidate checks: same pool, expected component/controller vtables, nonzero HP, not dying or marked for removal, not player or hidden Scout, hostile team 1, horizontal distance <=120 m and vertical distance <=60 m. Faults return no observation.
- Optional tactical attack assist applies a 15% score discount for an existing eligible aim candidate with a primary link to the driven Titan, or 5% for a secondary link. Lower score is preferred by the existing PickTitan algorithm. The existing cone, distance, candidate set, attack timing, and explicit lock-on target remain unchanged. Invalid observations use the original score; this is NOT an AI behavior override or an overhaul of the legacy aim candidate validation. The feature applies only to the actively owned player Titan in battle, with focus and without scripted/cinematic control. No changes to native AI target setters, team fields, hit resolution or animation states.
- Optional diagnostics sample both native pool lists at most once per two seconds, up to 120 samples per owner/pool/controller/drive epoch. Duplicate actor entries are counted once. The log records counts of nearby eligible hostiles, primary and secondary target links to the form, and links to the hidden Scout. This is synchronous on the existing player update hook, does not add a native hook, and stores no enemy pointer across scans. The scan rejects unexpected list lengths; individual bad actors are skipped. Timing and logging overhead remain unmeasured in the real game.

## Companion feasibility audit / blockers

Source anchors in `src/dllmain.cpp`:

- `DoSpawn`: resets `g_spawned` and `ForgetOwned()` before native allocation (`kRvaAlloc`, 0x29513b0); publishes exactly one `g_owned` identity after `kRvaFinish` (0x2948670). Using it for an ally would revoke the active form's ownership.
- `SpawnTest`: rejects a request while `g_drive` is active. `g_spawnState`, `g_spawnPool`, `g_spawnType`, `g_stage` and aligned position/facing buffers are a single-request protocol. Do not bypass the guard.
- `SetTypeGroup`: changes a shared live type-table row, not per-actor animation configuration. Multiple actors cannot safely be given conflicting banks for the same type without additional engine research.
- `SetTeam`: sets both actor+0x20B and controller+0x90. This does not establish that all native faction/attacker-list bookkeeping is updated. Native target setters and clearing functions exist but their contract for allied Titans is unverified.
- `SlayByForm` / kill-credit hook, `g_hit->form`, `g_aimSlot` and controller-gate refresh assume one player form. Companions must not use those fields or be mistaken for player-owned damage sources.
- `RequestDespawn` is asynchronous. Pointer/pool/type plus component checks are insufficient against reuse of an identical address with the same type. We need a confirmed native allocation identity or reaper/allocator lifecycle hook, not only a mod-generated token.

Required next steps before enabling companions: validate native pool lifetime and slot identity in-game; create a separate game-thread spawn request and ally registry without publishing into the player's ownership record; establish ally faction behavior and ordinary AI target selection in a non-story sandbox; verify unload, death, timeout and mission transition cleanup; verify kill credit and objective isolation. Do not apply AI edits to unowned/story actors. Neither companion spawning nor enemy AI modification is implemented in this checkpoint.

## Validation

See `PortableTests_Phase12.txt`. Run `python test/run_threat_tests.py` with Python 3 and a C++17 compiler (`CXX` defaults to g++). The test extracts the actual PickTitan function from dllmain.cpp and compiles it with the actual observer integration include and mocked native pools. SEH is represented by C++ try/catch, not actual Windows access-violation handling. Native offsets are inherited from upstream; the new behavior is not validated in Windows. Target links can be stale or recycled. The observer/assist are experimental, disabled by default; no live performance or gameplay results. Full Windows DLL compilation, integration, and gameplay validation remain pending. Phase 9 Pure Titan attack mappings and earlier advanced gameplay systems remain unresolved. Original idle playback source remains unchanged; this does not uninstall older idle archive patches. Do not install this source checkpoint.
