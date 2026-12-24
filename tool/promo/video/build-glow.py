"""Schein #6B16ED, Spitze 25 %, mit gedithertem Alpha gegen Farbstufen (Banding)."""
import sys

import numpy as np
from PIL import Image
N = 2000
y, x = np.mgrid[0:N, 0:N]
r = np.hypot(x - (N - 1) / 2, y - (N - 1) / 2) / (N / 2)
g = np.clip((np.exp(-(r / 0.45) ** 2) - np.exp(-(1 / 0.45) ** 2)) / (1 - np.exp(-(1 / 0.45) ** 2)), 0, 1)
rng = np.random.default_rng(7)
a = g * 63.0                                   # 63/255 = 24,7 %
d = rng.random((N, N)) - rng.random((N, N))    # dreiecksverteilt, +-1 Stufe
a = np.clip(np.round(a + d * (g > 0.002)), 0, 63).astype(np.uint8)
img = np.empty((N, N, 4), np.uint8); img[..., :3] = (0x6B, 0x16, 0xED); img[..., 3] = a
Image.fromarray(img).save(sys.argv[1], optimize=True)
