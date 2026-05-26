---
name: revit-api-csharp-wpf
description: >
  [WHAT] Hướng dẫn Claude lập trình Revit API với C# WPF để build External Command add-in cho Autodesk Revit 2026.
  [WHEN] Dùng khi user yêu cầu viết, debug, review hoặc deploy Revit add-in bằng C#.
  [TRIGGERS] "viết add-in Revit", "Revit API", "External Command", "IExternalCommand", "RevitAddin", "WPF dialog Revit", "Transaction Revit", "FilteredElementCollector", "parameter Revit".
  [FILE TYPES] .cs, .csproj, .addin, .xaml, .xaml.cs
metadata:
  author: Huỳnh — IT BIM, Công ty TNHH MTV Hoàng Phúc
  organization: Công ty TNHH MTV Hoàng Phúc — BIM Division
  version: 1.2.0
  revit_target: Revit 2026
  dotnet_target: .NET Framework 4.8
  ide: Visual Studio 2022
  last_updated: 2026-05-26
  copyright: © 2026 Công ty TNHH MTV Hoàng Phúc. All rights reserved.
  mvvm_pattern: Full MVVM (ViewModel + INotifyPropertyChanged + RelayCommand)
---

<!--
╔══════════════════════════════════════════════════════════════════╗
║         CÔNG TY TNHH MTV HOÀNG PHÚC — BIM DIVISION             ║
║         Revit API C# WPF — Official Skill Document              ║
║         © 2026 Hoàng Phúc Consultant. All rights reserved.      ║
╚══════════════════════════════════════════════════════════════════╝
-->

# Revit API C# WPF — Skill Lập Trình Add-in Chuẩn Hoàng Phúc

> **© 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division**
> Tài liệu nội bộ. Không phát hành ra bên ngoài khi chưa có sự đồng ý của Ban Giám Đốc.

---

## Tổng quan

Skill này hướng dẫn Claude hỗ trợ lập trình Revit API với C# WPF (sử dụng **Full MVVM Pattern**) để xây dựng External Command add-in cho **Autodesk Revit 2026**, phục vụ team BIM của Công ty Hoàng Phúc (5+ người). Mọi code output phải qua **Self-Review Gate 11 điểm** và tuân thủ **12 Revit API Guard Rules** trước khi trả lời user. Skill lấy **BIM Parameter Manager** làm example project xuyên suốt.

---

## ⚙️ Environment Setup

### Môi trường chuẩn Hoàng Phúc

| Thành phần | Phiên bản |
|---|---|
| Autodesk Revit | 2026 |
| .NET Framework | 4.8 |
| IDE | Visual Studio 2022 (Community/Pro) |
| RevitAPI.dll path | `C:\Program Files\Autodesk\Revit 2026\` |
| Deploy path (per-user) | `%APPDATA%\Autodesk\Revit\Addins\2026\` |
| Deploy path (all-users) | `C:\ProgramData\Autodesk\Revit\Addins\2026\` |

---

## 📁 Project Scaffold Chuẩn

Mọi add-in Hoàng Phúc phải có cấu trúc thư mục sau:

```
HP_{TenAddin}/
├── HP_{TenAddin}.csproj
├── HP_{TenAddin}.addin              ← Manifest file
├── App.cs                           ← IExternalApplication (nếu dùng)
├── Commands/
│   └── {TenCommand}Command.cs      ← IExternalCommand (thin entry point)
├── ViewModels/                      ← MVVM: Business logic + ICommand
│   ├── ViewModelBase.cs             ← INotifyPropertyChanged + SetProperty<T>
│   └── {TenDialog}ViewModel.cs     ← ViewModel (Revit API logic + binding)
├── UI/
│   ├── {TenDialog}Window.xaml      ← WPF View (data binding, không có logic)
│   └── {TenDialog}Window.xaml.cs   ← Code-behind (minimal: InitializeComponent + DataContext)
├── Models/
│   └── {TenModel}.cs               ← Data models / DTOs
├── Helpers/
│   ├── RelayCommand.cs              ← ICommand implementation
│   └── RevitHelper.cs              ← Utility methods tái sử dụng
└── Resources/
    └── HP_Logo.png                  ← Branding Hoàng Phúc
```

### File `.addin` Manifest Mẫu

```xml
<?xml version="1.0" encoding="utf-8"?>
<RevitAddIns>
  <AddIn Type="Command">
    <Name>HP_{TenAddin}</Name>
    <Assembly>HP_{TenAddin}.dll</Assembly>
    <AddInId>XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX</AddInId>
    <!-- Tạo GUID mới bằng: Tools > Create GUID trong Visual Studio -->
    <FullClassName>HP_{TenAddin}.Commands.{TenCommand}Command</FullClassName>
    <VendorId>HPCO</VendorId>
    <VendorDescription>Hoang Phuc Consultant Co., Ltd | BIM Division</VendorDescription>
  </AddIn>
