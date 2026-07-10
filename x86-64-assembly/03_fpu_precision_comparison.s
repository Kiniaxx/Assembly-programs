.section .data
format:     .string "x = %e, f(x) = %e, g(x) = %e\n"

# At x <= 8^-4, f(x) suffers from catastrophic cancellation (loss of significance)
x:          .double 0.125  
func_f:      .double 0.0
numerator:    .double 0.0
denominator:    .double 0.0
func_g:      .double 0.0
orig_cw:    .space 2
new_cw:     .space 2

.section .text
.globl main
.extern printf
.type main, @function

main:
        pushq %rbp
        movq %rsp, %rbp
        subq $16, %rsp

        fstcw orig_cw(%rip)

        movw orig_cw(%rip), %ax
        andw $0xFCFF, %ax
        orw $0x0000, %ax
        movw %ax, new_cw(%rip)
        fldcw new_cw(%rip)

	# --- Calculate f(x) = sqrt(1 + x^2) - 1 ---
        fldl x(%rip)       
        fmul %st(0), %st    
        fld1                
        fadd %st(1), %st     
	fstp %st(1)
        fsqrt               
        fld1                 
        fsubr %st(1), %st  
	fstp %st(1) 
        fstpl func_f(%rip)

	# --- Calculate g(x) = x^2 / (sqrt(1 + x^2) + 1) ---
	fldl x(%rip)
	fmul %st(0), %st
	fstpl numerator(%rip)

	fldl x(%rip)
	fmul %st(0), %st
	fld1
	fadd %st(1), %st
	fstp %st(1)
	fsqrt
	fld1
	fadd %st(1), %st
	fstp %st(1)
	fstpl denominator(%rip)
	
	fldl numerator(%rip)
	fldl denominator(%rip)
	fdivr %st(1), %st
	fstp %st(1)
	fstpl func_g(%rip)

	# --- Prepare arguments and call printf ---
	lea format(%rip), %rdi
        movsd x(%rip), %xmm0
	movsd func_f(%rip), %xmm1
        movsd func_g(%rip), %xmm2
        mov $3, %al               
        call printf

	fldcw orig_cw(%rip)
	xorl %eax, %eax

        leave
        ret
