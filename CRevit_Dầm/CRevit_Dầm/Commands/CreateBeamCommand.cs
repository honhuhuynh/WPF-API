using System;
using Autodesk.Revit.Attributes;
using Autodesk.Revit.DB;
using Autodesk.Revit.UI;
using CRevit_Dầm.UI;

namespace CRevit_Dầm.Commands
{
    [Transaction(TransactionMode.Manual)]
    [Regeneration(RegenerationOption.Manual)]
    public class CreateBeamCommand : IExternalCommand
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
                    TaskDialog.Show("CRevit Dầm",
                        "Vui lòng mở một Project (không phải Family) trước khi chạy lệnh này.");
                    return Result.Cancelled;
                }

                // Mở WPF dialog với owner chuẩn (Guard Rule #3)
                var window = new CreateBeamWindow(uiApp, doc);
                System.Windows.Interop.WindowInteropHelper helper =
                    new System.Windows.Interop.WindowInteropHelper(window);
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
                message = $"[CRevit Dầm] {ex.Message}";
                return Result.Failed;
            }
        }
    }
}
