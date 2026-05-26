---
Mã tài liệu : SOP-BIM-DEV-001
Tên tài liệu : Quy trình Lập trình Revit API Add-in
Phiên bản   : 1.0.0
Ngày ban hành: 2026-05-16
Người soạn  : Huỳnh — IT BIM & Trợ lý Giám đốc
Đơn vị      : Công ty TNHH MTV Hoàng Phúc — BIM Division
Phân loại   : Tài liệu nội bộ — Không phát hành bên ngoài
---

<!--
╔══════════════════════════════════════════════════════════════════╗
║         CÔNG TY TNHH MTV HOÀNG PHÚC — BIM DIVISION             ║
║         SOP-BIM-DEV-001 | Revit API Add-in Development          ║
║         © 2026 Hoàng Phúc Consultant. All rights reserved.      ║
╚══════════════════════════════════════════════════════════════════╝
-->

# SOP-BIM-DEV-001
# Quy Trình Lập Trình Revit API Add-in
## Công ty TNHH MTV Hoàng Phúc — BIM Division

---

## 1. MỤC ĐÍCH

Tài liệu này quy định quy trình chuẩn (Standard Operating Procedure) để **thiết kế, lập trình, kiểm tra và triển khai** Revit API Add-in bằng C# WPF trong môi trường BIM của Công ty Hoàng Phúc, đảm bảo chất lượng code đồng nhất, an toàn cho dữ liệu model và dễ bảo trì khi team mở rộng.

---

## 2. PHẠM VI ÁP DỤNG

| Đối tượng | Phạm vi |
|---|---|
| Áp dụng cho | IT BIM, Kỹ sư BIM có kỹ năng lập trình, Intern phát triển tool |
| Phần mềm | Autodesk Revit 2026 |
| Ngôn ngữ | C# (.NET Framework 4.8) + WPF |
| IDE | Visual Studio 2022 Community/Professional |
| Môi trường | Server nội bộ Hoàng Phúc + Workstation cá nhân |

---

## 3. TÀI LIỆU THAM CHIẾU

| Mã | Tên tài liệu |
|---|---|
| SKILL-DEV-001 | `SKILL.md` — Revit API C# WPF Skill (kèm theo SOP này) |
| BEP-HP-001 | BIM Execution Plan — Hoàng Phúc |
| ISO 19650-2 | Information management — Delivery phase |
| Revit API Docs | https://www.revitapidocs.com/ (Revit 2026) |

---

## 4. ĐỊNH NGHĨA & THUẬT NGỮ

| Thuật ngữ | Giải thích |
|---|---|
| Add-in | Phần mềm mở rộng chạy bên trong Revit |
| External Command | Lệnh được kích hoạt từ ribbon button, implement `IExternalCommand` |
| Transaction | Đơn vị thay đổi model trong Revit API, bắt buộc khi write |
| WPF | Windows Presentation Foundation — framework UI của Microsoft |
| Manifest (.addin) | File XML đăng ký add-in với Revit |
| Deploy | Quá trình cài đặt add-in lên máy người dùng |
| Self-Review Gate | Checklist 8 điểm bắt buộc trước khi output code |

---

## 5. QUY TRÌNH CHÍNH

### GIAI ĐOẠN 1 — Phân Tích Yêu Cầu

```
┌─────────────────────────────────────────────────────┐
│  GIAI ĐOẠN 1: PHÂN TÍCH YÊU CẦU                   │
├─────────────────────────────────────────────────────┤
│  Input:  Yêu cầu từ BIM Manager / Kỹ sư BIM        │
│  Output: Requirement Document (1 trang A4)          │
│  Thời gian: 0.5 – 1 ngày                           │
└─────────────────────────────────────────────────────┘
```

**Bước 1.1 — Thu thập yêu cầu**

Trả lời 5 câu hỏi sau trước khi code bất cứ thứ gì:

