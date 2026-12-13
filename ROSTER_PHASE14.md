# Phase 14 — story isolation and deferred actor operation safety

Development source only; not a release. Builds on Phase 13. No change to user's installed DLL, dinput8.dll, graphics mod, keybinds, idle animations or archives.

## Changes
- Replace pointer-only death and despawn arrays with bounded, synchronized queues (same capacities: 16 and 8). Capture the actor's pointer, native pool, character type, component vtable validity and removal flag when requesting an operation. Revalidate before consuming, reject duplicates without refreshing their expiry, discard mismatched identities, expire at two seconds of wall-clock time. Do not read a native actor snapshot at consumption unless its address appears in the queue. Queue synchronization uses a Windows SRW lock; calls to native death functions occur after release.
- Clear pending death/despawn requests when the existing scene-transition classifier fires and when AutoPreloadTick recognizes a new Scout. Keep the original scene classification rather than guess new native modes.
- In DieTick, verify the controller vtable, death state, health pointer, current record protection bit and actual native death-function signature before health or animation writes. This is a second protection check, not a full proof of story kill semantics.
- Remove the legacy auto-preload behavior that unconditionally set a team-1 native Scout to team 0 while not transformed. The explicit saved-team restore paths are retained. This intentionally stops automatic repair of stale team changes after hot-swapping old versions; restart a mission instead.

## Validation
- 966,690 portable queue assertions; 19 extracted integration assertions using synthetic native memory, including protection changes after enqueue, mismatched actor fields, removal flag, expired request, mission-clear behavior, and invalid native signature with health left unchanged. Mock OS synchronization, not Windows execution.
- All 20 earlier portable test executables passed when rerun (including extracted threat and inheritance integration, effect, audio and lock integration). No native game calls executed.
- Only dllmain.cpp and new queue header changed under src; previous animation, VFX, input and other modules remain byte-identical. No new default-enabled experimental gameplay feature.

## Remaining limitations
Actor address/pool/type reuse cannot distinguish an actor with the same identity fields. The queue does not cover the old corpse and movement caches, partial native spawn failures, or delayed producers crossing a mission boundary. A request expiring after a long pause may leave a Titan behind instead of removing it; actual cleanup, story progression, team restoration, controller rebuilds and lock overhead need native testing. AutoPreloadTick's Scout-change detection only runs with auto-preload enabled and no active transformation. Mission mode transitions are inferred from upstream classification, not newly validated. Do not claim story missions are fixed. Remaining requested mechanics (grappling, blocking/parrying, pure attack banks, variants, companions, possession, custom assembly, etc.) are not complete.

Next: establish a reproducible MSVC build with the exact existing compatibility loader, verify DLL loading/exports and dependencies, then run live game smoke/regression tests before delivering a replacement DLL. No Windows build or gameplay verification in this checkpoint.
