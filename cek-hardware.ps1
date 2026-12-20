# ============================================================
# Pemeriksa Hardware - Teknisi Komputer Pontianak
# https://www.teknisikomputerpontianak.com/p/cek-hardware.html
#
# Skrip ini HANYA MEMBACA informasi perangkat (CPU, SSD/HDD, RAM,
# GPU, nama laptop/PC, versi Windows). Tidak menginstal apa pun,
# tidak mengubah sistem, dan tidak mengirim data ke server mana pun.
# Hasil dibawa ke halaman cek hardware lewat alamat browser lokal
# (bagian setelah tanda #), tidak pernah diunggah.
# ============================================================

$ErrorActionPreference = 'SilentlyContinue'
$PageUrl = 'https://www.teknisikomputerpontianak.com/p/cek-hardware.html'

Write-Host ''
Write-Host 'Pemeriksa Hardware - Teknisi Komputer Pontianak' -ForegroundColor Cyan
Write-Host 'Membaca hardware komputer, mohon tunggu...'
Write-Host ''

$lines = New-Object System.Collections.Generic.List[string]

# --- Prosesor ---
foreach ($c in @(Get-CimInstance Win32_Processor)) {
    $lines.Add('CPU: ' + $c.Name.Trim() + ' (' + $c.NumberOfCores + ' core / ' + $c.NumberOfLogicalProcessors + ' thread)')
}

# --- SSD / HDD fisik ---
$disks = @(Get-PhysicalDisk)
if ($disks.Count -gt 0) {
    foreach ($d in $disks) {
        $lines.Add('DISK: ' + $d.FriendlyName + ' - ' + [math]::Round($d.Size / 1GB) + ' GB (' + $d.MediaType + ' / ' + $d.BusType + ')')
    }
} else {
    foreach ($d in @(Get-CimInstance Win32_DiskDrive)) {
        $lines.Add('DISK: ' + $d.Model + ' - ' + [math]::Round($d.Size / 1GB) + ' GB')
    }
}

# --- Drive / partisi ---
foreach ($v in @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3')) {
    $lines.Add('VOL: ' + $v.DeviceID + ' ' + [math]::Round($v.Size / 1GB) + ' GB total, ' + [math]::Round($v.FreeSpace / 1GB) + ' GB kosong')
}

# --- Kartu grafis ---
foreach ($g in @(Get-CimInstance Win32_VideoController)) {
    $lines.Add('GPU: ' + $g.Name)
}

# --- RAM terpasang ---
$ramBytes = (Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum
if ($ramBytes) { $lines.Add('RAM: ' + [math]::Round($ramBytes / 1GB) + ' GB') }

# --- Model perangkat & Windows ---
$cs = Get-CimInstance Win32_ComputerSystem
if ($cs) { $lines.Add('PC: ' + $cs.Manufacturer + ' ' + $cs.Model) }
$os = Get-CimInstance Win32_OperatingSystem
if ($os) { $lines.Add('OS: ' + $os.Caption) }

# --- Tampilkan di jendela ini agar bisa dibaca pengguna ---
foreach ($l in $lines) { Write-Host ('  ' + $l) }
Write-Host ''

$text = $lines -join '~'

# --- Salin ke clipboard (cadangan jika browser tidak terbuka) ---
try { Set-Clipboard -Value $text } catch { }

# --- Kirim ke halaman lewat bagian # pada alamat (tidak diunggah ke server) ---
$bytes = [Text.Encoding]::UTF8.GetBytes($text)
$b64 = [Convert]::ToBase64String($bytes).Replace('+', '-').Replace('/', '_').TrimEnd('=')
Start-Process ($PageUrl + '#tkp=' + $b64)

Write-Host 'Selesai. Hasil dibuka di browser dan juga disalin ke clipboard.' -ForegroundColor Green
