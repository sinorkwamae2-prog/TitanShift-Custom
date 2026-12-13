# Phase 11 — unique Titan traits (development only)

Cumulative Phase 10 source. Optional `TitanTraits=1` in `[TitanShift]` enables the new traits at startup; defaults to 0 and does not edit the player's settings. This is a source checkpoint, not a compiled DLL. No new keybinds, models, weapons, moves, animations, asset patches, graphics hooks or external loader requirements.

## Individual form traits
The table in `src/project_traits.h` covers all 20 existing release roster forms by actual native character type, rather than the shared animation base. Multipliers affect the existing mod-owned Titan health correction and post-hit regeneration only. `Health=0` bypasses the health correction, `Regen=0` still disables recovery. Numbers are experimental balance choices, not native stats.

| Type | Form | Toughness multiplier | Regeneration multiplier |
|---|---|---:|---:|
| 700 | Bertholdt | 1.20 | 0.65 |
| 710 | Reiner | 1.35 | 0.85 |
| 720 | Annie | 0.95 | 1.10 |
| 730 | Zeke | 1.05 | 0.90 |
| 741 | Eren Attack | 1.00 | 1.00 |
| 750 | Ymir | 0.85 | 1.20 |
| 760 | Pieck | 0.90 | 1.45 |
| 761–764 | Cart variants | 0.90 | 1.40 |
| 770 | Armin | 1.15 | 0.75 |
| 775 | Eren Colossal | 1.20 | 0.70 |
| 780 | War Hammer | 1.10 | 0.85 |
| 790 | Galliard | 0.85 | 1.15 |
| 890 | Armored predecessor | 1.30 | 0.90 |
| 891 | War Hammer predecessor | 1.10 | 0.90 |
| 893 | Ksaver | 1.05 | 1.05 |
| 894 | Grisha | 1.10 | 0.95 |
| 895 | Kruger | 0.95 | 1.15 |

## Existing move enhancements
- Hardened Fist (state 906540452): Eren, Grisha and Kruger receive an additional 1.35x toughness for 3.5 seconds. Ksaver is deliberately excluded despite sharing Eren's motion bank.
- Armored Charge (state 3244639827): Reiner and Armored predecessor receive an additional 1.25x toughness for 2.5 seconds.
- The original move table and cooldowns are untouched. A request is armed only for a normal mapped attack from a different initial state on an owned actor with a native bank. Activation requires the requested state to be observed with no pending transition, within 2 seconds. A failed/ended request is canceled. Timers use 64-bit ticks and actor/type/drive epoch scope. Existing actor ownership checks apply; fallback banks and experimental Pure forms do not get these bonuses. These are health modifiers, not additional hit rejection or visible hardening meshes. Native poise can already reject damage during some actions; that may reduce the practical effect of the bonuses. The old Berserk implementation and its existing effects are not modified here.

## Validation and limitations
`PortableTests_Phase11.txt` contains actual Linux C++ test results. Ten portable suites ran successfully, including the new trait test. The exact release roster was compared to the trait table. Existing source files other than dllmain.cpp are byte-for-byte unchanged; no animation or resource changes. No full Windows build, native activation testing, gameplay balance testing, or compatibility testing with the graphics mod has taken place. Same-address actor reuse remains an unresolved risk. Phase 9 Pure attack validation and Phase 10 block/parry/grapple implementation are still outstanding. New standalone transformation variants, new visual meshes, AI, companions, possession, inheritance, and customization are not implemented here. Original idle playback remains unchanged; the checkpoint does not restore any earlier installed idle asset override. Do not install.
