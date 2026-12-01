#!/bin/bash
# Faqat o'qish. Ishga tushirish: bash check_mac.sh
OUT="$(dirname "$0")/HISOBOT_$(hostname -s)_$(date +%Y%m%d_%H%M).txt"
{
echo "== UMUMIY =="; system_profiler SPHardwareDataType | sed 1,3d
echo "== BATAREYA (Cycle Count va Condition) =="; system_profiler SPPowerDataType | grep -E "Cycle Count|Condition|Maximum Capacity|Charge Remaining"
echo "== DISK =="; system_profiler SPStorageDataType | grep -E "Capacity|Free|Medium Type|S.M.A.R.T"
echo "== GRAFIKA/EKRAN =="; system_profiler SPDisplaysDataType | grep -E "Chipset|Resolution|VRAM"
} | tee "$OUT"
echo "Saqlandi: $OUT"
