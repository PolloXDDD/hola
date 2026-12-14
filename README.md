# OMEGA INFINITY — Cyclone V propagation experiment

Target: FPGA Vision Remote Lab C V 1 (5CEBA2F17C6). This is an unvalidated digital experiment, not a transistor-level electrical disconnect or a test that by itself establishes retrocausality.

## Design

The long route contains 64 LCELL buffers and 32 sampled taps. A shorter route contains two buffers and controls a final digital gate. Both routes are launched from the same register. SW0 (enable_in[0]) selects whether the short route is enabled; this setting is synchronized and latched before launch. The launch is high for 14 clock cycles, once per 1024 cycles. No oscillators, shorts, voltage changes or clock modifications are used.

Three raw tap words are captured at the following nominal times relative to launch: half a 74.25 MHz clock period (6.73 ns), one period (13.47 ns), and 13 periods (175 ns). Actual sampling skew and delays must be checked in the fitter and timing reports. The samples near transitions may contain metastability or bubbles. They are data only, not clocks or control signals.

## Build

GitHub Actions fetches the official board constraints from a pinned FPGA Vision reference commit and runs Quartus Lite 23.1. Download the artifact from the Actions run after a successful compile. It contains the candidate SOF and compilation/timing reports. Inspect the reports and confirm the chain survives fitting before any remote hardware use; follow the lab's rules and ask its maintainers if uncertain about acceptable designs. A successful build alone is not validation.

## Video readout

The first 1024 columns show 32 green/dark tiles (bright green = 1, dim green = 0; leftmost tile is tap 1). Top, middle and bottom bands of 180 active lines represent early, late and settled captures. The rightmost 256 columns encode mode in red, short path in green and gated output in blue. Remaining image lines pass through the input. Values are snapshots, not statistical aggregates.

Compare SW0 off and on with the same compiled binary. The digital gate blocks the final output, not electrical conduction upstream; the chain can still propagate in both conditions. SW0 is chosen before launch, so this experiment cannot establish a dependence on an independent future choice. It measures conventional physical propagation and illustrates the readout method.

The LCELL chain is intentionally used as an experimental measurement structure, not as a guaranteed timing element. Altera warns against relying on LCELL delays for production timing. Do not treat nominal clock times as measured node arrival times.

Board reference: https://github.com/Marco-Winzker/FPGA-Vision/tree/9677c5dea4c8b76514f2da8c9856205032259c01/FPGA-Design
Compiler container: https://github.com/raetro/sdk-docker-fpga
