# Titan Shift — source migration milestone 1 (development only)

Upstream: vantastepping/titan-shift, commit 9a3a287e9a06e8e66da6ffcd148c32b3102389b1 (1.1.4), MIT. Original license preserved. This is a private development working copy; no game assets or compiled DLLs added. It is not a release or an upgrade to install over the current patched build. Do not overwrite the user's existing dinput8.dll, TitanShift.dll, graphics/physics mod, settings, or v0.17 loader-free idle assets.

## Source changes implemented

| Area | Migration status |
|---|---|
| Damage ledger | Ported: match live enemy before allocating; prefer empty/expired slots, then oldest record; explicit first-hit freshness even at serial rollover. Original upstream count-per-blow behavior otherwise retained. |
| Running camera shake | Ported: removed Colossal exceptions in both existing step-shake suppression routes; respects StepShake=0. No new game hooks. |
| Individual cinematics | Ported: 20 explicit form profiles, original fallback and reveal durations retained; quintic easing; bounded flash shake respects master and game options. |
| Hand bite | Ported: 480ms raise, 115ms jaw close, compact recoil pulse and tighter opening shot. Original contact timing and skeletal hook unchanged. |
| Adaptive idle cadence | Partial port: 20 profiles, loop cadence and health-dependent fatigue. Exact native standing state and clip 5000, no action, movement, jump, cutscene or custom tempo. Lock-specific cadence pending lock-on port. |
| Upstream 1.1.4 changes | Retained; especially omission of flash effect 312, which upstream associates with freezes. |

## Not migrated yet

The source is 1.1.4, not the exact 1.1.3 executable used by the earlier binary patches. Do not transplant DLL-relative offsets. Still need source-level ports of cooldown/HUD, lock-on input, camera following and reticle, directional combat and precision weighting, pacing/hit-timing/health/VFX improvements from earlier custom versions, contextual Titan idle posture selection, and compatibility regression. v0.17's asset installer is separate and is not bundled into this source package. No Falco development resumed. The author's development-only listener fix remains disabled in release; it needs gameplay validation before enabling it. Existing story mission, looping audio and transform issues remain open.

## Useful source discoveries

- `dllmain.cpp` HUD section identifies action HUD `+0x20` aiming object, `+0x68` lock-on widget, `+0xA0/+0xA8` reticles. These are addresses relative to the documented objects, not a proven marker activation API. HudSweep/HudList include safeguards from an earlier hidden-widget memory leak. Do not simply force widget visibility.
- `ListenerHook`, `InstallEars` and `FollowView` show the author's existing development-only attempt to relocate the audio listener away from Titan footsteps. Known issues also describe the Armored looping sound and story AI/QTE problems.
- `pose.inc` provides a procedural human hand-bite pose mechanism; its runtime checks are human-specific. The rig capture supports Titan pose research but does not itself validate a runtime skeletal hook. `scene.inc` is the transformation camera path. `attacks.inc`, `hits.inc`, `loco.inc` define forms' native states and strike timing.
- `variants.inc` excludes Falco from release. Keep this unchanged.

## Validation and build

`test/project_tuning_test.cpp` is a standalone portable test of the actual helper functions called by the migrated source. Build on a C++14 compiler, e.g. `g++ -std=c++14 -O2 -Wall -Wextra -Werror -fsanitize=undefined test/project_tuning_test.cpp -o tuning_test` then run it. The 180,123 checks passed on Linux. This is not a full DLL build and does not test native hooks or runtime gameplay. Windows/MSVC and the Windows SDK are unavailable in this environment.

`Build_Project.bat` is an optional local compile-only helper for Windows with Visual Studio 2022 Desktop development with C++. It outputs `migration_build\TitanShift.dll` in this source folder, not the game directory. It uses the upstream release compiler options, resource file and existing `vcvars.cmd`. It has not been executed on Windows. Do not install that DLL until parity and gameplay tests are complete. No PowerShell required by this helper.

For the eventual release: retain the compatibility loader currently in use, replace only the active Titan Shift library after a verified build, preserve the existing ini and idle asset backups, include exact rollback, and test the same mission with original and candidate. Never install two copies of Titan Shift at once. Test lock acquisition and loss, Scout restoration, health and cooldowns, all form/weapon bindings, attack windows, audio, mission switches, and v0.17 animation loading. All offline tests should be rerun against the completed source build. Single player only.
