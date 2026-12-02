# Kompyuter tekshiruv to'plami

Yangi yoki ishlatilgan kompyuter/noutbuk xaridida, shuningdek kompyuter xonasida uskuna holatini tez tekshirish uchun oddiy skriptlar. Skriptlar **faqat ma'lumot o'qiydi**, hech narsani o'zgartirmaydi va o'chirmaydi. Natija `.txt` hisobot ko'rinishida skript turgan papkaga saqlanadi (flesh-diskda ham ishlaydi).

## Nimani tekshiradi
Protsessor, RAM, disk turi (SSD/HDD) va sog'lig'i, videokarta, ekran, batareya salomatligi (%), Windows litsenziyasi, seriya raqami, tarmoq.

Hisobot oxirida **XULOSA** bo'limi bor: har bir ko'rsatkich avtomatik `[YAXSHI]`, `[O'RTACHA]` yoki `[YOMON]` deb baholanadi va jiddiy muammolar soni ko'rsatiladi.

## Qanday ishlatiladi
| Tizim | Qadam |
|---|---|
| Windows | `windows/BOSHLASH_check_pc.bat` ni ikki marta bosing |
| Linux | `bash linux/check_pc.sh` |
| macOS | `bash mac/check_mac.sh` |
| Ekran testi (hammasida) | `ekran_test.html` ni brauzerda oching (Windows'da `.bat` oxirida o'zi taklif qiladi) |

## Qo'lda buyruqlar (Windows, PowerShell)
```powershell
Get-CimInstance Win32_Processor | select Name,NumberOfCores
Get-PhysicalDisk | select FriendlyName,MediaType,HealthStatus
powercfg /batteryreport
systeminfo
dxdiag
mdsched.exe
```

## Natijani qanday baholash
- **RAM:** kamida 8 GB, yaxshisi 16 GB
- **Disk:** SSD va `HealthStatus = Healthy`
- **Batareya:** 90% dan yuqori yaxshi, 80% dan past eskirgan
- **Windows:** `Licensed` bo'lishi kerak
- **Ekran:** `ekran_test.html` bilan qora, oq, qizil, yashil, ko'k va kulrang fonda o'lik piksellarni tekshiring

## Do'konda ko'z bilan
Klaviatura, USB portlar, kamera, mikrofon, Wi-Fi; noutbukni 10-15 daqiqa ishlatib, qizishini kuzating; seriya raqamini ishlab chiqaruvchi saytida tekshiring.

## Eslatma
Faqat o'zingizning yoki ruxsat berilgan kompyuterlarda ishlating. Windows va macOS skriptlari barcha modellarda sinab ko'rilmagan, xato topsangiz Issue oching.

## Litsenziya
MIT
