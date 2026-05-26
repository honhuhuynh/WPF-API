# ╔══════════════════════════════════════════════════════════════════╗
# ║         CÔNG TY TNHH MTV HOÀNG PHÚC — BIM DIVISION             ║
# ║         Script: Tạo scaffold Revit Add-in project mới           ║
# ║         © 2026 Hoàng Phúc Consultant. All rights reserved.      ║
# ╚══════════════════════════════════════════════════════════════════╝
#
# Cách dùng:
#   .\new-addin.ps1 -AddinName "BimParameterManager" -OutputPath "D:\BIM-Dev\Addins"
#
# Kết quả:
#   D:\BIM-Dev\Addins\HP_BimParameterManager\  (đầy đủ scaffold chuẩn Hoàng Phúc)

param(
    [Parameter(Mandatory=$true)]
    [string]$AddinName,

    [Parameter(Mandatory=$false)]
    [string]$OutputPath = "D:\BIM-Dev\Addins",

    [Parameter(Mandatory=$false)]
    [string]$RevitVersion = "2026",

    [Parameter(Mandatory=$false)]
    [string]$Author = "Hoàng Phúc BIM Division"
)

# ── Chuẩn hoá tên ──────────────────────────────────────────────────
$ProjectName = "HP_$AddinName"
$ProjectRoot = Join-Path $OutputPath $ProjectName
$NewGuid     = [System.Guid]::NewGuid().ToString().ToUpper()
$Today       = Get-Date -Format "yyyy-MM-dd"
$RevitDll    = "C:\Program Files\Autodesk\Revit $RevitVersion"

Write-Host ""
Write-Host "╔══════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  HOÀNG PHÚC — Revit Add-in Scaffold Tool    ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Project  : $ProjectName" -ForegroundColor Yellow
Write-Host "  GUID     : $NewGuid" -ForegroundColor Yellow
Write-Host "  Output   : $ProjectRoot" -ForegroundColor Yellow
Write-Host "  Revit    : $RevitVersion" -ForegroundColor Yellow
Write-Host ""

# ── Kiểm tra thư mục đã tồn tại ───────────────────────────────────
if (Test-Path $ProjectRoot) {
    Write-Host "⚠️  Thư mục đã tồn tại: $ProjectRoot" -ForegroundColor Red
    $confirm = Read-Host "Ghi đè? (y/N)"
    if ($confirm -ne "y") { exit 0 }
}

# ── Tạo cấu trúc thư mục ──────────────────────────────────────────
$folders = @(
    $ProjectRoot,
    "$ProjectRoot\Commands",
    "$ProjectRoot\UI",
    "$ProjectRoot\Models",
    "$ProjectRoot\Helpers",
    "$ProjectRoot\Resources"
)
foreach ($f in $folders) {
    New-Item -ItemType Directory -Force -Path $f | Out-Null
}
Write-Host "✅ Tạo cấu trúc thư mục" -ForegroundColor Green

# ── File: .csproj ─────────────────────────────────────────────────
$csproj = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net48</TargetFramework>
    <AssemblyName>$ProjectName</AssemblyName>
    <RootNamespace>$ProjectName</RootNamespace>
    <UseWPF>true</UseWPF>
    <Nullable>enable</Nullable>
    <LangVersion>latest</LangVersion>
    <Company>Công ty TNHH MTV Hoàng Phúc</Company>
    <Copyright>© 2026 Hoàng Phúc Consultant Co., Ltd</Copyright>
    <Trademark>HP BIM Division</Trademark>
    <AssemblyVersion>1.0.0.0</AssemblyVersion>
    <FileVersion>1.0.0.0</FileVersion>
  </PropertyGroup>
  <ItemGroup>
    <Reference Include="RevitAPI">
      <HintPath>$RevitDll\RevitAPI.dll</HintPath>
      <Private>False</Private>
    </Reference>
    <Reference Include="RevitAPIUI">
      <HintPath>$RevitDll\RevitAPIUI.dll</HintPath>
      <Private>False</Private>
    </Reference>
  </ItemGroup>
  <ItemGroup>
    <Resource Include="Resources\logo_HP.png" />
  </ItemGroup>
