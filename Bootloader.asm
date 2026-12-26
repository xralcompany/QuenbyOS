bits 16
org 0x7C00
KSECTORS equ 32

    jmp 0x0000:start
start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti
    cld
    mov [drive], dl

    mov ah, 0x08
    int 0x13
    jc .load
    and cx, 0x3F
    jz .load
    mov [spt], cx
    mov al, dh
    xor ah, ah
    inc ax
    mov [heads], ax

.load:
    xor ax, ax
    mov es, ax
    mov si, 1
    mov bx, 0x7E00
    mov di, KSECTORS
.next:
    mov ax, si
    xor dx, dx
    div word [spt]
    mov cl, dl
    inc cl
    xor dx, dx
    div word [heads]
    mov ch, al
    mov dh, dl
    mov dl, [drive]
    mov ax, 0x0201
    int 0x13
    jc .error
    add bx, 512
    inc si
    dec di
    jnz .next

    mov dl, [drive]
    jmp 0x0000:0x7E00

.error:
    mov si, msg
.print:
    lodsb
    test al, al
    jz .halt
    mov ah, 0x0E
    xor bh, bh
    int 0x10
    jmp .print
.halt:
    hlt
    jmp .halt

drive: db 0
spt:   dw 18
heads: dw 2
msg:   db "Disk read error", 0

times 510-($-$$) db 0
dw 0xAA55
