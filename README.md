# **Assembly-programs**
## **x86-64 Assembly**
A collection of x86-64 assembly (GNU AS, AT&T syntax) programs written for a university Computer Architecture and Organization course. The programs cover low-level numeric computation, string/number parsing, and arithmetic on values larger than a single machine word — implemented directly with general purpose registers, the stack, and the x87 FPU.

Each program is self-contained, uses raw Linux syscalls or the C standard library for output, and is written in AT&T syntax for the GNU assembler.

### **Requirements**
* Linux, x86-64
* GNU Assembler (as) and linker
* gcc (for linking against libc, needed by programs that call printf)

### **Programs**
| Script Name | Description |
|---|---|
| 01_recursive_factorial.s | Computes n! using a recursive function with stack-based argument passing; prints the result via printf |
| 02_hex_parser.s | Parses a hexadecimal string into its integer value by hand (digit validation + accumulation), then converts the result back to decimal and prints it via raw write syscalls |
| 03_fpu_precision_comparison.s | Computes two mathematically equivalent forms of the same function, $$f(x) = \sqrt{1+x^2} - 1$$ and $$g(x) = \frac{x^2}{\sqrt{1+x^2} + 1}$$, using the x87 FPU, to demonstrate catastrophic cancellation / loss of significance in floating-point arithmetic |
| 04_bignum_multiplication.s | Multiplies two arbitrary-precision decimal numbers (given as ASCII digit strings) using manual long multiplication with carry propagation- numbers far exceed a single 64-bit register |
| 05_hex_multiplier.s | Parses two 128-bit hexadecimal numbers from ASCII input and multiplies them byte-by-byte with carry propagation into a 256-bit result buffer, printing the result in hex |

### **Building and running**
Programs that use raw syscalls only (_start entry point, no libc):
```bash
as 02_hex_parser.s -o hex_parser.o
ld hex_parser.o -o hex_parser
./hex_parser
```
Programs that call printf (main entry point, linked against libc):
```bash
gcc 01_recursive_factorial.s -o factorial
./factorial
```
### **Skills:**
* Recursive function calls in assembly: stack frame setup, register save/restore across calls x87 FPU: floating-point stack (fld/fst/fadd/fsqrt), control word manipulation, precision/rounding
* Arbitrary-precision (bignum) arithmetic: manual long multiplication and carry propagation across byte/digit buffers
* Manual number-base conversion: ASCII hex/decimal parsing and formatting without library support Raw Linux syscalls (write, exit) vs. calling into libc (printf)- and the calling-convention differences between the two
* Numerical correctness awareness: recognizing and demonstrating floating-point catastrophic cancellation

## **8051**
soon