1. Add-in làm **gì** cụ thể? (không mơ hồ)
2. Làm việc với **element nào**? (Wall, Door, Family Instance...)
3. **Input** từ user là gì? (chọn element? nhập text? chọn file?)
4. **Output** là gì? (thay đổi model? xuất file? hiện thông báo?)
5. **Ai dùng**? Cần training không?

**Bước 1.2 — Xác định loại add-in**

```
Có thay đổi model?
├── CÓ  → TransactionMode.Manual, bắt buộc Transaction
└── KHÔNG → TransactionMode.ReadOnly, không cần Transaction

Cần giao diện phức tạp?
├── CÓ  → WPF Window + WindowInteropHelper
└── KHÔNG → TaskDialog (đơn giản hơn, dùng khi đủ)
```

---

### GIAI ĐOẠN 2 — Setup Môi Trường

```
┌─────────────────────────────────────────────────────┐
│  GIAI ĐOẠN 2: SETUP MÔI TRƯỜNG                    │
├─────────────────────────────────────────────────────┤
│  Thực hiện 1 lần, dùng cho tất cả add-in sau       │
└─────────────────────────────────────────────────────┘
```

**Bước 2.1 — Cài đặt công cụ**

```
Checklist cài đặt:
[ ] Visual Studio 2022 (Community đủ dùng)
    https://visualstudio.microsoft.com/
    → Workload cần chọn: ".NET desktop development"

[ ] Revit 2026 đã được cài (RevitAPI.dll có sẵn tại)
    C:\Program Files\Autodesk\Revit 2026\

[ ] Revit Lookup (Add-in debug/inspect element)
    https://github.com/jeremytammik/RevitLookup/releases

[ ] (Tùy chọn) Add-in Manager — để reload add-in không cần restart Revit
    https://github.com/chuongmep/RevitAddInManager
```

**Bước 2.2 — Tạo Project mới**

```
Visual Studio → New Project → Class Library (.NET Framework)
→ Đặt tên: HP_{TenAddin}
→ Framework: .NET Framework 4.8
→ Location: D:\BIM-Dev\Addins\  (hoặc thư mục dev nội bộ)
```

**Bước 2.3 — Thêm Reference**

```
References → Add Reference → Browse:
→ C:\Program Files\Autodesk\Revit 2026\RevitAPI.dll
→ C:\Program Files\Autodesk\Revit 2026\RevitAPIUI.dll

SAU ĐÓ: Set mỗi reference → Properties → Copy Local = FALSE
(tương đương <Private>False</Private> trong .csproj)
```

**Bước 2.4 — Enable WPF**

```
Trong .csproj thêm:
<UseWPF>true</UseWPF>
```

**Bước 2.5 — Tạo cấu trúc thư mục**

```
Tạo các folder: Commands/, UI/, Models/, Helpers/, Resources/
Copy HP_Logo.png vào Resources/ → Build Action: Resource
```

---

### GIAI ĐOẠN 3 — Lập Trình

```
┌─────────────────────────────────────────────────────┐
│  GIAI ĐOẠN 3: LẬP TRÌNH                           │
├─────────────────────────────────────────────────────┤
│  Thứ tự: Model → Command → UI → Wiring             │
└─────────────────────────────────────────────────────┘
```

**Bước 3.1 — Viết Business Logic (Models/)**

Tách logic xử lý dữ liệu ra khỏi UI và Command. Mỗi class chỉ làm 1 việc.

```csharp
// Models/ParameterService.cs
// Chứa toàn bộ logic làm việc với Revit parameter
// Không chứa UI code
public class ParameterService
{
    private readonly Document _doc;
    public ParameterService(Document doc) { _doc = doc; }

    public IList<Element> GetAllWalls()
        => new FilteredElementCollector(_doc)
            .OfClass(typeof(Wall))
            .ToElements();

    public bool SetParameter(Element el, string paramName, string value)
    {
        Parameter p = el.LookupParameter(paramName);
        if (p == null || p.IsReadOnly) return false;
        p.Set(value);
        return true;
    }
}
```

**Bước 3.2 — Viết External Command (Commands/)**