</RevitAddIns>
```

### File `.csproj` Template (.NET Framework 4.8)

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net48</TargetFramework>
    <AssemblyName>HP_{TenAddin}</AssemblyName>
    <RootNamespace>HP_{TenAddin}</RootNamespace>
    <UseWPF>true</UseWPF>
    <Nullable>enable</Nullable>
    <LangVersion>latest</LangVersion>
  </PropertyGroup>
  <ItemGroup>
    <Reference Include="RevitAPI">
      <HintPath>C:\Program Files\Autodesk\Revit 2026\RevitAPI.dll</HintPath>
      <Private>False</Private>
    </Reference>
    <Reference Include="RevitAPIUI">
      <HintPath>C:\Program Files\Autodesk\Revit 2026\RevitAPIUI.dll</HintPath>
      <Private>False</Private>
    </Reference>
  </ItemGroup>
</Project>
```

---

## 🏗️ MVVM Architecture — Full Pattern chuẩn

> **MVVM (Model-View-ViewModel)** là architectural pattern do Microsoft phát minh cho WPF (2005, John Gossman). Trong context Revit add-in Hoàng Phúc, MVVM tách biệt:
> - **View** (XAML) — UI only, không có business logic
> - **ViewModel** — Binding + INotifyPropertyChanged + Revit API (Transaction, Collector)
> - **Model** — Data objects / DTOs
> - **Command** — Thin entry point (IExternalCommand) → mở ViewModel vào WPF Window

### Luồng MVVM trong Revit Add-in

```
┌─────────────────────────────────────────────┐
│ Command (IExternalCommand)                  │ ← Entry point: Revit gọi Execute()
│ ↓                                           │
│ Command.Execute() → Window(uiApp, doc)     │
└─────────────────────────────────────────────┘
                    ↓
        ┌───────────────────────────┐
        │ ViewModel (MVVM logic)    │ ← INotifyPropertyChanged + Revit API
        │ - StatusMessage           │   - FilteredElementCollector
        │ - IsProcessing            │   - Transaction.Start/Commit
        │ - ApplyCommand (ICommand) │   - Parameter.Set()
        │ - CancelCommand           │
        └───────────────────────────┘
                    ↕ {Binding}
        ┌───────────────────────────┐
        │ WPF Window (XAML)         │ ← Pure UI
        │ - Buttons: {Binding Command}
        │ - TextBlock: {Binding StatusMessage}
        │ - Code-behind: ~10 dòng
        └───────────────────────────┘
```

### MVVM Core Files

#### Helper: ViewModelBase.cs (Helpers/)
```csharp
using System;
using System.ComponentModel;
using System.Runtime.CompilerServices;

namespace HP_{TenAddin}.Helpers
{
    public abstract class ViewModelBase : INotifyPropertyChanged
    {
        public event PropertyChangedEventHandler PropertyChanged;

        protected void OnPropertyChanged([CallerMemberName] string propertyName = null)
            => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));

        protected bool SetProperty<T>(ref T field, T value, [CallerMemberName] string propertyName = null)
        {
            if (EqualityComparer<T>.Default.Equals(field, value))
                return false;

            field = value;
            OnPropertyChanged(propertyName);
            return true;
        }
    }
}
```

#### Helper: RelayCommand.cs (Helpers/)
```csharp
using System;
using System.Windows.Input;

namespace HP_{TenAddin}.Helpers
{
    public class RelayCommand : ICommand
    {
        private readonly Action<object> _execute;
        private readonly Func<object, bool> _canExecute;

        public event EventHandler CanExecuteChanged
        {
            add => CommandManager.RequerySuggested += value;
            remove => CommandManager.RequerySuggested -= value;
        }

        public RelayCommand(Action<object> execute, Func<object, bool> canExecute = null)
        {
            _execute = execute ?? throw new ArgumentNullException(nameof(execute));
            _canExecute = canExecute;
        }

        public bool CanExecute(object parameter) => _canExecute?.Invoke(parameter) ?? true;
        public void Execute(object parameter) => _execute(parameter);
    }
}
```

---

## Instructions

### Bước 1: Phân tích yêu cầu

Khi user đưa ra yêu cầu lập trình, Claude phải xác định:

1. **Mục tiêu add-in**: Làm gì? Với element nào? Output là gì?
2. **Scope**: Toàn model hay selection hiện tại?
3. **Transaction**: Có thay đổi model không? → bắt buộc có `Transaction`
4. **UI cần thiết**: Chỉ cần thông báo (`TaskDialog`) hay cần WPF dialog đầy đủ?
5. **Deploy target**: Per-user hay all-users (team)?

---

### Bước 2: Áp dụng 10 Revit API Guard Rules

> ⚠️ **BẮT BUỘC** — Claude phải kiểm tra tất cả 10 rules trước khi viết code.

#### GUARD RULE #1 — Transaction Wrapping
Mọi thao tác **thay đổi model** (set parameter, delete, move, create) **phải** nằm trong `Transaction`:

```csharp
// ✅ ĐÚNG
using (Transaction tx = new Transaction(doc, "HP - Set Parameter"))
{
    tx.Start();
    // ... thay đổi model ...
    tx.Commit();
}

// ❌ SAI — sẽ crash Revit không báo lỗi
element.get_Parameter(BuiltInParameter.ALL_MODEL_MARK).Set("HP-001");
```

#### GUARD RULE #2 — Read-Only Context
Không bao giờ modify element bên trong `FilteredElementCollector` loop nếu chưa collect xong:

```csharp
// ✅ ĐÚNG — collect trước, modify sau
var elements = new FilteredElementCollector(doc)
    .OfClass(typeof(Wall))
    .ToElements(); // ToElements() hoặc ToList() để thoát khỏi collector

using (Transaction tx = new Transaction(doc, "HP - Modify Walls"))
{
    tx.Start();
    foreach (var el in elements) { /* modify */ }
    tx.Commit();
}
```

