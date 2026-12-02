$ErrorActionPreference = 'SilentlyContinue'
$out = Join-Path $PSScriptRoot ("HISOBOT_" + $env:COMPUTERNAME + "_" + (Get-Date -Format "yyyyMMdd_HHmm") + ".txt")
function Sec($t) { "`r`n===== $t =====" }

$r = & {
  $cs = Get-CimInstance Win32_ComputerSystem
  $bios = Get-CimInstance Win32_BIOS
  $os = Get-CimInstance Win32_OperatingSystem
  $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1

  Sec "UMUMIY MA'LUMOT"
  "Ishlab chiqaruvchi : $($cs.Manufacturer)"
  "Model              : $($cs.Model)"
  "Seriya raqami      : $($bios.SerialNumber)"
  "BIOS versiyasi     : $($bios.SMBIOSBIOSVersion)"
  "Windows            : $($os.Caption) ($($os.OSArchitecture)), build $($os.BuildNumber)"
  "Ishlayotgan vaqt   : $([math]::Round(((Get-Date) - $os.LastBootUpTime).TotalHours,1)) soat"

  Sec "PROTSESSOR (CPU)"
  "Nomi               : $($cpu.Name.Trim())"
  "Yadro / oqim       : $($cpu.NumberOfCores) / $($cpu.NumberOfLogicalProcessors)"
  "Maks. chastota     : $($cpu.MaxClockSpeed) MHz"
  "Hozirgi yuklama    : $($cpu.LoadPercentage) %"

  Sec "OPERATIV XOTIRA (RAM)"
  "Jami               : $([math]::Round($cs.TotalPhysicalMemory/1GB,1)) GB"
  Get-CimInstance Win32_PhysicalMemory | Select-Object Manufacturer, @{n='GB';e={[math]::Round($_.Capacity/1GB)}}, Speed, PartNumber | Format-Table -AutoSize | Out-String

  Sec "DISKLAR"
  Get-PhysicalDisk | Select-Object FriendlyName, MediaType, @{n='GB';e={[math]::Round($_.Size/1GB)}}, HealthStatus, OperationalStatus | Format-Table -AutoSize | Out-String
  "SMART hisoblagichlari (admin huquqi kerak bo'lishi mumkin):"
  Get-PhysicalDisk | Get-StorageReliabilityCounter | Select-Object DeviceId, Temperature, Wear, PowerOnHours, ReadErrorsTotal, WriteErrorsTotal | Format-Table -AutoSize | Out-String
  Get-Volume | Where-Object DriveLetter | Select-Object DriveLetter, FileSystem, @{n='Hajm GB';e={[math]::Round($_.Size/1GB)}}, @{n='Bosh GB';e={[math]::Round($_.SizeRemaining/1GB)}} | Format-Table -AutoSize | Out-String

  Sec "VIDEOKARTA va EKRAN"
  Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion, @{n='Ekran';e={"$($_.CurrentHorizontalResolution)x$($_.CurrentVerticalResolution)"}}, CurrentRefreshRate | Format-Table -AutoSize | Out-String

  Sec "BATAREYA (noutbuk bo'lsa)"
  $d = (Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData | Select-Object -First 1).DesignedCapacity
  $f = (Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity | Select-Object -First 1).FullChargedCapacity
  if ($d -and $f) {
    "Zavod sig'imi      : $d mWh"
    "Hozirgi to'liq sig': $f mWh"
    "Batareya salomatligi: $([math]::Round($f/$d*100,1)) %   (90% dan yuqori - yaxshi, 80% dan past - eskirgan)"
  } else { "Batareya topilmadi (stol kompyuteri bo'lishi mumkin)." }
  Get-CimInstance Win32_Battery | Select-Object EstimatedChargeRemaining, BatteryStatus | Format-Table -AutoSize | Out-String

  Sec "WINDOWS LITSENZIYASI"
  $lic = Get-CimInstance SoftwareLicensingProduct -Filter "PartialProductKey IS NOT NULL AND Name LIKE 'Windows%'" | Select-Object -First 1
  if ($lic.LicenseStatus -eq 1) { "Faollashtirilgan (Licensed)" } else { "DIQQAT: faollashtirilmagan yoki holati noaniq (LicenseStatus=$($lic.LicenseStatus))" }

  Sec "TARMOQ"
  Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object Name, InterfaceDescription, LinkSpeed | Format-Table -AutoSize | Out-String

  Sec "XULOSA (avtomatik baho)"
  $baho = @()
  # RAM: platalar yig'indisi aniqroq, topilmasa tizim ko'rsatgan hajm olinadi
  $ramGB = [math]::Round(((Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum)/1GB)
  if (-not $ramGB) { $ramGB = [math]::Round($cs.TotalPhysicalMemory/1GB) }
  if ($ramGB -ge 16)    { $baho += "[YAXSHI]   RAM: $ramGB GB" }
  elseif ($ramGB -ge 8) { $baho += "[O'RTACHA] RAM: $ramGB GB (16 GB yaxshiroq)" }
  else                  { $baho += "[YOMON]    RAM: $ramGB GB (kamida 8 GB tavsiya etiladi)" }

  foreach ($pd in Get-PhysicalDisk) {
    $t = "$($pd.MediaType)"; $hs = "$($pd.HealthStatus)"
    if ($hs -ne 'Healthy')  { $baho += "[YOMON]    Disk '$($pd.FriendlyName)': holati $hs" }
    elseif ($t -eq 'HDD')   { $baho += "[O'RTACHA] Disk '$($pd.FriendlyName)': HDD, sog'lom (lekin sekin, SSD yaxshiroq)" }
    elseif ($t -eq 'SSD')   { $baho += "[YAXSHI]   Disk '$($pd.FriendlyName)': SSD, sog'lom" }
    else                    { $baho += "[?]        Disk '$($pd.FriendlyName)': sog'lom, turi aniqlanmadi ($t)" }
  }

  $sysVol = Get-Volume -DriveLetter $env:SystemDrive.TrimEnd(':')
  if ($sysVol.Size) {
    $bosh = [math]::Round($sysVol.SizeRemaining / $sysVol.Size * 100)
    if ($bosh -ge 15) { $baho += "[YAXSHI]   Tizim diskida bo'sh joy: $bosh %" }
    else              { $baho += "[O'RTACHA] Tizim diskida bo'sh joy kam: $bosh %" }
  }

  if ($d -and $f) {
    $h = [math]::Round($f / $d * 100)
    if ($h -ge 90)     { $baho += "[YAXSHI]   Batareya salomatligi: $h %" }
    elseif ($h -ge 80) { $baho += "[O'RTACHA] Batareya salomatligi: $h %" }
    else               { $baho += "[YOMON]    Batareya salomatligi: $h % (eskirgan, almashtirish kerak bo'lishi mumkin)" }
  }

  if ($lic.LicenseStatus -eq 1) { $baho += "[YAXSHI]   Windows faollashtirilgan" }
  else                          { $baho += "[YOMON]    Windows faollashtirilmagan" }

  $baho
  $yomon = @($baho | Where-Object { $_.StartsWith('[YOMON]') }).Count
  ""
  if ($yomon -eq 0) { "Jiddiy muammo topilmadi. Ekran, klaviatura va portlarni ko'z bilan ham tekshiring." }
  else              { "DIQQAT: $yomon ta jiddiy muammo topildi (yuqoridagi [YOMON] qatorlar)." }
}
$r | Out-File -FilePath $out -Encoding utf8
$r | ForEach-Object { Write-Host $_ }
Write-Host "`r`nHisobot flesh-diskka saqlandi: $out" -ForegroundColor Green
