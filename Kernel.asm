bits 16
org 0x7E00

kernel_start:
    mov [boot_drive], dl
    cld
    call display_init
    call gui_start
.shell:
    mov si, msg_prompt
    call print
    call read_line
    call dispatch
    jmp .shell

dispatch:
    mov si, line
    cmp byte [si], 0
    je .done
    mov di, si
.split:
    mov al, [di]
    test al, al
    jz .search
    cmp al, ' '
    je .cut
    inc di
    jmp .split
.cut:
    mov byte [di], 0
    inc di
.search:
    mov bx, commands
.find:
    mov bp, [bx]
    test bp, bp
    jz .unknown
    mov si, line
.compare:
    mov al, [si]
    cmp al, [ds:bp]
    jne .no
    test al, al
    jz .hit
    inc si
    inc bp
    jmp .compare
.no:
    add bx, 4
    jmp .find
.hit:
    mov si, di
    call [bx+2]
.done:
    ret
.unknown:
    mov si, msg_unknown
    call print
    ret

cmd_help:
    mov si, msg_help
    call print
    ret

cmd_cpu:
    pushad
    xor eax, eax
    cpuid
    mov [vendor], ebx
    mov [vendor+4], edx
    mov [vendor+8], ecx
    mov si, vendor
    call print
    call newline
    popad
    ret

cmd_mem:
    pushad
    xor eax, eax
    int 0x12
    call print_dec
    mov si, msg_base
    call print
    mov ah, 0x88
    int 0x15
    movzx eax, ax
    call print_dec
    mov si, msg_ext
    call print
    popad
    ret

; BX = class:subclass. CF=0: AX=vendor, DX=device
pci_find:
    push ecx
    push edi
    xor ecx, ecx
.scan:
    mov eax, ecx
    shl eax, 8
    or eax, 0x80000000
    mov dx, 0xCF8
    out dx, eax
    mov dx, 0xCFC
    in eax, dx
    cmp ax, 0xFFFF
    je .next
    mov edi, eax
    mov eax, ecx
    shl eax, 8
    or eax, 0x80000008
    mov dx, 0xCF8
    out dx, eax
    mov dx, 0xCFC
    in eax, dx
    shr eax, 16
    cmp ax, bx
    je .found
.next:
    inc ecx
    cmp ecx, 0x10000
    jb .scan
    pop edi
    pop ecx
    stc
    ret
.found:
    mov eax, edi
    mov edx, edi
    shr edx, 16
    pop edi
    pop ecx
    clc
    ret

; SI = label, BX = class:subclass
pci_report:
    call print
    call pci_find
    jc .none
    mov si, msg_found
    call print
    call print_hex16
    mov al, ':'
    call putc
    mov ax, dx
    call print_hex16
    call newline
    ret
.none:
    mov si, msg_none
    call print
    ret

commands:
    dw n_gui, gui_start
    dw n_help, cmd_help
    dw n_cpu, cmd_cpu
    dw n_mem, cmd_mem
    dw n_clear, cmd_clear
    dw n_bright, cmd_bright
    dw n_battery, cmd_battery
    dw n_ring, cmd_ring
    dw n_wifi, cmd_wifi
    dw n_modem, cmd_modem
    dw n_dial, cmd_dial
    dw n_answer, cmd_answer
    dw n_hangup, cmd_hangup
    dw n_sms, cmd_sms
    dw n_save, cmd_save
    dw n_load, cmd_load
    dw n_camera, cmd_camera
    dw n_usb, cmd_usb
    dw n_off, cmd_off
    dw n_restart, cmd_restart
    dw n_sleep, cmd_sleep
    dw n_bt, cmd_bluetooth
    dw n_sensors, cmd_sensors
    dw 0

n_gui:     db "gui", 0
n_help:    db "help", 0
n_cpu:     db "cpu", 0
n_mem:     db "mem", 0
n_clear:   db "clear", 0
n_bright:  db "bright", 0
n_battery: db "battery", 0
n_ring:    db "ring", 0
n_wifi:    db "wifi", 0
n_modem:   db "modem", 0
n_dial:    db "dial", 0
n_answer:  db "answer", 0
n_hangup:  db "hangup", 0
n_sms:     db "sms", 0
n_save:    db "save", 0
n_load:    db "load", 0
n_camera:  db "camera", 0
n_usb:     db "usb", 0
n_off:     db "off", 0
n_restart: db "restart", 0
n_sleep:   db "sleep", 0
n_bt:      db "bluetooth", 0
n_sensors: db "sensors", 0

msg_prompt:  db "quenby> ", 0
msg_unknown: db "Unknown command", 13, 10, 0
msg_help:    db "gui help cpu mem clear bright battery ring wifi bluetooth", 13, 10
             db "modem dial answer hangup sms save load camera usb", 13, 10
             db "sensors sleep restart off", 13, 10, 0
msg_base:    db " KB base, ", 0
msg_ext:     db " KB extended", 13, 10, 0
msg_found:   db "found ", 0
msg_none:    db "not found", 13, 10, 0
boot_drive:  db 0
vendor:      times 13 db 0
line:        times 64 db 0

%include "drivers/display.asm"
%include "drivers/keyboard.asm"
%include "drivers/battery.asm"
%include "drivers/audio.asm"
%include "drivers/wifi.asm"
%include "drivers/sim.asm"
%include "drivers/storage.asm"
%include "drivers/camera.asm"
%include "drivers/usb.asm"
%include "drivers/power.asm"
%include "drivers/bluetooth.asm"
%include "drivers/sensors.asm"
%include "frontend.asm"

times (32*512)-($-$$) db 0
