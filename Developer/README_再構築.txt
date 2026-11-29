開発・再構築について

通常の利用者には不要です。原本は必ず作業領域へコピーしてください。
本ディレクトリにはゲームの逆コンパイル済みソースを同梱していません。
analyze.csxで自分の正規の原本からローカルに解析結果を生成します。

必要環境：
  Windows x64、UndertaleModTool CLI 0.9.2.0
  Python 3.12、Pillow 13.0.0、fontTools 4.69.1
  Fusion Pixel 12px Proportional JA / 2026.11.10 のTTF
  xdelta3 3.2.2（toolsに同梱）

空の作業フォルダで、次の構成を作ります。
  work\original\data.win
  work\original\Languages\English\（自分の原本から）
  work\ja\（パッケージのLanguages\ChineseのINIをコピー）
  work\tools\font\fusion-pixel-12px-proportional-ja.ttf
  work\pylibs\（pip --targetでPillow/fontToolsを導入）
  work\analysis\、work\assets\、work\game\
  work\analyze.csx、build_assets.py、patch_font.csx、patch_layout.csx、jp_layout.gml

上記workの親フォルダをカレントにして実行します。
  python work\build_assets.py
  UndertaleModCli.exe load work\original\data.win -s work\analyze.csx
  UndertaleModCli.exe load work\original\data.win -s work\patch_font.csx -o work\game\data.win
  UndertaleModCli.exe load work\game\data.win -s work\patch_layout.csx -o work\final-data.win
  UndertaleModCli.exe load work\final-data.win -s work\verify_font.csx
  xdelta3.exe -e -s work\original\data.win work\final-data.win data.win.xdelta

build_assets.pyはキーと特殊トークンの一致を検査し、
英語ファイルの物理改行・セクション順・キー順・BOM・末尾改行を保って
work\assets\Languages\Chineseに出力します。
日本語グリフを再生成した場合、画像サイズとpatch_font.csxのTPAGサイズを一致させてください。
今回のアトラスは1024x512、各グリフの高さは原本と同じ15pxです。
font.EmSizeはゲーム側レイアウト用の10を維持しています。

patch_layout.csxは、自分の原本から抽出したテキスト処理だけを基に修正し、
独自のjp_layout.gmlと会話枠補正を追加します。
描画と高さ計算の15か所の呼び出し先を専用関数へ変更します。
専用関数はChinese枠だけで日本語用の処理を行い、他言語では元の処理へ渡します。
字句分割は簡易規則です。形態素解析や完全な日本語組版を実装したものではありません。

再配布する場合はmanifest.jsonのtargetSha256、payload、languagesを再生成し、
差分適用後のハッシュと復元後の原本ハッシュを再度検証してください。
解析結果、data.win、復元バックアップ、逆コンパイルされた原作コードを
パッケージへ含めないでください。

フォント原本：
https://github.com/TakWolf/fusion-pixel-font/releases/tag/2026.11.10
解析ツール：
https://github.com/UnderminersTeam/UndertaleModTool/releases/tag/0.9.2.0

同梱のjapanese.pngとglyphs.jsonはフォントの派生データです。
licenses\fusion-pixel\のOFLと原作者表記を伴って取り扱ってください。
