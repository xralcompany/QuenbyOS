gui_start:
    mov byte [gui_quit], 0
    call gui_lock
.home:
    call draw_home
.key:
    call getkey_live
    cmp al, 13
    je .open
    cmp al, 27
    je .lock
    mov bl, 8
    cmp ah, 0x4B
    je .move
    mov bl, 10
    cmp ah, 0x4D
    je .move
    mov bl, 6
    cmp ah, 0x48
    je .move
    mov bl, 12
    cmp ah, 0x50
    je .move
    jmp .key
.move:
    mov al, [sel]
    add al, bl
    xor ah, ah
    mov bl, 9
    div bl
    mov [sel], ah
    jmp .home
.lock:
    call gui_lock
    jmp .home
.open:
    movzx bx, byte [sel]
    shl bx, 2
    call [apps+bx+2]
    cmp byte [gui_quit], 0
    je .home
    call cmd_clear
    ret

gui_lock:
    mov si, t_lock
    call screen
    mov dx, 0x061E
    call goto
    call show_date
    mov dx, 0x0A22
    mov si, t_enter
    call print_at
    call read_pin
    mov eax, [typed]
    cmp eax, [pin]
    jne gui_lock
    ret

read_pin:
    xor bx, bx
.next:
    call getkey_live
    cmp al, '0'
    jb .next
    cmp al, '9'
    ja .next
    mov [typed+bx], al
    mov dh, 12
    mov dl, bl
    add dl, 38
    call goto
    mov al, '*'
    call putc
    inc bx
    cmp bx, 4
    jb .next
    ret

draw_home:
    pusha
    mov si, t_home
    call screen
    xor di, di
.tile:
    mov ax, di
    mov bl, 3
    div bl
    mov dh, al
    mov al, 6
    mul dh
    add al, 3
    mov ch, al
    mov ax, di
    div bl
    mov al, 23
    mul ah
    add al, 8
    mov cl, al
    mov dx, cx
    add dh, 4
    add dl, 17
    mov bh, 0x70
    mov ax, di
    cmp al, [sel]
    jne .paint
    mov bh, 0x3F
.paint:
    call fill
    mov dx, cx
    add dh, 2
    add dl, 3
    mov bx, di
    shl bx, 2
    mov si, [apps+bx]
    call print_at
    inc di
    cmp di, 9
    jb .tile
    popa
    ret

; SI = title
screen:
    pusha
    mov bh, [theme]
    xor cx, cx
    mov dx, 0x184F
    call fill
    mov bh, 0x70
    mov dx, 0x004F
    call fill
    mov dx, 0x0002
    call print_at
    call draw_clock
    mov dx, 0x0302
    call goto
    popa
    ret

; BH = colour, CX = top left, DX = bottom right
fill:
    pusha
    mov ax, 0x0600
    int 0x10
    popa
    ret

; DH = row, DL = column
goto:
    pusha
    mov ah, 0x02
    xor bh, bh
    int 0x10
    popa
    ret

print_at:
    call goto
    call print
    ret

print_bcd:
    push ax
    push ax
    shr al, 4
    add al, '0'
    call putc
    pop ax
    and al, 0x0F
    add al, '0'
    call putc
    pop ax
    ret

draw_clock:
    pusha
    mov ah, 0x02
    int 0x1A
    jc .done
    mov dx, 0x0048
    call goto
    mov al, ch
    call print_bcd
    mov al, ':'
    call putc
    mov al, cl
    call print_bcd
.done:
    popa
    ret

show_date:
    pusha
    mov ah, 0x04
    int 0x1A
    jc .done
    mov al, dl
    call print_bcd
    mov al, '/'
    call putc
    mov al, dh
    call print_bcd
    mov al, '/'
    call putc
    mov al, ch
    call print_bcd
    mov al, cl
    call print_bcd
.done:
    popa
    ret

getkey_live:
    push bx
    push cx
    push dx
.wait:
    call draw_clock
    hlt
    mov ah, 1
    int 0x16
    jz .wait
    xor ah, ah
    int 0x16
    pop dx
    pop cx
    pop bx
    ret

wait_key:
    mov si, t_press
    call print
    xor ah, ah
    int 0x16
    ret

; SI = title, DI = prompt. ZF set if nothing typed
ask:
    call screen
    mov si, di
    call print
    call newline
    call read_line
    cmp byte [line], 0
    ret

app_phone:
    mov si, n_phone
    mov di, t_number
    call ask
    je .done
    mov si, line
    call cmd_dial
    mov si, t_hang
    call print
    xor ah, ah
    int 0x16
    call cmd_hangup
    call wait_key
.done:
    ret

app_sms:
    mov si, n_sms_app
    mov di, t_sms
    call ask
    je .done
    mov si, line
    call cmd_sms
    call wait_key
.done:
    ret

