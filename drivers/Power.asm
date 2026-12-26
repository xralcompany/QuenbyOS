apm_connect:
    pusha
    mov ax, 0x5304
    xor bx, bx
    int 0x15
    mov ax, 0x5301
    xor bx, bx
    int 0x15
    jc .done
    mov ax, 0x530E
    xor bx, bx
    mov cx, 0x0102
    int 0x15
    clc
.done:
    popa
    ret

cmd_off:
    call apm_connect
    jc .fail
    mov ax, 0x5308
    mov bx, 0x0001
    mov cx, 0x0001
    int 0x15
    mov ax, 0x5307
    mov bx, 0x0001
    mov cx, 0x0003
    int 0x15
.fail:
    mov si, msg_offfail
    call print
    ret

cmd_restart:
    jmp 0xFFFF:0x0000

cmd_sleep:
    mov si, msg_sleep
    call print
.doze:
    hlt
    mov ah, 1
    int 0x16
    jz .doze
    xor ah, ah
    int 0x16
    ret

msg_offfail: db "Power off not supported: hold the power button", 13, 10, 0
msg_sleep:   db "Sleeping. Press a key.", 13, 10, 0