#### GUARD RULE #3 — WPF Modal phải dùng WindowInteropHelper
WPF Window trong Revit **phải** set owner về Revit main window, nếu không dialog bị chìm xuống dưới:

```csharp
var window = new MyWpfWindow();
WindowInteropHelper helper = new WindowInteropHelper(window);
helper.Owner = uiApp.MainWindowHandle;
window.ShowDialog();
```

#### GUARD RULE #4 — ElementId vs UniqueId
- `ElementId`: dùng trong cùng session, không ổn định giữa các lần mở file
- `UniqueId` (string): dùng để lưu trữ, truyền qua API bên ngoài, log

```csharp
// Dùng UniqueId khi cần lưu/log
string uid = element.UniqueId;

// Dùng ElementId khi làm việc trong session hiện tại
ElementId id = element.Id;
```

#### GUARD RULE #5 — Null Check bắt buộc khi lấy Parameter

```csharp
Parameter param = element.LookupParameter("BIM_Status");
// ✅ ĐÚNG
if (param != null && !param.IsReadOnly)
{
    param.Set("Approved");
}
```

#### GUARD RULE #6 — Không dùng Revit API ngoài Revit API Context
Không gọi Revit API trong thread riêng (background thread, async/await) trừ khi dùng `ExternalEvent`:

```csharp
// ❌ SAI — sẽ crash
Task.Run(() => { doc.Delete(elementId); });

// ✅ ĐÚNG — dùng ExternalEvent nếu cần async
```

#### GUARD RULE #7 — Exception Handling chuẩn

```csharp
public Result Execute(ExternalCommandData commandData, ref string message, ElementSet elements)
{
    try
    {
        // ... logic ...
        return Result.Succeeded;
    }
    catch (OperationCanceledException)
    {
        // User cancel — không phải lỗi
        return Result.Cancelled;
    }
    catch (Exception ex)
    {
        message = $"[HP BIM Add-in] Lỗi: {ex.Message}";
        TaskDialog.Show("Hoàng Phúc — Lỗi hệ thống", ex.Message);
        return Result.Failed;
    }
}
```

#### GUARD RULE #8 — Shared Parameter phải dùng SharedParameterFile

```csharp
// Không hardcode BuiltInParameter nếu dùng Shared Parameter
// Phải dùng LookupParameter("TenParam") hoặc get_Parameter(guid)
```

#### GUARD RULE #9 — RevitAPI.dll không copy vào output
Trong `.csproj`, **bắt buộc** set `<Private>False</Private>` cho RevitAPI reference để không copy `.dll` vào thư mục build (đã có sẵn trong máy có Revit).

#### GUARD RULE #10 — GUID add-in phải unique
Mỗi add-in **phải** có GUID riêng trong file `.addin`. Không copy GUID từ add-in khác. Dùng `Tools > Create GUID` trong Visual Studio.

#### GUARD RULE #11 — ViewModel phải implement ViewModelBase
Tất cả ViewModel **phải** kế thừa `ViewModelBase` (implements `INotifyPropertyChanged`) để hỗ trợ data binding. Không implement `INotifyPropertyChanged` trực tiếp:

```csharp
// ✅ ĐÚNG
public class BimParameterManagerViewModel : ViewModelBase
{
    private string _statusMessage;
    public string StatusMessage
    {
        get => _statusMessage;
        set => SetProperty(ref _statusMessage, value);
    }
}

// ❌ SAI — implement trực tiếp
public class BimParameterManagerViewModel : INotifyPropertyChanged
{
    // ... boilerplate code ...
}
```

#### GUARD RULE #12 — Revit API call chỉ trong ViewModel, không trong code-behind
Code-behind của WPF Window **chỉ được phép**:
- `InitializeComponent()`
- `DataContext = new ViewModel(...)`
- `vm.RequestClose += ...`

**Không được phép**: `FilteredElementCollector`, `Transaction`, `Parameter.Set()`, lấy data từ UI controls trực tiếp.

```csharp
// ✅ ĐÚNG — ViewModel chứa Revit logic
public class BimParameterManagerViewModel : ViewModelBase
{
    public ICommand ApplyCommand { get; }
    
    private void OnApply(object parameter)
    {
        using (Transaction tx = new Transaction(_doc, "..."))
        {
            // ... Revit API logic ...
        }
    }
}

// ❌ SAI — Code-behind chứa Revit logic
private void BtnApply_Click(object sender, RoutedEventArgs e)
{
    using (Transaction tx = new Transaction(_doc, "..."))
    {
        // ... Revit API logic ...
    }
}
```

---

### Bước 3: Self-Review Gate — 11 Điểm Bắt Buộc

> Claude **phải** tự kiểm tra 11 điểm này trước khi output code. Nếu fail bất kỳ điểm nào → sửa trước khi trả lời.

