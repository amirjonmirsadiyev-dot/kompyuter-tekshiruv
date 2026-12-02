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

sec "XULOSA (avtomatik baho)"
YOMON=0
baho(){ printf '%-11s %s\n' "[$1]" "$2"; [ "$1" = "YOMON" ] && YOMON=$((YOMON+1)); return 0; }
# MemTotal o'rnatilgan hajmdan biroz kam ko'rinadi, shuning uchun chegara MB da biroz pastroq
ram_mb=$(( $(awk '/MemTotal/{print $2}' /proc/meminfo) / 1024 )); ram_gb=$(( (ram_mb + 512) / 1024 ))
if [ "$ram_mb" -ge 14500 ]; then baho YAXSHI "RAM: ~$ram_gb GB"
elif [ "$ram_mb" -ge 7000 ]; then baho "O'RTACHA" "RAM: ~$ram_gb GB (16 GB yaxshiroq)"
else baho YOMON "RAM: ~$ram_gb GB (kamida 8 GB tavsiya etiladi)"; fi
for d in $(lsblk -dno NAME 2>/dev/null | grep -E '^(sd|nvme|vd|mmcblk)'); do
  rota=$(cat /sys/block/$d/queue/rotational 2>/dev/null)
  if [ "$rota" = "0" ]; then baho YAXSHI "Disk /dev/$d: SSD"; else baho "O'RTACHA" "Disk /dev/$d: HDD (sekin, SSD yaxshiroq)"; fi
  if command -v smartctl >/dev/null; then
    res=$(sudo -n smartctl -H /dev/$d 2>/dev/null | grep -iE "overall|result")
    if echo "$res" | grep -qiE "PASSED|OK"; then baho YAXSHI "Disk /dev/$d: SMART sog'lom"
    elif [ -n "$res" ]; then baho YOMON "Disk /dev/$d: SMART muammo: $res"; fi
  fi
done
free_p=$(( 100 - $(df --output=pcent / 2>/dev/null | tail -1 | tr -dc 0-9) ))
if [ "$free_p" -ge 15 ]; then baho YAXSHI "Tizim diskida bo'sh joy: $free_p %"; else baho "O'RTACHA" "Tizim diskida bo'sh joy kam: $free_p %"; fi
for b in /sys/class/power_supply/BAT*; do
  [ -d "$b" ] || continue
  full=$(cat $b/energy_full 2>/dev/null || cat $b/charge_full 2>/dev/null); des=$(cat $b/energy_full_design 2>/dev/null || cat $b/charge_full_design 2>/dev/null)
  [ -n "$full" ] && [ -n "$des" ] && [ "$des" -gt 0 ] || continue
  h=$((full*100/des))
  if [ "$h" -ge 90 ]; then baho YAXSHI "Batareya salomatligi: $h %"
  elif [ "$h" -ge 80 ]; then baho "O'RTACHA" "Batareya salomatligi: $h %"
  else baho YOMON "Batareya salomatligi: $h % (eskirgan)"; fi
done
echo
if [ "$YOMON" -eq 0 ]; then echo "Jiddiy muammo topilmadi. Ekran, klaviatura va portlarni ko'z bilan ham tekshiring."
else echo "DIQQAT: $YOMON ta jiddiy muammo topildi (yuqoridagi [YOMON] qatorlar)."; fi
} | tee "$OUT"
echo; echo "Saqlandi: $OUT"
