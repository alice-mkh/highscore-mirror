#!/bin/env python3

from math import sin, cos, pi, exp

LOWPASS_SIZE=3
KERNEL_SIZE=16

def blackman(i: int, kernel_size: int) -> float:
    x = 2.0 * pi * float(i) / float(kernel_size * 2)

    return 0.42659 - 0.49656 * cos(x) + 0.076849 * cos(2.0 * x)

# Sinc window
def luma_tap(i: int, kernel_size: int, resolution: float, sharpness: float, cutoff: float) -> float:
    to_angle = resolution + 1.0
    rolloff = 1.0 + sharpness * 0.032
    maxh = float(kernel_size * 2)
    pow_a_n = pow(rolloff, maxh)
    to_angle = pi / maxh * cutoff * (to_angle * to_angle + 1.0)

    x = float(i - kernel_size)
    angle = x * to_angle

    kernel = 0.0

    # instability occurs at center point with rolloff very close to 1.0
    if x > 1.056 or pow_a_n > 1.056 or pow_a_n < 0.981:
        rolloff_cos_a = rolloff * cos(angle)
        num = 1.0 - rolloff_cos_a - \
              pow_a_n * cos(maxh * angle) + \
              pow_a_n * rolloff * cos((maxh - 1.0) * angle)
        den = 1.0 - rolloff_cos_a - rolloff_cos_a + rolloff * rolloff
        dsf = num / den
        kernel = dsf - 0.5

    return kernel * blackman(i, kernel_size)

# Gaussian kernel
def chroma_tap(i: int, kernel_size: int, bleed: float) -> float:
    cutoff_factor = -0.03125
    cutoff = bleed
    if cutoff < 0.0:
        # keep extreme value accessible only near upper end of scale (1.0)
        cutoff *= cutoff
        cutoff *= cutoff
        cutoff *= cutoff
        cutoff *= -30.0 / 0.65

    cutoff = cutoff_factor - 0.65 * cutoff_factor * cutoff

    x = float(i - kernel_size)

    return exp(cutoff * x * x)

def gaussian(x: float, sigma: float) -> float:
  return exp(-x * x / (2.0 * sigma * sigma));

for i in range(0, LOWPASS_SIZE + 1):
    print('      coeffs[{}] = {:6f};'.format(i, gaussian(i + 1, 0.23)))

print()

for i in range(0, LOWPASS_SIZE + 1):
    print('      coeffs[{}] = {:6f};'.format(i, gaussian(i + 1, 0.46)))

print()

for i in range(0, LOWPASS_SIZE + 1):
    print('      coeffs[{}] = {:6f};'.format(i, gaussian(i + 1, 0.69)))

print()

for i in range(0, LOWPASS_SIZE + 1):
    print('      coeffs[{}] = {:6f};'.format(i, gaussian(i + 1, 0.92)))

print()

for i in range(0, KERNEL_SIZE + 1):
    print('      luma_filter[{}] = {:6f};'.format(i, luma_tap(i, KERNEL_SIZE, 0.5, 0.1, 0.125)))

print()

for i in range(0, KERNEL_SIZE + 1):
    print('      luma_filter[{}] = {:6f};'.format(i, luma_tap(i, KERNEL_SIZE, 1.0, 0.1, 0.115)))

print()

for i in range(0, KERNEL_SIZE + 1):
    print('      luma_filter[{}] = {:6f};'.format(i, luma_tap(i, KERNEL_SIZE, -0.1, 0.1, 0.2)))

print()

for i in range(0, KERNEL_SIZE + 1):
    print('      luma_filter[{}] = {:6f};'.format(i, luma_tap(i, KERNEL_SIZE, 0.0, 0.1, 0.2)))

print()

for i in range(0, KERNEL_SIZE + 1):
    print('  chroma_filter[{}] = {:9f};'.format(i, chroma_tap(i, KERNEL_SIZE, 0.0)))

print()

for i in range(0, KERNEL_SIZE + 1):
    print('  rgb_filter[{}] = {:9f};'.format(i, luma_tap(i, KERNEL_SIZE, 0.5, 0.1, 0.2)))