</Project>
"@
$csproj | Out-File "$ProjectRoot\$ProjectName.csproj" -Encoding UTF8
Write-Host "✅ Tạo $ProjectName.csproj" -ForegroundColor Green

# ── File: .addin manifest ─────────────────────────────────────────
$addin = @"
<?xml version="1.0" encoding="utf-8"?>
<!-- © 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division -->
<RevitAddIns>
  <AddIn Type="Command">
    <Name>$ProjectName</Name>
    <Assembly>$ProjectName.dll</Assembly>
    <AddInId>$NewGuid</AddInId>
    <FullClassName>$ProjectName.Commands.${AddinName}Command</FullClassName>
    <VendorId>HPCO</VendorId>
    <VendorDescription>Hoang Phuc Consultant Co., Ltd | BIM Division</VendorDescription>
  </AddIn>
</RevitAddIns>
"@
$addin | Out-File "$ProjectRoot\$ProjectName.addin" -Encoding UTF8
Write-Host "✅ Tạo $ProjectName.addin (GUID: $NewGuid)" -ForegroundColor Green

# ── File: Command.cs ──────────────────────────────────────────────
$command = @"
// © 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division
// File: Commands/${AddinName}Command.cs
// Tạo bởi: $Author | $Today

using System;
using System.Windows.Interop;
using Autodesk.Revit.Attributes;
using Autodesk.Revit.DB;
using Autodesk.Revit.UI;
using $ProjectName.UI;

namespace $ProjectName.Commands
{
    [Transaction(TransactionMode.Manual)]
    [Regeneration(RegenerationOption.Manual)]
    public class ${AddinName}Command : IExternalCommand
    {
        public Result Execute(
            ExternalCommandData commandData,
            ref string message,
            ElementSet elements)
        {
            try
            {
                UIApplication uiApp = commandData.Application;
                UIDocument uiDoc = uiApp.ActiveUIDocument;
                Document doc = uiDoc.Document;

                if (doc == null || doc.IsFamilyDocument)
                {
                    TaskDialog.Show("Hoàng Phúc BIM",
                        "Vui lòng mở một Project trước khi chạy lệnh này.");
                    return Result.Cancelled;
                }

                var window = new MainWindow(uiApp, doc);
                WindowInteropHelper helper = new WindowInteropHelper(window);
                helper.Owner = uiApp.MainWindowHandle;
                bool? result = window.ShowDialog();

                return result == true ? Result.Succeeded : Result.Cancelled;
            }
            catch (OperationCanceledException)
            {
                return Result.Cancelled;
            }
            catch (Exception ex)
            {
                message = $"[HP BIM] {ex.Message}";
                return Result.Failed;
            }
        }
    }
}
"@
$command | Out-File "$ProjectRoot\Commands\${AddinName}Command.cs" -Encoding UTF8
Write-Host "✅ Tạo Commands\${AddinName}Command.cs" -ForegroundColor Green

# ── File: MainWindow.xaml ─────────────────────────────────────────
$xaml = @"
<Window x:Class="$ProjectName.UI.MainWindow"
        xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="HP $AddinName" Height="400" Width="600"
        WindowStartupLocation="CenterScreen"
        ResizeMode="NoResize">
    <Grid Margin="16">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- Header -->
        <StackPanel Grid.Row="0" Orientation="Horizontal" Margin="0,0,0,12">
            <TextBlock Text="HP $AddinName" FontSize="16" FontWeight="Bold" Foreground="#8B0000"/>
            <TextBlock Text=" | Hoàng Phúc BIM" FontSize="12" Foreground="#666" VerticalAlignment="Bottom" Margin="8,0,0,2"/>
        </StackPanel>

        <!-- Content area -->
        <Border Grid.Row="1" BorderBrush="#DDD" BorderThickness="1" Padding="12">
            <TextBlock Text="[Thêm UI controls tại đây]" Foreground="#999" HorizontalAlignment="Center" VerticalAlignment="Center"/>
        </Border>

        <!-- Footer buttons -->
        <StackPanel Grid.Row="2" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,12,0,0">
            <Button x:Name="BtnApply" Content="Áp dụng" Width="90" Height="30"
                    Background="#8B0000" Foreground="White" Margin="0,0,8,0"
                    Click="BtnApply_Click"/>
            <Button x:Name="BtnCancel" Content="Huỷ" Width="70" Height="30"
                    Click="BtnCancel_Click"/>
        </StackPanel>
    </Grid>
