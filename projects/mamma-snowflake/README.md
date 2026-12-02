# Familiesnøkrystall – julepynt til Mamma

**Type:** accessory (gave)  **Status:** designing – venter på navn  **Printer:** Prusa XL+ 2T

En hvit snøkrystall med én arm per familiemedlem. Navnet står i rødt langs armen, med et rødt hjerte
ytterst. Alle armene møtes i et rødt hjerte i midten der det står «Mamma». Hun er midtpunktet som
holder familien sammen. På baksiden står «God jul 2026», felt inn i flaten i rødt.

| Del | Fil | Materiale | Plate | Retning | Support |
|-----|-----|-----------|-------|---------|---------|
| Snøkrystall (2 farger) | `out/snowflake.3mf` | PLA, **hvit i hode 1, rød i hode 2** | Satin | bakside ned, flat | nei |

Ca. 102 × 121 × 3,2 mm med hempe, ca. 13 g PLA.

## Slik endrer du innholdet
Øverst i `snowflake.scad`:
- `names`: én arm per navn, i rekkefølge med klokka fra toppen (armen med hempe). 4–8 navn passer best.
  Lange navn krympes automatisk, men under ca. 3,5 mm bokstavhøyde (navn på mer enn ca. 10 tegn)
  blir teksten tynn. Bruk da kortnavn.
- `centre_text`: «Mamma».
- `back_lines`: teksten bak, én linje per element. `[]` gir ingen tekst.

Kjør så `scripts/build.sh projects/mamma-snowflake`.

## Print
1. Last **hvit PLA i hode 1** og **rød PLA i hode 2**. Delene er allerede fordelt på hodene i .3mf-en.
2. Bruk Satin-platen. Den glatte platen gir blank bakside og skarp rød tekst bak.
3. Åpne `out/snowflake.3mf` → **Slice**. Hvis rensetårnet (wipe tower) havner oppå snøkrystallen,
   dra det til siden.
4. Fargebyttene skjer bare i de 2 nederste lagene (teksten bak) og de 4 øverste (hjerter og navn).
   Resten er hvitt, så printen går raskt.
5. Tre et rødt silkebånd eller en tynn snor gjennom hempen.

Hvis den skal tåle mer, kan du øke `base_t` til 3,0 mm.

## Print log
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