Implement `IExternalCommand`. Command chỉ làm nhiệm vụ: lấy context, mở UI, gọi service.

**Bước 3.3 — Viết WPF UI (UI/)**

- XAML: layout, controls
- Code-behind: event handlers, gọi service, đóng dialog

**Bước 3.4 — Viết file .addin Manifest**

Tạo file `.addin` theo template trong SKILL.md. **Tạo GUID mới** bằng `Tools > Create GUID`.

---

### GIAI ĐOẠN 4 — Self-Review Gate (BẮT BUỘC)

```
┌─────────────────────────────────────────────────────┐
│  GIAI ĐOẠN 4: SELF-REVIEW GATE — 8 ĐIỂM           │
├─────────────────────────────────────────────────────┤
│  ⚠️ KHÔNG deploy nếu bất kỳ điểm nào FAIL          │
└─────────────────────────────────────────────────────┘
```

| # | Kiểm tra | Pass condition |
|---|---|---|
| 1 | **Transaction** | Mọi write op có `Transaction.Start/Commit` |
| 2 | **Null Check** | Mọi `LookupParameter()`, `doc`, `uiDoc` có null check |
| 3 | **WPF Owner** | `ShowDialog()` có `WindowInteropHelper.Owner` |
| 4 | **Exception** | Có `try/catch` trả về `Result.Failed` + message |
| 5 | **Threading** | Không có Revit API call trong `Task.Run` / async |
| 6 | **Reference** | RevitAPI.dll có `Copy Local = False` |
| 7 | **GUID** | File `.addin` có GUID unique, không trùng add-in khác |
| 8 | **Namespace** | Pattern `HP_{TenAddin}.{Layer}` nhất quán |

**→ Tất cả 8 PASS mới được chuyển sang Giai đoạn 5.**

---

### GIAI ĐOẠN 5 — Test

```
┌─────────────────────────────────────────────────────┐
│  GIAI ĐOẠN 5: TEST                                 │
├─────────────────────────────────────────────────────┤
│  Test trên model thật của dự án đang chạy          │
└─────────────────────────────────────────────────────┘
```

**Bước 5.1 — Setup Debug**

```
Visual Studio → Project Properties → Debug tab:
→ Start external program:
   C:\Program Files\Autodesk\Revit 2026\Revit.exe
→ F5 để launch Revit với debugger attached
→ Đặt breakpoint trong Execute() để step qua từng dòng
```

**Bước 5.2 — Test cases bắt buộc**

```
Checklist test:
[ ] Happy path: add-in chạy đúng với model có đủ dữ liệu
[ ] Empty case: model không có element target → không crash
[ ] Null parameter: element không có parameter tên đó → null check hoạt động
[ ] User cancel: bấm Cancel/X trong dialog → Result.Cancelled, model không thay đổi
[ ] Read-only parameter: thử set parameter IsReadOnly → skip gracefully
[ ] Transaction rollback: nếu lỗi giữa chừng → model trở về trạng thái ban đầu
```

**Bước 5.3 — Kiểm tra Revit Journal**

```
Path: %APPDATA%\Autodesk\Revit\Autodesk Revit 2026\Journals\
→ Mở file journal mới nhất sau khi test
→ Tìm "Exception" hoặc "Error" để phát hiện lỗi silent
```

---

### GIAI ĐOẠN 6 — Deploy cho Team

```
┌─────────────────────────────────────────────────────┐
│  GIAI ĐOẠN 6: DEPLOY                              │
├─────────────────────────────────────────────────────┤
│  Áp dụng cho team 5+ người tại Hoàng Phúc         │
└─────────────────────────────────────────────────────┘
```

**Bước 6.1 — Build Release**

```
Visual Studio → Build → Configuration: Release
Output: bin\Release\HP_{TenAddin}.dll
```

**Bước 6.2 — Đặt tên file theo convention**

```
HP_{TenAddin}_v{Major}.{Minor}.{Patch}_{YYYYMMDD}.dll
Ví dụ: HP_BimParameterManager_v1.0.0_20260516.dll
```

