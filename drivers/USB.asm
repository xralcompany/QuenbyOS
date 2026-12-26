cmd_usb:
    mov si, msg_usbc
    mov bx, 0x0C03
    call pci_report
    ret

msg_usbc: db "USB controller: ", 0
