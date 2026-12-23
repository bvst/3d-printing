# LG GR-L207QVSK – plasttapp på isdispenserens motorhus

**Type:** repair  **Status:** test print – rund krage (N/O), venter på prøving i maskinen
**Material:** PETG (tapp), PLA (målelære)   **Printer:** Prusa XL+ 2T, HF 0.4

## Mål
Hvit plasttapp i taket av fryseren, på motorhuset til isdispenseren (servicemanual GR-L207/GR-P207,
«Ice & Water part»: motorhus 606A med isbit-solenoid 614A, se `ref_614A_solenoid.png`).
Tappen har krage, rundt skaft og en ende med flate (D-profil) og tverrhull. D-enden går gjennom et
hull med flate, og trinnet fra rund til D er stoppet. **Den knakk ved det trinnet** (`ref_broken_pin.jpg`).

Solenoiden trekker skodda i isboksen for isbiter (knust is går uten den). Den går på 230 V:
**trekk ut kontakten** før du skrur på motorhuset.

## Mål (estimert, ingen skyvelære ennå)
Skalert fra `ref_broken_pin.jpg` med skruehodet (antatt ca. 7,5 mm) som referanse, ±15–20 %.
Alle står som `// GUESS - verify` i `pin.scad`.

| Mål | Estimat (mm) | Mål med målelæren |
|-----|-------------:|-------------------|
| Krage diameter | 20.8 | linjal |
| Krage tykkelse | 4.3 | linjal |
| Skaft diameter | 12.3 | minste runde hull skaftet går i |
| Skaft lengde (krage → start på flaten) | 40.8 | linjal |
| D-ende lengde | 22.2 | linjal |
| D-bredde (flate → motsatt rund side) | 9.5 | smaleste spor D-enden går i |
| Tverrhull diameter | 4.6 | største pinne som går i hullet |
| Tverrhull senter fra tuppen | 7.3 | linjal |

## Filer
- `out/variants.3mf` – **testsett A–E** (PLA, ca. 55 min): samme tapp i 5 størrelser, bokstaven er gravert
  i enden av kragen. Gi alle fem til den som har kjøleskapet, og få svar på hvilken bokstav som passer best.
- `out/gauge.3mf` – **målelære** (PLA, ca. 1 t 30 min): linjal, runde hull 10–15 mm, pinner 3–6 mm,
  spor 7–12 mm, i 0,5 mm-trinn. Prøv originalbitene i den, og skriv målene inn øverst i `pin.scad`.
- `out/pin.3mf` – tappen (PETG). **v0 er basert på estimatene.** Print den gjerne i PLA først og legg
  den inntil originalen for å se om størrelsen stemmer.

## Testsett A–E
Alle mål skaleres sammen, fordi målestokken fra bildet er det mest usikre.

| Bokstav | Skala | Krage Ø | Skaft Ø | Skaft lengde | D-ende lengde | D-bredde | Tverrhull Ø | Total lengde |
|---|---|---|---|---|---|---|---|---|
| A | 85 % | 17.7 | 10.5 | 34.7 | 18.9 | 8.1 | 3.9 | 57.2 |
| B | 92 % | 19.1 | 11.3 | 37.5 | 20.4 | 8.7 | 4.2 | 61.9 |
| C | 100 % | 20.8 | 12.3 | 40.8 | 22.2 | 9.5 | 4.6 | 67.3 |
| D | 108 % | 22.5 | 13.3 | 44.1 | 24.0 | 10.3 | 5.0 | 72.7 |
| E | 116 % | 24.1 | 14.3 | 47.3 | 25.8 | 11.0 | 5.3 | 78.1 |

**Testsett 2, F–J (mindre)** – `out/variants_small.3mf` (PLA, ca. 25 min, 3 mm brim). A–E så for store ut.

| Bokstav | Skala | Krage Ø | Skaft Ø | Skaft lengde | D-ende lengde | D-bredde | Tverrhull Ø | Total lengde |
|---|---|---|---|---|---|---|---|---|
| F | 50 % | 10.4 | 6.2 | 20.4 | 11.1 | 4.8 | 2.3 | 33.6 |
| G | 57 % | 11.9 | 7.0 | 23.3 | 12.7 | 5.4 | 2.6 | 38.4 |
| H | 64 % | 13.3 | 7.9 | 26.1 | 14.2 | 6.1 | 2.9 | 43.1 |
| I | 71 % | 14.8 | 8.7 | 29.0 | 15.8 | 6.7 | 3.3 | 47.8 |
| J | 78 % | 16.2 | 9.6 | 31.8 | 17.3 | 7.4 | 3.6 | 52.5 |

