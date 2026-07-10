.section .data
	n: .quad 5
	fmt: .string "%ld\n"

.section .bss
	result: .quad 0

.section .text
.extern printf
.global main

main: 
	pushq %rbp
  	movq %rsp, %rbp
    	movq n(%rip), %rdi
	call factorial
	movq %rax, result(%rip)

	movq %rax, %rsi
	lea fmt(%rip), %rdi
	xor %rax, %rax
	call printf	
	
	xorq %rax, %rax            
    	leave                          
   	ret

factorial: 
	pushq %rdi
	
	cmpq $1, %rdi
	jbe .base_case
	
	decq %rdi
	call factorial

	popq %rdi
	imulq %rdi, %rax
	ret

.base_case:
	popq %rdi
	movq $1, %rax
	ret
