# Revit API C# — Quick Reference Cheatsheet
## Công ty TNHH MTV Hoàng Phúc — BIM Division
> © 2026 Hoàng Phúc Consultant. Tài liệu nội bộ.
> Revit 2026 | .NET Framework 4.8 | Cập nhật: 2026-05-16

---

## 1. FILTEREDELEMENTCOLLECTOR — Lấy element từ model

```csharp
// Lấy theo Class
var walls = new FilteredElementCollector(doc)
    .OfClass(typeof(Wall))
    .ToElements();

// Lấy theo Category
var doors = new FilteredElementCollector(doc)
    .OfCategory(BuiltInCategory.OST_Doors)
    .WhereElementIsNotElementType()   // bỏ FamilySymbol, chỉ lấy instance
    .ToElements();

// Lấy theo Level
var level = doc.GetElement(levelId) as Level;
var collector = new FilteredElementCollector(doc)
    .OfCategory(BuiltInCategory.OST_Walls)
    .WhereElementIsNotElementType();

// Lấy từ selection hiện tại
ICollection<ElementId> selectedIds = uiDoc.Selection.GetElementIds();
var selectedElements = selectedIds.Select(id => doc.GetElement(id)).ToList();

// ⚠️ Luôn dùng .ToElements() hoặc .ToList() để thoát collector trước khi modify
```

---

## 2. TRANSACTION — Bắt buộc khi thay đổi model

```csharp
// Cơ bản
using (Transaction tx = new Transaction(doc, "HP - Tên hành động"))
{
    tx.Start();
    // ... thay đổi model ...
    tx.Commit();
}

// Có rollback khi lỗi
using (Transaction tx = new Transaction(doc, "HP - Safe Operation"))
{
    tx.Start();
    try
    {
        // ... logic ...
        tx.Commit();
    }
    catch
    {
        if (tx.HasStarted()) tx.RollbackToSavepoint(tx.GetSavepoint());
        throw;
    }
}

// TransactionGroup (nhiều transaction liên quan)
using (TransactionGroup tg = new TransactionGroup(doc, "HP - Group"))
{
    tg.Start();
    using (Transaction tx1 = new Transaction(doc, "Step 1")) { tx1.Start(); tx1.Commit(); }
    using (Transaction tx2 = new Transaction(doc, "Step 2")) { tx2.Start(); tx2.Commit(); }
    tg.Assimilate(); // hoặc tg.RollBack()
}
```

---

## 3. PARAMETER — Đọc và ghi thông số

```csharp
// Lấy parameter theo tên (Shared/Project Parameter)
Parameter param = element.LookupParameter("BIM_Status");

// Lấy parameter theo BuiltInParameter
Parameter markParam = element.get_Parameter(BuiltInParameter.ALL_MODEL_MARK);

// ⚠️ Luôn null check + readonly check trước khi Set
if (param != null && !param.IsReadOnly)
{
    // Set theo StorageType
    switch (param.StorageType)
    {
        case StorageType.String:  param.Set("Approved"); break;
        case StorageType.Integer: param.Set(1); break;
        case StorageType.Double:  param.Set(UnitUtils.ConvertToInternalUnits(3.5, UnitTypeId.Meters)); break;
        case StorageType.ElementId: param.Set(someElementId); break;
    }
}

// Đọc giá trị
string val    = param?.AsString() ?? "";
int    intVal = param?.AsInteger() ?? 0;
double dblVal = param?.AsDouble() ?? 0.0;
string valStr = param?.AsValueString() ?? ""; // Có đơn vị, dùng để hiển thị
```

---

## 4. ELEMENT — Thao tác cơ bản

```csharp
// Lấy element từ Id
Element el = doc.GetElement(elementId);

// Cast về type cụ thể
Wall wall = doc.GetElement(id) as Wall;
FamilyInstance fi = el as FamilyInstance;

// UniqueId vs ElementId
string uid  = el.UniqueId;    // Dùng để lưu/log — ổn định qua session
ElementId id = el.Id;          // Dùng trong session hiện tại

// Lấy Category
string catName = el.Category?.Name ?? "No Category";

// Lấy Level
Level level = doc.GetElement(el.LevelId) as Level;

// Xoá element
doc.Delete(el.Id); // Phải trong Transaction
```

---

## 5. WPF DIALOG — Mở dialog chuẩn trong Revit

```csharp
// ⚠️ BẮT BUỘC set Owner để dialog không bị chìm
var window = new MyWpfWindow(uiApp, doc);
WindowInteropHelper helper = new WindowInteropHelper(window);
helper.Owner = uiApp.MainWindowHandle;
bool? result = window.ShowDialog();

if (result == true)  { /* User bấm OK/Apply */ }
if (result == false) { /* User bấm Cancel/X */ }
```

---

## 6. TASKDIALOG — Thông báo nhanh (không cần WPF)

