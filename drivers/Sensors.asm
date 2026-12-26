cmd_sensors:
    mov si, msg_sens
    call print
    ret

msg_sens: db "Light and vibration sensors are not supported", 13, 10, 0
