#!/usr/bin/env python3
"""Draws Textures/Sparkle.tga, the four-pointed twinkle for crowd control. Needs NumPy."""
import struct
from pathlib import Path

import numpy as np

SIZE = 32
axis = (np.arange(SIZE * 8) + .5) / (SIZE * 4) - 1          # drawn at 8x, then averaged down
x, y = np.meshgrid(abs(axis), abs(axis))
r = np.hypot(x, y)
points = np.exp(-(y / .075) ** 1.3) * np.clip(1 - x, 0, 1) ** 1.5
points += np.exp(-(x / .075) ** 1.3) * np.clip(1 - y, 0, 1) ** 1.5
light = points + 1.1 * np.exp(-(r / .17) ** 2) + .28 * np.exp(-(r / .38) ** 2) * np.clip(1 - r, 0, 1)
light = np.clip(light, 0, 1).reshape(SIZE, 8, SIZE, 8).mean((1, 3))
light[[0, -1]] = light[:, [0, -1]] = 0
pixels = np.full((SIZE, SIZE, 4), 255, np.uint8)
pixels[..., 3] = np.round(light * 255)
header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, SIZE, SIZE, 32, 8)
(Path(__file__).resolve().parents[1] / "Textures" / "Sparkle.tga").write_bytes(header + pixels.tobytes())
