# Phase 15 — Windows candidate build and integration gate

Status: build infrastructure and offline checks complete; actual Windows compile, link, loading, gameplay validation and release are NOT complete. Not an installable mod. Phase 14 remains the gameplay source baseline; changes under `src` are only log and resource version identification. Original idle playback is retained; no asset archive changes. No new features enabled. Pure Titan development macros are deliberately omitted from this candidate. The optional audio, stamina, traits, threat and inheritance settings remain off by default.

## Build (outside the game directory)

On a Windows PC with Visual Studio 2022 or its Build Tools, select Desktop development with C++, MSVC x64/x86 compiler and a Windows SDK. Extract the entire ZIP into a separate development folder. Double-click `Build_Candidate.bat`. This does not use PowerShell. It invokes the upstream vcvars setup, compiles x64 with TITAN_RELEASE and /MT, and stages the result under candidate/. It does not run or inject the DLL, install dependencies, modify game files, or build a replacement dinput8.dll. Do not run upstream release.ps1 or experimental lab builds as part of this procedure.

Send candidate/TitanShift.dll and candidate/build.log, headers.txt, exports.txt, dependents.txt for inspection if it succeeds; if it fails, send candidate/build.log. The build script is untested on Windows in this environment. Never install a development candidate yet. Build tools are needed only on the build machine, not for eventual DLL installation.

## Alternative (no local compiler)

If you have GitHub, place the extracted project in a repository you control (preferably private), including hidden .github/workflows files. Enable Actions and run the manual workflow `Phase 15 Windows candidate (not a release)` from the Actions tab. Download `phase15-development-build` if successful, or `phase15-build-diagnostics` if not. Send the artifact here. The workflow is prepared but has not been run. No account or repository was created or modified by this checkpoint. The archive includes upstream MIT license. Do not upload any proprietary game files; they are not needed to compile the source. The workflow's full PE check gates the candidate artifact; logs are available on failure.

## Compatibility evidence

The original AOT3_Compatibility_Patch.zip loader is AMD64, exports the six original DirectInput functions, imports KERNEL32.dll and contains the literal TitanShift.dll. The original mod and previous v0.16 DLL are AMD64 and both export Aot3TitanTag and DirectInput8Create. Existing loader hash: c8c1937b03876518aa65f8fe03dec4c18ad8af5f469555449c26c1ad79e378ff. Game executable hash: 7025ed923ee5561d4102f3bcb33739039347076d05e8f7625da41d4d374fee13. Source retains the release guard (game timestamp 0x6b06aa53, SizeOfImage 0x0435c000), proxy export and tag. The staged build uses the original mod's static CRT convention; check actual candidate imports when it is available. Keep the existing loader and graphics/physics files unchanged. PE compatibility does not establish native hook compatibility.

`build_tools/verify_pe.py` performs a read-only PE architecture, DLL flag, entry-point, export and import check. It rejects unexpected exports and direct static imports of dinput8.dll from TitanShift.dll. The original loader and both historical Titan DLLs passed; see the JSON files and negative tests. No new binary exists to inspect. `clang-cl` compile attempt failed at windows.h; the Windows SDK, MSVC standard libraries, Windows import libs and resource compiler are not available in the current container; network name resolution for SDK acquisition also failed. No claim of successful Windows build.

## Phase 16 entry criteria

1. Obtain successful full MSVC build and inspect real candidate export/import table, game release gate and compiler warnings. Do not skip failed compilation or diagnostics.
2. Before a live test, back up the working TitanShift.dll and settings, leave dinput8.dll and graphics/physics plugin untouched, ensure there is no duplicate Titan Shift ASI/proxy. If the old v0.17 direct idle asset patch was actually installed, use its existing restore tool to restore the original archives (after checking its documented backup requirements). This new package never modifies archives.
3. Only after binary review: controlled game launch, inspect log for candidate version, guard and hook installation. Test baseline forms, transform/revert, inputs and lock-on, combat/cooldowns, graphics/physics, mission transitions and story-critical actors. Validate experimental features separately, not all at once. Revert on failure.
4. Advanced mechanics and expanded Pure Titan attack banks remain unfinished; a successful build is not full feature parity or permission to release. The production candidate leaves experimental Pure Titans disabled.
