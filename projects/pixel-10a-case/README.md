# Pixel 10a – rugged TPU-deksel med PLA-støttebein

**Type:** accessory  **Status:** v3 – justert etter posisjonstest i PLA  **Printer:** Prusa XL 2T

| Del | Fil | Materiale | Plate | Retning | Support |
|-----|-----|-----------|-------|---------|---------|
| **Posisjonstest (print først, ~1 t)** | `out/position_check_pla.3mf` | PLA | Satin | bakside ned | nei |
| Fit-test (valgfri, ~2 t 40 min) | `out/fit_test_rim.3mf` | TPU (FLEX) | Textured | bakside ned | nei |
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
| `corner_r` | Hjørneradius sett forfra | **12 (målt med hjørnemal)** |
| `edge_r` | Avrunding på kanten foran/bak | 1,5 |
| `power_y`, `power_len` | Av/på: toppkant → midten av knappen, og knappens lengde | **48,5 / 12 (målt)** |
| `vol_y`, `vol_len` | Volum: toppkant → midten, og lengde | **72,75 / 22 (målt)** |
| `cam_from_top`, `cam_from_side`, `cam_len`, `cam_hgt` | Kamerapille på baksiden | **12,0 / 7,3 / 31,0 / 19,4 (justert etter PLA-test)** |
| `flash_x`, `flash_y`, `flash_d` | Blits (eget hull) | **46,5 / 22,0 / 6,4 (justert etter PLA-test)** |
| `usb_w`, `grille_x`, `grille_w` | Bunn: USB-C i midten, høyttaler/mik-rister på ±11,6–21,8 mm | **målt** |
| side | Kameraet er på samme side som knappene (sett bakfra: øverst til venstre) | **ja (bekreftet)** |

Posisjonstesten i PLA er et lavt, åpent brett med ekstra klaring (0,35 mm), så telefonen
bare legges oppi. Den viser om knapper, porter, kamera og hjørner treffer — ikke hvor stramt
TPU-dekselet sitter (TPU strekker seg, så det er tilgivende).

## Print log
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
| 2026-12-01 | v2 posisjonstest (PLA) | Passer. Kamera/blits ~1 mm for høyt, topp-mik feil plassert (sitter 22,7 mm mot knappesiden) | v3: kamera/blits flyttet, rundt mik-hull |
