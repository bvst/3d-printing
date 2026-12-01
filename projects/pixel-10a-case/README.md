# Pixel 10a – rugged TPU-deksel med PLA-støttebein

**Type:** accessory  **Status:** v1 – fit test  **Printer:** Prusa XL 2T

| Del | Fil | Materiale | Plate | Retning | Support |
|-----|-----|-----------|-------|---------|---------|
| Fit-test (print først) | `out/fit_test_rim.3mf` | TPU (FLEX) | Textured | bakside ned | nei |
| Deksel | `out/case.3mf` | TPU (FLEX) | Textured | bakside ned | nei |
| Støttebein | `out/kickstand.3mf` | PLA | Satin | flatt | nei |

## Design
- Offisielle mål (Google): 153,9 × 73,0 × 9,0 mm. Alt annet er **GUESS** til det er målt.
- 2 mm sidevegger, 3,4 mm bakside, ekstra tykke hjørner (støtdemping), 1,2 mm kant over skjermen
  (45° skrå, printes uten support), grip-ribber på begge sider.
- Åpninger: av/på + volum (høyre side), bred åpning nederst (USB-C, høyttaler, mikrofon),
  mikrofon øverst, kameravindu.
- Støttebein: PLA-klaff som klikkes inn fra utsiden i et vindu i baksiden. Pinnene sitter litt
  stramt i TPU-en, så den blir stående i vinkelen du setter den (friksjonshengsel).
  For liggende visning (landskap), ca. 35° helning.

## Mål som må sjekkes (skyvelære)
Målearket `out/maleark_A4.pdf` (skriv ut i 100 %) har telefonomriss 1:1, linjaler og hjørnemal.
Telefonen med skjermen mot deg:
| Variabel i `case.scad` | Hva | Gjetning |
|---|---|---|
| `corner_r` | Hjørneradius sett forfra | **12,5 (målt, mellom r=12 og r=13)** |
| `edge_r` | Avrunding på kanten foran/bak | 1,5 |
| `power_y`, `power_len` | Av/på: toppkant → midten av knappen, og knappens lengde | **48,5 / 12 (målt)** |
| `vol_y`, `vol_len` | Volum: toppkant → midten, og lengde | **72,75 / 22 (målt)** |
| `cam_from_top`, `cam_from_side`, `cam_len`, `cam_hgt` | Kamerafelt (inkl. blits) på baksiden | 7 / 7 / 36 / 13 |
| side | Er kameraet på samme side som knappene (sett bakfra: øverst til venstre)? | ja |

## Print log
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
