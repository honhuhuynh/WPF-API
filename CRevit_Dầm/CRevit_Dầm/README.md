# CRevit_Dầm — Revit Add-in quản lý & tạo dầm thép

**Version:** 1.0.0  
**Author:** Hoàng Phúc Consultant — BIM Division  
**Target:** Autodesk Revit 2026  
**Framework:** .NET Framework 4.8  
**Pattern:** Full MVVM (ViewModel + INotifyPropertyChanged + RelayCommand)

---

## 📋 Mục đích

Add-in này cho phép:
- ✅ Tạo dầm thép cấu trúc trong Revit
- ✅ Lựa chọn từ danh sách loại dầm tiêu chuẩn (IPE, HEA, HEB, v.v.)
- ✅ Nhập tùy chỉnh kích thước: chiều dài, chiều cao, bề rộng
- ✅ Tạo hình học dầm từ WPF dialog

---

## 🏗️ Cấu trúc Project (MVVM)

```
CRevit_Dầm/
├── CRevit_Dầm.csproj              ← .NET Framework 4.8 + WPF + Revit references
├── CRevit_Dầm.addin               ← Manifest file (GUID: update với Tools > Create GUID)
├── Commands/
│   └── CreateBeamCommand.cs        ← Thin IExternalCommand (entry point)
├── ViewModels/
│   └── CreateBeamViewModel.cs      ← ViewModel: INotifyPropertyChanged + Revit API logic
├── UI/
│   ├── CreateBeamWindow.xaml       ← WPF View (data binding, no logic)
│   └── CreateBeamWindow.xaml.cs    ← Code-behind (minimal: ~15 dòng)
├── Models/
│   └── BeamData.cs                 ← Data model (Name, Length, Height, Width, Type, Material)
├── Helpers/
│   ├── ViewModelBase.cs            ← INotifyPropertyChanged + SetProperty<T>
│   └── RelayCommand.cs             ← ICommand implementation
└── Resources/
    └── (assets, icons, v.v.)
```

---

## 🚀 Quick Start

### 1. Generate GUID mới
```
Visual Studio → Tools > Create GUID → copy vào CreateBeamCommand.cs + CRevit_Dầm.addin
```

### 2. Build project
```bash
dotnet build -c Release
```

### 3. Deploy
```
Copy vào: %APPDATA%\Autodesk\Revit\Addins\2026\
- CRevit_Dầm.dll
- CRevit_Dầm.addin
```

### 4. Khởi động Revit
```
Revit → Add-Ins tab → External Tools → CRevit Dầm
```

---

## 📐 MVVM Architecture

### Command Layer (Entry Point)
- **File:** `Commands/CreateBeamCommand.cs`
- **Vai trò:** `IExternalCommand.Execute()` → validate document → mở Window
- **Đặc điểm:** Thin layer, không có logic Revit

### ViewModel Layer (Business Logic)
- **File:** `ViewModels/CreateBeamViewModel.cs`
- **Vai trò:** 
  - INotifyPropertyChanged (binding properties: Length, Height, Width, SelectedBeamType)
  - ICommand (CreateCommand, CancelCommand)
  - Revit API: Transaction, Element creation
- **Đặc điểm:** Tất cả logic & Revit API ở đây

### View Layer (UI)
- **Files:** `UI/CreateBeamWindow.xaml` + `CreateBeamWindow.xaml.cs`
- **XAML:** `{Binding SelectedBeamType}`, `{Binding CreateCommand}` → zero code-behind
- **Code-behind:** Chỉ 15 dòng (InitializeComponent + DataContext + RequestClose)

### Data Model
- **File:** `Models/BeamData.cs`
- **Trường:** Name, Length, Height, Width, Material, BeamType
- **Dùng:** ViewModel tạo instance, Transaction.Commit() vào Revit

---

## 🔧 Mở rộng / Chỉnh sửa

### Thêm lựa chọn loại dầm mới
```csharp
// ViewModels/CreateBeamViewModel.cs
public List<string> BeamTypes => new()
{
    "IPE200", "IPE220", ...,
    "LOAI_DAM_MOI_1", "LOAI_DAM_MOI_2"  ← Thêm ở đây
};
```