</Window>
"@
$xaml | Out-File "$ProjectRoot\UI\MainWindow.xaml" -Encoding UTF8
Write-Host "✅ Tạo UI\MainWindow.xaml" -ForegroundColor Green

# ── File: MainWindow.xaml.cs ──────────────────────────────────────
$codebehind = @"
// © 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division
using System;
using System.Windows;
using Autodesk.Revit.DB;
using Autodesk.Revit.UI;

namespace $ProjectName.UI
{
    public partial class MainWindow : Window
    {
        private readonly UIApplication _uiApp;
        private readonly Document _doc;

        public MainWindow(UIApplication uiApp, Document doc)
        {
            InitializeComponent();
            _uiApp = uiApp;
            _doc = doc;
        }

        private void BtnApply_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                using (Transaction tx = new Transaction(_doc, "HP - $AddinName"))
                {
                    tx.Start();
                    // TODO: Thêm logic xử lý tại đây
                    tx.Commit();
                }
                DialogResult = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Lỗi: {ex.Message}", "Hoàng Phúc BIM", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void BtnCancel_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
        }
    }
}
"@
$codebehind | Out-File "$ProjectRoot\UI\MainWindow.xaml.cs" -Encoding UTF8
Write-Host "✅ Tạo UI\MainWindow.xaml.cs" -ForegroundColor Green

# ── File: RevitHelper.cs ──────────────────────────────────────────
$helper = @"
// © 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division
// File: Helpers/RevitHelper.cs — Utility methods tái sử dụng

using System.Collections.Generic;
using Autodesk.Revit.DB;

namespace $ProjectName.Helpers
{
    public static class RevitHelper
    {
        /// <summary>Lấy tất cả element theo Category</summary>
        public static IList<Element> GetElementsByCategory(Document doc, BuiltInCategory category)
            => new FilteredElementCollector(doc)
                .OfCategory(category)
                .WhereElementIsNotElementType()
                .ToElements();

        /// <summary>Set string parameter an toàn — có null check và readonly check</summary>
        public static bool TrySetParameter(Element element, string paramName, string value)
        {
            Parameter param = element.LookupParameter(paramName);
            if (param == null || param.IsReadOnly) return false;
            param.Set(value);
            return true;
        }

        /// <summary>Lấy giá trị string parameter an toàn</summary>
        public static string GetParameterValue(Element element, string paramName)
        {
            Parameter param = element.LookupParameter(paramName);
            return param?.AsString() ?? string.Empty;
        }
    }
}
"@
$helper | Out-File "$ProjectRoot\Helpers\RevitHelper.cs" -Encoding UTF8
Write-Host "✅ Tạo Helpers\RevitHelper.cs" -ForegroundColor Green

# ── File: CHANGELOG.md ────────────────────────────────────────────
$changelog = @"
# CHANGELOG — $ProjectName
© 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division

## v1.0.0 — $Today
- Khởi tạo project từ HP scaffold template
- Tạo bởi: $Author
- Revit target: $RevitVersion
"@
$changelog | Out-File "$ProjectRoot\CHANGELOG.md" -Encoding UTF8
Write-Host "✅ Tạo CHANGELOG.md" -ForegroundColor Green

# ── Kết quả ───────────────────────────────────────────────────────
Write-Host ""
Write-Host "╔══════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║  ✅ SCAFFOLD HOÀN THÀNH                     ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "  Thư mục: $ProjectRoot"
Write-Host ""
Write-Host "  Bước tiếp theo:"
Write-Host "  1. Mở $ProjectName.csproj bằng Visual Studio 2022"
Write-Host "  2. Verify reference path đến RevitAPI.dll"
Write-Host "  3. Bắt đầu code trong Commands\${AddinName}Command.cs"
Write-Host "  4. Deploy: .\deploy.ps1 -AddinName `"$AddinName`""
Write-Host ""
