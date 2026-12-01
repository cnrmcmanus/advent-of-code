section .bss
    input resb 32768            ; stdin input
    number_counts resb 4096     ; 512 pairs of u32 numbers with their u32 count
    number_counts_n resb 4

section .text
    global _start

_start:
    ; read stdin to lines buffer
    mov eax, 0                  ; 'read' syscall
    mov edi, 0                  ; stdin file descriptor
    mov rsi, input              ; read to input buffer
    mov edx, 32768              ; max number of bytes to read
    syscall

    add rax, input
    mov r13, rax                ; r13 = input buffer end

    mov rdi, input              ; rdi = pointer into input buffer

; read u32 numbers from the ascii input buffer
; and count how many times they appear
next_number:
    cmp rdi, r13
    je sort                     ; all input read, goto sort numbers
    call read_number
    mov r14, rax
    mov ebx, [number_counts_n]
; iterate through each recorded number for the number just read 
find_place:
    ; if iteration ends, the number is new
    cmp ebx, 0
    je new_number
    dec ebx
    mov eax, [number_counts + ebx*8]
    cmp eax, r14d
    jne find_place
    ; number found, increment count and read next number
    inc dword [number_counts + ebx*8 + 4]
    jmp next_number
new_number:
    mov ebx, [number_counts_n]
    mov [number_counts + ebx*8], r14d
    mov dword [number_counts + ebx*8 + 4], 1
    inc dword [number_counts_n]
    jmp next_number

; bubble sort numbers by count, largest first 
sort:
    mov r13, [number_counts_n]
    dec r13
    mov r14, 0
compare:
    cmp r13, 0
    je sort_check
    dec r13
    mov ebx, [number_counts + r13*8 + 4]
    mov ecx, [number_counts + r13*8 + 12]
    cmp ebx, ecx
    jl swap
    jmp compare
swap:
    mov [number_counts + r13*8 + 4], ecx
    mov [number_counts + r13*8 + 12], ebx
    mov ebx, [number_counts + r13*8]
    mov ecx, [number_counts + r13*8 + 8]
    mov [number_counts + r13*8], ecx
    mov [number_counts + r13*8 + 8], ebx
    mov r14, 1
    jmp compare
sort_check:
    cmp r14, 0
    jne sort

answer_1:
    mov eax, 1
    mov ebx, [number_counts]
    mul ebx
    mov ebx, [number_counts+8]
    mul ebx
    mov ebx, [number_counts+16]
    mul ebx
    mov rdi, rax
    call print_u32

answer_2:
    mov r13, [number_counts_n]
    dec r13
    mov eax, 1
    mov ebx, [number_counts+r13*8]
    mul ebx
    mov ebx, [number_counts + r13*8 - 8]
    mul ebx
    mov ebx, [number_counts + r13*8 - 16]
    mul ebx
    mov rdi, rax
    call print_u32

    jmp exit
 
; read a u32 delimited by a line feed
; rdi = buffer 
read_number:
    mov rax, 0
    mov rbx, 10
    mov rcx, 0
read_digit:
    mov cl, [rdi]
    inc rdi
    cmp cl, 10
    je read_number_done
    sub cl, 48
    mul ebx
    add eax, ecx
    jmp read_digit
read_number_done:
    ret

; prints a u32 to stdout
; rdi = number to print
print_u32:
    mov rax, rdi                ; rax = quotient
    lea rsi, [rsp - 1]          ; rsi = message buffer
    mov byte [rsi], 10          ; message ends with a line break
    dec rsi
    mov rcx, 1                  ; rcx = message length
print_loop:
    ; div/rem the number by 10 to get the last digit
    xor rdx, rdx
    mov r8, 10
    div r8
    ; move digit into ascii range, add it to message
    add dl, 48
    mov [rsi], dl
    dec rsi
    inc rcx
    ; loop if the quotient is not 0
    cmp rax, 0
    jnz print_loop
    ; write to stdout
    mov rax, 1                  ; 'write' syscall
    mov rdi, 1                  ; stdout file descriptor
    inc rsi                     ; undo unwanted dec (rsi is write's buffer)
    mov rdx, rcx                ; message length
    syscall

    ret

exit:
    mov rax, 60
    xor rdi, rdi
    syscall
