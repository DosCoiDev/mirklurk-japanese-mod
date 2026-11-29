using System;
using System.IO;
using System.Linq;
using UndertaleModLib.Compiler;
using UndertaleModLib.Decompiler;
var group=new CodeImportGroup(Data,null,Data.ToolInfo.DecompilerSettings);
var source=File.ReadAllText("work/analysis/gml_GlobalScript_scr_text_related.gml");
string ReplaceFunction(string s,string name,string replacement) {
 int a=s.IndexOf("function "+name+"(",StringComparison.Ordinal);
 if(a<0) throw new Exception("Function not found: "+name);
 int b=s.IndexOf("\nfunction ",a+1,StringComparison.Ordinal);
 if(b<0)b=s.IndexOf("\nenum ",a+1,StringComparison.Ordinal);
 if(b<0)throw new Exception("Function end not found: "+name);
 return s.Substring(0,a)+replacement+"\n"+s.Substring(b);
}
source=ReplaceFunction(source,"chinese_space","function chinese_space(arg0) { return (global.fontMain == fnt_gui_chinese) ? jp_tokenize(arg0) : arg0; }");
source=ReplaceFunction(source,"textf_draw_thinwrap",@"function textf_draw_thinwrap(arg0,arg1,arg2,arg3,arg4,arg5) {
 if(global.fontMain==fnt_gui_chinese) jp_draw_text_ext_transformed(arg0,arg1,arg2,arg3,arg4,arg5,arg5,0);
 else draw_text_ext_transformed(arg0+arg5,arg1+arg5,arg2,arg3,arg4,arg5,arg5,0);
}");
var needle="function textf_parse_dialogue(arg0, arg1, arg2, arg3, arg4)\n{";
source=source.Replace("\r\n","\n");
if(!source.Contains(needle))throw new Exception("Dialogue hook missing");
source=source.Replace(needle,needle+"\n    if(global.fontMain==fnt_gui_chinese) { jp_draw_dialogue(arg0,arg1,arg2,arg3,arg4); return; }");
group.QueueReplace("gml_GlobalScript_scr_text_related",source);
group.QueueReplace("gml_GlobalScript_jp_layout",File.ReadAllText("work/jp_layout.gml"));
group.QueueFindReplace("gml_Object_UI_Draw_64","M.WIDTH = 360;","M.WIDTH = 360;\njp_prepare_dialogue(M);");
group.QueueFindReplace("gml_Object_UI_Draw_64","var w = M.WIDTH - PW - ((FA / S) * 3);","var w = M.WIDTH - PW - ((FA / S) * 3);\nif(global.fontMain==fnt_gui_chinese) w-=12;");
group.Import();
var helpers=Data.Code.ByName("gml_GlobalScript_jp_layout");
if(!Data.GlobalInitScripts.Any(g=>g.Code==helpers))Data.GlobalInitScripts.Add(new UndertaleGlobalInit {Code=helpers});
var height=Data.Functions.Single(f=>f.Name.Content=="gml_Script_jp_text_height");
var draw=Data.Functions.Single(f=>f.Name.Content=="gml_Script_jp_draw_text_ext_transformed");
int changed=0;
foreach(var c in Data.Code.Where(c=>c.ParentEntry==null&&c!=helpers))foreach(var ins in c.Instructions) {
 if(ins.Kind!=UndertaleInstruction.Opcode.Call)continue;
 if(ins.ValueFunction.Name.Content=="string_height_ext") {ins.ValueFunction=height;changed++;}
 else if(ins.ValueFunction.Name.Content=="draw_text_ext_transformed") {ins.ValueFunction=draw;changed++;}
}
ScriptMessage("Japanese layout patched, redirected calls: "+changed);
