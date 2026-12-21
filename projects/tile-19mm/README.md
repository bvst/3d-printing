# Flis 19 × 19 mm

**Type:** replica  **Status:** klar til print  **Materiale:** PLA  **Printer:** Prusa XL+ 2T

| Del | Fil | Materiale | Plate | Retning | Support | Tid |
|-----|-----|-----------|-------|---------|---------|-----|
| **30 fliser (6 × 5)** | `out/tile_x30.3mf` | PLA | Satin | forsenkningen opp | nei | ~1 t 20 min (+ ~5 min oppstart), ~38 g |
| 1 flis | `out/tile.3mf` | PLA | Satin | forsenkningen opp | nei | ~3 min (+ ~5 min oppstart), ~1,3 g |

## Mål
- Fra eierens `tile.stl` (lagret som `original_tile.stl`), skalert likt i alle retninger til **19 × 19 mm**.
  Tykkelsen følger med: **3,0 mm**.
- Avrundede hjørner r = 0,72 mm. Rund forsenkning i den ene flaten: Ø13,8 mm, 0,42 mm dyp.
- Originalfila hadde hull i mesh-et (i forsenkningen), så flisen er bygget opp på nytt i `tile.scad`
  med de samme målene. Den 0,08 mm lille kantavrundingen øverst/nederst er utelatt (mindre enn ett lag).
- Annen størrelse: endre `width` i `tile.scad` og kjør `scripts/build.sh projects/tile-19mm`.

## Print
- Åpne `out/tile_x30.3mf` i PrusaSlicer: 30 fliser med 5 mm mellomrom (139 × 115 mm, midt på platen).
  Annet antall: endre `nx`/`ny` i `tile_x30.scad`. 100 fliser (10 × 10) får plass, men tar ~4,5 t.
- `out/tile_x13.3mf`: de siste 13 (104 ønsket, 91 printet), ~35 min.
- Geometri og mål ligger i `_tile.scad`; `tile.scad`, `tile_x30.scad` og `tile_x13.scad` bruker den.
- Flisen ligger med den flate siden ned på satin-platen (blank, jevn overflate) og forsenkningen opp,
  så ingen bro eller support trengs.
- 3 perimetre, 100 % fyll (rectilinear): like raskt for en så liten del, og solid.

## Printlogg
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
