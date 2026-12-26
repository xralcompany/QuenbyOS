COM1 equ 0x3F8

modem_init:
    mov dx, COM1+5
    in al, dx
    cmp al, 0xFF
    je .none
    mov dx, COM1+1
    xor al, al
    out dx, al
    mov dx, COM1+3
    mov al, 0x80
    out dx, al
    mov dx, COM1
    mov al, 1
    out dx, al
    mov dx, COM1+1
    xor al, al
    out dx, al
    mov dx, COM1+3
    mov al, 0x03
    out dx, al
    mov dx, COM1+2
    mov al, 0xC7
    out dx, al
    mov dx, COM1+4
    mov al, 0x0B
    out dx, al
    clc
    ret
.none:
    push si
    mov si, msg_noport
    call print
    pop si
    stc
    ret

serial_putc:
    pusha
    mov ah, al
    mov cx, 0xFFFF
    mov dx, COM1+5
.busy:
    in al, dx
    test al, 0x20
    jnz .send
    loop .busy
    jmp .done
.send:
    mov al, ah
    mov dx, COM1
    out dx, al
.done:
    popa
    ret

serial_print:
    push ax
    push si
.next:
    lodsb
    test al, al
    jz .done
    call serial_putc
    jmp .next
.done:
    pop si
    pop ax
    ret

modem_listen:
    pushad
    xor si, si
    mov ebx, [0x046C]
.poll:
    mov dx, COM1+5
    in al, dx
    test al, 1
    jz .time
    mov dx, COM1
    in al, dx
    inc si
    call putc
.time:
    mov eax, [0x046C]
    sub eax, ebx
    cmp eax, 36
    jb .poll
    test si, si
    jnz .done
    mov si, msg_silent
    call print
.done:
    popad
    ret

; SI = command text
modem_command:
    call modem_init
    jc .done
    call serial_print
    mov al, 13
    call serial_putc
    call modem_listen
.done:
    ret

; SI = arguments. Copies the number, leaves SI at what follows
copy_number:
    mov di, number
    mov cx, 20
.next:
    mov al, [si]
    test al, al
    jz .end
    inc si
    cmp al, ' '
    je .end
    cmp al, '+'
    je .keep
    cmp al, '*'
    je .keep
    cmp al, '#'
    je .keep
    cmp al, '0'
    jb .bad
    cmp al, '9'
    ja .bad
.keep:
    jcxz .bad
    mov [di], al
    inc di
    dec cx
    jmp .next
.end:
    mov byte [di], 0
    cmp di, number
    je .bad
    clc
    ret
.bad:
    mov si, msg_badnum
    call print
    stc
    ret

cmd_modem:
    mov si, at_test
    call modem_command
    ret

cmd_answer:
    mov si, at_answer
    call modem_command
    ret

cmd_hangup:
    mov si, at_hangup
    call modem_command
    ret

cmd_dial:
    call copy_number
    jc .done
    call modem_init
    jc .done
    mov si, at_dial
    call serial_print
    mov si, number
    call serial_print
    mov al, ';'
    call serial_putc
    mov al, 13
    call serial_putc
    call modem_listen
.done:
    ret

cmd_sms:
    call copy_number
    jc .done
    cmp byte [si], 0
    je .usage
    push si
    mov si, at_textmode
    call modem_command
    jc .fail
    mov si, at_send
    call serial_print
    mov si, number
    call serial_print
    mov al, '"'
    call serial_putc
    mov al, 13
    call serial_putc
    call modem_listen
    pop si
    call serial_print
    mov al, 26
    call serial_putc
    call modem_listen
.done:
    ret
.fail:
    pop si
    ret
.usage:
    mov si, msg_usage
    call print
    ret

at_test:     db "AT", 0
at_answer:   db "ATA", 0
at_hangup:   db "ATH", 0
at_dial:     db "ATD", 0
at_textmode: db "AT+CMGF=1", 0
at_send:     db 'AT+CMGS="', 0
msg_noport:  db "No serial port", 13, 10, 0
msg_silent:  db "No answer from modem on COM1", 13, 10, 0
msg_badnum:  db "Invalid number", 13, 10, 0
msg_usage:   db "Use: sms NUMBER MESSAGE", 13, 10, 0
number:      times 21 db 0
