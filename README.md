# sha256 #
Hardware implementation of the SHA-256 cryptographic hash function with
support for both SHA-256 and SHA-224.

### Actions
[![Icarus Verilog](https://github.com/secworks/sha256/actions/workflows/icarus.yml/badge.svg?branch=master&event=push)](https://github.com/secworks/sha256/actions/workflows/icarus.yml)
[![Verilator lint](https://github.com/secworks/sha256/actions/workflows/verilator.yml/badge.svg?branch=master&event=push)](https://github.com/secworks/sha256/actions/workflows/verilator.yml)
[![Lattice iCE40](https://github.com/secworks/sha256/actions/workflows/ice40.yml/badge.svg?branch=master&event=push)](https://github.com/secworks/sha256/actions/workflows/ice40.yml)
[![Lattice ECP5](https://github.com/secworks/sha256/actions/workflows/ecp5.yml/badge.svg?branch=master&event=push)](https://github.com/secworks/sha256/actions/workflows/ecp5.yml)
[![Gowin](https://github.com/secworks/sha256/actions/workflows/gowin.yml/badge.svg?branch=master&event=push)](https://github.com/secworks/sha256/actions/workflows/gowin.yml)
[![AMD Artix-7](https://github.com/secworks/sha256/actions/workflows/artix7.yml/badge.svg?branch=master&event=push)](https://github.com/secworks/sha256/actions/workflows/artix7.yml)
[![LibreLane SKY130](https://github.com/secworks/sha256/actions/workflows/sky130.yml/badge.svg?branch=master&event=workflow_dispatch)](https://github.com/secworks/sha256/actions/workflows/sky130.yml)
[![LibreLane GF180MCU](https://github.com/secworks/sha256/actions/workflows/gf180mcu.yml/badge.svg?branch=master&event=workflow_dispatch)](https://github.com/secworks/sha256/actions/workflows/gf180mcu.yml)
[![actionlint](https://github.com/secworks/sha256/actions/workflows/actionlint.yml/badge.svg?branch=master&event=push)](https://github.com/secworks/sha256/actions/workflows/actionlint.yml)

[![FuseSoC](https://img.shields.io/badge/Powered%20by-FuseSoC-blue)](https://github.com/olofk/fusesoc)
[![Edalize](https://img.shields.io/badge/Powered%20by-Edalize-blue)](https://github.com/olofk/edalize)

## Implementation status ##
The core has been completed for a long time and been used in several
designs in ASICs as well as in FPGAs. The core is considered mature and
ready for use. Minor changes are non-functional cleanups of code.

Optional automatic final padding is new and has seen less use in
practice than the compression core.


## Introduction
Hardware implementation of the SHA-256 cryptographic hash function with
support for both SHA-256 and SHA-224. The implementation is written in
Verilog 2001 compliant code. The implementation includes the main core
as well as wrappers that provides interfaces for simple integration.

This is a low area implementation that iterates over the rounds but
there is no sharing of operations such as adders.

The hardware implementation is complemented by a functional model
written in Python.

The compression core (`sha256_core`) processes complete 512-bit blocks.
The register wrapper (`sha256.v`) supports optional automatic final
padding for byte-aligned messages.


### Contact information ##
Assured provides customer support including customization, integration
and system development related to the core. For more information,
please contact [Assured Security
Consultants](https://www.assured.se/contact).


### Contact information ##
Assured provides customer support including customization, integration
and system development related to the core. For more information,
please contact [Assured Security
Consultants](https://www.assured.se/contact).


## Implementation details ##
The sha256 design is divided into the following sections.
- src/rtl - RTL source files
- src/tb  - Testbenches for the RTL files
- src/model/python - Functional model written in python
- doc - documentation (currently not done.)
- toolruns - Where tools are supposed to be run. Includes a Makefile for
building and simulating the design using
[Icarus Verilog](http://iverilog.icarus.com/). There are also targets
for linting the core using [Verilator](http://www.veripool.org/wiki/verilator).

The actual core consists of the following files:
- sha256_core.v - The core itself with wide interfaces.
- sha256_w_mem.v - W message block memory and block expansion logic.
- sha256_k_constants.v - K constants ROM memory.

The top level entity is called sha256_core. This entity has wide
interfaces (512 bit block input, 256 bit digest). In order to make it
usable you probably want to wrap the core with a bus interface.


The top-level wrapper (`sha256.v`) provides a 32-bit memory-mapped
interface with its own block registers. Load a block into those registers
before issuing the command that submits it. Once the current block has
been accepted, you can load the next block while the core processes the
current one. Wait for `STATUS.ready` before submitting the next block.


The core supports both sha224 and sha256 modes. The default mode is
sha256. The mode bit is located in the ADDR_CTRL API register and this
means that when writing to this register to start processing a block,
care must be taken to set the mode bit to the intended mode. This means
that old code that for example simply wrote 0x01 to initiate SHA256
processing will now initiate SHA224 processing. Writing 0x05 will
now initiate SHA256 processing.

Regarding SHA224, it is up to the user to only read seven, not eight
words from the digest registers. The core will update the LSW too.


## Automatic final padding

The `sha256` register wrapper can apply final padding to byte-aligned
SHA-256 and SHA-224 messages according to
[FIPS 180-4, section 5.1.1](https://csrc.nist.gov/pubs/fips/180-4/upd1/final).
The padding logic counts the total message length in bits and emits an
extra block when the last partial block contains 56 to 63 bytes.

Control register (`CTRL`, address `0x08`)

| Bits | Field | Description |
| --- | --- | --- |
| 0 | `init` | Starts a new message. With padding disabled, it also submits the first complete block. |
| 1 | `next` | Submits a complete 64-byte block. |
| 2 | `mode` | Set to 1 for SHA-256 or 0 for SHA-224. |
| 3 | `padding_enable` | Enables automatic padding. Defaults to 0 after reset. |
| 4 | `final` | Submits the final partial block when padding is enabled. |
| 13:8 | `final_len` | Number of valid bytes in the final block, from 0 to 63. Write it with `final`. These bits read as zero. |

Each write to `CTRL` updates both `mode` and `padding_enable`. Keep both
settings consistent throughout the message. With padding disabled, supply
complete, already padded blocks. Load the first block before issuing
`init` and submit subsequent blocks with `next`.

With padding enabled, wait for `STATUS.ready` before starting and use
this sequence.

1. Write `init` to begin the message.
2. Load each complete 64-byte block and write `next`. Wait for
   `STATUS.ready` after each block.
3. Load the remaining 0 to 63 bytes at the start of the block buffer, in
   the most significant bytes. Write `final` and `final_len` together.
   For an empty message or a message ending on a block boundary, write
   `final` with `final_len = 0`.
4. Wait for `STATUS.ready` and `STATUS.digest_valid` before reading the
   digest.

For example, to hash `abc` with SHA-256, write `0x0000000d` to `CTRL`,
load `0x61626300` into the first block word and zero the remaining words,
then write `0x0000031c` to `CTRL`.


## Streaming interface ##

The streaming interface does not include the final padding functionality.
The caller must apply final padding to the message before submitting it.
There is a streaming interface for the core contributed by
[Olof Kindgren](https://github.com/olofk).

- src/interfaces/stream/rtl - RTL source file for wrapped core
- src/interfaces/stream/tb - Testbench for the wrapped core


## AXI4 interface ##

The AXI4 interface does not include the final padding functionality.
The caller must apply final padding to the message before submitting it.

**NOTE** This interface is currently being developed. Expect bugs as this
interface is still under development.

There is now an AXI4 interface for the core contributed by
[Sanjay A Menon](https://github.com/Sanjay-A-Menon). The interface wraps
sha256_core, replacing sha256.v

The interface provides an AXI4-Lite slave interface with added hash
complete interrupt signal. Chip select is implemented via axi_awprot
signal.

- src/interfaces/axi4/rtl - RTL source file for wrapped core
- src/interfaces/axi4/tb  - Testbench for the wrapped core



## FuseSoC Integration
This core is supported by the
[FuseSoC](https://github.com/olofk/fusesoc) core package manager and
build system. Some quick  FuseSoC instructions:

install FuseSoC
~~~
pip install fusesoc
~~~

Create and enter a new workspace
~~~
mkdir workspace && cd workspace
~~~

Register sha256 as a library in the workspace
~~~
fusesoc library add sha256 /path/to/sha256
~~~

...if repo is available locally or...
...to get the upstream repo
~~~
fusesoc library add sha256 https://github.com/secworks/sha256
~~~

To run lint
~~~
fusesoc run --target=lint secworks:crypto:sha256
~~~

Run tb_sha256 testbench
~~~
fusesoc run --target=tb_sha256 secworks:crypto:sha256
~~~

Run with modelsim instead of default tool (icarus)
~~~
fusesoc run --target=tb_sha256 --tool=modelsim secworks:crypto:sha256
~~~

List all targets
~~~
fusesoc core show secworks:crypto:sha256
~~~


## ASIC-results ##
Implementation in 40 nm low power standard cell process.
- Area: 14200 um2
- Combinational cells: 2344.9230
- Non-combinational cells: 2902.4856
- Clock frequency: 250 MHz


## Fpga-results ##

### Altera Cyclone FPGAs ###
Implementation results using Altera Quartus-II 13.1.

**Cyclone IV E**
- EP4CE6F17C6
- 3882 LEs
- 1813 registers
- 74 MHz
- 66 cycles latency

**Cyclone IV GX**
- EP4CGX22CF19C6
- 3773 LEs
- 1813 registers
- 76 MHz
- 66 cycles latency

**Cyclone V**
- 5CGXFC7C7F23C8
- 1469 ALMs
- 1813 registers
- 79 MHz
- 66 cycles latency


### Microchip ###

***IGLOO2***
- Tool: Libero v 12.4
- Device: M2GL090TS-1FG484I
- LUTs: 2811
- SLEs: 1900
- BRAMs: 0
- Fmax: 114 MHz


### Xilinx FPGAs ###
Implementation results using ISE 14.7.

**Spartan-6**
- xc6slx45-3csg324
- 2012 LUTs
- 688 Slices
- 1929 regs
- 70 MHz
- 66 cycles latency

**Artix-7**
- xc7a200t-3fbg484
- 2471 LUTs
- 747 Slices
- 1930 regs
- 108 MHz
- 66 cycles latency


Implementation results using Vivado 2014.4.

**Zynq-7030**
- xc7z030fbg676-1
- 2308 LUTs
- 796 Slices
- 2116 regs
- 116 MHz
- 66 cycles latency


Implementation results using Vivado v.2019.2

Results kindly provided by
[Sanjay-A-Menon](https://github.com/Sanjay-A-Menon). Implemented design
includes the AXI4 wrapper.

**Zynq-7020**
- Device: 7z020clg400-1
- Slice LUTs: 2555
- Slice regs: 2606
- Fmax: 78 MHz
- 66 cycles latency
