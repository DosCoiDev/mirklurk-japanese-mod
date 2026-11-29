using System;
using System.IO;
using System.Linq;
using Newtonsoft.Json;
using UndertaleModLib.Decompiler;
using UndertaleModLib.Util;
var root = Path.GetFullPath("work/analysis");
Directory.CreateDirectory(root);
File.WriteAllText(Path.Combine(root,"metadata.json"), JsonConvert.SerializeObject(new { General=new {Data.GeneralInfo.Major,Data.GeneralInfo.Minor,Data.GeneralInfo.Release,Data.GeneralInfo.Build,Data.GeneralInfo.BytecodeVersion,Name=Data.GeneralInfo.Name.Content}, Fonts=Data.Fonts.Select(f=>new {Name=f.Name.Content,Display=f.DisplayName.Content,f.EmSize,f.ScaleX,f.ScaleY,f.Ascender,f.AscenderOffset,f.RangeStart,f.RangeEnd,Count=f.Glyphs.Count,MinHeight=f.Glyphs.Min(g=>g.SourceHeight),MaxHeight=f.Glyphs.Max(g=>g.SourceHeight),Hiragana=f.Glyphs.Count(g=>g.Character>=0x3040&&g.Character<=0x309f),Katakana=f.Glyphs.Count(g=>g.Character>=0x30a0&&g.Character<=0x30ff), Texture=f.Texture?.ToString()}) },Formatting.Indented, new JsonSerializerSettings {ReferenceLoopHandling=ReferenceLoopHandling.Ignore}));
File.WriteAllLines(Path.Combine(root,"code_names.txt"),Data.Code.Select(c=>c.Name.Content));
var ctx = new GlobalDecompileContext(Data);
foreach(var code in Data.Code.Where(c=>c.ParentEntry==null)) {
 try { var s = new Underanalyzer.Decompiler.DecompileContext(ctx,code,Data.ToolInfo.DecompilerSettings).DecompileToString();
 if(s.Contains("font") || s.Contains("Languages") || s.Contains("Chinese") || s.Contains("draw_text")) File.WriteAllText(Path.Combine(root,code.Name.Content+".gml"),s);
 } catch(Exception e) {File.AppendAllText(Path.Combine(root,"errors.txt"),code.Name.Content+": "+e.Message+"\n");}
}
using(var w = new TextureWorker()) foreach(var f in Data.Fonts) {
 w.ExportAsPNG(f.Texture,Path.Combine(root,f.Name.Content+".png"));
 File.WriteAllLines(Path.Combine(root,f.Name.Content+".csv"),f.Glyphs.Select(g=>$"{g.Character};{g.SourceX};{g.SourceY};{g.SourceWidth};{g.SourceHeight};{g.Shift};{g.Offset}"));
}
ScriptMessage("Analysis complete");