```
SELF-REVIEW CHECKLIST — HP Revit Add-in (MVVM)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[ ] 1. TRANSACTION  — Mọi thao tác write model đều có Transaction.Start/Commit?
[ ] 2. NULL CHECK   — Mọi Parameter, Element, Document đều có null check?
[ ] 3. WPF OWNER   — ShowDialog() đã set WindowInteropHelper.Owner?
[ ] 4. EXCEPTION   — Có try/catch với Result.Failed và message rõ ràng?
[ ] 5. THREADING   — Không có Revit API call trong async/Task.Run?
[ ] 6. REFERENCE   — RevitAPI.dll có <Private>False</Private> trong .csproj?
[ ] 7. GUID        — File .addin có GUID placeholder rõ ràng, không duplicate?
[ ] 8. NAMESPACE   — Namespace theo pattern HP_{TenAddin}.{Layer}?
[ ] 9. VIEWMODEL   — ViewModel kế thừa ViewModelBase (INotifyPropertyChanged)?
[ ] 10. BINDING    — XAML dùng {Binding Command} thay vì Click event handler?
[ ] 11. CODEBEHIND — Code-behind chỉ có InitializeComponent + DataContext + RequestClose?

→ Tất cả 11 PASS → OK để output
→ Bất kỳ FAIL → sửa trước khi trả lời user
```

---

### Bước 4: Viết Code theo Pattern Chuẩn

#### Pattern: External Command với WPF Dialog

```csharp
// Commands/BimParameterManagerCommand.cs
using Autodesk.Revit.Attributes;
using Autodesk.Revit.DB;
using Autodesk.Revit.UI;
using HP_BimParameterManager.UI;

namespace HP_BimParameterManager.Commands
{
    [Transaction(TransactionMode.Manual)]
    [Regeneration(RegenerationOption.Manual)]
    public class BimParameterManagerCommand : IExternalCommand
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

                // Kiểm tra document hợp lệ
                if (doc == null || doc.IsFamilyDocument)
                {
                    TaskDialog.Show("Hoàng Phúc BIM",
                        "Vui lòng mở một Project (không phải Family) trước khi chạy lệnh này.");
                    return Result.Cancelled;
                }

                // Mở WPF dialog với owner chuẩn
                var window = new BimParameterManagerWindow(uiApp, doc);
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
```

#### Pattern: ViewModel chuẩn HP (MVVM)

```csharp
// ViewModels/BimParameterManagerViewModel.cs
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using Autodesk.Revit.DB;
using Autodesk.Revit.UI;
using HP_BimParameterManager.Helpers;

namespace HP_BimParameterManager.ViewModels
{
    public class BimParameterManagerViewModel : ViewModelBase
    {
        private readonly UIApplication _uiApp;
        private readonly Document _doc;
        private string _statusMessage;
        private bool _isProcessing;
        private Visibility _statusVisibility = Visibility.Collapsed;

        public string StatusMessage
        {
            get => _statusMessage;
            set => SetProperty(ref _statusMessage, value);
        }

        public bool IsProcessing
        {
            get => _isProcessing;
            set => SetProperty(ref _isProcessing, value);
        }

        public Visibility StatusVisibility
        {
            get => _statusVisibility;
            set => SetProperty(ref _statusVisibility, value);
        }

        public ICommand ApplyCommand { get; }
        public ICommand CancelCommand { get; }

        public bool DialogResult { get; private set; }
        public event EventHandler RequestClose;

        public BimParameterManagerViewModel(UIApplication uiApp, Document doc)
        {
            _uiApp = uiApp;
            _doc = doc;
            ApplyCommand = new RelayCommand(OnApply, CanApply);
            CancelCommand = new RelayCommand(OnCancel);
        }

        private bool CanApply(object parameter) => !IsProcessing;

        private void OnApply(object parameter)
        {
            try
            {
                IsProcessing = true;
                StatusVisibility = Visibility.Visible;
                StatusMessage = "Đang xử lý...";

                // Guard Rule #2: Collect trước, modify sau
                var walls = new FilteredElementCollector(_doc)
                    .OfClass(typeof(Wall))
                    .ToElements();

                int successCount = 0;
                int skipCount = 0;

                // Guard Rule #1: Transaction wrapping
                using (Transaction tx = new Transaction(_doc, "HP - Apply BIM Parameters"))
                {
                    tx.Start();
                    try
                    {
                        foreach (Element wall in walls)
                        {
                            // Guard Rule #5: Null check khi lấy Parameter
                            Parameter param = wall.LookupParameter("BIM_Status");
                            if (param != null && !param.IsReadOnly)
                            {
                                param.Set("Approved");
                                successCount++;
                            }
                            else
                            {
                                skipCount++;
                            }
                        }
                        tx.Commit();
                    }
                    catch
                    {
                        tx.RollbackToSavepoint(tx.GetSavepoint());
                        throw;
                    }
                }

                // Feedback rõ ràng
                StatusMessage = $"✅ Hoàn thành!\n\nĐã xử lý: {successCount} phần tử\nBỏ qua: {skipCount}";
                DialogResult = true;
                RequestClose?.Invoke(this, EventArgs.Empty);
            }
            // Guard Rule #7: Exception handling chuẩn
            catch (OperationCanceledException)
            {
                StatusMessage = "Hoạt động đã bị hủy.";
            }
            catch (Exception ex)
            {
                StatusMessage = $"❌ Lỗi: {ex.Message}";
                DialogResult = false;
            }
            finally
            {
                IsProcessing = false;
            }
        }

        private void OnCancel(object parameter)
        {
            DialogResult = false;
            RequestClose?.Invoke(this, EventArgs.Empty);
        }
    }
}
```

