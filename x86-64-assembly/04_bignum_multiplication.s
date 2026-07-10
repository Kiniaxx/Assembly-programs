.section .data
    num1:       .asciz "123"    # First large number
    num2:       .asciz "987"    # Second large number
    newline:    .asciz "\n"
    
.section .bss
    .lcomm result, 200
    .lcomm temp_buffer, 200

.section .text
.global _start

_start:
    movq $num1, %rdi
    call strlen
    movq %rax, %r12        # %r12 = len(num1)
    
    movq $num2, %rdi
    call strlen
    movq %rax, %r13        # %r13 = len(num2)
    
    movq $num1, %rdi
    movq %r12, %rsi
    call reverse_string
    
    movq $num2, %rdi
    movq %r13, %rsi
    call reverse_string
    
    movq $0, %r15    

mul_loop:
    cmpq %r15, %r13
    jle mul_done
    
    movq $num2, %rsi
    movb (%rsi, %r15, 1), %bl
    subb $'0', %bl       
    
    # Multiply entire num1 by the single num2 and add to result buffer
    movq $num1, %rdi
    movq %r12, %rsi
    movq $result, %rdx
    movq %r15, %rcx 
    call mul_digit
    
    incq %r15
    jmp mul_loop

mul_done:
    movq $num1, %rdi
    movq %r12, %rsi
    call reverse_string
    
    movq $num2, %rdi
    movq %r13, %rsi
    call reverse_string
    
    # print the result
    movq $result, %rdi
    movq %r12, %rax
    addq %r13, %rax 
    movq %rax, %rsi
    call print_number
    
    # Exit
    movq $60, %rax
    xorq %rdi, %rdi
    syscall


strlen:
    xorq %rax, %rax
strlen_loop:
    cmpb $0, (%rdi, %rax, 1)
    je strlen_done
    incq %rax
    jmp strlen_loop
strlen_done:
    ret


reverse_string:
    decq %rsi
    xorq %rcx, %rcx
reverse_loop:
    cmpq %rcx, %rsi
    jle reverse_done
    
    movb (%rdi, %rcx, 1), %al
    movb (%rdi, %rsi, 1), %ah
    movb %ah, (%rdi, %rcx, 1)
    movb %al, (%rdi, %rsi, 1)
    
    incq %rcx
    decq %rsi
    jmp reverse_loop
reverse_done:
    ret


mul_digit:
    pushq %rbp
    movq %rsp, %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    
    movq %rdi, %r12        # num1
    movq %rsi, %r13        # len(num1)
    movq %rdx, %r14        # result buffer
    movq %rcx, %r15        # current result offset
    
    xorq %rcx, %rcx        # iterator
    xorq %r8, %r8          # carry
    
mul_digit_loop:
    cmpq %rcx, %r13
    jle mul_digit_end
    
    movb (%r12, %rcx, 1), %al
    subb $'0', %al
    
    mulb %bl              # %ax = %al * %bl
    addb %r8b, %al        # add previous carry
    adcb $0, %ah	  # add overflow to %ah

    movb $10, %dl
    divb %dl	          # %al = %ax / 10, %ah = %ax % 10
    
    movb %al, %r8b        # store new carry
    movb %ah, %al         # digit to be added to the result
    
    addb %al, (%r14, %r15, 1)
    movq %r14, %rdi
    addq %r15, %rdi
    call adjust_carry
    
    incq %rcx
    incq %r15
    jmp mul_digit_loop
    
mul_digit_end:
    testb %r8b, %r8b
    jz mul_digit_done
    
    addb %r8b, (%r14, %r15, 1)
    movq %r14, %rdi
    addq %r15, %rdi
    call adjust_carry
    
mul_digit_done:
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    leave
    ret


adjust_carry:
adjust_loop:
    cmpb $10, (%rdi)
    jl adjust_done
    
    subb $10, (%rdi)
    incq %rdi
    addb $1, (%rdi)
    jmp adjust_loop
adjust_done:
    ret



print_number:
    pushq %rbp
    movq %rsp, %rbp
    
    movq %rsi, %rcx
    decq %rcx
find_msb:
    cmpq $0, %rcx
    jl is_zero_result
    
    cmpb $0, (%rdi, %rcx, 1)
    jne msb_found
    
    decq %rcx
    jmp find_msb

is_zero_result:
    movb $'0', temp_buffer(%rip)
    movq $1, %rdx
    leaq temp_buffer(%rip), %rsi
    jmp do_print

msb_found:
    leaq temp_buffer(%rip), %r8      
    movq $0, %r9
    
build_string_loop:
    cmpq $0, %rcx
    jl print_ready
    movb (%rdi, %rcx, 1), %al
    addb $'0', %al               
    movb %al, (%r8, %r9, 1)
    incq %r9
    decq %rcx
    jmp build_string_loop

print_ready:
    movq %r9, %rdx              
    movq %r8, %rsi        

do_print:
    movq $1, %rax        
    movq $1, %rdi      
    syscall

    # Print newline
    movq $1, %rax
    movq $1, %rdi
    leaq newline(%rip), %rsi
    movq $1, %rdx
    syscall

    leave
    ret
