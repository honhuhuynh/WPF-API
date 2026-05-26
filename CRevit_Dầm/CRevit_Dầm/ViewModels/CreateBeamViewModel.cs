using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Input;
using Autodesk.Revit.DB;
using Autodesk.Revit.UI;
using CRevit_Dầm.Helpers;
using CRevit_Dầm.Models;
using Microsoft.Win32;

namespace CRevit_Dầm.ViewModels
{
    public class CreateBeamViewModel : ViewModelBase
    {
        private readonly UIApplication _uiApp;
        private readonly Document _doc;
        private string _statusMessage;
        private bool _isProcessing;
        private System.Windows.Visibility _statusVisibility = System.Windows.Visibility.Collapsed;
        private string _selectedBeamType = "";
        private double _length = 5;
        private double _height = 0.3;
        private double _width = 0.15;
        private string _beamMark = "";
        private string _beamComment = "";
        private Level _selectedLevel;
        private ObservableCollection<BeamData> _existingBeams = new();
        private ObservableCollection<Level> _availableLevels = new();
        private List<string> _beamTypes = new();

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

        public System.Windows.Visibility StatusVisibility
        {
            get => _statusVisibility;
            set => SetProperty(ref _statusVisibility, value);
        }

        public string SelectedBeamType
        {
            get => _selectedBeamType;
            set => SetProperty(ref _selectedBeamType, value);
        }

        public double Length
        {
            get => _length;
            set => SetProperty(ref _length, value);
        }

        public double Height
        {
            get => _height;
            set => SetProperty(ref _height, value);
        }

        public double Width
        {
            get => _width;
            set => SetProperty(ref _width, value);
        }

        public string BeamMark
        {
            get => _beamMark;
            set => SetProperty(ref _beamMark, value);
        }

        public string BeamComment
        {
            get => _beamComment;
            set => SetProperty(ref _beamComment, value);
        }

        public Level SelectedLevel
        {
            get => _selectedLevel;
            set => SetProperty(ref _selectedLevel, value);
        }

        public ObservableCollection<BeamData> ExistingBeams
        {
            get => _existingBeams;
            set => SetProperty(ref _existingBeams, value);
        }

        public ObservableCollection<Level> AvailableLevels
        {
            get => _availableLevels;
            set => SetProperty(ref _availableLevels, value);
        }

        public List<string> BeamTypes => _beamTypes;

        public ICommand CreateCommand { get; }
        public ICommand CancelCommand { get; }
        public ICommand LoadBeamsCommand { get; }
        public ICommand ExportCommand { get; }

        public bool DialogResult { get; private set; }
        public event EventHandler RequestClose;

        public CreateBeamViewModel(UIApplication uiApp, Document doc)
        {
            _uiApp = uiApp;
            _doc = doc;
            CreateCommand = new RelayCommand(OnCreate, CanCreate);
            CancelCommand = new RelayCommand(OnCancel);
            LoadBeamsCommand = new RelayCommand(OnLoadBeams);
            ExportCommand = new RelayCommand(OnExport);

            // Load available levels and beam types on init
            LoadAvailableLevels();
            LoadAvailableBeamTypes();
        }

        private bool CanCreate(object parameter) => !IsProcessing;

        private void LoadAvailableLevels()
        {
            try
            {
                var levels = new FilteredElementCollector(_doc)
                    .OfClass(typeof(Level))
                    .Cast<Level>()
                    .OrderBy(l => l.Elevation)
                    .ToList();

                AvailableLevels.Clear();
                foreach (var level in levels)
                    AvailableLevels.Add(level);

                SelectedLevel = AvailableLevels.FirstOrDefault();
            }
            catch (Exception ex)
            {
                StatusMessage = $"❌ Lỗi tải Level: {ex.Message}";
            }
        }

