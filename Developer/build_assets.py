from pathlib import Path
import sys, re, json, hashlib
sys.path.insert(0, str(Path('work/pylibs').resolve()))
from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont

ROOT=Path(__file__).resolve().parent
out=ROOT/'assets'; out.mkdir(exist_ok=True)
def parse(text):
    sec=''; records=[]
    for ln in text.splitlines():
        if ln.startswith('['): sec=ln
        elif '=' in ln:
            k,v=ln.split('=',1)
            assert v.startswith('"') and v.endswith('"'),ln
            records.append((sec,k,v[1:-1]))
    assert len({(s,k) for s,k,v in records})==len(records)
    return records

report={}; chars=set('日本語Chinese中文 ')
for src in sorted((ROOT/'original/Languages/English').glob('*.ini')):
    original=src.read_bytes(); eng=original.decode('utf-8-sig')
    ja=(ROOT/'ja'/src.name).read_text(encoding='utf-8-sig')
    enrecs=parse(eng); jarecs=parse(ja)
    assert [(s,k) for s,k,v in enrecs]==[(s,k) for s,k,v in jarecs],src.name
    for (s,k,e),(_,_,j) in zip(enrecs,jarecs):
        tokens=lambda t: sorted([m.group(0) for m in re.finditer(r'(?<![A-Z])([A-Z])\1\1(?![A-Z])|\\[nrt]|%[sdif]|\{[^{}]+\}',t)])
        assert tokens(e)==tokens(j),(src.name,s,k,tokens(e),tokens(j))
        assert '"' not in j,(src.name,s,k)
        chars.update(j)
    # Replace only the values in the source skeleton. Preserve every physical
    # line ending, key, section, BOM, blank line, and final newline exactly.
    values=iter(v for s,k,v in jarecs)
    lines=[]
    for ln in eng.splitlines(keepends=True):
        if '=' in ln:
            ending='\r\n' if ln.endswith('\r\n') else '\n' if ln.endswith('\n') else ''
            ln=ln.split('=',1)[0]+'="'+next(values)+'"'+ending
        lines.append(ln)
    data=(''.join(lines)).encode('utf-8')
    if original.startswith(b'\xef\xbb\xbf'):data=b'\xef\xbb\xbf'+data
    target=out/'Languages/Chinese'/src.name;target.parent.mkdir(parents=True,exist_ok=True)
    target.write_bytes(data)
    report[src.name]={'entries':len(jarecs),'sha256':hashlib.sha256(data).hexdigest(),'CRLF':data.count(b'\r\n'),'BOM':data.startswith(b'\xef\xbb\xbf')}

chars.update(chr(c) for c in range(32,127))
chars.update(chr(c) for c in range(0x3041,0x3097))
chars.update(chr(c) for c in range(0x30a1,0x30fb))
fontpath=ROOT/'tools/font/fusion-pixel-12px-proportional-ja.ttf'
tt=TTFont(fontpath); cmap=tt.getBestCmap()
missing=[f'U+{ord(c):04X} {c}' for c in sorted(chars) if ord(c) not in cmap and c!=' ']
assert not missing,missing
font=ImageFont.truetype(str(fontpath),12)
print('Font metrics:',font.getmetrics(),'bbox',font.getbbox('あア漢Ag'))
cw,ch=16,17
ordered=sorted(chars,key=ord)
width=1024; rows=(len(ordered)+width//cw-1)//(width//cw)
height=1
while height<rows*ch:height*=2
atlas=Image.new('RGBA',(width,height))
draw=ImageDraw.Draw(atlas); glyphs=[]
for i,c in enumerate(ordered):
    x=(i%(width//cw))*cw; y=(i//(width//cw))*ch
    advance=round(font.getlength(c))
    if c==' ': advance=0
    else:
        # 12px pixel font, top anchored to the 15px original glyph cell.
        draw.text((x,y+12),c,font=font,fill='white',anchor='ls',stroke_width=0)
    glyphs.append([ord(c),x,y,14,15,advance,0])
atlas.save(out/'japanese.png')
(out/'glyphs.json').write_text(json.dumps(glyphs),encoding='utf-8')
report['font']={'name':'Fusion Pixel 12px Proportional JA','version':'2026.11.10','glyphs':len(glyphs),'missing':missing,'atlas':[width,height],'cellHeight':15,'thinSpaceAdvance':0}
(ROOT/'analysis/validation.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
preview=Image.new('RGB',(900,240),'#202927'); d=ImageDraw.Draw(preview)
for i,t in enumerate(['日本語フォント：あいうえお アイウエオ 漢字 0123456789','健康度 / 満腹度 / スタミナ / 集中力 / 体温','ミルクの闇に消えた...','「ここで生き延びるには、一歩一歩が大切だ。」','HPと健康度は別のもの。LLL / UUU / CCC']):
    small=Image.new('RGBA',(300,16)); ImageDraw.Draw(small).text((0,12),t,font=font,fill='#eadca4',anchor='ls')
    preview.paste(small.resize((900,48),Image.Resampling.NEAREST),(0,i*48),small.resize((900,48),Image.Resampling.NEAREST))
preview.save(out/'font-preview.png')
print(json.dumps(report,ensure_ascii=False,indent=2))



