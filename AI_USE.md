# AI使用の開示 / Generative AI disclosure

使用ツール：OpenAI Codex／ChatGPT。具体的な基盤モデルの版番号は、この配布物の作成記録では固定していません。

生成AIによる出力が主要部分を占めるもの：

- `Languages/Chinese/*.ini` の日本語訳。
- 適用・復元・バックアップ用の独自PowerShell／CMDスクリプト。
- フォント画像生成、文字収録検査、検証・再構築用の独自スクリプト。
- `Developer/jp_layout.gml` など、日本語の折り返しと会話枠を調整する独自コード。
- README、導入手順、公開ページの説明文。

利用者が行ったこと：対象ゲームと版、実施済みテスト、作業要件の提示。実画面の改行と会話右端の文字切れの指摘。修正版で文字切れが解消したことの確認。全1,182項目の人手校閲済みとはしていません。

生成AIで作成していない第三者資産：Fusion Pixel Fontの字形、xdelta3の公式実行ファイルとその依存ライブラリ、ゲーム本体の既存画像・音声。これらは元の権利者とライセンスに従います。

Nexusでの分類は、翻訳と独自コードの主要部分をAIで生成しているため **AI-Generated Content** が該当します。このREADMEや投稿説明文を使用する場合は、説明文について **AI Media** の申告も行います。

Most Japanese translation text, custom installer/restorer scripts, asset-generation and validation scripts, Japanese layout code, and page documentation were generated with OpenAI Codex/ChatGPT. The user supplied the project requirements, reported visible layout problems, and confirmed the clipping fix. We do not claim a full human review of all translation entries. The font glyph shapes and bundled xdelta3 binary are existing third-party assets, not newly AI-generated assets.
