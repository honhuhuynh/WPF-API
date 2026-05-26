# ╔══════════════════════════════════════════════════════════════════╗
# ║         CÔNG TY TNHH MTV HOÀNG PHÚC — BIM DIVISION             ║
# ║         Script: Deploy Revit Add-in cho team                    ║
# ║         © 2026 Hoàng Phúc Consultant. All rights reserved.      ║
# ╚══════════════════════════════════════════════════════════════════╝
#
# Cách dùng:
#   .\deploy.ps1 -AddinName "BimParameterManager" -Mode "user"
#   .\deploy.ps1 -AddinName "BimParameterManager" -Mode "team" -ServerPath "\\SERVER-HP\BIM-Tools"
#
# Mode:
#   user  → Deploy cho máy hiện tại (%APPDATA%\Autodesk\Revit\Addins\2026\)
#   team  → Copy lên shared folder để team tự cài

param(
    [Parameter(Mandatory=$true)]
    [string]$AddinName,

    [Parameter(Mandatory=$false)]
    [ValidateSet("user","team")]
    [string]$Mode = "user",

    [Parameter(Mandatory=$false)]
    [string]$RevitVersion = "2026",

    [Parameter(Mandatory=$false)]
    [string]$ServerPath = "\\SERVER-HP\BIM-Tools\Addins",

    [Parameter(Mandatory=$false)]
    [string]$BuildPath = "bin\Release"
)

$ProjectName  = "HP_$AddinName"
$DllFile      = "$BuildPath\$ProjectName.dll"
$AddinFile    = "$ProjectName.addin"
$UserDeploy   = "$env:APPDATA\Autodesk\Revit\Addins\$RevitVersion"
$TeamDeploy   = "$ServerPath\Revit$RevitVersion\$ProjectName"
$Today        = Get-Date -Format "yyyyMMdd"
$DeployedBy   = $env:USERNAME

Write-Host ""
Write-Host "╔══════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  HOÀNG PHÚC — Revit Add-in Deploy Tool      ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Add-in : $ProjectName" -ForegroundColor Yellow
Write-Host "  Mode   : $Mode" -ForegroundColor Yellow
Write-Host "  Revit  : $RevitVersion" -ForegroundColor Yellow
Write-Host ""

# ── Kiểm tra file build tồn tại ───────────────────────────────────
if (-not (Test-Path $DllFile)) {
    Write-Host "❌ Không tìm thấy: $DllFile" -ForegroundColor Red
    Write-Host "   → Hãy Build Release trong Visual Studio trước." -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $AddinFile)) {
    Write-Host "❌ Không tìm thấy: $AddinFile" -ForegroundColor Red
    exit 1
}

# ── Deploy per-user (máy hiện tại) ────────────────────────────────
if ($Mode -eq "user") {
    Write-Host "📦 Deploy → $UserDeploy" -ForegroundColor Cyan

    # Backup file cũ nếu có
    $OldDll = "$UserDeploy\$ProjectName.dll"
    if (Test-Path $OldDll) {
        $BackupName = "${ProjectName}_backup_${Today}.dll"
        Copy-Item $OldDll "$UserDeploy\$BackupName" -Force
        Write-Host "  💾 Backup: $BackupName" -ForegroundColor Gray
    }

    New-Item -ItemType Directory -Force -Path $UserDeploy | Out-Null
    Copy-Item $DllFile   "$UserDeploy\$ProjectName.dll"   -Force
    Copy-Item $AddinFile "$UserDeploy\$ProjectName.addin" -Force

    Write-Host "  ✅ $ProjectName.dll" -ForegroundColor Green
    Write-Host "  ✅ $ProjectName.addin" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Deploy thành công. Khởi động lại Revit để áp dụng." -ForegroundColor Green
}

# ── Deploy lên shared folder (team) ───────────────────────────────
if ($Mode -eq "team") {
    Write-Host "📦 Deploy → $TeamDeploy" -ForegroundColor Cyan

    if (-not (Test-Path $ServerPath)) {
        Write-Host "❌ Không kết nối được server: $ServerPath" -ForegroundColor Red
        Write-Host "   → Kiểm tra VPN hoặc kết nối mạng nội bộ." -ForegroundColor Red
        exit 1
    }

    New-Item -ItemType Directory -Force -Path $TeamDeploy | Out-Null
    Copy-Item $DllFile   "$TeamDeploy\$ProjectName.dll"   -Force
    Copy-Item $AddinFile "$TeamDeploy\$ProjectName.addin" -Force

    # Cập nhật CHANGELOG tự động
    $ChangelogPath = "$TeamDeploy\CHANGELOG.md"
    $NewEntry = "`n## Deploy — $Today`n- File: $ProjectName.dll`n- Deployed by: $DeployedBy`n- Revit: $RevitVersion`n"
    if (Test-Path $ChangelogPath) {
        $NewEntry | Add-Content $ChangelogPath
    } else {
        "# CHANGELOG — $ProjectName`n© 2026 Hoàng Phúc BIM Division`n$NewEntry" | Out-File $ChangelogPath -Encoding UTF8
    }

    Write-Host "  ✅ $ProjectName.dll" -ForegroundColor Green
    Write-Host "  ✅ $ProjectName.addin" -ForegroundColor Green
    Write-Host "  ✅ CHANGELOG.md cập nhật" -ForegroundColor Green
    Write-Host ""
    Write-Host "✅ Upload lên server thành công." -ForegroundColor Green
    Write-Host "   Thông báo team copy từ: $TeamDeploy" -ForegroundColor Yellow
}

# ── Hướng dẫn rollback ────────────────────────────────────────────
Write-Host ""
Write-Host "  💡 Rollback nếu có lỗi:" -ForegroundColor Gray
Write-Host "     Rename $ProjectName.addin → $ProjectName.addin.bak" -ForegroundColor Gray
Write-Host "     Restart Revit → add-in sẽ không load." -ForegroundColor Gray
Write-Host ""