(Skaft og D-ende blir i tillegg 0,2 mm smalere for glideklaring, tverrhullet kompenseres med `HOLE_COMP`.)
Når en bokstav passer best: sett `s` i `pin.scad` til den skalaen, eller juster enkeltmålene i `_pin.scad`,
og print den endelige tappen i PETG. Passer to bokstaver halvveis, ta midt imellom (f.eks. 0,96).

## Tilbakemelding 20.12.2026 og testsett 3
- **F (50 %) passet i den store runde delen.** Målestokken fra det første bildet var altså ca. dobbelt så stor som antatt.
- F gikk **ikke inn i blokka**. Det sitter limrester fra et tidligere limforsøk i hullet, så det må rengjøres først
  (aceton på bomullspinne for superlim, ikke bor eller fil i hullet med flaten).
- **Splinten** (slisset fjærsplint, ca. 2–2,5 × 15–16 mm, anslått fra bilde) gikk ikke inn i tverrhullet på F (2,3 mm).

| Fil | Hva | Tid |
|---|---|---|
| `out/splint_test.3mf` | Hull 2,2–3,2 mm: finn det minste hullet splinten går gjennom | ca. 9 min |
| `out/variants_klm.3mf` | F-kropp med 2,6 mm tverrhull (fra splint-testen). K: D-ende som F, L: 0,2 mm tynnere, M: 0,4 mm tynnere | ca. 10 min |

- **Splint-test:** 2,6 mm passet best. `pin.scad` bruker nå F-størrelse (50 %) og 2,6 mm tverrhull.

- **M passet i blokka** (med gammelt superlim fortsatt i hullet). `pin.scad` = M, i PETG, uten brim.
  Blir den løs etter at limet er fjernet: prøv L (`d_shrink = 0.2`).
Deretter printes den endelige tappen i PETG.

## Utskriftstider (PrusaSlicer-estimat, pluss ca. 5 min oppvarming/kalibrering)
| Hva | PLA | PETG |
|---|---|---|
| Testsett A–E (3 vegger, 10 %) | 55 min | ca. 57 min |
| Én tapp i estimert størrelse, massiv (6 vegger, 100 %) | 21 min | 21 min |
| N og O (begge), massive, med support | – | 12 min |
| Målelære | 1 t 26 min | – |

## Utskrift
| Del | Materiale | Ark | Orientering | Support |
|-----|-----------|-----|-------------|---------|
| pin (N og O) | PETG, 6 vegger, 100 % fyll, 3 mm brim | Teksturert PEI | Liggende, flaten opp (lagene går langs tappen) | Ja, fra platen, under skaftet |
| variants | PLA, 3 vegger, 10 %, 3 mm brim | Satin | Liggende som pin | Nei (brim mot lav heft) |
| gauge | PLA, 3 vegger, 20 % | Satin | Flat | Nei |

Hvorfor liggende: stående ville lagene gått på tvers ved D-trinnet, der originalen knakk.
Kragen skal fylle boringen og skyve på fjæren, så den må være rund (bare 0,4 mm flate mot platen).
Skaftet henger derfor ca. 3 mm over platen og trenger support. A–M hadde krage kuttet i høyde med skaftet.
Forsterkning: 0,6 mm hulkil ved D-trinnet, massiv PETG.

## Print-logg
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
| 2026-12 | A–E (85–116 % av fotoestimat) | Alle for store | Skalaen fra fotoet var ~2x for stor |
| 2026-12 | F–J (50–78 %) | F passet i den runde delen; D-enden gikk ikke i blokka (gammelt superlim), splint for trang | Splint-test + K–M |
| 2026-12 | splint_test | 2,6 mm passet best for splinten | `hole_abs = 2.6` |
| 2026-12 | K–M (F, 2,6 mm hull, D-ende 0/−0,2/−0,4) | M passet i blokka, splinten gikk gjennom | Endelig = M |
| 2026-12 | pin.scad (= M), PETG | Printet, splinten passer | Ferdig. Løs etter at limet er fjernet? → L (`d_shrink = 0.2`) |
| 2026-12-23 | M (PETG) + G/H i boringen | Flat krage lar fjæren slippe forbi. G-krage (11,9 mm) passer, H (13,3 mm) er for stor | Rund G-krage på M-skaft |
| | N / O, PETG | N: skaftlengde som G (total 36,8 mm). O: som M (34,0 mm). Ellers like | |
