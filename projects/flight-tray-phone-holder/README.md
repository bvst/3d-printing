# Mobilholder for flysete (klemmes på det sammenslåtte bordet)

**Type:** accessory  **Status:** v1 – klar til første print  **Printer:** Prusa XL+ 2T

| Del | Fil | Materiale | Plate | Retning | Support |
|-----|-----|-----------|-------|---------|---------|
| Holder | `out/holder.3mf` | **PETG** | **Textured** | på siden (S-profilen flatt på platen, 60 mm høy) | nei |

Ca. 25–30 g og rundt 1,5 time. PETG fordi PLA kan bli mykt i varmen i Thailand (bil, sol).
Retningen gjør at lagene går langs belastningen, så holderen ikke kan sprekke langs et lag.

![Slik sitter den](out/illustration.png)

## Slik brukes den
1. Slå ned bordet.
2. Legg den tynne tungen mot seteryggen, med «kroken» over bordets **øvre kant**.
   Sett den til **siden for låsen** i midten.
3. Slå opp bordet og lås det. Bordet holder tungen fast.
4. Sett mobilen **liggende** på hylla, med baksiden mot holderen.

Fungerer ikke på seter der bordet ligger i armlenet (første rad og noen premium-seter).

## Design
- Tunge 1,8 mm (bordet skal fortsatt kunne låses), bro over bordkanten, framben og hylle med kant.
- Plass til bordet: **28 mm** (`tray_t`, **GUESS**). Vanlige bord er ca. 15–25 mm. Det gjør ikke
  noe om det er litt slark: mobilen trekker holderen inntil bordet.
- Hylla er laget til Pixel 10a **i TPU-dekselet** fra `projects/pixel-10a-case`
  (13,6 mm tykt; hyllespor 15,4 mm). Hylla er 60 mm bred; mobilen stikker ut på hver side.

| Variabel | Hva | Verdi |
|---|---|---|
| `device_t` | Mobil + deksel, tykkelse | 13,6 (fra dekseldesignet) |
| `tray_t` | Plass til flybordet | 28 – **GUESS**, kan ikke måles før du sitter på flyet |

## Print log
| Dato | Versjon | Resultat | Endring til neste |
|------|---------|----------|-------------------|
