# JYSK VOEL klappstol – endehetter til bakbeina

**Type:** replica / forbedring  **Status:** måling – print `gauge` først
**Material:** TPU (hetter), PLA (målelære)   **Printer:** Prusa XL+ 2T, HF 0.4

## Mål
Klappstol VOEL (JYSK varenr. 3601370). De originale endehettene i hard PP på bakbeina faller av
når stolene bæres og stables. Nye hetter i TPU som klemmer rundt røret (boring mindre enn røret +
tre innvendige riller) og er like lange som originalen eller lengre.
Klipsene på frambøylen ryker også av og til: ikke tegnet ennå.

## Målinger
Bare meterstokk og bilder (se `ref_*.jpg`), ingen skyvelære. Alt under er **GUESS - verify**:

| Mål | Anslag | Kilde |
|-----|--------|-------|
| Rør ytterdiameter (`tube_d`) | 19,0 mm (trolig 3/4" = 19,05) | rørende mot meterstokk: 19–19,7 |
| Skråvinkel gulvflate (`floor_a`) | 27° | original hette stående på gulvflaten: 25–30° |
| Original hette | ca. 22–23 mm ytre, boring 19–20, ca. 25 mm lang, filt under | bilder |
| Rørende | åpen, rett kuttet | bilder |

## Rekkefølge
1. **`out/gauge.3mf`** (PLA, satin, ~35 min): ni ringer A–I, 18,0–20,0 mm i 0,25 mm-trinn.
   Ta av en hette og finn den **minste ringen som glir inn på røret**. Det er `tube_d`.
2. Sett `tube_d` i `cap.scad`, bygg på nytt, print **én** hette og test før et helt sett.
3. Sitter den for løst/stramt: juster `squeeze` (0,6 mm nå). Står den ikke flatt på gulvet: juster `floor_a`.

## Printinnstillinger
Åpne `out/<del>.3mf` i PrusaSlicer (innstillingene ligger i filen).

- **Hette:** TPU, teksturert plate, ligger på den skrå gulvflaten (slik modellen er), ingen støtter.
  4 perimetre, 30 % infill. Ca. 1 t per hette, 9 g.
- **Målelære:** PLA, satin plate, flatt, ingen støtter.

## Printlogg
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
