# Screen-Space Perceptual Rendering of Human Skin

CSC-52084-EP Image Synthesis — Namil Kim

Real-time screen-space subsurface scattering (SSS) for human skin rendering, implemented in WebGPU.

Based on Jimenez et al. 2009 and d'Eon et al. 2007.

## Live Demo

https://csc52084.namilk.im

## Run Locally

```
python3 -m http.server 8000
```

Open http://localhost:8000 in Google Chrome (WebGPU required).

## Features

- G-Buffer MRT (Diffuse, Specular, Depth, Matte)
- Separable SSS blur (Jimenez 2015, 11-sample kernel)
- 6-Gaussian SSS blur (d'Eon 2007, per-channel scattering)
- GGX PBR / Blinn-Phong BRDF (switchable)
- Bloom (bright extract + separable Gaussian blur)
- Reinhard tone mapping + sRGB gamma
- Albedo texture (Lee Perry-Smith head, CC BY 3.0)
- Interactive controls for all parameters
- Debug views for G-Buffer channels

## References

- Jimenez, J. et al. 2009. Screen-Space Perceptual Rendering of Human Skin. *ACM TAP* 6(4).
- Jimenez, J. et al. 2015. Separable Subsurface Scattering. *CGF* 34(6).
- d'Eon, E. et al. 2007. Efficient Rendering of Human Skin. *EGSR*.