#### Pattern: WPF Window chuẩn (MVVM) — Minimal code-behind

```csharp
// UI/BimParameterManagerWindow.xaml.cs
using System.Windows;
using System.Windows.Interop;
using Autodesk.Revit.DB;
using Autodesk.Revit.UI;
using HP_BimParameterManager.ViewModels;

namespace HP_BimParameterManager.UI
{
    public partial class BimParameterManagerWindow : Window
    {
        public BimParameterManagerWindow(UIApplication uiApp, Document doc)
        {
            InitializeComponent();
            
            // Guard Rule #12: Code-behind minimal, DataContext set ở đây
            var vm = new BimParameterManagerViewModel(uiApp, doc);
            DataContext = vm;
            
            // Phải set owner để không bị chìm (Guard Rule #3)
            WindowInteropHelper helper = new WindowInteropHelper(this);
            helper.Owner = uiApp.MainWindowHandle;
            
            // RequestClose event từ ViewModel
            vm.RequestClose += (s, e) =>
            {
                DialogResult = vm.DialogResult;
                Close();
            };
        }
    }
}
```

---

### Bước 5: Deploy cho Team

#### Deploy thủ công (5+ người)
```
1. Build Release trong Visual Studio
2. Copy HP_{TenAddin}.dll → %APPDATA%\Autodesk\Revit\Addins\2026\
3. Copy HP_{TenAddin}.addin → %APPDATA%\Autodesk\Revit\Addins\2026\
4. Khởi động lại Revit
5. Kiểm tra: Add-Ins tab → External Tools
```

#### Deploy qua shared folder (khuyến nghị cho Hoàng Phúc)
```
\\SERVER-HP\BIM-Tools\Addins\Revit2026\
├── HP_BimParameterManager.dll
├── HP_BimParameterManager.addin
└── CHANGELOG.md   ← ghi version, ngày deploy, người deploy
```

#### Rollback
```
1. Xóa hoặc rename file .addin → .addin.bak
2. Revit khởi động lại sẽ bỏ qua add-in đó
3. Không cần xóa .dll
```

#### Versioning convention
```
HP_{TenAddin}_v{Major}.{Minor}.{Patch}_{YYYYMMDD}
Ví dụ: HP_BimParameterManager_v1.2.0_20260516.dll
```

---

## 🎨 WPF UI Design Guidelines — Chuẩn Hoàng Phúc

> Lấy cảm hứng từ frontend-design thinking: **Clarity > Creativity** với add-in công cụ nội bộ. Ưu tiên tốc độ, phản hồi rõ ràng, và branding nhất quán — không cần animation hay maximalism.

### Nguyên tắc trước khi thiết kế WPF

Trả lời 3 câu hỏi này trước khi viết XAML:

1. **Ai dùng add-in này?** (KTS, kỹ sư kết cấu, MEP, dự toán?) → ảnh hưởng đến ngôn ngữ label, layout ưu tiên
2. **Tần suất dùng?** (hàng ngày / thỉnh thoảng) → Hàng ngày: tối giản, phím tắt. Thỉnh thoảng: label đầy đủ, tooltip
3. **Một điều user sẽ nhớ về add-in này là gì?** → Feedback rõ ràng, không để user đoán kết quả

### Color System — Bảng màu chuẩn HP

```xml
<!-- Dùng như ResourceDictionary hoặc inline style -->
<!-- Primary: Đỏ đậm Hoàng Phúc -->
<SolidColorBrush x:Key="HP_Primary"     Color="#8B0000"/>
<SolidColorBrush x:Key="HP_PrimaryHov"  Color="#A50000"/>  <!-- Hover state -->

<!-- Neutral -->
<SolidColorBrush x:Key="HP_Background"  Color="#F5F5F5"/>
<SolidColorBrush x:Key="HP_Surface"     Color="#FFFFFF"/>
<SolidColorBrush x:Key="HP_Border"      Color="#DDDDDD"/>
<SolidColorBrush x:Key="HP_TextPrimary" Color="#1A1A1A"/>
<SolidColorBrush x:Key="HP_TextMuted"   Color="#666666"/>

<!-- Status -->
<SolidColorBrush x:Key="HP_Success"     Color="#2E7D32"/>
<SolidColorBrush x:Key="HP_Warning"     Color="#F57C00"/>
<SolidColorBrush x:Key="HP_Error"       Color="#C62828"/>
```

### Typography — Font chuẩn

```xml
<!-- Segoe UI — font chuẩn Windows, không dùng font mặc định hệ thống -->
<!-- Header add-in -->
<TextBlock Text="HP BIM Parameter Manager"
           FontFamily="Segoe UI" FontSize="15" FontWeight="SemiBold"
           Foreground="#8B0000"/>

<!-- Label thường -->
<TextBlock FontFamily="Segoe UI" FontSize="12" Foreground="#1A1A1A"/>

<!-- Muted / hint text -->
<TextBlock FontFamily="Segoe UI" FontSize="11" Foreground="#666666"/>
```

### Layout Template chuẩn HP

