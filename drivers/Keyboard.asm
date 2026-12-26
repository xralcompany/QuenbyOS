read_line:
    pusha
    mov di, line
    xor cx, cx
.next:
    xor ah, ah
    int 0x16
    cmp al, 13
    je .done
    cmp al, 8
    je .back
    cmp al, 32
    jb .next
    cmp cx, 63
    jae .next
    stosb
    inc cx
    call putc
    jmp .next
.back:
    test cx, cx
    jz .next
    dec di
    dec cx
    mov al, 8
    call putc
    mov al, ' '
    call putc
    mov al, 8
    call putc
    jmp .next
.done:
    mov byte [di], 0
    call newline
    popa
    ret
