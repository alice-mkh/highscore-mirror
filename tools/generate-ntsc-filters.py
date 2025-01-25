#!/bin/env python3

from math import sin, cos, pi

# Lanczos kernel
def luma_tap(i: int, taps: int, a: float, b: float) -> float:
  x = float(taps - i) * b

  if i == taps:
    return 1.0

  return a * sin(pi*x) * sin(pi*x/a) / (pi*x)**2

# Flat top window function
def chroma_tap(i: int, taps: int, a0: float, a1: float, a2: float, a3: float, a4: float) -> float:
  x = 0.5 - float(i) / float(taps * 2)

  return (a0 +
          a1 * cos(2.0 * pi * x) +
          a2 * cos(4.0 * pi * x) +
          a3 * cos(6.0 * pi * x) +
          a4 * cos(8.0 * pi * x))

LUMA_TAPS_320 = 24
LUMA_TAPS_256 = 24
CHROMA_TAPS = 24

for i in range(0, LUMA_TAPS_320 + 1):
    print('    luma_filter[{}] = {:6f};'.format(i, luma_tap(i, LUMA_TAPS_320, 3.0, 0.155)))

print()

for i in range(0, LUMA_TAPS_256 + 1):
    print('    luma_filter[{}] = {:6f};'.format(i, luma_tap(i, LUMA_TAPS_256, 3.0, 0.155 / 256.0 * 320.0)))

print()

for i in range(0, CHROMA_TAPS + 1):
    print('  chroma_filter[{}] = {:9f};'.format(i, chroma_tap(i, CHROMA_TAPS, 0.22, 0.42, 0.277, 0.0835, 0.00694)))