```xml
<Window ... Title="HP {TenAddin}" Height="420" Width="580"
        FontFamily="Segoe UI" Background="#F5F5F5"
        WindowStartupLocation="CenterScreen" ResizeMode="NoResize">
    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="48"/>   <!-- Header cố định -->
            <RowDefinition Height="*"/>    <!-- Content -->
            <RowDefinition Height="Auto"/> <!-- Status bar -->
            <RowDefinition Height="52"/>   <!-- Footer buttons -->
        </Grid.RowDefinitions>

        <!-- HEADER: Branding bắt buộc -->
        <Border Grid.Row="0" Background="#8B0000">
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Margin="16,0">
                <TextBlock Text="HP" FontSize="16" FontWeight="Bold"
                           Foreground="White" VerticalAlignment="Center"/>
                <TextBlock Text=" | {Tên add-in}" FontSize="13"
                           Foreground="#FFCCCC" VerticalAlignment="Center"/>
            </StackPanel>
        </Border>

        <!-- CONTENT: Nội dung chính -->
        <ScrollViewer Grid.Row="1" Margin="16,12">
            <!-- ... controls ... -->
        </ScrollViewer>

        <!-- STATUS BAR: Feedback tiến trình (hiện khi đang xử lý, MVVM binding) -->
        <Border Grid.Row="2" Background="#FFF8E1" Padding="16,6"
                Visibility="{Binding StatusVisibility}">
            <TextBlock Text="{Binding StatusMessage}"
                       FontSize="11" Foreground="#F57C00"/>
        </Border>

        <!-- FOOTER: Buttons (MVVM Command binding) -->
        <Border Grid.Row="3" Background="#EEEEEE"
                BorderBrush="#DDDDDD" BorderThickness="0,1,0,0">
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right"
                        VerticalAlignment="Center" Margin="16,0">
                <Button Content="Áp dụng" Width="100" Height="32" Margin="0,0,8,0"
                        Background="#8B0000" Foreground="White" BorderThickness="0"
                        IsEnabled="{Binding IsProcessing, Converter={StaticResource InverseBoolConverter}}"
                        Command="{Binding ApplyCommand}"/>
                <Button Content="Đóng" Width="72" Height="32"
                        Background="Transparent" BorderBrush="#CCCCCC"
                        Command="{Binding CancelCommand}"/>
            </StackPanel>
        </Border>
    </Grid>
</Window>
```

### Feedback Rules — Không để user đoán kết quả

```csharp
// ✅ ĐÚNG — Feedback cụ thể, có số liệu
TaskDialog.Show("Hoàng Phúc BIM",
    $"✅ Hoàn thành!\n\nĐã xử lý: {successCount} phần tử\nBỏ qua: {skipCount} (read-only hoặc không có parameter)\nLỗi: {errorCount}");

// ❌ SAI — Mơ hồ, user không biết chuyện gì xảy ra
TaskDialog.Show("Done", "Completed.");

// ✅ Progress trong WPF khi xử lý nhiều element (>50)
ProgressBar.Value = (double)processed / total * 100;
StatusText.Text = $"Đang xử lý {processed}/{total}...";

// ✅ Error message có hướng dẫn xử lý
TaskDialog.Show("Hoàng Phúc BIM — Lỗi",
    $"Không thể gán parameter '{paramName}'.\n\nNguyên nhân: Parameter là Read-Only.\nHướng xử lý: Kiểm tra lại Shared Parameter file hoặc quyền chỉnh sửa model.");
```

### NEVER — Những thứ không làm trong WPF add-in (MVVM)

```
❌ Màu nền trắng trơn không có header branding HP
❌ Button mặc định Windows không có style (xám, vuông góc)
❌ Label "OK" / "Cancel" thay vì "Áp dụng" / "Đóng" (dùng tiếng Việt)
❌ Không có feedback sau khi xử lý xong
❌ Font mặc định hệ thống (không khai báo FontFamily)
❌ Dialog quá nhỏ (<400px) hoặc quá to (>800px) không có lý do
❌ Animation / transition phức tạp → làm chậm công việc

MVVM-SPECIFIC — Bắt buộc tuân thủ:
❌ Business logic (Transaction, Collector, Parameter.Set) trong code-behind — phải ở ViewModel
❌ ICommand (RelayCommand) implement trực tiếp trong Window — phải ở ViewModel + binding
❌ Dùng x:Name để thao tác control từ code-behind — thay bằng data binding
❌ ViewModel không kế thừa ViewModelBase — phải implement INotifyPropertyChanged chuẩn
❌ Event handler Click trong XAML — dùng Command={Binding} thay vì Click=
```

---

## Examples

### Ví dụ 1: Build BIM Parameter Manager — MVVM Pattern (Example Project)

**User nói:** "Viết add-in để gán parameter 'BIM_Status' = 'Approved' cho tất cả Wall trong model (với WPF dialog + feedback)"

**Claude làm:**
1. Xác định: write operation → cần Transaction → ViewModel chứa logic
2. Xác định: toàn model → `FilteredElementCollector` với `OfClass(typeof(Wall))`
3. Xác định: custom parameter → dùng `LookupParameter()` với null check
4. Áp dụng MVVM: Command (thin) → ViewModel (Revit logic) → Window code-behind (minimal) + XAML binding
5. Chạy Self-Review Gate 11 điểm
6. Output code theo scaffold chuẩn HP

**Result (3 phần):**

