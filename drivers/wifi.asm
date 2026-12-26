cmd_wifi:
    mov si, msg_no_wifi
    call print
    ret
msg_no_wifi: db "No WiFi", 13, 10, 0
