# Klesvask-kasse (vaskemaskin → tørketrommel)

**Type:** accessory  **Status:** klar til print (ikke printet ennå)  **Printer:** Prusa XL+ 2T

| Del | Fil | Materiale | Plate | Retning | Support | Tid |
|-----|-----|-----------|-------|---------|---------|-----|
| Kasse | `out/crate.3mf` | PETG | Textured | bunnen ned | nei | ~20 t 20 min, ~780 g |

## Mål
Står på gulvet foran vaskemaskinen, går under de åpne dørene og skyves bort til tørketrommelen.

- Ytre mål 350 × 350 × 205 mm, ca. 22 liter til kanten (full vask stables litt over kanten).
- 2 mm vegger med rutemønster (45°, printes uten support), 5 mm tykk kant øverst.
- Gripeåpning under kanten på to motstående sider.
- Bunnen har 45° skråkant hele veien rundt, så kassa glir over flisfugene.

## Mål fra bildene (tommestokk, ±10 mm)
| Variabel i `crate.scad` | Hva | Verdi |
|---|---|---|
| `WASHER_DOOR_Z` | gulv → laveste punkt på vaskemaskindøra (hengslet venstre) | 220 |
| `DRYER_DOOR_Z` | gulv → laveste punkt på tørketrommeldøra (hengslet høyre) | 235 |
| `WASHER_LIP_Z` | gulv → nederste kant av åpningen, vaskemaskin | 300 |
| `DRYER_LIP_Z` | gulv → nederste kant av åpningen, tørketrommel | 370 |

Høyden er laveste dør minus 15 mm klaring = 205 mm. **Sjekk før print:** hold tommestokken under
den åpne vaskemaskindøra; det må være minst 21 cm fritt. Er det mindre, endre `WASHER_DOOR_Z` og bygg på nytt.

## Print
- Åpne `out/crate.3mf` i PrusaSlicer. PETG på textured-platen, ingen limstift nødvendig.
- 0,3 mm lag (20 t i stedet for 28 t med 0,2 mm), 3 perimetre, ingen support.
- Kassa fyller nesten hele platen (350 av 360 mm): la den stå midt på.

## Printlogg
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