**Part 1: Command (thin entry point)**
```csharp
// Commands/SetBimStatusCommand.cs
[Transaction(TransactionMode.Manual)]
[Regeneration(RegenerationOption.Manual)]
public class SetBimStatusCommand : IExternalCommand
{
    public Result Execute(ExternalCommandData commandData, ref string message, ElementSet elements)
    {
        try
        {
            UIApplication uiApp = commandData.Application;
            UIDocument uiDoc = uiApp.ActiveUIDocument;
            Document doc = uiDoc.Document;

            if (doc == null || doc.IsFamilyDocument)
            {
                TaskDialog.Show("Hoàng Phúc BIM", "Vui lòng mở Project trước.");
                return Result.Cancelled;
            }

            // Thin Command: chỉ mở Window, pass context, không có logic
            var window = new BimParameterManagerWindow(uiApp, doc);
            WindowInteropHelper helper = new WindowInteropHelper(window);
            helper.Owner = uiApp.MainWindowHandle;
            bool? result = window.ShowDialog();

            return result == true ? Result.Succeeded : Result.Cancelled;
        }
        catch (Exception ex)
        {
            message = $"[HP BIM] {ex.Message}";
            return Result.Failed;
        }
    }
}
```

**Part 2: ViewModel (Revit API logic + INotifyPropertyChanged)**
```csharp
// ViewModels/BimParameterManagerViewModel.cs
public class BimParameterManagerViewModel : ViewModelBase
{
    private readonly UIApplication _uiApp;
    private readonly Document _doc;
    private string _statusMessage;
    private bool _isProcessing;
    private Visibility _statusVisibility = Visibility.Collapsed;

    public string StatusMessage
    {
        get => _statusMessage;
        set => SetProperty(ref _statusMessage, value);
    }

    public bool IsProcessing
    {
        get => _isProcessing;
        set => SetProperty(ref _isProcessing, value);
    }

    public Visibility StatusVisibility
    {
        get => _statusVisibility;
        set => SetProperty(ref _statusVisibility, value);
    }

    public ICommand ApplyCommand { get; }
    public ICommand CancelCommand { get; }
    public bool DialogResult { get; private set; }
    public event EventHandler RequestClose;

    public BimParameterManagerViewModel(UIApplication uiApp, Document doc)
    {
        _uiApp = uiApp;
        _doc = doc;
        ApplyCommand = new RelayCommand(OnApply, CanApply);
        CancelCommand = new RelayCommand(OnCancel);
    }

    private bool CanApply(object parameter) => !IsProcessing;

    private void OnApply(object parameter)
    {
        try
        {
            IsProcessing = true;
            StatusVisibility = Visibility.Visible;
            StatusMessage = "Đang xử lý...";

            // Guard Rule #2: Collect trước, modify sau
            var walls = new FilteredElementCollector(_doc)
                .OfClass(typeof(Wall))
                .ToElements();

            int successCount = 0, skipCount = 0;

            // Guard Rule #1: Transaction wrapping
            using (Transaction tx = new Transaction(_doc, "HP - Set BIM_Status"))
            {
                tx.Start();
                try
                {
                    foreach (Element wall in walls)
                    {
                        // Guard Rule #5: Null check Parameter
                        Parameter param = wall.LookupParameter("BIM_Status");
                        if (param != null && !param.IsReadOnly)
                        {
                            param.Set("Approved");
                            successCount++;
                        }
                        else
                        {
                            skipCount++;
                        }
                    }
                    tx.Commit();
                }
                catch
                {
                    tx.RollbackToSavepoint(tx.GetSavepoint());
                    throw;
                }
            }

            StatusMessage = $"✅ Hoàn thành!\n\nĐã cập nhật: {successCount}\nBỏ qua: {skipCount}";
            DialogResult = true;
            RequestClose?.Invoke(this, EventArgs.Empty);
        }
        catch (Exception ex)
        {
            StatusMessage = $"❌ Lỗi: {ex.Message}";
            DialogResult = false;
        }
        finally
        {
            IsProcessing = false;
        }
    }

    private void OnCancel(object parameter)
    {
        DialogResult = false;
        RequestClose?.Invoke(this, EventArgs.Empty);
    }
}
```

**Part 3: Window code-behind (minimal) + XAML binding**
```csharp
// UI/BimParameterManagerWindow.xaml.cs
public partial class BimParameterManagerWindow : Window
{
    public BimParameterManagerWindow(UIApplication uiApp, Document doc)
    {
        InitializeComponent();
        
        var vm = new BimParameterManagerViewModel(uiApp, doc);
        DataContext = vm;
        
        WindowInteropHelper helper = new WindowInteropHelper(this);
        helper.Owner = uiApp.MainWindowHandle;
        
        vm.RequestClose += (s, e) =>
        {
            DialogResult = vm.DialogResult;
            Close();
        };
    }
}
```

