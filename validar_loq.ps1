# powershell -ExecutionPolicy Bypass -File validar_loq.ps1

# ==============================================================================
# CONFIGURACION (Cambia estos valores cuando vayas a revisar otro equipo)
# ==============================================================================
$ExpectedSN = "PF61H1DW"   # Dejalo en "" si no quieres validar un serial especifico
$MinRamGB   = 16           # RAM minima esperada en GB
$MinVramGB  = 6            # VRAM minima esperada en GB (GPU dedicada)
# ==============================================================================

Clear-Host
$Errores = 0
$Advertencias = 0

function Mostrar-Resultado {
    param([string]$Prueba, [string]$Estado, [string]$Detalle)
    switch ($Estado) {
        "OK"   { Write-Host "[ OK ]   " -ForegroundColor Green -NoNewline }
        "INFO" { Write-Host "[ INFO ] " -ForegroundColor Cyan -NoNewline }
        "WARN" { Write-Host "[ WARN ] " -ForegroundColor Yellow -NoNewline; $script:Advertencias++ }
        "FAIL" { Write-Host "[ FAIL ] " -ForegroundColor Red -NoNewline; $script:Errores++ }
    }
    Write-Host "$Prueba`: $Detalle"
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "     DIAGNOSTICO COMPLETO DE HARDWARE, SLOTS Y RED" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# 1. EQUIPO, BIOS Y NUMERO DE SERIE
$cs = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS
$sn = $bios.SerialNumber.Trim()

Mostrar-Resultado "Equipo" "INFO" "$($cs.Manufacturer.Trim()) $($cs.Model.Trim()) | BIOS: $($bios.SMBIOSBIOSVersion)"
if ($ExpectedSN -ne "") {
    if ($sn -eq $ExpectedSN) {
        Mostrar-Resultado "Numero de Serie" "OK" "$sn (Coincide exactamente)"
    } else {
        Mostrar-Resultado "Numero de Serie" "FAIL" "Detectado '$sn' (Esperado: '$ExpectedSN')"
    }
} else {
    Mostrar-Resultado "Numero de Serie" "INFO" "$sn"
}

# 2. PROCESADOR (CPU)
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$ghz = [math]::Round($cpu.MaxClockSpeed / 1000, 2)
Mostrar-Resultado "Procesador" "OK" "$($cpu.Name.Trim()) | $($cpu.NumberOfCores) Nucleos / $($cpu.NumberOfLogicalProcessors) Hilos | Base/Max: $ghz GHz"

# 3. MEMORIA RAM Y SLOTS
$ramArray = Get-CimInstance Win32_PhysicalMemoryArray | Select-Object -First 1
$ramModules = Get-CimInstance Win32_PhysicalMemory
$totalSlots = $ramArray.MemoryDevices
$usedSlots = ($ramModules | Measure-Object).Count
$freeSlots = $totalSlots - $usedSlots
$maxRamGB = if ($ramArray.MaxCapacity) { [math]::Round($ramArray.MaxCapacity / 1MB) } else { "N/A" }
$totalRamGB = [math]::Round(($ramModules | Measure-Object -Property Capacity -Sum).Sum / 1GB)

if ($totalRamGB -ge $MinRamGB) {
    Mostrar-Resultado "Memoria RAM" "OK" "$totalRamGB GB totales | Slots: $usedSlots/$totalSlots usados ($freeSlots libre) | Max placa: $maxRamGB GB"
} else {
    Mostrar-Resultado "Memoria RAM" "FAIL" "Detectados $totalRamGB GB (Minimo esperado: $MinRamGB GB)"
}
foreach ($m in $ramModules) {
    $mGB = [math]::Round($m.Capacity / 1GB)
    Write-Host "           -> Slot $($m.DeviceLocator): $mGB GB | $($m.Speed) MT/s | Marca: $($m.Manufacturer.Trim())" -ForegroundColor DarkGray
}

# 4. TARJETAS GRAFICAS (DEDICADA + INTEGRADA / COMPARTIDA)
$sharedGpuGB = [math]::Round($totalRamGB / 2, 1)
$gpusWmi = Get-CimInstance Win32_VideoController

foreach ($g in $gpusWmi) {
    if ($g.Name -notmatch "NVIDIA") {
        Mostrar-Resultado "GPU Integrada" "INFO" "$($g.Name) | Memoria compartida (Sistema): ~$sharedGpuGB GB | Driver: $($g.DriverVersion)"
    }
}

$nvidiaSmi = Get-Command "nvidia-smi" -ErrorAction SilentlyContinue
if ($nvidiaSmi) {
    $gpuInfo = & nvidia-smi --query-gpu=name,memory.total,temperature.gpu,driver_version --format=csv,noheader,nounits 2>$null
    if ($gpuInfo) {
        $parts = $gpuInfo -split ","
        $gpuName = $parts[0].Trim()
        $gpuVramMiB = [int]$parts[1].Trim()
        $gpuVramGB = [math]::Round($gpuVramMiB / 1024, 1)
        $gpuTemp = [int]$parts[2].Trim()
        $gpuDriver = $parts[3].Trim()

        if ($gpuVramGB -ge ($MinVramGB - 0.3)) {
            Mostrar-Resultado "GPU Dedicada" "OK" "$gpuName | VRAM: $gpuVramMiB MiB (~$gpuVramGB GB) + ~$sharedGpuGB GB compartida | Temp: $gpuTemp C | Driver: $gpuDriver"
        } else {
            Mostrar-Resultado "GPU Dedicada" "FAIL" "$gpuName | VRAM: $gpuVramMiB MiB (Esperado: >= $MinVramGB GB)"
        }
        if ($gpuTemp -gt 65) {
            Mostrar-Resultado "Temp GPU reposo" "WARN" "$gpuTemp C (Alta si no hay nada pesado abierto)"
        }
    } else {
        Mostrar-Resultado "GPU Dedicada" "FAIL" "nvidia-smi no respondio (posible falla de GPU o driver)"
    }
} else {
    $nvWmi = $gpusWmi | Where-Object { $_.Name -match "NVIDIA" }
    if ($nvWmi) {
        Mostrar-Resultado "GPU Dedicada" "WARN" "$($nvWmi.Name) detectada, pero sin nvidia-smi. Revisa drivers."
    } else {
        Mostrar-Resultado "GPU Dedicada" "FAIL" "No se detecta tarjeta grafica NVIDIA"
    }
}

# 5. PANTALLA (RESOLUCION Y HZ)
$video = $gpusWmi | Where-Object { $_.CurrentHorizontalResolution -ne $null } | Select-Object -First 1
if ($video) {
    Mostrar-Resultado "Pantalla" "OK" "$($video.CurrentHorizontalResolution)x$($video.CurrentVerticalResolution) a $($video.CurrentRefreshRate) Hz"
} else {
    Mostrar-Resultado "Pantalla" "WARN" "No se pudo leer la resolucion/frecuencia"
}

# 6. ALMACENAMIENTO (SSD, INTERFAZ, FIRMWARE, DESGASTE) Y SLOTS M.2
$disks = Get-PhysicalDisk
foreach ($d in $disks) {
    $sizeGB = [math]::Round($d.Size / 1GB)
    $rel = $d | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
    $extra = ""
    if ($rel) {
        if ($rel.Temperature) { $extra += " | Temp: $($rel.Temperature) C" }
        if ($null -ne $rel.Wear) { $extra += " | Desgaste: $($rel.Wear)%" }
    }
    $detalleDisk = "$($d.FriendlyName) ($sizeGB GB) | Tipo: $($d.MediaType) ($($d.BusType)) | Firmware: $($d.FirmwareVersion) | Salud: $($d.HealthStatus)$extra"
    if ($d.HealthStatus -eq "Healthy" -and $d.OperationalStatus -eq "OK") {
        Mostrar-Resultado "Almacenamiento" "OK" $detalleDisk
    } else {
        Mostrar-Resultado "Almacenamiento" "FAIL" "$detalleDisk (Estado: $($d.OperationalStatus))"
    }
}

$slots = Get-CimInstance Win32_SystemSlot -ErrorAction SilentlyContinue | Where-Object { $_.SlotDesignation -match "M\.2|NVMe|PCI|SSD" }
if ($slots) {
    Mostrar-Resultado "Slots M.2/PCIe" "INFO" "Reportados por BIOS (puede variar segun fabricante):"
    foreach ($s in $slots) {
        $uso = switch ($s.CurrentUsage) { 3 { "Disponible" } 4 { "En uso" } default { "N/A" } }
        Write-Host "           -> $($s.SlotDesignation) | Estado: $uso" -ForegroundColor DarkGray
    }
}

# 7. BATERIA Y CARGADOR
$batWmi = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1
if ($batWmi) {
    $carga = $batWmi.EstimatedChargeRemaining
    $estadoAC = if ($batWmi.BatteryStatus -eq 2 -or $batWmi.BatteryStatus -ge 6) { "Cargador CONECTADO" } else { "Usando BATERIA (sin cargador)" }
    Mostrar-Resultado "Energia / Carga" "INFO" "Nivel: $carga% | $estadoAC"

    $xmlPath = "$env:TEMP\battery-check.xml"
    powercfg /batteryreport /xml /output $xmlPath | Out-Null
    if (Test-Path $xmlPath) {
        [xml]$batXml = Get-Content $xmlPath
        $bat = $batXml.BatteryReport.Batteries.Battery | Select-Object -First 1
        if ($bat -and [double]$bat.DesignCapacity -gt 0) {
            $design = [double]$bat.DesignCapacity
            $full   = [double]$bat.FullChargeCapacity
            $cycles = $bat.CycleCount
            $salud  = [math]::Round(($full / $design) * 100, 1)

            if ($salud -ge 90) {
                Mostrar-Resultado "Salud Bateria" "OK" "$salud% | Ciclos: $cycles ($full / $design mWh)"
            } elseif ($salud -ge 80) {
                Mostrar-Resultado "Salud Bateria" "WARN" "$salud% | Ciclos: $cycles (Desgaste moderado)"
            } else {
                Mostrar-Resultado "Salud Bateria" "FAIL" "$salud% | Ciclos: $cycles (Bateria desgastada)"
            }
        }
        Remove-Item $xmlPath -ErrorAction SilentlyContinue
    }
} else {
    Mostrar-Resultado "Bateria" "INFO" "No detectada (PC de escritorio o sin bateria)"
}

# 8. RED, BLUETOOTH Y PING A GOOGLE
$wifi = Get-NetAdapter | Where-Object { $_.InterfaceDescription -match "Wi-Fi|Wireless|802\.11" } | Select-Object -First 1
if ($wifi) {
    if ($wifi.Status -eq "Up" -or $wifi.Status -eq "Disconnected") {
        Mostrar-Resultado "Tarjeta Wi-Fi" "OK" "$($wifi.InterfaceDescription) (Estado: $($wifi.Status))"
    } else {
        Mostrar-Resultado "Tarjeta Wi-Fi" "FAIL" "$($wifi.InterfaceDescription) (Estado anomalo: $($wifi.Status))"
    }
} else {
    Mostrar-Resultado "Tarjeta Wi-Fi" "WARN" "No se detecta adaptador Wi-Fi"
}

$bt = Get-PnpDevice -Class Bluetooth -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "OK" }
if ($bt) {
    Mostrar-Resultado "Bluetooth" "OK" "Detectado y funcionando"
} else {
    Mostrar-Resultado "Bluetooth" "WARN" "No detectado o desactivado"
}

