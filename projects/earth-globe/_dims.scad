// Shared dimensions for the whole globe. build_globe.py reads the plain "name = number;" lines too.
// ---------- Real-world values (WGS84 + ETOPO 2022) --------------
EARTH_A_M   = 6378137;     // equatorial radius, m
EARTH_B_M   = 6356752.3;   // polar radius, m (21 km less: the real flattening is kept at true scale)
AXIS_TILT   = 23.4;        // degrees

// ---------- Design choices --------------------------------------
GLOBE_D     = 200;   // equatorial diameter at sea level, mm
RELIEF_X    = 30;    // heights and depths are exaggerated this many times (1 = true scale, invisible)
COAST_STEP  = 0.4;   // extra drop at the shoreline so coasts are readable, mm (0 = off)

// Dowels that line up the two halves (uneven angles: they only fit one way)
DOWEL_D     = 6;
DOWEL_L     = 16;
DOWEL_FIT   = 0.35;  // total extra on the hole
DOWEL_R     = 72;    // distance from the axis
DOWEL_A1    = 0;
DOWEL_A2    = 120;
DOWEL_A3    = 215;

// Post up through the south pole
POST_D      = 14;
POST_FIT    = 0.5;   // total extra on the hole: turns freely
POST_IN     = 45;    // depth of the hole, measured from sea level at the pole
BASE_GAP    = 10;    // air between globe and base

// Hidden ribs around the post hole (see build_globe.py)
RIB_N       = 3;
RIB_SLOT    = 0.15;  // must stay above 0.1 or the slicer closes it
RIB_R       = 42;    // ribs reach this far from the axis
RIB_TOP     = 82;    // and this high above the cut face
