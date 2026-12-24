# Real-time image filters on FPGA (OV7670 to VGA)

## About the project
This is a real-time image filtering system written in Verilog for the Artix-7 FPGA on a
Nexys A7-100T board. It takes video from an OV7670 camera, stores a frame in block RAM and
displays it on a VGA monitor at 640x480. Switches select between the original picture and
15 filters, including grayscale, sepia, blur, median, sharpen and Sobel edge detection.
A split-screen mode compares the original with the filtered image.

## How I developed it
I started with a camera-to-VGA design and removed its colour adjustment switches. I then
added filters with AI assistance (Claude), keeping the stored frame untouched and filtering
it on the way to the screen, so switching is instant.

The work progressed in stages:
1. Filters that need only one pixel, such as grayscale and negative.
2. Mirror and pixelate, which change the address being read.
3. A 3x3 window built from two line buffers, used for blur, sharpen, median and edge detection.
4. The cartoon effect, split screen and on-screen filter names.

Each filter sits in its own module and takes two clock cycles, so changing filters never
shifts the picture. The filter output was checked in simulation against a Python reference
model, pixel by pixel, excluding the on-screen label. I then ran synthesis and
implementation in Vivado.

![Simulated output of each filter](docs/filters_preview.png)

*Images are from RTL simulation on a generated test picture with added noise, not photos of a monitor.*

## Status
| Stage | State |
|---|---|
| RTL simulation of the VGA and filter path | passing, pixel-exact against a Python model |
| Vivado synthesis | run |
| Vivado implementation | run |
| Test on the board | not yet done |

## Architecture
```
OV7670 --> cam_capture --> mem_bram (one 640x480x12 frame) --> vga_top --> VGA
  ^                                                              |
cam_init (SCCB)                 window3x3 --> filter modules --> mux --> label
```
- The frame buffer keeps the untouched picture and filters run on read-out, so switching is instant.
- Two line buffers form a sliding 3x3 window: one pixel per clock at 25 MHz, no second frame buffer.
- Every filter takes 2 clocks, so changing filter never shifts the picture.
- The buffer is read 6 pixels and 1 line ahead of the screen to hide the pipeline delay.
- Integer arithmetic only: for example, divide by 9 is done as `* 57 >> 9`.

## Controls
| Input | Action |
|---|---|
| SW3..SW0 | filter number |
| SW15 | split screen: original left, filtered right |
| BTNC | reset and set up the camera again |

| # | Filter | # | Filter |
|---|---|---|---|
| 0 | Original | 8 | Box blur |
| 1 | Grayscale | 9 | Gaussian blur |
| 2 | Negative | 10 | Median |
| 3 | Sepia | 11 | Sharpen |
| 4 | Threshold | 12 | Sobel edge |
| 5 | Posterize | 13 | Laplacian |
| 6 | Pixelate | 14 | Emboss |
| 7 | Mirror | 15 | Cartoon (Gaussian + Sobel) |

