#!/bin/bash

OUTPUT=$(xrandr | awk ' /connected/{print $1}')
xrandr --newmode "1920x1080_60.00" 173.00 1920 2048 2248 2576 1080 1083 1088 1120 -hsync +vsync
xrandr --addmode $OUTPUT "1920x1080_60.00"
xrandr --output $OUTPUT --mode "1920x1080_60.00"
xrandr --dpi 96

export GTK_IM_MODULE=fcitx5
export QT_IM_MODULE=fcitx5
export XMODIFIERS=@im=fcitx5

. ~/.profile

start_desktop_services() {
	_UID=$(id -u)
	eval $(echo "" | gnome-keyring-daemon --components=pkcs11,secrets --control-directory=/run/user/$_UID/keyring)
	fcitx5 -d
	exec gnome-session
}

export -f start_desktop_services
exec dbus-run-session -- bash -c start_desktop_services
