display_init:
    mov ax, 0x0003
    int 0x10
    call cmd_clear
    ret

cmd_clear:
    pusha
    mov ax, 0x0600
    mov bh, [attr]
    xor cx, cx
    mov dx, 0x184F
    int 0x10
    mov ah, 0x02
    xor bh, bh
    xor dx, dx
    int 0x10
    popa
    ret

cmd_bright:
    pusha
    push es
    xor byte [attr], 0x08
    mov ax, 0xB800
    mov es, ax
    mov di, 1
    mov cx, 2000
    mov al, [attr]
.paint:
    mov [es:di], al
    add di, 2
    loop .paint
    pop es
    popa
    ret

putc:
    pusha
    mov ah, 0x0E
    xor bh, bh
    int 0x10
    popa
    ret

print:
    push ax
    push si
.next:
    lodsb
    test al, al
    jz .done
    call putc
    jmp .next
.done:
    pop si
    pop ax
    ret

newline:
    push ax
    mov al, 13
    call putc
    mov al, 10
    call putc
    pop ax
    ret

print_dec:
    pushad
    mov ebx, 10
    xor cx, cx
.divide:
    xor edx, edx
    div ebx
    push dx
    inc cx
    test eax, eax
    jnz .divide
.show:
    pop ax
    add al, '0'
    call putc
    loop .show
    popad
    ret

print_hex16:
    pusha
    mov bx, ax
    mov cx, 4
.digit:
    rol bx, 4
    mov al, bl
    and al, 0x0F
    add al, '0'
    cmp al, '9'
    jbe .show
    add al, 7
.show:
    call putc
    loop .digit
    popa
    ret

attr: db 0x07
