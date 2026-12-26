NOTE_LBA equ 40
NOTE_BUF equ 0xC000

; AH = 2 read, 3 write
disk_note:
    pusha
    push es
    mov bp, ax
    mov ah, 0x08
    mov dl, [boot_drive]
    int 0x13
    jc .fail
    and cx, 0x3F
    mov [d_spt], cx
    mov al, dh
    xor ah, ah
    inc ax
    mov [d_heads], ax
    xor ax, ax
    mov es, ax
    mov ax, NOTE_LBA
    xor dx, dx
    div word [d_spt]
    mov cl, dl
    inc cl
    xor dx, dx
    div word [d_heads]
    mov ch, al
    mov dh, dl
    mov dl, [boot_drive]
    mov ax, bp
    mov al, 1
    mov bx, NOTE_BUF
    int 0x13
    jc .fail
    pop es
    popa
    clc
    ret
.fail:
    pop es
    popa
    stc
    ret

cmd_save:
    pusha
    push si
    mov di, NOTE_BUF
    mov cx, 512
    xor al, al
    rep stosb
    pop si
    mov di, NOTE_BUF
    mov ax, 0x4E51
    stosw
.copy:
    lodsb
    stosb
    test al, al
    jnz .copy
    mov ah, 3
    call disk_note
    mov si, msg_saved
    jnc .show
    mov si, msg_diskerr
.show:
    call print
    popa
    ret

cmd_load:
    pusha
    mov ah, 2
    call disk_note
    mov si, msg_diskerr
    jc .show
    mov si, msg_empty
    cmp word [NOTE_BUF], 0x4E51
    jne .show
    mov si, NOTE_BUF+2
    call print
    call newline
    popa
    ret
.show:
    call print
    popa
    ret

d_spt:       dw 18
d_heads:     dw 2
msg_saved:   db "Saved", 13, 10, 0
msg_empty:   db "Nothing saved", 13, 10, 0
msg_diskerr: db "Disk error", 13, 10, 0
