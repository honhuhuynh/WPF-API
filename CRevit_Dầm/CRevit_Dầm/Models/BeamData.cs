using Autodesk.Revit.DB;

namespace CRevit_Dầm.Models
{
    /// <summary>
    /// Model đại diện cho dữ liệu dầm — binding với Revit elements
    /// </summary>
    public class BeamData
    {
        // Revit integration
        public ElementId RevitId { get; set; }    // Track element sau khi tạo
        public string LevelName { get; set; }    // Tầng đặt dầm
        public string Mark { get; set; }         // BuiltInParameter.ALL_MODEL_MARK
        public string Comment { get; set; }      // BuiltInParameter.ALL_MODEL_INSTANCE_COMMENTS

        // Beam properties
        public string Name { get; set; }
        public double Length { get; set; }       // mm
        public double Height { get; set; }       // mm
        public double Width { get; set; }        // mm
        public string Material { get; set; }
        public string BeamType { get; set; }     // "IPE", "HEA", "HEB", v.v.

        public BeamData()
        {
            Name = "Dầm mới";
            Length = 5000;
            Height = 300;
            Width = 150;
            Material = "Thép";
            BeamType = "IPE300";
            Mark = "";
            Comment = "";
            LevelName = "Ground Floor";
        }

        public override string ToString()
            => $"{Name} ({BeamType}) - {Length:F0}mm x {Height}mm x {Width}mm [{LevelName}]";
    }
}
