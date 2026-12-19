# 4-entry synchronous FIFO

A Verilog FIFO that stores up to four 8-bit values and reads them in the order they were written. The self-checking testbench uses the FIFO's public inputs and outputs.

| File | Purpose |
| --- | --- |
| `fifo.v` | FIFO design with one clock and synchronous active-high reset |
| `fifo_tb.v` | Directed simulation tests that stop on the first mismatch |
| `clock_demo.v` | Standalone clock exercise from the first project step |

## Run the simulation

Open a terminal in this folder with Icarus Verilog available on PATH.

```powershell
iverilog -g2012 -s fifo_tb -o fifo_tb.vvp fifo.v fifo_tb.v
vvp fifo_tb.vvp
```

For the Windows installation at `E:\iverilog`, use the full executable paths.

```powershell
& 'E:\iverilog\bin\iverilog.exe' -g2012 -s fifo_tb -o fifo_tb.vvp fifo.v fifo_tb.v
& 'E:\iverilog\bin\vvp.exe' .\fifo_tb.vvp
```

The last test message should be `PASS: all FIFO tests`. To save a waveform for viewing in GTKWave, add `+waves` after `fifo_tb.vvp` in the simulation command. This creates `fifo.vcd`.

## Interface behavior

Requests are sampled at the rising clock edge. Reset takes priority and sets the FIFO empty and `data_out` to zero. An accepted write stores `data_in`. An accepted read registers the oldest queued value on `data_out`, which holds that value until the next accepted read or reset.

| Occupancy before the rising edge | Write request accepted | Read request accepted |
| --- | --- | --- |
| Empty (0 entries) | Yes | No |
| 1–3 entries | Yes | Yes |
| Full (4 entries) | No | Yes |

When both requests are accepted at the same edge, one value enters and one leaves, so occupancy stays the same. Each two-bit pointer wraps from slot 3 to slot 0. A three-bit count distinguishes empty and full even when the pointers match.

## What the testbench checks

- Writes `10` and `20` and reads them back in that order.
- Attempts a read while empty and checks that the previous output holds.
- Fills the FIFO, attempts an extra write, reuses freed slots, and checks the exact read order.
- Requests reads and writes together at empty, full, and intermediate occupancy.
- Resets a FIFO with queued data while both requests are asserted, then checks that it can accept and return a new value.