**Bước 6.3 — Copy lên Shared Folder**

```
Đường dẫn deploy Hoàng Phúc:
\\SERVER-HP\BIM-Tools\Addins\Revit2026\

Cấu trúc thư mục:
\\SERVER-HP\BIM-Tools\Addins\Revit2026\
├── HP_BimParameterManager\
│   ├── HP_BimParameterManager.dll
│   ├── HP_BimParameterManager.addin
│   └── CHANGELOG.md
└── (add-in khác...)
```

**Bước 6.4 — Cập nhật CHANGELOG.md**

```markdown
## v1.0.0 — 2026-05-16
- Phát hành lần đầu
- Tính năng: Gán BIM_Status hàng loạt cho Wall/Floor/Column
- Deploy bởi: Huỳnh (IT BIM)
- Test trên: Dự án XYZ — model ngày 15/05/2026
```

**Bước 6.5 — Thông báo team**

```
Gửi thông báo nội bộ (Slack / Teams / Email):
- Tên add-in + version
- Tính năng mới/thay đổi
- Cách cài: copy file từ \\SERVER-HP\BIM-Tools\...
- Người liên hệ khi có vấn đề: Huỳnh IT BIM
```

---

### GIAI ĐOẠN 7 — Bảo Trì & Rollback

**Rollback khi có lỗi nghiêm trọng:**

```
1. Rename file .addin → .addin.bak (không xóa .dll)
2. Revit khởi động lại → add-in không load
3. Thông báo team qua nội bộ
4. Restore version trước từ \\SERVER-HP\BIM-Tools\Archive\
5. Debug → fix → deploy lại theo Giai đoạn 6
```

**Review định kỳ:**

```
Mỗi 3 tháng:
[ ] Kiểm tra compatibility khi Revit update (hotfix/service pack)
[ ] Review CHANGELOG → archive version cũ
[ ] Cập nhật SOP nếu quy trình thay đổi
```

---

## 6. REVIT API GUARD RULES — TÓM TẮT NHANH

> Xem chi tiết với code example trong SKILL.md

| # | Rule | Hậu quả nếu vi phạm |
|---|---|---|
| 1 | Wrap Transaction khi write | Revit crash không báo lỗi |
| 2 | Collect xong rồi mới modify | Model bị corrupt |
| 3 | WindowInteropHelper cho WPF | Dialog chìm sau Revit |
| 4 | ElementId vs UniqueId đúng chỗ | Data không nhất quán |
| 5 | Null check sau LookupParameter | NullReferenceException |
| 6 | Không dùng Revit API trong thread | Access violation crash |
| 7 | try/catch với Result.Failed | User không biết có lỗi |
| 8 | Shared Parameter dùng file | Parameter không sync team |
| 9 | RevitAPI.dll Private=False | .dll bị copy thừa vào output |
| 10 | GUID unique trong .addin | Conflict với add-in khác |

---

## 7. BRANDING & BẢN QUYỀN

Mọi add-in phát triển bởi Hoàng Phúc phải:

1. **Có prefix `HP_`** trong tên Assembly và namespace
2. **Hiển thị tên công ty** trong TaskDialog, About window
3. **Ghi copyright** trong AssemblyInfo: `© 2026 Công ty TNHH MTV Hoàng Phúc`
4. **VendorId = "HPCO"** trong file `.addin`
5. **VendorDescription** ghi rõ: `Hoang Phuc Consultant Co., Ltd | BIM Division`

---

## 8. LỊCH SỬ SỬA ĐỔI

| Phiên bản | Ngày | Người sửa | Nội dung |
|---|---|---|---|
| 1.0.0 | 2026-05-16 | Huỳnh — IT BIM | Ban hành lần đầu |

---

*© 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division*
*Tài liệu nội bộ. Không phát hành ra bên ngoài khi chưa có sự đồng ý của Ban Giám Đốc.*
*Mã tài liệu: SOP-BIM-DEV-001 | Phiên bản: 1.0.0 | Ngày: 2026-05-16*