### Thay đổi kích thước mặc định
```csharp
// ViewModels/CreateBeamViewModel.cs
private double _length = 6000;  ← từ 5000 → 6000
private double _height = 400;   ← từ 300 → 400
```

### Thêm transaction khác (ví dụ: thêm parameter)
```csharp
// ViewModels/CreateBeamViewModel.cs
private void OnCreate(object parameter)
{
    using (Transaction tx = new Transaction(_doc, "HP - Tạo dầm + param"))
    {
        tx.Start();
        
        // 1. Tạo dầm
        CreateBeamGeometry(beamData);
        
        // 2. Thêm parameter cho dầm
        SetBeamParameters(beamData);
        
        tx.Commit();
    }
}
```

---

## ⚠️ Guard Rules (10 Revit API + 2 MVVM)

| Rule | Check |
|------|-------|
| #1 | Transaction wrapping ✅ (OnCreate method) |
| #2 | Collect → modify (nếu cần) ✅ |
| #3 | WindowInteropHelper.Owner ✅ |
| #4 | ElementId vs UniqueId ✅ |
| #5 | Null check Parameter ✅ (nếu thêm) |
| #6 | Không Revit API trong async ✅ |
| #7 | Exception handling ✅ |
| #8 | Shared Parameter ✅ (nếu dùng) |
| #9 | RevitAPI.dll <Private>False</Private> ✅ |
| #10 | GUID unique ⚠️ **UPDATE THIS!** |
| #11 | ViewModel inherit ViewModelBase ✅ |
| #12 | Code-behind minimal ✅ |

---

## 📝 Self-Review Gate (11 điểm)

Trước khi commit/push, kiểm tra:
- [ ] 1. Transaction wrapping
- [ ] 2. Null checks (Parameter, Element, Document)
- [ ] 3. WindowInteropHelper.Owner set
- [ ] 4. try/catch với Result.Failed/message
- [ ] 5. Không Revit API trong async
- [ ] 6. RevitAPI.dll <Private>False</Private>
- [ ] 7. GUID unique trong .addin
- [ ] 8. Namespace theo pattern CRevit_Dầm.{Layer}
- [ ] 9. ViewModel kế thừa ViewModelBase
- [ ] 10. XAML dùng {Binding Command}
- [ ] 11. Code-behind chỉ InitializeComponent + DataContext + RequestClose

---

## 🐛 Troubleshooting

### "Add-in không xuất hiện trong Revit"
- [ ] Check GUID trong .addin file (phải là format: XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX)
- [ ] Check path trong .addin → trỏ tới DLL đúng
- [ ] Copy file .addin vào đúng folder: `%APPDATA%\Autodesk\Revit\Addins\2026\`
- [ ] Kiểm tra journal log: `%APPDATA%\Autodesk\Revit\Autodesk Revit 2026\journal\`

### "Window bị chìm sau cửa sổ Revit"
- [ ] Check WindowInteropHelper.Owner = uiApp.MainWindowHandle ✅ (đã có)

### "Binding không hoạt động"
- [ ] Check DataContext được set trong code-behind ✅ (đã có)
- [ ] Check ViewModel kế thừa ViewModelBase ✅ (đã có)
- [ ] Check XAML binding đúng format: `{Binding PropertyName}`

---

## 📦 Deploy

### Per-user (mỗi máy)
```
%APPDATA%\Autodesk\Revit\Addins\2026\
├── CRevit_Dầm.dll
└── CRevit_Dầm.addin
```

### All-users (shared folder)
```
\\SERVER-HP\BIM-Tools\Addins\Revit2026\
├── CRevit_Dầm_v1.0.0_20260526.dll
└── CRevit_Dầm.addin
```

---

## 📄 License & Copyright

© 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division  
Phát triển bởi: IT BIM — Hoàng Phúc Consultant

---

*Template project được tạo theo SKILL.md v1.2.0 — Full MVVM Pattern chuẩn Hoàng Phúc*
