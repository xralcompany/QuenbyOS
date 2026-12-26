cmd_bluetooth:
    mov si, msg_btc
    mov bx, 0x0D11
    call pci_report
    mov si, msg_bt_note
    call print
    ret

msg_btc:     db "PCI Bluetooth: ", 0
msg_bt_note: db "USB Bluetooth and pairing are not supported", 13, 10, 0
