# APB GPIO Peripheral

A synthesizable Verilog implementation of an AMBA APB GPIO peripheral with APB read/write transactions, configurable GPIO input and output registers, status access, and comprehensive RTL verification.

## Overview

This project implements a simple memory-mapped GPIO peripheral connected through an APB interface.

The peripheral allows a processor or APB master to:

- Write an 8-bit GPIO output value
- Read back the GPIO output value
- Read the external GPIO input value
- Read GPIO input status
- Perform standard APB setup and access phase transactions

    APB MASTER
         |
         | APB
         v
    +----------------------+
    |    APB GPIO          |
    |                      |
    |  GPIO_OUT Register   |----> gpio_out[7:0]
    |                      |
    |  GPIO_IN Read        |<---- gpio_in[7:0]
    |                      |
    |  GPIO_STATUS Read    |
    |                      |
    |  APB Response        |
    +----------------------+

## Features

- AMBA APB slave interface
- 32-bit APB data path
- 4-bit APB address path
- APB setup phase support
- APB access phase support
- Configurable GPIO input
- 8-bit GPIO output register
- GPIO output readback
- GPIO input read access
- GPIO status register
- `PREADY` response
- `PSLVERR` response
- Synchronous GPIO output update
- Active-low reset
- RTL simulation
- Multi-case regression testing
- GTKWave waveform verification

## APB Interface

The peripheral uses the following APB signals:

    PCLK
    PRESETn
    PSEL
    PENABLE
    PWRITE
    PADDR
    PWDATA
    PRDATA
    PREADY
    PSLVERR

GPIO signals:

    GPIO_IN[7:0]
    GPIO_OUT[7:0]

## APB Transaction Flow

A standard APB transfer consists of two phases.

### Setup Phase

During the setup phase:

    PSEL    = 1
    PENABLE = 0

The APB master provides:

- Address
- Read/write control
- Write data when performing a write

### Access Phase

During the access phase:

    PSEL    = 1
    PENABLE = 1

The peripheral completes the transaction and provides read data when required.

This project uses:

    PREADY  = 1
    PSLVERR = 0

so transactions complete without wait states or slave errors.

## Register Map

The GPIO peripheral uses the following address map:

    Address    Register        Access
    -----------------------------------
    0x0        GPIO_OUT        Read/Write
    0x4        GPIO_IN         Read
    0x8        GPIO_STATUS     Read

### GPIO_OUT — 0x0

Stores the 8-bit GPIO output value.

APB write:

    PWDATA[7:0] -> GPIO_OUT

APB read:

    PRDATA[7:0] <- GPIO_OUT

### GPIO_IN — 0x4

Provides the current external GPIO input value.

APB read:

    PRDATA[7:0] <- GPIO_IN

### GPIO_STATUS — 0x8

Provides the current GPIO input status.

APB read:

    PRDATA[7:0] <- GPIO_IN

## RTL Architecture

The peripheral contains:

- APB write logic
- APB read logic
- GPIO output register
- GPIO input read path
- Address decoding
- APB response generation

### Write Path

When an APB write transaction accesses address `0x0`:

    PSEL    = 1
    PENABLE = 1
    PWRITE  = 1
    PADDR   = 0x0

The lower eight bits of `PWDATA` are stored in the GPIO output register.

Example:

    PWDATA = 0x000000A5

results in:

    GPIO_OUT = 0xA5

### Read Path

For APB read transactions, the peripheral decodes the address and drives `PRDATA`.

Examples:

    Address 0x0 -> GPIO_OUT
    Address 0x4 -> GPIO_IN
    Address 0x8 -> GPIO_STATUS

## Repository Structure

    apb-gpio-peripheral/
    |
    +-- README.md
    +-- .gitignore
    |
    +-- rtl/
    |   +-- apb_gpio.v
    |
    +-- tb/
    |   +-- apb_gpio_tb.v
    |
    +-- docs/
        +-- apb_gpio_waveform.png
        +-- apb_gpio_internal_waveform.png

## Verification

The APB GPIO peripheral was verified using Icarus Verilog and GTKWave.

The testbench performs multiple APB read and write transactions and checks both GPIO behavior and APB response signals.

## Regression Tests

### Test 1 — Reset Value

After reset:

    GPIO_OUT = 0x00

Result:

    PASS

### Test 2 — APB GPIO Output Write

