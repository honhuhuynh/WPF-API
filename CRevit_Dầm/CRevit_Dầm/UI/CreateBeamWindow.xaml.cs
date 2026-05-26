using System.Windows;
using System.Windows.Interop;
using Autodesk.Revit.DB;
using Autodesk.Revit.UI;
using CRevit_Dầm.ViewModels;

namespace CRevit_Dầm.UI
{
    public partial class CreateBeamWindow : Window
    {
        public CreateBeamWindow(UIApplication uiApp, Document doc)
        {
            InitializeComponent();

            // Guard Rule #12: Code-behind minimal, DataContext set ở đây
            var vm = new CreateBeamViewModel(uiApp, doc);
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
