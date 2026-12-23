 
# ECC-Based Memory Controller

## 1. Project Overview

This project implements an Error Correction Code (ECC)-based memory controller using Verilog HDL.

The design uses Hamming (7,4) coding to detect and correct single-bit errors in stored memory data.

The encoder converts 4-bit input data into a 7-bit codeword by adding three parity bits. During a read operation, the decoder checks the parity bits, detects an error, corrects the corrupted bit and recovers the original data.

## 2. Objectives

- Design an ECC encoder using Hamming (7,4) code.
- Design an ECC decoder for error detection and correction.
- Implement memory read and write operations.
- Detect single-bit errors.
- Correct single-bit errors.
- Verify the design using a testbench.

## 3. Technologies Used

- Verilog HDL
- SystemVerilog
- Hamming Code
- ECC
- Xilinx Vivado
- Functional Simulation

## 4. Project Architecture

### ECC Encoder
- Takes 4-bit input data.
- Calculates three parity bits using XOR.
- Generates a 7-bit codeword.

### Memory Controller
- Performs memory read and write operations.
- Stores encoded data.
- Connects the encoder and decoder.

### ECC Decoder
- Checks parity bits.
- Calculates the syndrome.
- Identifies the error position.
- Corrects a single-bit error.
- Recovers the original data.

## 5. Hamming (7,4) Code

The 7-bit codeword contains:
- 4 data bits
- 3 parity bits

Parity bit positions: 1, 2 and 4.

Parity equations:

P1 = D1 XOR D2 XOR D4

P2 = D1 XOR D3 XOR D4

P4 = D2 XOR D3 XOR D4

## 6. Error Injection

Errors are deliberately introduced in the testbench by changing a stored memory bit.

Example:

```verilog
dut.memory[1][2] = ~dut.memory[1][2];
```

This statement flips one bit in the stored codeword at address 1.

The decoder detects and corrects the error using the syndrome.

## 7. Test Cases

| Test | Input | Operation |
|---|---|---|
| 1 | 0101 | Normal operation |
| 2 | 1101 | Single-bit error |
| 3 | 1001 | Single-bit error |
| 4 | 0110 | Normal operation |
| 5 | 1111 | Normal operation |

Expected result:
- Total tests: 5
- Pass count: 5
- Fail count: 0

## 8. Simulation Results

Simulation was performed using Xilinx Vivado.
<img width="1571" height="701" alt="image" src="https://github.com/user-attachments/assets/084cfe51-8041-45f6-babe-a2f5634668f3" />


The following signals were verified:
- Input data
- Encoded codeword
- Corrupted codeword
- Syndrome
- Corrected codeword
- Recovered output data
- Error detected flag
- Error corrected flag

## 9. Limitations

- Supports single-bit error correction.
- Does not reliably detect double-bit errors.
- SECDED can be implemented using an additional overall parity bit.

## 10. Future Enhancements

- Implement SECDED.
- Add more memory locations.
- Perform exhaustive verification.
- Add corrected-data write-back functionality.

## 11. Author

Brijit Shite

Electronics and Communication Engineering