app_notes:
    mov si, n_notes
    call screen
    call cmd_load
    call newline
    mov si, t_note
    call print
    call read_line
    cmp byte [line], 0
    je .done
    mov si, line
    call cmd_save
    call wait_key
.done:
    ret

app_calc:
    mov si, n_calc
    mov di, t_calc
    call ask
    je .done
    mov si, line
    call parse_num
    jc .bad
    mov ebx, eax
    call skip_spaces
    mov cl, [si]
    inc si
    call parse_num
    jc .bad
    xchg eax, ebx
    cmp byte [si], 0
    jne .bad
    cmp cl, '+'
    je .add
    cmp cl, '-'
    je .sub
    cmp cl, '*'
    je .mul
    cmp cl, '/'
    jne .bad
    test ebx, ebx
    jz .bad
    cmp ebx, -1
    je .negate
    cdq
    idiv ebx
    jmp .show
.negate:
    neg eax
    jo .bad
    jmp .show
.add:
    add eax, ebx
    jo .bad
    jmp .show
.sub:
    sub eax, ebx
    jo .bad
    jmp .show
.mul:
    imul eax, ebx
    jo .bad
.show:
    test eax, eax
    jns .positive
    push eax
    mov al, '-'
    call putc
    pop eax
    neg eax
.positive:
    call print_dec
    call newline
    jmp .wait
.bad:
    mov si, t_bad
    call print
.wait:
    call wait_key
.done:
    ret

skip_spaces:
    cmp byte [si], ' '
    jne .done
    inc si
    jmp skip_spaces
.done:
    ret

; SI = text, returns EAX. CF set on error
parse_num:
    push ebx
    push ecx
    push edx
    call skip_spaces
    xor eax, eax
    xor ecx, ecx
    xor dl, dl
    cmp byte [si], '-'
    jne .digit
    mov dl, 1
    inc si
.digit:
    movzx ebx, byte [si]
    sub ebx, '0'
    cmp ebx, 9
    ja .end
    imul eax, eax, 10
    jo .error
    add eax, ebx
    jo .error
    inc si
    inc ecx
    jmp .digit
.end:
    test ecx, ecx
    jz .error
    test dl, dl
    jz .ok
    neg eax
.ok:
    call skip_spaces
    clc
    jmp .out
.error:
    stc
.out:
    pop edx
    pop ecx
    pop ebx
    ret

app_battery:
    mov si, n_batt
    call screen
    call cmd_battery
    call wait_key
    ret

app_ring:
    call cmd_ring
    ret

app_settings:
    mov si, n_set
    call screen
    mov si, t_set
    call print
    xor ah, ah
    int 0x16
    or al, 0x20
    cmp al, 't'
    je .theme
    cmp al, 'p'
    je .pin
    ret
.theme:
    mov al, [theme]
    add al, 0x10
    cmp al, 0x60
    jb .set
    mov al, 0x0F
.set:
    mov [theme], al
    ret
.pin:
    mov si, t_newpin
    call screen
    call read_pin
    mov eax, [typed]
    mov [pin], eax
    ret

app_terminal:
    mov byte [gui_quit], 1
    ret

app_power:
    mov si, n_power
    call screen
    mov si, t_power
    call print
    xor ah, ah
    int 0x16
    or al, 0x20
    cmp al, 'o'
    je .off
    cmp al, 'r'
    je cmd_restart
    cmp al, 's'
    je cmd_sleep
    ret
.off:
    call cmd_off
    call wait_key
    ret

apps:
    dw n_phone, app_phone
    dw n_sms_app, app_sms
    dw n_notes, app_notes
    dw n_calc, app_calc
    dw n_batt, app_battery
    dw n_ringer, app_ring
    dw n_set, app_settings
    dw n_term, app_terminal
    dw n_power, app_power

n_phone:   db "Phone", 0
n_sms_app: db "Messages", 0
n_notes:   db "Notes", 0
n_calc:    db "Calculator", 0
n_batt:    db "Battery", 0
n_ringer:  db "Ringtone", 0
n_set:     db "Settings", 0
n_term:    db "Terminal", 0
n_power:   db "Power", 0

t_home:   db "QuenbyOS", 0
t_lock:   db "QuenbyOS - Locked", 0
t_enter:  db "Enter PIN", 0
t_press:  db "Press any key", 0
t_number: db "Number to call:", 0
t_hang:   db "Press any key to hang up", 13, 10, 0
t_sms:    db "Type NUMBER MESSAGE:", 0
t_note:   db "New note (Enter to skip):", 13, 10, 0
t_calc:   db "Example: 12*5", 0
t_bad:    db "Cannot calculate that", 13, 10, 0
t_set:    db "T = change colour, P = change PIN", 0
t_newpin: db "Type a new 4-digit PIN", 0
t_power:  db "O = off, R = restart, S = sleep", 13, 10, 0

sel:      db 0
gui_quit: db 0
theme:    db 0x1F
pin:      db "1234"
typed:    times 4 db 0
