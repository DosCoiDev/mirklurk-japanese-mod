// Japanese layout helpers. Original game code is not included in this file.
function jp_kind(_c) {
    var _n=ord(_c);
    if ((_n>=48 && _n<=57) || (_n>=65 && _n<=90) || (_n>=97 && _n<=122) || string_pos(_c,".%/_+-<>=")>0) return 1;
    if (_n>=0x30a0 && _n<=0x30ff) return 2;
    if ((_n>=0x3400 && _n<=0x9fff) || _c=="々") return 3;
    if (_n>=0x3040 && _n<=0x309f) return 4;
    return 0;
}

function jp_tokenize(_s) {
    _s=string_replace_all(_s," ","");
    var _out="";
    var _len=string_length(_s);
    var _close="、。，．！？!?：；:;）)]｝}〉》」』】〕…ーぁぃぅぇぉっゃゅょゎァィゥェォッャュョヮヵヶ゛゜%";
    var _open="（([｛{〈《「『【〔";
    for(var _i=1;_i<=_len;_i++) {
        var _c=string_char_at(_s,_i);
        _out+=_c;
        if(_i>=_len) continue;
        var _d=string_char_at(_s,_i+1);
        var _a=jp_kind(_c),_b=jp_kind(_d);
        var _break=true;
        if(_a==_b && _a!=0) _break=false;
        if(_a>=1 && _a<=3 && _b>=1 && _b<=3) _break=false;
        if(_a>=1 && _a<=3 && _b==4) _break=false;
        if(string_pos(_d,_close)>0 || string_pos(_c,_open)>0) _break=false;
        if(_c=="'" || _d=="'" || _c=="*" || _d=="*") _break=false;
        if(_c==" " || _d==" " || _c=="\n" || _d=="\n") _break=false;
        if(_break) _out+=" ";
    }
    return _out;
}

function jp_visible_width(_s) {
    _s=string_replace_all(_s,"''","");
    _s=string_replace_all(_s,"*","");
    return string_width(_s);
}

function jp_wrap(_s,_width) {
    if(_width<=0) return string_replace_all(_s," ","");
    var _tokens=string_split(jp_tokenize(_s)," ");
    var _out="",_line="";
    for(var _i=0;_i<array_length(_tokens);_i++) {
        var _token=_tokens[_i];
        if(_line!="" && jp_visible_width(_line+_token)>_width) {
            _out+=_line+"\n";
            _line="";
        }
        // Split an unusually long run only when it cannot fit on a whole line.
        if(jp_visible_width(_token)>_width) {
            for(var _j=1;_j<=string_length(_token);_j++) {
                var _c=string_char_at(_token,_j);
                if(_c=="\r") continue;
                if(_c=="\n") { _out+=_line+"\n";_line="";continue; }
                if(_line!="" && jp_visible_width(_line+_c)>_width && string_pos(_c,"、。！？）」』】ーぁぃぅぇぉっゃゅょァィゥェォッャュョ%")<=0) {
                    _out+=_line+"\n";_line="";
                }
                _line+=_c;
            }
        } else { _line+=_token; }
    }
    return _out+_line;
}

function jp_text_height(_s,_sep,_width) {
    if(global.fontMain!=fnt_gui_chinese) return string_height_ext(_s,_sep,_width);
    var _lines=string_split(jp_wrap(_s,_width),"\n");
    var _step=(_sep<0)?string_height("A"):_sep;
    return string_height("A")+max(0,array_length(_lines)-1)*_step;
}

function jp_draw_text_ext_transformed(_x,_y,_s,_sep,_width,_sx,_sy,_angle) {
    if(global.fontMain!=fnt_gui_chinese || _angle!=0) {
        draw_text_ext_transformed(_x,_y,_s,_sep,_width,_sx,_sy,_angle);
        return;
    }
    var _lines=string_split(jp_wrap(_s,_width),"\n");
    var _step=(_sep<0)?string_height("A"):_sep;
    var _height=string_height("A")+max(0,array_length(_lines)-1)*_step;
    var _valign=draw_get_valign();
    if(_valign==fa_middle) _y-=_height*_sy/2;
    if(_valign==fa_bottom) _y-=_height*_sy;
    draw_set_valign(fa_top);
    for(var _i=0;_i<array_length(_lines);_i++)
        draw_text_transformed(_x,_y+_i*_step*_sy,_lines[_i],_sx,_sy,0);
    draw_set_valign(_valign);
}

function jp_draw_dialogue(_s,_x,_y,_sep,_width) {
    var _text=jp_wrap(_s,_width);
    var _scale=global.SCALE;
    var _xx=_x,_yy=_y;
    var _col=global.c_oldTerracotta,_speech=false,_ribbit=false;
    for(var _i=1;_i<=string_length(_text);_i++) {
        var _c=string_char_at(_text,_i);
        if(_c=="\r" || _c==" ") continue;
        if(_c=="\n") { _xx=_x;_yy+=_sep*_scale;continue; }
        if(_c=="'" && string_char_at(_text,_i+1)=="'") {
            _speech=!_speech;
            _col=_speech?global.c_kingdomMid:global.c_oldTerracotta;
            _i++;continue;
        }
        if(_c=="*") {
            _ribbit=!_ribbit;
            _col=_ribbit?global.c_UIgold6:(_speech?global.c_kingdomMid:global.c_oldTerracotta);
            continue;
        }
        textf_outliner1(_xx,_yy,_c,-_scale,-_scale,_col,0);
        _xx+=string_width(_c)*_scale;
    }
}

function jp_prepare_dialogue(_m) {
    if(global.fontMain!=fnt_gui_chinese) return;
    var _s=global.SCALE,_ww=window_get_width(),_hh=window_get_height();
    _m.WIDTH=min(_m.WIDTH,max(160,(_ww-16*_s)/_s));
    _m.X=clamp(_m.X,8*_s,max(8*_s,_ww-_m.WIDTH*_s-8*_s));
    _m.Y=clamp(_m.Y,8*_s,max(8*_s,_hh-_m.HEIGHT*_s-8*_s));
}
