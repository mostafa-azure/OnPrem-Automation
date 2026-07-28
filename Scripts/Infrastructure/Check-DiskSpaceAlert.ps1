# 1. Get all fixed physical hard drives connected to the server
$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"

# 2. Loop through each discovered drive to check its space
foreach ($disk in $disks) {
    $driveLetter = $disk.DeviceID
    $totalSizeGB = [math]::Round($disk.Size / 1GB, 2)
    $freeSpaceGB = [math]::Round($disk.FreeSpace / 1GB, 2)
    $percentFree = [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 2)

    # Print current drive statistics to the console
    Write-Host "Drive $driveLetter -> Total: ${totalSizeGB}GB | Free: ${freeSpaceGB}GB (${percentFree}% free)" -ForegroundColor Yellow

    # 3. Check if free space is less than 15% to trigger a warning
    if ($percentFree -lt 15) {
        Write-Host "Warning: Drive $driveLetter is running low on space!" -ForegroundColor Red
    } else {
        Write-Host "Drive $driveLetter is healthy." -ForegroundColor Green
    }
}