```xaml
<!-- UI/BimParameterManagerWindow.xaml -->
<Window x:Class="HP_BimParameterManager.UI.BimParameterManagerWindow"
        Title="HP BIM Parameter Manager" Height="280" Width="400"
        FontFamily="Segoe UI" Background="#F5F5F5"
        WindowStartupLocation="CenterScreen" ResizeMode="NoResize">
    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="48"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="52"/>
        </Grid.RowDefinitions>

        <Border Grid.Row="0" Background="#8B0000">
            <TextBlock Text="HP | BIM Parameter Manager" Foreground="White"
                       FontSize="15" FontWeight="SemiBold" VerticalAlignment="Center" Margin="16,0"/>
        </Border>

        <ScrollViewer Grid.Row="1" Margin="16,12">
            <StackPanel>
                <TextBlock Text="Gán BIM_Status = 'Approved' cho tất cả Wall trong model"
                           FontSize="12" TextWrapping="Wrap"/>
            </StackPanel>
        </ScrollViewer>

        <Border Grid.Row="2" Background="#FFF8E1" Padding="16,6"
                Visibility="{Binding StatusVisibility}">
            <TextBlock Text="{Binding StatusMessage}" FontSize="11" Foreground="#F57C00"/>
        </Border>

        <Border Grid.Row="3" Background="#EEEEEE" BorderBrush="#DDDDDD" BorderThickness="0,1,0,0">
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right"
                        VerticalAlignment="Center" Margin="16,0">
                <Button Content="Áp dụng" Width="100" Height="32" Margin="0,0,8,0"
                        Background="#8B0000" Foreground="White" BorderThickness="0"
                        Command="{Binding ApplyCommand}"/>
                <Button Content="Đóng" Width="72" Height="32"
                        Background="Transparent" BorderBrush="#CCCCCC"
                        Command="{Binding CancelCommand}"/>
            </StackPanel>
        </Border>
    </Grid>
</Window>
```

**Checklist Self-Review Gate (11 điểm):**
- ✅ 1-8: (Revit API + Exception + Threading + Reference + GUID + Namespace)
- ✅ 9. VIEWMODEL — ViewModel kế thừa ViewModelBase ✅
- ✅ 10. BINDING — XAML dùng Command={Binding} ✅
- ✅ 11. CODEBEHIND — Code-behind chỉ ~12 dòng ✅

---

### Ví dụ 2: WPF Dialog với danh sách element

**User nói:** "Tôi muốn có dialog cho user chọn Discipline trước khi gán parameter"

**Claude làm:**
1. Tạo WPF Window với ComboBox chứa list Discipline
2. Set `WindowInteropHelper.Owner` (Guard Rule #3)
3. Xử lý logic trong `BtnApply_Click` với Transaction
4. Chạy Self-Review Gate → output

---

### Ví dụ 3: Debug lỗi phổ biến

**User nói:** "Add-in của tôi crash Revit không báo lỗi"

**Claude làm:**
1. Hỏi: "Có wrap Transaction không?" → thường là Guard Rule #1
2. Hỏi: "Có modify element trong collector loop không?" → Guard Rule #2
3. Hỏi: "Có gọi Revit API từ thread khác không?" → Guard Rule #6
4. Đề xuất thêm try/catch với logging để bắt exception chính xác

---

## Troubleshooting

### Lỗi: Add-in không xuất hiện trong Revit

**Nguyên nhân:** File `.addin` sai path, sai GUID format, hoặc Assembly path không đúng.
**Cách xử lý:**
- Kiểm tra path trong `.addin` → phải trỏ đúng đến `.dll`
- Kiểm tra GUID format: `XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX`
- Xem log: `%APPDATA%\Autodesk\Revit\Autodesk Revit 2026\journal\`

---

### Lỗi: `Autodesk.Revit.Exceptions.InvalidOperationException`

**Nguyên nhân:** Thao tác write model ngoài Transaction (Guard Rule #1).
**Cách xử lý:** Bọc toàn bộ write operation trong `using (Transaction tx = ...)`.

---

### Lỗi: WPF dialog bị chìm sau Revit window

**Nguyên nhân:** Thiếu `WindowInteropHelper` (Guard Rule #3).
**Cách xử lý:**
```csharp
WindowInteropHelper helper = new WindowInteropHelper(window);
helper.Owner = uiApp.MainWindowHandle;
window.ShowDialog();
```

---

### Lỗi: `NullReferenceException` khi lấy Parameter

**Nguyên nhân:** Parameter không tồn tại trong element hoặc chưa load Shared Parameter file.
**Cách xử lý:** Luôn null-check sau `LookupParameter()` (Guard Rule #5).

---

### Lỗi: `RevitAPI.dll` bị copy vào output folder

**Nguyên nhân:** Thiếu `<Private>False</Private>` trong `.csproj` (Guard Rule #9).
**Cách xử lý:** Thêm vào tất cả Revit reference trong `.csproj`.

---

## Branding & Copyright

Mọi add-in xuất ra từ Skill này phải có branding Hoàng Phúc:

```csharp
// Trong TaskDialog hoặc About window
TaskDialog dialog = new TaskDialog("Hoàng Phúc BIM Add-in");
dialog.MainInstruction = "HP BIM Parameter Manager";
dialog.MainContent = "© 2026 Công ty TNHH MTV Hoàng Phúc\nBIM Division | Bình Dương";
dialog.FooterText = "Phát triển bởi IT BIM — Hoàng Phúc Consultant";
```

```xml
<!-- Trong AssemblyInfo.cs hoặc .csproj -->
<Company>Công ty TNHH MTV Hoàng Phúc</Company>
<Copyright>© 2026 Hoàng Phúc Consultant Co., Ltd</Copyright>
<Trademark>HP BIM Division</Trademark>
```

---

*© 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division. Tài liệu nội bộ.*
*Phát triển bởi: Huỳnh — IT BIM & Trợ lý Giám đốc*
