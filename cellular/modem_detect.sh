#! /vendor/bin/sh
#
# The cellular modem is optional on these boards. Detect it by its USB vendor id and
# publish vendor.modem.present ("1" or "0") so that the Android 16 telephony stack does
# not wait forever for radio HALs that will never register.
#
# Only shell builtins are used for reading; sleep and setprop are the only external tools.

VID=2c7c       # Quectel
DEADLINE=20    # give up once the system uptime (seconds) reaches this value

found() {
    for f in /sys/bus/usb/devices/*/idVendor; do
        [ -r "$f" ] || continue
        read -r v < "$f"
        [ "$v" = "$VID" ] && return 0
    done
    return 1
}

while :; do
    if found; then
        setprop vendor.modem.present 1
        exit 0
    fi
    read -r up _ < /proc/uptime
    [ "${up%%.*}" -ge "$DEADLINE" ] && break
    sleep 1
done

setprop vendor.modem.present 0
