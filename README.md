# chip8_emu

A complete, zero-dependency **CHIP-8** interpreter and emulator written in **Ada**, running directly in the Windows terminal using ANSI escape sequences and native Win32 keyboard polling.

Designed around Ada's strong type system, modular arithmetic, and Abstract Data Types (`private` types), the codebase enforces hardware boundaries (12-bit addresses, 16 registers, 64×32 framebuffer coordinates) at compile time and runtime without external libraries.

## Features

* **Full CHIP-8 Instruction Set:** Implements all 35 standard opcodes, verified against Timendus's `3-corax+` and `4-flags` diagnostic ROMs.
* **Flicker-Free ANSI Terminal Renderer:** Renders the 64×32 monochrome framebuffer in a single buffered I/O write per frame with 2× horizontal aspect-ratio scaling (`##`).
* **Real-Time 60 Hz Timing:** Uses `Ada.Real_Time` (`delay until`) to drive the 60 Hz delay/sound timers and main execution loop without clock drift.
* **Non-Blocking Hardware Input:** Polls physical key press/release states directly via `GetAsyncKeyState` (`user32.dll`), supporting continuous movement in games like *Pong* and *Tetris*.
* **Zero External Dependencies:** Built purely with the Ada standard library and Alire.

## Architecture

The project is structured into encapsulated packages under the `Chip8` hierarchy:

* `Chip8.Types` — Modular types (`Byte`, `Word`) and constrained range subtypes (`Address`, `Register_Index`, `Stack_Index`, `X_Coord`, `Y_Coord`, `Key_Index`).
* `Chip8.Memory` — 4 KB RAM subsystem, built-in hexadecimal fontset (`0x050`–`0x09F`), big-endian instruction fetch, and bounds-checked ROM loading at `0x200`.
* `Chip8.Display` — 64×32 framebuffer with XOR sprite drawing, collision detection (`VF`), and single-syscall ANSI rendering.
* `Chip8.CPU` — Fetch-decode-execute cycle, 16-level call stack, 60 Hz timers, and hardware-seeded PRNG (`Ada.Numerics.Discrete_Random`).
* `Chip8.Input` — Windows Virtual-Key mapping and non-blocking keypad state polling via `Interfaces.C`.
* `chip8_emu` — CLI entry point and 60 Hz main loop.

## Prerequisites & Build

* **OS:** Windows 10 / 11 (Windows Terminal or PowerShell with ANSI escape support)
* **Toolchain:** [Alire](https://alire.ada.dev/) (`alr`) with a GNAT Ada compiler

Clone the repository and build the optimized release binary:

```bash
git clone [https://github.com/](https://github.com/)<Koru00>/chip8_emu.git
cd chip8_emu
alr build --release
```

## Usage

Pass the path to any `.ch8` ROM file as a command-line argument:

```bash
bin\chip8_emu.exe roms\tetris.ch8
```

Or run directly through Alire:

```bash
alr run -- roms/tetris.ch8
```

## Controls

The original 16-key hexadecimal CHIP-8 keypad (`0x0`–`0xF`) is mapped to the left side of the PC keyboard:

| CHIP-8 Keypad | PC Keyboard |
| :---: | :---: |
| `1` `2` `3` `C` | `1` `2` `3` `4` |
| `4` `5` `6` `D` | `Q` `W` `E` `R` |
| `7` `8` `9` `E` | `A` `S` `D` `F` |
| `A` `0` `B` `F` | `Z` `X` `C` `V` |

Press **`ESC`** at any time to quit the emulator.

## Verification

Tested and verified with:
* `IBM Logo.ch8` (display rendering & sprite wrap-around)
* `3-corax+.ch8` (CPU opcode accuracy)
* `4-flags.ch8` (carry, borrow, and shift flag edge cases)
* Classic playable ROMs (*Pong*, *Tetris*, *Space Invaders*)