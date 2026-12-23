# JYSK VOEL klappstol – endehetter til bakbeina

**Type:** replica / forbedring  **Status:** ferdig – v1 valgt, print sett med `cap_plate`
**Material:** TPU (hetter), PLA (målelære)   **Printer:** Prusa XL+ 2T, HF 0.4

## Mål
Klappstol VOEL (JYSK varenr. 3601370). De originale endehettene i hard PP på bakbeina faller av
når stolene bæres og stables. Nye hetter i TPU som klemmer rundt røret (boring mindre enn røret +
tre innvendige riller) og er like lange som originalen eller lengre.
Klipsene på frambøylen ryker også av og til: ikke tegnet ennå.

## Målinger
Bare meterstokk og bilder (se `ref_*.jpg`), ingen skyvelære. Alt unntatt `tube_d` er **GUESS - verify**:

| Mål | Anslag | Kilde |
|-----|--------|-------|
| Rør ytterdiameter (`tube_d`) | **19,0 mm – målt** | målelære ring E; går ~5 mm inn og stopper, røret er litt tykkere lenger opp |
| Skråvinkel gulvflate (`floor_a`) | 27° | v1 står stabilt på stolen. Ser brattere ut enn originalen på bilde, men fungerer |
| Original hette | ca. 22–23 mm ytre, boring 19–20, ca. 25 mm lang, filt under | bilder |
| Rørende | åpen, rett kuttet | bilder |

## Rekkefølge
1. **`out/gauge.3mf`** (PLA, satin, ~35 min): ni ringer A–I, 18,0–20,0 mm i 0,25 mm-trinn.
   Ta av en hette og finn den **minste ringen som glir inn på røret**. Det er `tube_d`.
2. Sett `tube_d` i `cap.scad`, bygg på nytt, print **én** hette og test før et helt sett.
   Sett: `out/cap_plate.3mf` = 4 hetter (2 stoler); endre `n_chairs` i `cap_plate.scad` for flere.
3. Sitter den for løst/stramt: juster `squeeze` (0,4 mm nå). Står den ikke flatt på gulvet: juster `floor_a`.

## Printinnstillinger
Åpne `out/<del>.3mf` i PrusaSlicer (innstillingene ligger i filen).

- **Hette:** TPU, teksturert plate, ligger på den skrå gulvflaten (slik modellen er), ingen støtter.
  4 perimetre, 30 % infill. Ca. 1 t per hette, 9 g.
- **Målelære:** PLA, satin plate, flatt, ingen støtter.

## Printlogg
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
| 2026-12-22 | gauge A–I (PLA) | E (19,0) passer veldig bra, men stopper etter ~5 mm | tube_d = 19,0, squeeze 0,4, print én hette i TPU |
| 2026-12-22 | cap v1 (TPU): 27°, dybde 25 | ca. 40 mm lang mot ~26 for originalen, skråflaten brattere enn originalen (`ref_v1_vs_original.jpg`). Passform på røret ikke rapportert | v2: 20°, dybde 20 (ca. 32 mm lang) |
| 2026-12-22 | cap v1 på røret | sitter greit, men leppa ved åpningen buler ut på én side (`ref_v1_on_tube_flared_lip.jpg`) | v2: øverste rille flyttet helt ut til åpningen, mindre innføringsfas (0,8) |
| 2026-12-22 | cap v1 på stolen | står stabilt | v2 = v1 (27°, dybde 25) + leppefiks. Forsøket med 20°/dybde 20 er forkastet uten print |
| 2026-12-22 | cap v1 (TPU), mer testing | sitter hardt og godt på røret, «faller nok ikke av» | v2 er IKKE printet ennå: print én v2 og sjekk leppa før sett |
| 2026-12-23 | valg | eier foretrekker v1: enklere å sette på og sitter bra. Leppa buler litt på én side, godtatt | `_cap.scad` satt tilbake til v1 (fas 1,2, riller jevnt fordelt). v2 (rille ved åpningen) forkastet. Klips til frambøylen gjenstår |
| 2026-12-23 | cap v2 (TPU) | fikk også leppe, og var tyngre å sette på enn v1 | rille ved åpningen hjalp ikke: årsaken til leppa er ikke funnet (kanskje skråstilt print). Ikke forfulgt videre |
