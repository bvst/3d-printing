#!/usr/bin/env python3
"""A4 measuring sheet (1:1) for the Pixel 10a case. Writes out/maleark_A4.pdf.
Usage: python3 measure_sheet.py"""
import os
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.pdfgen import canvas

PHONE_W, PHONE_H, CORNER_GUESS = 73.0, 153.9, 9.5     # Google spec + guess
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "out", "maleark_A4.pdf")
PAGE_H = 297

c = canvas.Canvas(OUT, pagesize=A4)
c.setTitle("Pixel 10a maleark")
def Y(y): return (PAGE_H - y) * mm            # measure from the top of the page, in mm
def line(x1, y1, x2, y2, w=0.2): c.setLineWidth(w); c.line(x1*mm, Y(y1), x2*mm, Y(y2))
def text(x, y, s, size=8, bold=False, anchor="l"):
    c.setFont("Helvetica-Bold" if bold else "Helvetica", size)
    {"l": c.drawString, "c": c.drawCentredString, "r": c.drawRightString}[anchor](x*mm, Y(y), s)

def ruler(x, y, length, direction="down", label_side="right", start=0):
    """mm ruler starting at (x, y). Ticks 1 mm, longer at 5 and 10, numbers every 10."""
    for i in range(int(length) + 1):
        t = 4 if i % 10 == 0 else 2.5 if i % 5 == 0 else 1.5
        s = 1 if label_side in ("right", "below") else -1
        if direction == "down":
            line(x, y + i, x + s*t, y + i, 0.15)
            if i % 10 == 0: text(x + s*5.2, y + i + 1, str(start + i), 6, anchor="l" if s > 0 else "r")
        else:
            line(x + i, y, x + i, y + s*t, 0.15)
            if i % 10 == 0: text(x + i, y + s*6.5 + (1.5 if s > 0 else 0), str(start + i), 6, anchor="c")
    if direction == "down": line(x, y, x, y + length, 0.3)
    else: line(x, y, x + length, y, 0.3)

# ---------- Header ----------
text(10, 12, "Pixel 10a - måleark for deksel (1:1)", 14, True)
text(10, 18, "Skriv ut i 100 % / «Faktisk størrelse» - IKKE «Tilpass til side». Sjekk linjen til høyre: den skal være nøyaktig 100 mm.", 7.5)
line(100, 24, 200, 24, 0.6); line(100, 22, 100, 26, 0.6); line(200, 22, 200, 26, 0.6)
text(150, 28, "100 mm (mål med skyvelære / linjal)", 7, anchor="c")

# ---------- Phone outline with side rulers ----------
px, py = 22, 40
c.setLineWidth(0.4); c.setDash(3, 2)
c.roundRect(px*mm, Y(py + PHONE_H), PHONE_W*mm, PHONE_H*mm, CORNER_GUESS*mm)
c.setDash()
text(px + PHONE_W/2, py - 5, "TOPP", 8, True, "c")
line(px + PHONE_W/2, py - 3.5, px + PHONE_W/2, py - 0.5, 0.4)
text(px + PHONE_W/2, py + PHONE_H/2 - 6, "Legg telefonen her,", 8, anchor="c")
text(px + PHONE_W/2, py + PHONE_H/2 - 1.5, "SKJERMEN OPP,", 8, True, "c")
text(px + PHONE_W/2, py + PHONE_H/2 + 3, "toppen mot «TOPP».", 8, anchor="c")
text(px + PHONE_W/2, py + PHONE_H/2 + 10, "Stiplet linje = offisielt mål", 6.5, anchor="c")
text(px + PHONE_W/2, py + PHONE_H/2 + 13.5, "73,0 x 153,9 mm", 6.5, anchor="c")
# right ruler (buttons) and left ruler (SIM), 0 = top edge of the phone
ruler(px + PHONE_W + 1.5, py, 154, "down", "right")
text(px + PHONE_W + 3, py - 3, "Knapper (mm fra toppen)", 6.5, True)
ruler(px - 1.5, py, 154, "down", "left")
text(px - 3, py - 3, "SIM", 6.5, True, "r")
# bottom ruler centred on the phone (USB-C / speaker positions)
for i in range(-36, 37):
    t = 4 if i % 10 == 0 else 2.5 if i % 5 == 0 else 1.5
    line(px + PHONE_W/2 + i, py + PHONE_H + 1.5, px + PHONE_W/2 + i, py + PHONE_H + 1.5 + t, 0.15)
    if i % 10 == 0: text(px + PHONE_W/2 + i, py + PHONE_H + 9, str(i), 6, anchor="c")
