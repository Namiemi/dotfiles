#!/usr/bin/env bash
# Power menu adi1090x type-3 style-3 + pywal, diadaptasi untuk XFCE/Mint.
# Alur dan tampilan ikut upstream; yang diubah: glif opsi diganti padanan
# FontAwesome yang ada di JetBrainsMono NFP (glif Material upstream tidak
# ada di font itu), dan aksi lewat xfce4-session-logout/xflock4 seperti
# script powermenu bawaan mesin ini (bukan systemctl mentah).

dir="$HOME/.config/rofi/adi/powermenus/type-3"
theme='style-3'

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
	rofi -dmenu \
		-p 'Confirmation' \
		-mesg 'Are you Sure?' \
		-theme ${dir}/shared/confirm.rasi
}

confirm_exit() {
	echo -e "$yes\n$no" | confirm_cmd
}

run_rofi() {
	echo -e "$lock\n$suspend\n$logout\n$reboot\n$shutdown" | rofi_cmd
}

do_lock() {
	"$HOME/.local/bin/session-action" lock
}

run_cmd() {
	selected="$(confirm_exit)"
	if [[ "$selected" == "$yes" ]]; then
		if [[ $1 == '--shutdown' ]]; then
		 "$HOME/.local/bin/session-action" shutdown
		elif [[ $1 == '--reboot' ]]; then
		 "$HOME/.local/bin/session-action" reboot
		elif [[ $1 == '--suspend' ]]; then
		 "$HOME/.local/bin/session-action" suspend
		elif [[ $1 == '--logout' ]]; then
		 "$HOME/.local/bin/session-action" logout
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