Write-Host "Probando conexion a Internet (Ping a Google)..." -ForegroundColor DarkGray
$pingIP = Test-Connection -ComputerName 8.8.8.8 -Count 3 -ErrorAction SilentlyContinue
$pingDNS = Test-Connection -ComputerName google.com -Count 2 -ErrorAction SilentlyContinue
if ($pingIP -and $pingDNS) {
    $avgMs = [math]::Round(($pingIP | Measure-Object -Property ResponseTime -Average).Average)
    Mostrar-Resultado "Internet / Ping" "OK" "Conectado a Google (DNS OK | Latencia promedio: $avgMs ms)"
} elseif ($pingIP) {
    Mostrar-Resultado "Internet / Ping" "WARN" "Responde 8.8.8.8 pero fallo DNS (google.com)"
} else {
    Mostrar-Resultado "Internet / Ping" "WARN" "Sin conexion a Internet (conectalo a Wi-Fi para probar red)"
}

# 9. CAMARA Y AUDIO
$cam = Get-PnpDevice -Class Camera -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "OK" }
if ($cam) {
    Mostrar-Resultado "Camara" "OK" "Detectada y sin errores"
} else {
    Mostrar-Resultado "Camara" "WARN" "No detectada o bloqueada (revisa interruptor fisico)"
}

