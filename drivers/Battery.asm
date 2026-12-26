cmd_battery:
    pushad
    call apm_connect
    jc .none
    mov ax, 0x530A
    mov bx, 0x0001
    int 0x15
    jc .none
    cmp cl, 255
    je .none
    movzx eax, cl
    call print_dec
    mov al, '%'
    call putc
    cmp bh, 1
    jne .line
    mov si, msg_plugged
    call print
.line:
    call newline
    popad
    ret
.none:
    mov si, msg_nobat
    call print
    popad
    ret

msg_plugged: db " (plugged in)", 0
msg_nobat:   db "Battery information not available", 13, 10, 0
