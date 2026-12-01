#!/bin/bash
# Faqat o'qish: hech narsani o'zgartirmaydi. Ishga tushirish: bash check_pc.sh
OUT="$(dirname "$0")/HISOBOT_$(hostname)_$(date +%Y%m%d_%H%M).txt"
sec(){ echo; echo "===== $1 ====="; }
{
sec "UMUMIY"; echo "Model: $(cat /sys/class/dmi/id/sys_vendor 2>/dev/null) $(cat /sys/class/dmi/id/product_name 2>/dev/null)"; uname -sr
sec "CPU"; lscpu | grep -E "Model name|^CPU\(s\)|Core|Thread|max MHz"
sec "RAM"; free -h | head -2
sec "DISKLAR"; lsblk -d -o NAME,SIZE,TYPE,MODEL,ROTA 2>/dev/null; echo "(ROTA=0: SSD, 1: HDD)"; df -h --total 2>/dev/null | tail -1
if command -v smartctl >/dev/null; then for d in $(lsblk -dno NAME | grep -E '^(sd|nvme)'); do echo "--- /dev/$d"; sudo smartctl -H /dev/$d 2>/dev/null | grep -i "overall\|result"; done; else echo "smartctl yo'q: sudo apt install smartmontools"; fi
sec "VIDEOKARTA"; lspci 2>/dev/null | grep -iE "vga|3d|display"
sec "BATAREYA"; for b in /sys/class/power_supply/BAT*; do [ -d "$b" ] || continue; full=$(cat $b/energy_full 2>/dev/null || cat $b/charge_full); des=$(cat $b/energy_full_design 2>/dev/null || cat $b/charge_full_design); [ -n "$des" ] && echo "$(basename $b): salomatlik $((full*100/des)) %, zaryad $(cat $b/capacity) %"; done
sec "TARMOQ"; ip -br addr 2>/dev/null
} | tee "$OUT"
echo; echo "Saqlandi: $OUT"
