.section .data
	input: .asciz "A1F4"
	error: .asciz "Error\n"
	error_len= . -error
	prefix: .asciz "Result (dec): "
	prefix_len = . - prefix - 1
	newline: .byte '\n'

.section .bss
	.lcomm num_buffer, 32

.section .text
.global _start

_start: 
	xorq %rax, %rax
	lea input(%rip), %rsi
loop:
	movb (%rsi), %bl
	testb %bl, %bl
	jz done

	cmpb $'0', %bl
	jb invalid
	cmpb $'9', %bl
	jbe is_digit

	cmpb $'A', %bl
	jb check_lower
	cmpb $'F', %bl
	jbe is_upper

check_lower:
	cmpb $'a', %bl
	jb invalid
	cmpb $'f', %bl
	jbe is_lower
	jmp invalid

is_digit: 
	subb $'0', %bl
	jmp shift_add

is_upper:
	subb $('A'-10), %bl
	jmp shift_add
is_lower:
	subb $('a'-10), %bl


shift_add:
	shlq $4, %rax
	movzbl %bl, %ebx
	orq %rbx, %rax
	incq %rsi
	jmp loop

invalid:
	movq $1, %rax
	movq $1, %rdi
	lea error(%rip), %rsi
	movq $error_len, %rdx
	syscall
	jmp exit
done:
	movq %rax, %r12
	movq $1, %rax
	movq $1, %rdi
	lea prefix(%rip), %rsi
	movq $prefix_len, %rdx
	syscall

	movq %r12, %rax
        lea num_buffer(%rip), %r13
        addq $31, %r13            
        movq %r13, %r14            
        movq $10, %rcx
 
        testq %rax, %rax
        jnz convert_loop
        decq %r13
        movb $'0', (%r13)
        jmp print_number

convert_loop:
        testq %rax, %rax
        jz print_number
        xorq %rdx, %rdx
        divq %rcx                   # rax = rax/10, rdx = rax%10 
        addb $'0', %dl
        decq %r13
        movb %dl, (%r13)
        jmp convert_loop
 
print_number:
        movq %r14, %rax
        subq %r13, %rax           
        movq %rax, %rdx            
        movq %r13, %rsi      
 
        movq $1, %rax
        movq $1, %rdi
        syscall
 
        movq $1, %rax
        movq $1, %rdi
        lea newline(%rip), %rsi
        movq $1, %rdx
        syscall

exit: 
	movq $60, %rax
	xorq %rdi, %rdi
	syscall
