#!/usr/bin/env bash
# Power menu adi1090x type-2 style-8 + pywal, diadaptasi untuk XFCE/Mint.
# Alur dan tampilan ikut upstream; yang diubah: glif opsi diganti padanan
# FontAwesome yang ada di JetBrainsMono NFP (glif Material upstream tidak
# ada di font itu), dan aksi lewat xfce4-session-logout/xflock4 seperti
# script powermenu bawaan mesin ini (bukan systemctl mentah).

dir="$HOME/.config/rofi/adi/powermenus/type-2"
theme='style-8'

uptime="`uptime -p | sed -e 's/up //g'`"

shutdown=''
reboot=''
lock=''
suspend=''
logout=''
yes=''
no=''

rofi_cmd() {
	rofi -dmenu \
		-p "Uptime: $uptime" \
		-mesg "Uptime: $uptime" \
		-theme ${dir}/${theme}.rasi
}

confirm_cmd() {
	rofi -theme-str 'window {location: center; anchor: center; fullscreen: false; width: 350px;}' \
		-theme-str 'mainbox {children: [ "message", "listview" ];}' \
		-theme-str 'listview {columns: 2; lines: 1;}' \
		-theme-str 'element-text {horizontal-align: 0.5;}' \
		-theme-str 'textbox {horizontal-align: 0.5;}' \
		-dmenu \
		-p 'Confirmation' \
		-mesg 'Are you Sure?' \
		-theme ${dir}/${theme}.rasi
}

confirm_exit() {
	echo -e "$yes\n$no" | confirm_cmd
}

run_rofi() {
	echo -e "$lock\n$suspend\n$logout\n$reboot\n$shutdown" | rofi_cmd
}

do_lock() {
	if command -v xflock4 >/dev/null 2>&1; then
		xflock4
	elif command -v slock >/dev/null 2>&1; then
		slock
	fi
}

run_cmd() {
	selected="$(confirm_exit)"
	if [[ "$selected" == "$yes" ]]; then
		if [[ $1 == '--shutdown' ]]; then
		 xfce4-session-logout --halt
		elif [[ $1 == '--reboot' ]]; then
		 xfce4-session-logout --reboot
		elif [[ $1 == '--suspend' ]]; then
		 xfce4-session-logout --suspend
		elif [[ $1 == '--logout' ]]; then
		 xfce4-session-logout --logout
		fi
	else
		exit 0
	fi
}

chosen="$(run_rofi)"
case ${chosen} in
    $shutdown)
		run_cmd --shutdown
        ;;
    $reboot)
		run_cmd --reboot
        ;;
    $lock)
		do_lock
        ;;
    $suspend)
		run_cmd --suspend
        ;;
    $logout)
		run_cmd --logout
        ;;
esac