line(px + PHONE_W/2 - 36, py + PHONE_H + 1.5, px + PHONE_W/2 + 36, py + PHONE_H + 1.5, 0.3)
text(px + PHONE_W/2, py + PHONE_H + 13, "Bunn: 0 = midten (USB-C)", 6.5, True, "c")

# ---------- Corner radius gauge ----------
gx, gy = 128, 40
text(gx, gy - 4, "Hjørneradius", 9, True)
text(gx, gy + 1, "Legg et hjørne av telefonen oppå hvert felt, kant i kant.", 7)
text(gx, gy + 4.5, "Hvilket avrundet hjørne følger telefonen best?", 7)
size, gap = 20, 5
for i, r in enumerate(range(7, 15)):
    col, row = i % 3, i // 3
    x0, y0 = gx + col * (size + gap), gy + 10 + row * (size + 9)
    p = c.beginPath()            # square with rounded top-left corner of radius r
    p.moveTo((x0 + r)*mm, Y(y0)); p.lineTo((x0 + size)*mm, Y(y0))
    p.lineTo((x0 + size)*mm, Y(y0 + size)); p.lineTo(x0*mm, Y(y0 + size)); p.lineTo(x0*mm, Y(y0 + r))
    p.arcTo(x0*mm, Y(y0 + 2*r), (x0 + 2*r)*mm, Y(y0), startAng=180, extent=-90)
    p.close()
    c.setFillGray(0.85); c.setLineWidth(0.4); c.drawPath(p, stroke=1, fill=1); c.setFillGray(0)
    text(x0 + size/2 + 2, y0 + size/2 + 2, f"r = {r}", 7, True, "c")
# ---------- Cut-out rulers ----------
ry = 145
text(128, ry - 9, "Linjaler for kamera (klipp ut)", 9, True)
text(128, ry - 5, "Legg 0-enden kant i kant med telefonens topp / side.", 7)
for k, (ln, yy) in enumerate([(70, ry), (70, ry + 16)]):
    c.setDash(1, 1.5); c.setLineWidth(0.2)
    c.rect(128*mm, Y(yy + 11), (ln + 2)*mm, 11*mm); c.setDash()
    ruler(128, yy, ln, "right", "below")

# ---------- Fill-in table ----------
ty = 186
text(128, ty, "Skriv ned (mm)", 9, True)
rows = [("Av/på: topp -> midten", ""), ("Av/på: lengde", ""), ("Volum: topp -> midten", ""),
        ("Volum: lengde", ""), ("Kamera: topp -> kamerafelt", ""), ("Kamera: side -> kamerafelt", ""),
        ("Kamerafelt bredde / høyde (m/blits)", ""), ("Kamera på knappesiden? (ja/nei)", ""),
        ("Hjørneradius", ""), ("USB-C / høyttaler fra midten", "")]
for i, (a, _) in enumerate(rows):
    yy = ty + 6 + i * 5.6
    text(128, yy, a, 7); line(176, yy + 0.8, 200, yy + 0.8, 0.2)

text(10, 290, "Lag: projects/pixel-10a-case/measure_sheet.py  ·  Del målene med Claude, så oppdateres case.scad.", 6)
c.showPage(); c.save()
print("wrote", OUT)
