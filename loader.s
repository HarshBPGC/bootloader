; loader.s - NASM 16-bit Bootloader (Corrected for Floppy)
[org 0x7c00]    ; BIOS loads bootloader at this address
[bits 16]       ; 16-bit real mode

KERNEL_LOAD_SEGMENT equ 0x0000
KERNEL_LOAD_OFFSET  equ 0x1000  ; Load kernel at physical address 0x1000

_start:
    ; --- 1. Setup Segment Registers and Stack ---
    xor ax, ax      ; AX = 0
    mov ds, ax      ; DS = 0
    mov es, ax      ; ES = 0 (ES:BX will be our buffer)
    mov ss, ax      ; SS = 0
    mov sp, 0x7c00  ; Stack pointer starts at 0x7C00

    ; --- 2. Preserve Boot Drive Number ---
    mov [boot_drive], dl

    ; --- 3. Print Boot Banner ---
    mov si, boot_msg
    call print_string

    ; --- 4. Read Kernel from Floppy Disk (CHS Read) ---
    ; Use INT 0x13, AH=0x02 (CHS Read for Floppy)
    mov ah, 0x02            ; AH = 0x02 (Read Sectors)
    mov al, 1               ; AL = 1 (Number of sectors to read)
    mov ch, 0               ; CH = 0 (Cylinder 0)
    mov cl, 2               ; CL = 2 (Sector 2 - sector 1 is bootloader)
    mov dh, 0               ; DH = 0 (Head 0)
    mov dl, [boot_drive]    ; DL = 0x00 (from saved boot drive)
    mov bx, KERNEL_LOAD_OFFSET  ; ES:BX = 0x0000:0x1000
    
    int 0x13
    jc read_error           ; Jump if carry flag (error) is set

    ; --- 5. Jump to Kernel ---
    jmp KERNEL_LOAD_SEGMENT:KERNEL_LOAD_OFFSET

; --- Error Handling ---
read_error:
    mov si, read_error_msg
    call print_string

halt:
    cli         ; Clear interrupts
    hlt         ; Halt the CPU
    jmp halt    ; Infinite loop

; --- Reusable Print String Function ---
; Input: SI = address of null-terminated string
print_string:
    mov ah, 0x0E    ; BIOS teletype function
.loop:
    lodsb           ; Load byte from [DS:SI] into AL, inc SI
    cmp al, 0       ; Check for null terminator
    je .done
    int 0x10        ; Print character
    jmp .loop
.done:
    ret

; --- Data Section ---
boot_drive:       db 0
boot_msg:         db 'Booting...', 13, 10, 0
read_error_msg:   db 'Disk read error!', 13, 10, 0

; --- Bootloader Padding and Signature ---
; We removed the 'dap' data, so we need to pad more
times 510 - ($ - $$) db 0   ; Pad to 510 bytes
dw 0xAA55                   ; Boot signature