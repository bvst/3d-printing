# TIE-fighter på sokkel (gave til pappa)

**Type:** accessory (pyntemodell)  **Status:** designet – ikke printet ennå  **Printer:** Prusa XL+ 2T HF0.4

Stilisert TIE-fighter fra Imperiet, ca. 120 mm høye vinger, 85 mm bred, på rund sokkel (Ø 90 mm)
med teksten «BESTE PAPPA I GALAKSEN». Skipet står 15° med nesa opp og kan løftes av sokkelen.

![montert](out/assembly_front.png)

| Del | Fil | Antall på plata | Materiale | Plate | Retning | Support |
|-----|-----|-----------------|-----------|-------|---------|---------|
| Kule + armer | `out/body.3mf` | 2 halvdeler | PLA | Satin | deleflaten ned, armen opp | nei |
| Vinger | `out/wings.3mf` | 2 | PLA | Satin | innsiden ned, ribbene opp | nei |
| Sokkel | `out/stand.3mf` | 1 | PLA | Satin | flatt | nei |
| **Alt på én plate (én farge)** | `out/all_parts.3mf` | alle 5 delene | PLA | Satin | som over | nei |

Åpne .3mf-filene i PrusaSlicer → Slice → print. 0,2 mm lag, 3 vegger, 15 % infill (ligger i filene).

## Farger (forslag)
- `all_parts.3mf` gir alt i én farge i én print (206 × 218 mm). Vil du ha ulike farger per del, bruk de tre
  separate filene – et verktøybytte ved en laghøyde gjelder alle delene på plata.
- Kule + armer: grå. Vinger og sokkel: svart.
- **Tofargede vinger** (svarte paneler, grå ramme): i PrusaSlicer, dra i lag-slideren til høyre til
  **2,40 mm**, høyreklikk på «+» → *Change extruder* → verktøy 2. Da printes ribbene i farge nr. 2.
- **Tekst i annen farge**: samme triks på sokkelen ved **5,00 mm** (da får også stolpen farge nr. 2).

## Montering
1. Klipp to biter filament (1,75 mm) på **9 mm** – de er styrepinner mellom kulehalvdelene.
2. Lim halvdelene sammen (superlim) med pinnene i hullene. Hullet til sokkelen skal bli rundt.
3. Lim en vinge på hver arm: tappen på armen passer bare én vei i lommen på vingens glatte side.
   Ribbene skal peke utover.
4. Sett skipet på stolpen (ikke lim – da kan det tas av). Vinduet skal peke mot midten av teksten.

## Design
- Ingen målte verdier – ren pyntemodell. Alle valg står øverst i `_tie.scad` (størrelse, vinkel, tekst).
- Tekst endres med `base_text` (sett `""` for ingen tekst). Positur: `pose_pitch`.
- Detaljer: åttekantet cockpitvindu (nedsenkede ruter), luke på toppen, to ionemotorer bak,
  gravérte linjer på innsiden av vingene.
- Passform bruker `FIT_SNUG` (tapp/lomme, pinner) og `FIT_LOOSE` (stolpe i kula) fra `lib/common.scad`.
- `_assembly.scad` er bare forhåndsvisning (`out/assembly_*.png`), ikke en printfil.

## Usikkert / sjekk ved første print
- Stolpehullet er delt mellom to halvdeler; blir det for trangt, øk klaringen ved `post_d + FIT_LOOSE`.
- Vinduets rammer har 0,8 mm små overheng på loddrett flate – bør gå fint, men er ikke testet.

## Print log
| Date | Version | Result | Change for next |
|------|---------|--------|-----------------|
