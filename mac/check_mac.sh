#!/bin/bash
# Faqat o'qish. Ishga tushirish: bash check_mac.sh
OUT="$(dirname "$0")/HISOBOT_$(hostname -s)_$(date +%Y%m%d_%H%M).txt"
{
echo "== UMUMIY =="; system_profiler SPHardwareDataType | sed 1,3d
echo "== BATAREYA (Cycle Count va Condition) =="; system_profiler SPPowerDataType | grep -E "Cycle Count|Condition|Maximum Capacity|Charge Remaining"
echo "== DISK =="; system_profiler SPStorageDataType | grep -E "Capacity|Free|Medium Type|S.M.A.R.T"
echo "== GRAFIKA/EKRAN =="; system_profiler SPDisplaysDataType | grep -E "Chipset|Resolution|VRAM"

echo; echo "== XULOSA (avtomatik baho) =="
YOMON=0
baho(){ printf '%-11s %s\n' "[$1]" "$2"; [ "$1" = "YOMON" ] && YOMON=$((YOMON+1)); return 0; }
ram_gb=$(( $(sysctl -n hw.memsize) / 1073741824 ))
if [ "$ram_gb" -ge 16 ]; then baho YAXSHI "RAM: $ram_gb GB"
elif [ "$ram_gb" -ge 8 ]; then baho "O'RTACHA" "RAM: $ram_gb GB (16 GB yaxshiroq)"
else baho YOMON "RAM: $ram_gb GB (kamida 8 GB tavsiya etiladi)"; fi
dinfo=$(diskutil info / 2>/dev/null)
if echo "$dinfo" | grep -q "Solid State:.*Yes"; then baho YAXSHI "Tizim diski: SSD"
elif echo "$dinfo" | grep -q "Solid State:.*No"; then baho "O'RTACHA" "Tizim diski: HDD (sekin, SSD yaxshiroq)"; fi
smart=$(echo "$dinfo" | awk -F: '/SMART Status/{gsub(/^ +/,"",$2); print $2}')
if [ "$smart" = "Verified" ]; then baho YAXSHI "Disk SMART holati: Verified"
elif [ -n "$smart" ] && [ "$smart" != "Not Supported" ]; then baho YOMON "Disk SMART holati: $smart"; fi
free_p=$(( 100 - $(df -k / | tail -1 | awk '{print $5}' | tr -dc 0-9) ))
if [ "$free_p" -ge 15 ]; then baho YAXSHI "Tizim diskida bo'sh joy: $free_p %"; else baho "O'RTACHA" "Tizim diskida bo'sh joy kam: $free_p %"; fi
pwr=$(system_profiler SPPowerDataType 2>/dev/null)
h=$(echo "$pwr" | awk -F: '/Maximum Capacity/{print $2}' | tr -dc 0-9)
if [ -n "$h" ]; then
  if [ "$h" -ge 90 ]; then baho YAXSHI "Batareya salomatligi: $h %"
  elif [ "$h" -ge 80 ]; then baho "O'RTACHA" "Batareya salomatligi: $h %"
  else baho YOMON "Batareya salomatligi: $h % (eskirgan)"; fi
fi
cond=$(echo "$pwr" | awk -F: '/Condition/{gsub(/^ +/,"",$2); print $2}')
if [ -n "$cond" ] && [ "$cond" != "Normal" ]; then baho YOMON "Batareya holati: $cond"; fi
echo
if [ "$YOMON" -eq 0 ]; then echo "Jiddiy muammo topilmadi. Ekran, klaviatura va portlarni ko'z bilan ham tekshiring."
else echo "DIQQAT: $YOMON ta jiddiy muammo topildi (yuqoridagi [YOMON] qatorlar)."; fi
} | tee "$OUT"
echo "Saqlandi: $OUT"
