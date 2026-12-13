# Phase 13 — optional inheritance progression and custom-model inventory

Cumulative Phase 12. Development source only. Do not install. No change to the DLL loader, existing game files, idle behavior, movement, attack bindings, or graphics hooks.

## Implemented

`TitanInheritance=1` in `[TitanShift]` is an opt-in session-only progression mode (default 0). Starts with Eren (741). Defeating an eligible exact native shifter type with the driven form can unlock that form in the existing F11/controller selection cycle. Uses all 20 already registered forms; no family/variant automatic unlock, no experimental Pure Titan or Falco unlock. With the setting off, original selection is unchanged. No save-file changes, no new bindings, and no unlocks survive DLL reload. This is a combat-earned form-selection system, not an eating animation or actual canonical transfer of power. If enabled, some forms may not be obtainable in available missions; disable setting and restart to restore unrestricted selection.

The optional code captures a victim/controller/owner/scout/pool/type/drive-epoch stamp before SlayByForm, records it only after the death request was accepted, consumes it only in the existing fresh KillStepHook credit branch, and awards only when the native Scout kill counter increases and the stamp matches again. Requires active owned Titan, eligible battle state, hostile victim, matching pool, expected component/controller vtables and no marked removal. Bounded 64-entry ledger, eight-second expiration, SRW lock around ledger only, atomic unlock mask. No new native hook, actor mutations, save writes or kill calls. All native death/credit handling is inherited. Existing credit ring has potential races; pointer reuse with identical native identity remains unresolved. Late kills, state changes, unusual mission scripts and native death flag transitions can reject legitimate awards. Game-side kill counter behavior remains unverified. The new feature is not a proof of actual native kill ownership.

## Custom Titans and possession: research only

`Custom_Titan_Asset_Inventory.csv` includes 187 distinct mesh records from the supplied Titan model catalog (9 body families, 69 facial components, 6 event-model base records, plus variants). All 187 mesh IDs and IDRK header locations rechecked against original root.rdb. Mesh resources are not character IDs; body/face skeleton compatibility, native assembly call, texture/material bindings, profile allocation and streaming lifecycle still need research. No runtime character construction is enabled.

`DriveOn` only considers IsShifterChar, which now requires published ownership. Native possession would require a different ownership contract and a complete reversible snapshot of AI/controller gates, target links, team, objective participation, collision, health and player control state. A possessed existing actor must not enter RequestDespawn or the normal transformation death/cleanup path. Do not bypass OwnsActor or simply publish story actors. Native allocation/reaper identity remains unresolved. No possession or new companion spawning implemented. Existing alternate body/event records do not establish playable Founding Titan, hardened or one-armed forms.

## Validation

See PortableTests_Phase13.txt. `python test/run_inheritance_tests.py` compiles portable tests and extracted production credit/capture functions with synthetic native actors. SEH and Windows atomics mocked. `python test/verify_custom_inventory.py <original root.rdb>` verifies record IDs, not asset payloads. Prior independent regression tests rerun. Full Windows compile and live testing still pending. Original idle archive patches from earlier releases are not uninstalled by this package. All earlier phase limitations remain.