        private void LoadAvailableBeamTypes()
        {
            try
            {
                var symbols = new FilteredElementCollector(_doc)
                    .OfClass(typeof(FamilySymbol))
                    .OfCategory(BuiltInCategory.OST_StructuralFraming)
                    .Cast<FamilySymbol>()
                    .OrderBy(s => s.Name)
                    .ToList();

                _beamTypes.Clear();
                foreach (var symbol in symbols)
                    _beamTypes.Add(symbol.Name);

                if (_beamTypes.Count > 0)
                    SelectedBeamType = _beamTypes[0];
                else
                    StatusMessage = "⚠️ Không tìm thấy Structural Framing family trong project. Vui lòng load family trước.";
            }
            catch (Exception ex)
            {
                StatusMessage = $"❌ Lỗi tải beam types: {ex.Message}";
            }
        }

        private void OnCreate(object parameter)
        {
            try
            {
                IsProcessing = true;
                StatusVisibility = System.Windows.Visibility.Visible;
                StatusMessage = "Đang tạo dầm...";

                var beamData = new BeamData
                {
                    Name = $"Dầm {SelectedBeamType}",
                    BeamType = SelectedBeamType,
                    Length = Length,
                    Height = Height,
                    Width = Width,
                    Material = "Thép",
                    Mark = BeamMark,
                    Comment = BeamComment,
                    LevelName = SelectedLevel?.Name ?? "Ground Floor"
                };

                // Guard Rule #1: Transaction wrapping
                using (Transaction tx = new Transaction(_doc, "HP - Tạo dầm"))
                {
                    tx.Start();
                    try
                    {
                        // Tạo beam geometry từ Revit API
                        FamilyInstance beam = CreateBeamGeometry(beamData);

                        if (beam != null)
                        {
                            beamData.RevitId = beam.Id;
                            SetBeamParameters(beam, beamData);
                            tx.Commit();

                            StatusMessage = $"✅ Tạo thành công!\n\nDầm: {beamData.Name}\n" +
                                          $"Chiều dài: {Length:F2} m\n" +
                                          $"Tầng: {beamData.LevelName}";
                            DialogResult = true;
                            RequestClose?.Invoke(this, EventArgs.Empty);
                        }
                        else
                        {
                            tx.RollBack();
                            StatusMessage = "❌ Không thể tạo dầm. Kiểm tra Family type.";
                        }
                    }
                    catch
                    {
                        tx.RollBack();  // FIX CRITICAL BUG: RollBack() thay vì RollbackToSavepoint
                        throw;
                    }
                }
            }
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

        private FamilyInstance CreateBeamGeometry(BeamData beamData)
        {
            // Guard Rule #2: Collect trước, modify sau
            // Tìm FamilySymbol khớp BeamType
            FamilySymbol symbol = new FilteredElementCollector(_doc)
                .OfClass(typeof(FamilySymbol))
                .OfCategory(BuiltInCategory.OST_StructuralFraming)
                .Cast<FamilySymbol>()
                .FirstOrDefault(s => s.Name.Contains(beamData.BeamType));

            if (symbol == null)
                throw new InvalidOperationException($"Không tìm thấy Family Symbol '{beamData.BeamType}'");

            if (!symbol.IsActive) symbol.Activate();

            // Tính toán điểm đầu/cuối (m → feet: / 0.3048)
            double lengthFeet = beamData.Length / 0.3048;
            var startPt = new XYZ(0, 0, 0);
            var endPt = new XYZ(lengthFeet, 0, 0);
            Line line = Line.CreateBound(startPt, endPt);

            // Lấy Level
            Level level = SelectedLevel ?? new FilteredElementCollector(_doc)
                .OfClass(typeof(Level))
                .Cast<Level>()
                .OrderBy(l => l.Elevation)
                .FirstOrDefault();

            if (level == null)
                throw new InvalidOperationException("Không tìm thấy Level trong model");

            // Tạo StructuralFraming instance (Guard Rule #1 in Transaction)
            FamilyInstance beam = _doc.Create.NewFamilyInstance(
                line, symbol, level,
                Autodesk.Revit.DB.Structure.StructuralType.Beam);

            return beam;
        }

        private void SetBeamParameters(FamilyInstance beam, BeamData beamData)
        {
            // Guard Rule #5: Null check bắt buộc khi lấy Parameter
            if (!string.IsNullOrEmpty(beamData.Mark))
            {
                Parameter markParam = beam.get_Parameter(BuiltInParameter.ALL_MODEL_MARK);
                if (markParam != null && !markParam.IsReadOnly)
                    markParam.Set(beamData.Mark);
            }

            if (!string.IsNullOrEmpty(beamData.Comment))
            {
                Parameter commentParam = beam.get_Parameter(BuiltInParameter.ALL_MODEL_INSTANCE_COMMENTS);
                if (commentParam != null && !commentParam.IsReadOnly)
                    commentParam.Set(beamData.Comment);
            }
        }

        private void OnLoadBeams(object parameter)
        {
            try
            {
                IsProcessing = true;
                StatusVisibility = System.Windows.Visibility.Visible;
                StatusMessage = "Đang tải danh sách dầm...";

                var beams = LoadExistingBeams();
                ExistingBeams.Clear();

                foreach (var beam in beams)
                    ExistingBeams.Add(beam);

                StatusMessage = $"✅ Tải thành công! Tìm thấy {beams.Count} dầm trong model.";
            }
            catch (Exception ex)
            {
                StatusMessage = $"❌ Lỗi: {ex.Message}";
            }
            finally
            {
                IsProcessing = false;
            }
        }

        private List<BeamData> LoadExistingBeams()
        {
            // Guard Rule #2: FilteredElementCollector tách rõ ràng
            var fiElements = new FilteredElementCollector(_doc)
                .OfClass(typeof(FamilyInstance))
                .OfCategory(BuiltInCategory.OST_StructuralFraming)
                .Cast<FamilyInstance>()
                .ToList();

            var result = new List<BeamData>();

            foreach (var fi in fiElements)
            {
                try
                {
                    double lengthM = 0;
                    var lengthParam = fi.get_Parameter(BuiltInParameter.INSTANCE_LENGTH_PARAM);
                    if (lengthParam != null)
                    {
                        double lengthFeet = lengthParam.AsDouble();
                        lengthM = lengthFeet * 0.3048;
                    }

                    // Get Level name from LevelId
                    string levelName = "No Level";
                    if (fi.LevelId != null && fi.LevelId != ElementId.InvalidElementId)
                    {
                        Level level = _doc.GetElement(fi.LevelId) as Level;
                        if (level != null) levelName = level.Name;
                    }

                    var beamData = new BeamData
                    {
                        RevitId = fi.Id,
                        Name = fi.Name,
                        BeamType = fi.Symbol?.Name ?? "Unknown",
                        LevelName = levelName,
                        Mark = fi.get_Parameter(BuiltInParameter.ALL_MODEL_MARK)?.AsString() ?? "",
                        Comment = fi.get_Parameter(BuiltInParameter.ALL_MODEL_INSTANCE_COMMENTS)?.AsString() ?? "",
                        Length = lengthM,
                        Material = "Thép"
                    };
                    result.Add(beamData);
                }
                catch { /* Skip problematic elements */ }
            }

            return result;
        }

        private void OnExport(object parameter)
        {
            try
            {
                IsProcessing = true;
                StatusVisibility = System.Windows.Visibility.Visible;
                StatusMessage = "Đang tải dữ liệu để export...";

                var beams = LoadExistingBeams();

                if (beams.Count == 0)
                {
                    StatusMessage = "❌ Không có dầm để export!";
                    return;
                }

                // Tạo CSV content
                var sb = new StringBuilder();
                sb.AppendLine("Tên,Loại Dầm,Chiều dài (m),Tầng,Mark,Ghi chú");

                foreach (var beam in beams)
                {
                    sb.AppendLine($"\"{beam.Name}\",\"{beam.BeamType}\",{beam.Length:F2},\"{beam.LevelName}\",\"{beam.Mark}\",\"{beam.Comment}\"");
                }

                // SaveFileDialog
                var dlg = new SaveFileDialog
                {
                    Filter = "CSV Files|*.csv",
                    FileName = $"DanhSachDam_{DateTime.Now:yyyyMMdd_HHmmss}.csv"
                };

                if (dlg.ShowDialog() == true)
                {
                    System.IO.File.WriteAllText(dlg.FileName, sb.ToString(), Encoding.UTF8);
                    StatusMessage = $"✅ Đã xuất {beams.Count} dầm → {dlg.FileName}";
                }
            }
            catch (Exception ex)
            {
                StatusMessage = $"❌ Lỗi export: {ex.Message}";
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
