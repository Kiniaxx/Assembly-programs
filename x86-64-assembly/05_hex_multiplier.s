.section .data
input_hex:
    .ascii "28a3b17fdeadbeef0123456789abcdef"
input_hex2:
    .ascii "0123456789abcdef28a3b17fdeadbeef"
input_hex_len:
    .quad 32                                

error_msg:
    .asciz "Error\n"
hex_chars:
    .asciz "0123456789ABCDEF"
newline:
    .asciz "\n"

.section .bss
    .lcomm result_buffer, 16
    .lcomm result_buffer2, 16  
    .lcomm mul_result, 32     
    .lcomm debug_buffer, 64 

.section .text
.globl _start

_start:
    movq $input_hex, %rsi
    movq $result_buffer, %rdi
    movq input_hex_len, %rcx
    call parse_hex

    movq $input_hex2, %rsi
    movq $result_buffer2, %rdi
    movq input_hex_len, %rcx
    call parse_hex

    movq $result_buffer, %rdi
    movq $16, %rcx
    call reverse_buffer

    movq $result_buffer2, %rdi
    movq $16, %rcx
    call reverse_buffer

    call multiply_big_numbers

    movq $mul_result, %rdi
    movq $32, %rcx
    call reverse_buffer
    
    movq $result_buffer, %rdi
    movq $16, %rcx
    call reverse_buffer

    movq $result_buffer2, %rdi
    movq $16, %rcx
    call reverse_buffer

    call print_results

    movq $60, %rax
    xorq %rdi, %rdi
    syscall

parse_hex:
    pushq %rbp
    movq %rsp, %rbp
    pushq %rbx

.parse_loop:
    cmpq $0, %rcx
    je .parse_done

    movb (%rsi), %al
    call hexchar_to_nibble
    shlb $4, %al
    movb %al, %bl
    incq %rsi
    decq %rcx

    cmpq $0, %rcx
    je .one_nibble_left

    movb (%rsi), %al
    call hexchar_to_nibble
    orb %al, %bl
    movb %bl, (%rdi)
    incq %rdi
    incq %rsi
    decq %rcx
    jmp .parse_loop

.one_nibble_left:
    movb %bl, (%rdi)
    incq %rdi
    jmp .parse_done

.parse_done:
    popq %rbx
    leave
    ret

hexchar_to_nibble:
    cmpb $'0', %al
    jb .invalid_char
    cmpb $'9', %al
    jbe .from_digit
    cmpb $'A', %al
    jb .invalid_char
    cmpb $'F', %al
    jbe .from_upper
    cmpb $'a', %al
    jb .invalid_char
    cmpb $'f', %al
    jbe .from_lower

.invalid_char:
    movq $2, %rdi    
    movq $error_msg, %rsi
    movq $21, %rdx
    movq $1, %rax
    syscall
    movq $60, %rax
    movq $1, %rdi
    syscall

.from_digit:
    subb $'0', %al
    ret

.from_upper:
    subb $'A'-10, %al
    ret

.from_lower:
    subb $'a'-10, %al
    ret

multiply_big_numbers:
    pushq %rbp
    movq %rsp, %rbp
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15

    movq $mul_result, %rdi
    movq $32, %rcx
    xorq %rax, %rax
    rep stosb

    movq $result_buffer, %rsi 
    movq $result_buffer2, %rdi
    movq $mul_result, %rbx

    movq $0, %r10               # i = 0
.outer_loop:
    cmpq $16, %r10
    je .end_multiply

    movq $0, %r11               # j = 0
.inner_loop:
    cmpq $16, %r11
    je .next_outer

    movzbl (%rsi, %r10), %eax
    movzbl (%rdi, %r11), %ecx

    mul %cl
    mov %ax, %dx          
    mov %dl, %r14b     
    shr $8, %dx             
    mov %dl, %r15b    

    leaq (%r10, %r11), %r12

    addb %r14b, (%rbx, %r12)
    jnc .no_carry_low

    mov %r12, %r13
    inc %r13
.carry_loop_low:
    addb $1, (%rbx, %r13)
    jnc .no_carry_low
    inc %r13
    cmpq $32, %r13
    jl .carry_loop_low

.no_carry_low:
    addb %r15b, 1(%rbx, %r12)
    jnc .no_carry_high

    mov %r12, %r13
    add $2, %r13
.carry_loop_high:
    addb $1, (%rbx, %r13)
    jnc .no_carry_high
    inc %r13
    cmpq $32, %r13
    jl .carry_loop_high

.no_carry_high:
    incq %r11
    jmp .inner_loop

.next_outer:
    incq %r10
    jmp .outer_loop

.end_multiply:
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    leave
    ret

print_results:
    movq $result_buffer, %rsi
    movq $16, %rcx
    call print_hex

    movq $result_buffer2, %rsi
    movq $16, %rcx
    call print_hex

    movq $mul_result, %rsi
    movq $32, %rcx
    call print_hex
    ret

print_hex:
    movq $debug_buffer, %rdi
    movw $0x3078, (%rdi)    
    addq $2, %rdi

    movq %rcx, %r8         
    xorq %rdx, %rdx    

.print_loop:
    cmpq %rdx, %r8    
    je .print_done

    movzbl (%rsi, %rdx), %eax   
    movb %al, %r9b             
    movb %al, %r10b         
    shrb $4, %r10b        
    andb $0xF, %r10b     
    movb hex_chars(, %r10, 1), %bl
    movb %bl, (%rdi)
    incq %rdi

    movb %r9b, %r10b       
    andb $0xF, %r10b     
    movb hex_chars(, %r10, 1), %bl
    movb %bl, (%rdi)
    incq %rdi

    incq %rdx
    jmp .print_loop

.print_done:
    movb $'\n', (%rdi)
    incq %rdi

    movq %rdi, %rdx
    subq $debug_buffer, %rdx

    movq $1, %rax
    movq $1, %rdi
    movq $debug_buffer, %rsi
    syscall
    ret

reverse_buffer:
    pushq %rbp
    movq %rsp, %rbp
    xorq %r8, %r8    
    movq %rcx, %r9       
    decq %r9         
.rev_loop:
    cmpq %r9, %r8
    jge .rev_done   
    
    movb (%rdi, %r8), %al
    movb (%rdi, %r9), %bl 
    movb %bl, (%rdi, %r8) 
    movb %al, (%rdi, %r9)
    
    incq %r8
    decq %r9
    jmp .rev_loop
.rev_done:
    leave
    ret
