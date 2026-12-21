# Flis 19 × 19 mm

**Type:** replica  **Status:** klar til print  **Materiale:** PLA  **Printer:** Prusa XL+ 2T

| Del | Fil | Materiale | Plate | Retning | Support | Tid |
|-----|-----|-----------|-------|---------|---------|-----|
| Flis | `out/tile.3mf` | PLA | Satin | forsenkningen opp | nei | ~3 min (+ ~5 min oppstart), ~1,3 g |

## Mål
- Fra eierens `tile.stl` (lagret som `original_tile.stl`), skalert likt i alle retninger til **19 × 19 mm**.
  Tykkelsen følger med: **3,0 mm**.
- Avrundede hjørner r = 0,72 mm. Rund forsenkning i den ene flaten: Ø13,8 mm, 0,42 mm dyp.
- Originalfila hadde hull i mesh-et (i forsenkningen), så flisen er bygget opp på nytt i `tile.scad`
  med de samme målene. Den 0,08 mm lille kantavrundingen øverst/nederst er utelatt (mindre enn ett lag).
- Annen størrelse: endre `width` i `tile.scad` og kjør `scripts/build.sh projects/tile-19mm`.

## Print
- Åpne `out/tile.3mf` i PrusaSlicer. Flere fliser: høyreklikk → «Increase instances».
- Flisen ligger med den flate siden ned på satin-platen (blank, jevn overflate) og forsenkningen opp,
  så ingen bro eller support trengs.
- 3 perimetre, 100 % fyll (rectilinear): like raskt for en så liten del, og solid.

## Printlogg
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
