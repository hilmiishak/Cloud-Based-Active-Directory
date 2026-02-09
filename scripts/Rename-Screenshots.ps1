# ============================================
# SCREENSHOT RENAME SCRIPT
# Run this to give your screenshots professional names before pushing to GitHub
# ============================================

$basePath = "C:\Users\ACER\OneDrive - Universiti Sains Islam Malaysia\Desktop\Cloud-Based\screenshots"

Write-Host "=== Screenshot Rename Script ===" -ForegroundColor Cyan
Write-Host "This script will rename your screenshots with professional names.`n" -ForegroundColor Yellow

# ============================================
# 01-azure-setup folder
# ============================================
$folder01 = "$basePath\01-azure-setup"
$renameMap01 = @{
    "Screenshot 2026-02-09 155403.png" = "01-azure-portal-dashboard.png"
    "Screenshot 2026-02-09 160528.png" = "02-resource-group-created.png"
    "Screenshot 2026-02-09 161034.png" = "03-virtual-network-configuration.png"
    "Screenshot 2026-02-09 162229.png" = "04-vm-deployment-complete.png"
    "Screenshot 2026-02-09 162931.png" = "05-static-ip-configuration.png"
    "Screenshot 2026-02-09 163339.png" = "06-rdp-connection-successful.png"
}

Write-Host "[01-azure-setup]" -ForegroundColor Green
foreach ($old in $renameMap01.Keys) {
    $oldPath = Join-Path $folder01 $old
    $newPath = Join-Path $folder01 $renameMap01[$old]
    if (Test-Path $oldPath) {
        Rename-Item -Path $oldPath -NewName $renameMap01[$old] -Force
        Write-Host "  Renamed: $old -> $($renameMap01[$old])" -ForegroundColor Gray
    } else {
        Write-Host "  Skipped (not found): $old" -ForegroundColor DarkYellow
    }
}

# ============================================
# 02-adds-installation folder
# ============================================
$folder02 = "$basePath\02-adds-installation"
$renameMap02 = @{
    "Screenshot 2026-02-09 163645.png" = "01-network-configuration-powershell.png"
    "Screenshot 2026-02-09 164105.png" = "02-adds-role-installation-complete.png"
}

Write-Host "`n[02-adds-installation]" -ForegroundColor Green
foreach ($old in $renameMap02.Keys) {
    $oldPath = Join-Path $folder02 $old
    $newPath = Join-Path $folder02 $renameMap02[$old]
    if (Test-Path $oldPath) {
        Rename-Item -Path $oldPath -NewName $renameMap02[$old] -Force
        Write-Host "  Renamed: $old -> $($renameMap02[$old])" -ForegroundColor Gray
    } else {
        Write-Host "  Skipped (not found): $old" -ForegroundColor DarkYellow
    }
}

# ============================================
# 03-dc-promotion folder
# ============================================
$folder03 = "$basePath\03-dc-promotion"
$renameMap03 = @{
    "Screenshot 2026-02-09 165113.png" = "01-dc-promotion-successful.png"
    "Screenshot 2026-02-09 165456.png" = "02-get-addomain-output.png"
}

Write-Host "`n[03-dc-promotion]" -ForegroundColor Green
foreach ($old in $renameMap03.Keys) {
    $oldPath = Join-Path $folder03 $old
    $newPath = Join-Path $folder03 $renameMap03[$old]
    if (Test-Path $oldPath) {
        Rename-Item -Path $oldPath -NewName $renameMap03[$old] -Force
        Write-Host "  Renamed: $old -> $($renameMap03[$old])" -ForegroundColor Gray
    } else {
        Write-Host "  Skipped (not found): $old" -ForegroundColor DarkYellow
    }
}

# ============================================
# Summary
# ============================================
Write-Host "`n=== Rename Complete ===" -ForegroundColor Cyan
Write-Host "Folders 04-06 already have professional names - no changes needed." -ForegroundColor Green

Write-Host "`n=== Current Screenshot Structure ===" -ForegroundColor Cyan
Get-ChildItem -Path $basePath -Recurse -File | ForEach-Object {
    $relativePath = $_.FullName.Replace($basePath, "screenshots")
    Write-Host "  $relativePath" -ForegroundColor Gray
}

Write-Host "`nYou're ready to push to GitHub!" -ForegroundColor Green