Write:

    Address = 0x0
    Data    = 0x000000A5

Expected:

    GPIO_OUT = 0xA5

Result:

    PASS

### Test 3 — APB GPIO Output Read

Read:

    Address = 0x0

Expected:

    PRDATA = 0x000000A5

Result:

    PASS

### Test 4 — GPIO Input Read

Set:

    GPIO_IN = 0x3C

Read:

    Address = 0x4

Expected:

    PRDATA = 0x0000003C

Result:

    PASS

### Test 5 — GPIO Status Read

Set:

    GPIO_IN = 0xF0

Read:

    Address = 0x8

Expected:

    PRDATA = 0x000000F0

Result:

    PASS

### Test 6 — Second GPIO Output Write

Write:

    Address = 0x0
    Data    = 0x00000055

Expected:

    GPIO_OUT = 0x55

Result:

    PASS

### Test 7 — Second GPIO Input Read

Set:

    GPIO_IN = 0xAA

Read:

    Address = 0x4

Expected:

    PRDATA = 0x000000AA

Result:

    PASS

### Test 8 — APB Response

Expected:

    PREADY  = 1
    PSLVERR = 0

Result:

    PASS

## Final Regression Result

    ========================================
    APB GPIO PERIPHERAL TEST
    ========================================

    TEST 1: RESET VALUE
    PASS

    TEST 2: APB WRITE GPIO OUT
    PASS

    TEST 3: APB READ GPIO OUT
    PASS

    TEST 4: GPIO INPUT READ
    PASS

    TEST 5: GPIO STATUS READ
    PASS

    TEST 6: SECOND GPIO OUTPUT WRITE
    PASS

    TEST 7: SECOND GPIO INPUT READ
    PASS

    TEST 8: APB RESPONSE
    PASS

    ========================================
    REGRESSION SUMMARY
    ========================================
    PASS COUNT = 8
    FAIL COUNT = 0

    ALL APB GPIO TESTS PASSED

## Waveform Verification

### APB GPIO Protocol Waveform

The external waveform demonstrates the APB transaction flow and GPIO behavior.

The waveform provides visibility into:

- APB clock
- Reset
- Address
- Write data
- Read data
- PSEL
- PENABLE
- PWRITE
- PREADY
- GPIO input
- GPIO output

The verified transactions include:

    GPIO_OUT: 0x00 -> 0xA5 -> 0x55
    GPIO_IN : 0x00 -> 0x3C -> 0xF0 -> 0xAA

![APB GPIO Waveform](docs/apb_gpio_waveform.png)

### Internal RTL Waveform

The internal waveform provides visibility into the peripheral's RTL behavior, including:

- GPIO input
- GPIO output register
- APB address
- APB read data

The GPIO output register transitions during APB write transactions:

    0x00 -> 0xA5 -> 0x55

![APB GPIO Internal Waveform](docs/apb_gpio_internal_waveform.png)

## Simulation

### Compile

    iverilog -g2012 -o apb_gpio_sim rtl/apb_gpio.v tb/apb_gpio_tb.v

### Run

    vvp apb_gpio_sim

### Open Waveform

    gtkwave apb_gpio.vcd

## Tools

- Verilog
- Icarus Verilog
- GTKWave
- RTL Simulation
- Digital Design
- AMBA APB
- Git
- GitHub

## Skills Demonstrated

- RTL design
- APB protocol implementation
- Memory-mapped peripheral design
- Register-map design
- Address decoding
- Synchronous logic
- GPIO interface design
- APB read/write transactions
- Testbench development
- Regression testing
- Waveform-based debugging
- RTL verification
- Git/GitHub workflow

## Verification Summary

    APB GPIO functional test       PASS
    APB write transactions         PASS
    APB read transactions          PASS
    GPIO output verification       PASS
    GPIO input verification        PASS
    GPIO status verification       PASS
    APB response verification      PASS
    Total checks                    8
    Regression failures             0

## Future Improvements

Possible extensions include:

- Configurable GPIO direction register
- Individual GPIO pin control
- GPIO interrupt generation
- Edge detection
- Rising/falling-edge interrupt support
- GPIO pull-up/pull-down configuration
- APB wait-state generation
- APB error response for invalid addresses
- More comprehensive register map
- Parameterized GPIO width
- Integration with a RISC-V processor subsystem
- Integration with a larger SoC interconnect
