#!/usr/bin/env python3
"""Photo -> lithophane heightmaps for OpenSCAD surface().

Run from anywhere:  python3 projects/paris-lithophane-lamp/make_heightmap.py
Writes (next to this script):
  heightmap.png        full panel (image + frame), mirrored so the FLAT side faces the viewer
  heightmap_test.png   small test piece (the faces) to check contrast before the long print
  _litho_dims.scad     sizes for lithophane*.scad and lamp_box.scad (generated, do not edit)
  out/lit_preview.png  rough simulation of how the lit panel will look

Pixel value -> thickness: thickness = value/255 * T_FRAME (surface() gives 0..100, scaled in .scad).
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter, ImageOps

HERE = Path(__file__).resolve().parent

# ---- Design: lithophane ----
PHOTO      = HERE / "photo.jpg"
CROP       = None         # (left, top, right, bottom) in photo pixels; None = whole (square) photo
IMG_MM     = 120.0        # visible image size (square), mm
BORDER_MM  = 6.0          # solid frame around the image (3 mm of it sits in the grooves)
PIX_MM     = 0.2          # mm per heightmap pixel (0.2 ~ half a 0.4 nozzle line: plenty of detail)
T_MIN      = 0.8          # thinnest = brightest (sky)        2 lines of 0.4 -> still strong
T_MAX      = 3.0          # thickest = darkest (coats, hats)
T_FRAME    = 4.0          # frame thickness (opaque-ish, stiff, slides in the box grooves)
AUTOCONTRAST_CUTOFF = 0.5 # % of darkest/brightest pixels clipped
LOCAL_CONTRAST = (40, 60) # unsharp mask (radius px, percent): lifts faces out of the dark coats
GAMMA      = 1.0          # >1 = brighter midtones, <1 = darker midtones

# ---- Design: light compensation ----
# The LED sits behind the middle of the panel, so the centre gets much more light than the
# corners. Add extra thickness in the centre, fading to 0 at the corners.
LIGHT_DIST_MM = 45.0      # LED -> panel distance (matches lamp_box.scad)
COMP_MAX_MM   = 0.5       # GUESS - verify: extra thickness at the centre. Tune after the first print.

# ---- Design: test piece ----
TEST_CENTER = (1250, 1150)   # photo pixels: centre of the two faces
TEST_IMG_MM = 40.0
TEST_BORDER_MM = 3.0


def load_gray():
    img = Image.open(PHOTO)
    img = ImageOps.exif_transpose(img).convert("L")
    if CROP:
        img = img.crop(CROP)
    return img


def enhance(img):
    img = ImageOps.autocontrast(img, cutoff=AUTOCONTRAST_CUTOFF)
    img = img.filter(ImageFilter.UnsharpMask(radius=LOCAL_CONTRAST[0], percent=LOCAL_CONTRAST[1], threshold=0))
    a = np.asarray(img, dtype=np.float64) / 255.0
    return np.clip(a, 0, 1) ** (1.0 / GAMMA)


def thickness(lum, comp_max):
    """lum: 0..1 brightness (image space). Linear mapping bright->thin, dark->thick."""
    t = T_MIN + (T_MAX - T_MIN) * (1.0 - lum)
    if comp_max > 0:
        lnf = np.log(falloff(lum.shape[0]))
        t = t + comp_max * (lnf - lnf.min()) / (-lnf.min())
    return t


def panel(img_gray, img_mm, border_mm, comp_max):
    n_img = int(round(img_mm / PIX_MM))
    n_b = int(round(border_mm / PIX_MM))
    lum = enhance(img_gray.resize((n_img, n_img), Image.LANCZOS))
    t_img = thickness(lum, comp_max)
    n = n_img + 2 * n_b + 1                 # surface(): N pixels span (N-1) * PIX_MM
    t = np.full((n, n), T_FRAME)
    t[n_b:n_b + n_img, n_b:n_b + n_img] = t_img
    return t


def save_heightmap(t, name):
    v = np.clip(np.round(t / T_FRAME * 255), 0, 255).astype(np.uint8)
    # Mirror left-right: the model is viewed from its flat (bottom) side.
    Image.fromarray(v[:, ::-1]).save(HERE / name)
    return v.shape[0]


def falloff(n):
    """Relative light on the panel from a point LED LIGHT_DIST_MM behind its centre (1 = centre)."""
    c = (np.arange(n) - (n - 1) / 2) * PIX_MM
    rho2 = c[None, :] ** 2 + c[:, None] ** 2
    return (LIGHT_DIST_MM ** 2 / (LIGHT_DIST_MM ** 2 + rho2)) ** 1.5


def lit_preview(t, path, k=1.6, bounce=0.3):
    """Very rough view of the lit panel in the box: Beer-Lambert (k = 1/mm, GUESS), point LED
    plus some light bounced off the white box walls, warm LED tint."""
    tr = np.exp(-k * t) * (bounce + (1 - bounce) * falloff(t.shape[0]))
    tr = tr / tr.max()
    g = tr ** (1 / 2.2)
    rgb = np.stack([g * 255, g * 225, g * 170], axis=-1).clip(0, 255).astype(np.uint8)
    Image.fromarray(rgb).save(path)


def main():
    gray = load_gray()
    t_full = panel(gray, IMG_MM, BORDER_MM, COMP_MAX_MM)
    n_full = save_heightmap(t_full, "heightmap.png")

    w, h = gray.size
    s = TEST_IMG_MM / IMG_MM * w           # same scale as the full panel
    cx, cy = TEST_CENTER
    box = (int(cx - s / 2), int(cy - s / 2), int(cx + s / 2), int(cy + s / 2))
    # Enhance the whole photo first, then crop, so the test piece matches the full panel.
    full_enh = Image.fromarray((enhance(gray) * 255).astype(np.uint8))
    test_lum = full_enh.crop(box)
    n_img = int(round(TEST_IMG_MM / PIX_MM)); n_b = int(round(TEST_BORDER_MM / PIX_MM))
    lum = np.asarray(test_lum.resize((n_img, n_img), Image.LANCZOS), dtype=np.float64) / 255
    n_test = n_img + 2 * n_b + 1
    t_test = np.full((n_test, n_test), T_FRAME)
    t_test[n_b:n_b + n_img, n_b:n_b + n_img] = thickness(lum, 0)
    save_heightmap(t_test, "heightmap_test.png")

    (HERE / "out").mkdir(exist_ok=True)
    lit_preview(t_full, HERE / "out" / "lit_preview.png")

    (HERE / "_litho_dims.scad").write_text(
        "// GENERATED by make_heightmap.py - edit the values there, then re-run it.\n"
        f"PIX_MM = {PIX_MM};\n"
        f"T_FRAME = {T_FRAME};\n"
        f"LIGHT_DIST_MM = {LIGHT_DIST_MM};\n"
        f"PANEL_N = {n_full};      // heightmap.png is PANEL_N x PANEL_N\n"
        f"PANEL_W = {(n_full - 1) * PIX_MM:.3f};\n"
        f"BORDER_MM = {BORDER_MM};\n"
        f"TEST_N = {n_test};\n"
        f"TEST_W = {(n_test - 1) * PIX_MM:.3f};\n")
    print(f"panel {(n_full - 1) * PIX_MM:.1f} mm ({n_full} px), test {(n_test - 1) * PIX_MM:.1f} mm, "
          f"thickness {t_full.min():.2f}..{t_full.max():.2f} mm")


if __name__ == "__main__":
    main()