```csharp
// Thông báo đơn giản
TaskDialog.Show("Hoàng Phúc BIM", "Hoàn thành! Đã xử lý 42 phần tử.");

// Có nút tuỳ chọn
TaskDialog td = new TaskDialog("Hoàng Phúc BIM");
td.MainInstruction = "Xác nhận thao tác";
td.MainContent = "Bạn có chắc muốn xoá 42 phần tử?";
td.AddCommandLink(TaskDialogCommandLinkId.CommandLink1, "Có, tiếp tục");
td.AddCommandLink(TaskDialogCommandLinkId.CommandLink2, "Không, huỷ");
TaskDialogResult res = td.Show();

if (res == TaskDialogResult.CommandLink1) { /* Xác nhận */ }
```

---

## 7. SELECTION — Làm việc với selection

```csharp
// Lấy các element đang được chọn
ICollection<ElementId> ids = uiDoc.Selection.GetElementIds();

// Yêu cầu user chọn 1 element
Reference pickedRef = uiDoc.Selection.PickObject(
    ObjectType.Element, "Chọn một phần tử");
Element picked = doc.GetElement(pickedRef);

// Yêu cầu user chọn nhiều element
IList<Reference> refs = uiDoc.Selection.PickObjects(
    ObjectType.Element, "Chọn các phần tử cần xử lý");

// Set selection
uiDoc.Selection.SetElementIds(new List<ElementId> { el.Id });
```

---

## 8. UNIT CONVERSION — Đổi đơn vị (Revit dùng feet nội bộ)

```csharp
// Metres → Revit internal (feet)
double internalVal = UnitUtils.ConvertToInternalUnits(3.5, UnitTypeId.Meters);

// Revit internal → Metres
double metres = UnitUtils.ConvertFromInternalUnits(val, UnitTypeId.Meters);

// Millimetres
double mm = UnitUtils.ConvertFromInternalUnits(val, UnitTypeId.Millimeters);
```

---

## 9. FAMILY & TYPE

```csharp
// Lấy FamilySymbol (Type)
FamilySymbol symbol = doc.GetElement(fi.GetTypeId()) as FamilySymbol;

// Kích hoạt Symbol trước khi đặt
if (!symbol.IsActive) symbol.Activate();

// Tạo FamilyInstance mới
FamilyInstance newInst = doc.Create.NewFamilyInstance(
    location, symbol, level, StructuralType.NonStructural);
```

---

## 10. SHARED PARAMETER

```csharp
// Mở Shared Parameter File
doc.Application.SharedParametersFilename = @"\\SERVER-HP\BIM-Tools\SharedParams\HP_SharedParams.txt";
DefinitionFile defFile = doc.Application.OpenSharedParameterFile();

// Tìm definition theo tên
DefinitionGroup group = defFile.Groups.get_Item("HP BIM Parameters");
ExternalDefinition def = group.Definitions.get_Item("BIM_Status") as ExternalDefinition;

// Gán vào Category
CategorySet cats = doc.Application.Create.NewCategorySet();
cats.Insert(doc.Settings.Categories.get_Item(BuiltInCategory.OST_Walls));

Binding binding = doc.Application.Create.NewInstanceBinding(cats);
doc.ParameterBindings.Insert(def, binding, BuiltInParameterGroup.PG_IDENTITY_DATA);
```

---

## 11. EXTERNAL EVENT (Dùng khi cần async/modeless)

```csharp
// Handler
public class MyEventHandler : IExternalEventHandler
{
    public void Execute(UIApplication app)
    {
        // Code Revit API chạy ở đây — an toàn
        Document doc = app.ActiveUIDocument.Document;
        using (Transaction tx = new Transaction(doc, "HP - Async Action"))
        {
            tx.Start();
            // ...
            tx.Commit();
        }
    }
    public string GetName() => "HP MyEventHandler";
}

// Đăng ký và raise
ExternalEvent ev = ExternalEvent.Create(new MyEventHandler());
ev.Raise(); // Gọi từ WPF modeless dialog
```

---

## 12. ERROR HANDLING CHUẨN

```csharp
public Result Execute(ExternalCommandData commandData,
    ref string message, ElementSet elements)
{
    try
    {
        // ... logic ...
        return Result.Succeeded;
    }
    catch (OperationCanceledException)
    {
        return Result.Cancelled; // User cancel — không phải lỗi
    }
    catch (Autodesk.Revit.Exceptions.InvalidOperationException ex)
    {
        message = $"[HP BIM] Lỗi Revit API: {ex.Message}";
        return Result.Failed;
    }
    catch (Exception ex)
    {
        message = $"[HP BIM] Lỗi không xác định: {ex.Message}";
        TaskDialog.Show("Hoàng Phúc — Lỗi hệ thống", ex.Message);
        return Result.Failed;
    }
}
```

---

*© 2026 Công ty TNHH MTV Hoàng Phúc — BIM Division*
*Mã tài liệu: REF-BIM-DEV-002 | Revit 2026 | Cập nhật: 2026-05-16*
