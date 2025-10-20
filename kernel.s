; kernel.s - NASM 16-bit Kernel
[org 0x1000]    ; Must match the load address from loader.s
[bits 16]

_start:
    ; --- 1. Print Kernel Message ---
    mov si, kernel_msg
    call print_string

    ; --- 2. Halt the System ---
halt:
    cli
    hlt
    jmp halt

; --- Reusable Print String Function ---
; Input: SI = address of null-terminated string
print_string:
    mov ah, 0x0E
.loop:
    lodsb
    cmp al, 0
    je .done
    int 0x10
    jmp .loop
.done:
    ret

; --- Data Section ---
kernel_msg: db 'Hello from kernel!', 13, 10, 0

; --- Padding to 512 bytes ---
times 512 - ($ - $$) db 0