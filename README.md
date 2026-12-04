# 2-Bit Signed Calculator on an Artix-7 FPGA

A 2-bit add/subtract calculator written in structural Verilog and run on a Digilent Nexys 4 DDR
(Xilinx Artix-7). Two 2-bit operands come in on slide switches; the result appears as a
**sign-magnitude** value: magnitude on 7-segment display #0, sign on an LED.

Built for the ENES 246 digital logic lab (Lab H, Week 4) as a three-person lab team.

**Portfolio:** [affanfahimkhan.vercel.app](https://affanfahimkhan.vercel.app/?chip=fpga&project=fpga-calculator)

![1 − 3 on the board: the display shows 2 and the sign LED is lit](images/01-test9-1-minus-3.jpg)

## How it works

```
A[1:0] ─┐
B[1:0] ─┼─► TwoBitAddSub ──► C2 S1 S0 ─┐
Add_Sub ┘   (complement + 2× FA)        ├─► Correcting ─► C2out S1out S0out ─► Decoder ─► SegA..SegG
        └─► MagCom ──► OALB (A < B) ────┘                 Sign ─► LED
                                                           Display ─► Anode1..7 = 1 (digits off)
```

| Module | Role |
|---|---|
| `Full_Adder` | `S = A ⊕ B ⊕ Cin`, `Co = AB + Cin(A ⊕ B)` |
| `Comp` | XORs B with `Add_Sub`: passes B for addition, inverts it for subtraction |
| `TwoBitAddSub` | Ripple-carry adder; `Add_Sub` doubles as the carry-in, so subtraction is A + B̄ + 1 (two's complement) |
| `MagCom` | Magnitude comparator, `OALB = 1` when A < B |
| `Correcting` | Turns the two's-complement result into sign-magnitude (see below) |
| `Decoder` | BCD to 7-segment (active-low) from a minimised truth table |
| `Display` | Holds anodes 1–7 high so only digit 0 lights |
| `Calculate` | Top level that wires everything together |

### Correcting a negative result

When subtracting with A < B, the 2-bit adder gives the two's complement of the answer
(e.g. 1 − 3 → `10`). The `Correcting` module:

- sets `Sign = Add_Sub · OALB`;
- passes the result back through a second `TwoBitAddSub` computing `0 − S` when `Sign = 1`,
  which negates it back to a positive magnitude (`10` → `10` = 2);
- clears the carry bit for subtraction (`C2out = C2 · ¬(Add_Sub · ¬OALB)`), because during
  subtraction a carry-out means "no borrow", not a value of 4.

### 7-segment decoder

Minimised from the truth table (digits 0–9 valid, 10–15 don't-care), active-low segments:

```
SegA = BC'D' + W'B'C'D          SegE = D + BC'
SegB = BC'D + BCD'              SegF = B'C + CD + W'B'D
SegC = B'CD'                    SegG = W'B'C' + BCD
SegD = W'B'C'D + BC'D' + BCD
```

`W` is tied low because the largest magnitude is 6.

## Board I/O (Nexys 4 DDR)

| Signal | Pin | Board | | Signal | Pin | Board |
|---|---|---|---|---|---|---|
| A0 | J15 | SW0 | | S0out | H17 | LD0 |
| A1 | L16 | SW1 | | S1out | K15 | LD1 |
| B0 | M13 | SW2 | | C2out | J13 | LD2 |
| B1 | R15 | SW3 | | Sign | R18 | LD4 |
| Add_Sub | V10 | SW15 | | SegA–G | T10 R10 K16 K13 P15 T11 L18 | Digit 0 cathodes |
| | | | | Anode1–7 | J18 T9 J14 P14 T14 K2 U13 | Held high |

Full constraints: [constraints/nexys4ddr.xdc](constraints/nexys4ddr.xdc).

## Results on hardware

Measured on the board (`Add_Sub` = 1 means subtract):

| A | B | Op | Sign | Display |
|---|---|---|---|---|
| 0 | 0 | + | 0 | 0 |
| 0 | 1 | + | 0 | 1 |
| 1 | 1 | + | 0 | 2 |
| 1 | 2 | + | 0 | 3 |
| 2 | 2 | + | 0 | 4 |
| 2 | 3 | + | 0 | 5 |
| 3 | 3 | + | 0 | 6 |
| 3 | 3 | − | 0 | 0 |
| 0 | 3 | − | 1 | 3 |
| 1 | 3 | − | 1 | 2 |
| 2 | 3 | − | 1 | 1 |

| 1 + 2 = 3 | 3 − 3 = 0 | Decoder RTL schematic (Vivado) |
|---|---|---|
| ![](images/02-test3-1-plus-2.jpg) | ![](images/05-test7-3-minus-3.jpg) | ![](images/03-decoder-rtl-schematic.jpg) |

## Build

1. Create a Vivado project for the Nexys 4 DDR (`xc7a100tcsg324-1`).
2. Add [src/calculator.v](src/calculator.v) and [constraints/nexys4ddr.xdc](constraints/nexys4ddr.xdc).
3. Set `Calculate` as the top module, then generate the bitstream and program the board.
