cmd_camera:
    mov si, msg_cam
    mov bx, 0x0400
    call pci_report
    mov si, msg_cam_note
    call print
    ret

msg_cam:      db "PCI video capture: ", 0
msg_cam_note: db "Taking pictures is not supported", 13, 10, 0
