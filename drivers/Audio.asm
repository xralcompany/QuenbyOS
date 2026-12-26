; BX = frequency in Hz
tone:
    pushad
    movzx ebx, bx
    mov eax, 1193180
    xor edx, edx
    div ebx
    mov bx, ax
    mov al, 0xB6
    out 0x43, al
    mov al, bl
    out 0x42, al
    mov al, bh
    out 0x42, al
    in al, 0x61
    or al, 3
    out 0x61, al
    mov ah, 0x86
    mov cx, 0x0003
    mov dx, 0x0D40
    int 0x15
    in al, 0x61
    and al, 0xFC
    out 0x61, al
    popad
    ret

cmd_ring:
    pusha
    mov cx, 4
.ring:
    mov bx, 880
    call tone
    mov bx, 660
    call tone
    loop .ring
    popa
    ret
