# Paris – litofan-lampe (gave)

**Type:** accessory (gave)  **Status:** testbit godkjent, print hele panelet  **Printer:** Prusa XL+ 2T HF0.4

Bildet fra Paris (Trocadéro, kyss foran Eiffeltårnet) som litofan: et tynt panel i hvit PLA som
ser nesten blankt ut, men viser bildet i varme gråtoner når det lyser bakfra. Panelet står i en
lyskasse med et LED-telys inni, og «Paris 2018» er gravert i foten.

![Oversikt](out/overview.png)

`out/lit_preview.png` er en grov simulering av det tente panelet. Den virkelige kontrasten avhenger av
filamentet, og det er derfor du skal printe testbiten først.

## Deler

| # | Del | Fil | Materiale | Plate | Retning | Support |
|---|-----|-----|-----------|-------|---------|---------|
| 1 | **Testbit (print først)**, ansiktene, 46 × 46 mm | `out/lithophane_test.3mf` | **Hvit** PLA | Satin | stående (som i filen) | nei |
| 2 | Litofan-panel 132 × 132 × 4 mm | `out/lithophane.3mf` | **Hvit** PLA | Satin | **stående** (som i filen), 10 mm brim | nei |
| 3 | Lyskasse 137 × 74 × 140 mm | `out/lamp_box.3mf` | PLA (hvit gir mest lys) | Satin | bunnen ned | nei |
| 4 | Lokk | `out/lamp_lid.3mf` | PLA, samme farge som kassen | Satin | oversiden ned (som i filen) | nei |

Du må også ha **ett LED-telys**. Kassen er tilpasset IKEA SKATGÅS (Ø 39 mm, 21 mm høyt, oppladbart).
SKATGÅS-refillen (4 stk.) lades bare på laderen i SKATGÅS-settet. Ellers fungerer et LED-telys med fjernkontroll eller timer, og det er mest
praktisk. Velg gjerne et som lyser jevnt, ikke flimrer.

Utskriftsinnstillinger for panelet ligger i .3mf-filen: 0,12 mm lag, 100 % fyll, lav fart og
myk akselerasjon. Panelet er høyt og tynt, så det må ikke vingle. Hvit PLA er viktig fordi
farget eller gjennomsiktig PLA gir dårlig bilde. Ikke bytt plate eller materiale midt i printen.

`out/lithophane.stl` er ikke lagt inn i git, fordi den er 90 MB. Den samme modellen ligger i `lithophane.3mf`.

## Montering
1. Ta av lokket og skyv panelet ned i sporet foran. **Den glatte siden skal vende ut** mot den som ser på,
   og den ru siden med relieffet vender inn mot lyset.
2. Sett LED-telyset i koppen på sokkelen, skru det på og legg på lokket. Lokket holder toppen av panelet.
3. Hullet bak (Ø 8 mm) er til en USB-LED-kabel hvis du heller vil bruke det enn telys.

## Design
- `make_heightmap.py` gjør bildet om til høydekart: lyst = tynt (0,8 mm), mørkt = tykt (3,0 mm),
  med 4 mm tykk ramme. Bildet speilvendes slik at det ser riktig ut fra den glatte siden.
  Lokal kontrast er løftet så ansiktene skiller seg ut fra de mørke frakkene.
- LED-en sitter 45 mm bak midten av bildet. Midten får mye mer lys enn hjørnene, så panelet er
  litt tykkere i midten (`COMP_MAX_MM`) for å jevne det ut.
- Sporet holder 3 mm av den 6 mm brede rammen på alle fire sider: bunn og sider i kassen, toppen i lokket.
  Klaringen er `FIT_LOOSE`.
- Kassen og lokket bruker mål fra `_lamp.scad`, og panelmålene kommer fra `_litho_dims.scad`, som blir generert.

## Justering (etter testbiten)
Hold testbiten foran LED-telyset eller et vindu. Endre verdiene øverst i `make_heightmap.py`, og kjør så:
```
python3 projects/paris-lithophane-lamp/make_heightmap.py
scripts/build.sh projects/paris-lithophane-lamp
```
| Problem | Endre |
|---|---|
| For mørkt totalt / ansikter druknet | `T_MAX` ned (2,6), eller `GAMMA` opp (1,2–1,4) |
| Flatt, lite kontrast | `T_MAX` opp (3,2), eller `LOCAL_CONTRAST` opp |
| Midten for lys / hjørnene for mørke i lampa | `COMP_MAX_MM` opp (0,8) |
| Annen tekst i foten | `TEXT` i `_lamp.scad` (nå `"Paris 2018"`) |

## Gjetninger som bør sjekkes
| Verdi | Hvor | Gjetning | Slik måler du |
|---|---|---|---|
| `TEA_D` | `_lamp.scad` | 39 mm (SKATGÅS, IKEA-siden) | Diameteren på LED-telyset (skyvelære). Koppen har 1 mm klaring. |
| `TEA_LED_H` | `_lamp.scad` | 20 mm (SKATGÅS er 21 mm høyt) | Fra bunnen av telyset til lyspunktet. Avgjør at lyset treffer midt på bildet. |
| `COMP_MAX_MM` | `make_heightmap.py` | 0,5 mm | Se tabellen over, og juster etter at du har sett panelet tent. |

## Print log
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
| 2026-12-02 | v1 testbit (hvit PLA, stående) | Tydelig og fint bilde mot lys bakfra i mørkt rom. Relieffet er skarpt. | Ingen endring, print hele panelet |