$audio = Get-PnpDevice -Class AudioEndpoint -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "OK" }
if ($audio) {
    Mostrar-Resultado "Audio / Micro" "OK" "Dispositivos de audio detectados"
} else {
    Mostrar-Resultado "Audio / Micro" "FAIL" "Problemas con controladores de audio"
}

# 10. ERRORES EN ADMINISTRADOR DE DISPOSITIVOS
$badDevices = Get-CimInstance Win32_PnPEntity | Where-Object { $_.ConfigManagerErrorCode -ne 0 }
if (-not $badDevices) {
    Mostrar-Resultado "Drivers/Hardware" "OK" "0 dispositivos con errores en el sistema"
} else {
    $countBad = ($badDevices | Measure-Object).Count
    Mostrar-Resultado "Drivers/Hardware" "WARN" "Hay $countBad dispositivo(s) con error/sin driver:"
    foreach ($bd in $badDevices) {
        Write-Host "           -> $($bd.Name) (Codigo: $($bd.ConfigManagerErrorCode))" -ForegroundColor Yellow
    }
}

# RESUMEN FINAL
Write-Host ""
Write-Host "==========================================================" -ForegroundColor Cyan
if ($Errores -eq 0 -and $Advertencias -eq 0) {
    Write-Host " VEREDICTO: TODO ESTA PERFECTO (0 fallas, 0 alertas)" -ForegroundColor Green
} elseif ($Errores -eq 0) {
    Write-Host " VEREDICTO: EQUIPO BIEN, PERO REVISA $Advertencias ALERTA(S)" -ForegroundColor Yellow
} else {
    Write-Host " VEREDICTO: SE DETECTARON $Errores FALLA(S) CRITICA(S)" -ForegroundColor Red
}
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# PRUEBAS MANUALES RAPIDAS
$resp = Read-Host "¿Abrir Teclado en Pantalla, Camara y hacer prueba de sonido? (S/N)"
if ($resp -match "^[Ss]$") {
    [console]::beep(800, 300)
    Start-Process "osk.exe"
    Start-Process "microsoft.windows.camera:"
}