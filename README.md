# Mirklurk: Every Step Matters 日本語化MOD

Windows / Steam版 **v1.0.1.5** 向けの非公式日本語化MODです。現在は **0.1.0-beta** です。

英語の言語ファイル5本、合計**1,182項目**を日本語化します。中国語の言語枠 `Chinese` を流用し、日本語フォント、折り返し処理、会話枠の画面内補正を追加しています。

## ダウンロードと導入

1. このリポジトリの [Releases](https://github.com/DosCoiDev/mirklurk-japanese-mod/releases) から **`Mirklurk_Japanese_MOD_0.1.0-beta.zip`** をダウンロードします。
2. ゲームを終了し、ZIPをゲームフォルダとは別の場所へすべて展開します。
3. `Apply.cmd` を実行し、`data.win` と `Mirklurk.exe` が入ったゲームフォルダを選択します。
4. 導入後にゲームを起動します。言語は自動的に `Chinese` へ変更され、日本語が表示されます。

ゲーム内の言語名と国旗は **Chinese／中国のまま**です。日本語表示にはChineseを選択してください。

**通常の導入には、Releasesに添付した配布ZIPを使ってください。** GitHubが自動生成する `Source code (zip)` は開発用です。

詳しい手順は [README_日本語.txt](README_日本語.txt)、確認範囲は [検証結果_日本語.txt](検証結果_日本語.txt) を参照してください。

## 内容

- UI・操作説明・日誌・スキル・アイテム・生物名・会話の日本語訳。
- Fusion Pixel 12px Proportional JA由来の日本語ビットマップフォント（1,298グリフ）。
- 単語のまとまりと句読点を考慮する簡易折り返し。
- 本文の描画と高さ計算の統一、会話枠と右余白の調整。
- `data.win` の差分パッチ、適用・復元スクリプト、自動バックアップ。

ゲーム本体、原本 `data.win`、原本の言語データ、セーブデータは同梱していません。正規のゲーム本体が必要です。

## 対応環境

- Windows x64 / Steam版 v1.0.1.5。
- Windows標準のWindows PowerShell 5.1。
- 導入時の作業用空き容量：約2 GB。
- 通常の導入にPython・GameMaker・UndertaleModTool・インターネット接続は不要。
- Vortexによる導入には対応していません。`Apply.cmd` を使用してください。

対応する原本 `data.win` のSHA-256：

```text
262a5d80a360e5020284ae0ecf87dc87513116e34b6ee801497fbe00ef2a0e71
```

同じバージョン表示でもハッシュが異なるファイルや、別のMODで変更済みのファイルには適用しません。

## バックアップと復元

変更前の `data.win`、中国語INI5本、`Settings.ini` を `.mirklurk-ja/` にバックアップし、ハッシュを確認します。`Saves` には触れません。

元に戻すには、ゲームを終了して `Restore.cmd` を実行し、同じゲームフォルダを選びます。設定も導入前の状態へ戻ります。復元直前のファイルも保存します。

## 確認範囲・制限

1,182項目のキー・置換トークン・物理改行と、使用文字のグリフ収録を機械検査しました。起動、キャラクター作成、導入文、チュートリアル、エイルの序盤会話と長文会話、基本的な装備・所持品表示を実機確認しています。1280x720・UI倍率100%で指摘された会話右端の文字切れは修正し、利用者にも解消を確認してもらいました。

中盤以降の通しプレイ、全アイテム、全解像度・全UI倍率は未確認です。簡易的な字句分割を使用しており、完全な日本語組版や文節解析ではありません。任意の日本語名をすべて表示する構成ではないため、キャラクター名は半角英数字を推奨します。

## AI使用の開示

このMODの日本語訳の初稿、適用・復元スクリプト、フォント生成・検証処理、表示修正コード、説明文の主要部分は、**OpenAI Codex／ChatGPTによる生成AI出力をもとに作成**しました。利用者が対象ゲームと作業方針を指定し、動作確認中の表示崩れを指摘し、修正版の文字切れ解消を確認しています。全訳文の人手校閲が完了したとは表明しません。

フォントの字形は既存のFusion Pixel Fontから生成したもので、生成AIで新しく描いたものではありません。ゲーム本体の画像・音声を生成AIで置き換えるMODでもありません。詳しくは [AI_USE.md](AI_USE.md) を参照してください。

## 不具合・訳文の報告

[Issues](https://github.com/DosCoiDev/mirklurk-japanese-mod/issues) に、ゲーム版、MOD版、画面解像度・UI倍率、発生箇所、再現手順を記載してください。可能なら該当画面の画像を添えてください。ゲーム本体や原本 `data.win`、セーブデータの公開アップロードは不要です。

## 権利と謝辞

- 原作：**Mirklurk: Every Step Matters / Mattias Myde**。原作の文章・名称・画像等の権利は各権利者に帰属します。[Steam](https://store.steampowered.com/app/3972980/)
- フォント：**Fusion Pixel Font / TakWolf**、2026.11.10版。SIL Open Font License 1.1。[配布元](https://github.com/TakWolf/fusion-pixel-font/releases/tag/2026.11.10)
- 差分ツール：**xdelta3 3.2.2 / Joshua MacDonald**。Apache License 2.0。[配布元](https://github.com/jmacd/xdelta/releases/tag/v3.2.2)
- 開発に使用：**UndertaleModTool CLI 0.9.2.0 / UnderminersTeam**（配布物には含みません）。[配布元](https://github.com/UnderminersTeam/UndertaleModTool/releases/tag/0.9.2.0)

**リポジトリ全体を一律にMITとして扱わないでください。** 独自スクリプトは [MIT](licenses/mod-scripts-MIT.txt)、フォント画像とグリフ表および差分内のフォント部分は [OFL 1.1](licenses/fusion-pixel/OFL.txt)、同梱ツールと依存ライブラリはそれぞれのライセンスに従います。[権利と謝辞](権利と謝辞.txt)、[licenses](licenses) に全文を収録しています。

## English summary

Unofficial Japanese translation and pixel-font patch for **Mirklurk: Every Step Matters, Windows/Steam v1.0.1.5**. Uses the **Chinese language slot**. Includes 1,182 translated entries, Japanese glyphs, wrapping/layout fixes, a binary delta patch, and backup/restore scripts. Download the packaged ZIP from Releases; exit the game, extract the ZIP, and run `Apply.cmd`. Run `Restore.cmd` to undo it.

This is a beta with early-game testing, not a complete playthrough certification. Most translation text and custom code were generated with OpenAI Codex/ChatGPT and tested with user feedback. Font shapes come from the existing OFL-licensed Fusion Pixel Font. No original game binaries are distributed.

## DosCoiDev ASCII Logo
```
                                      ###################
                                  ######                #####
                                ####       #########        ####
                              ###      ##################      ###
                            ###      ######################      ###
                           ##      #########################      ###
                          ##       ##########################       ##
                         ##       # ####    #######     ######       ##
                        ##        ####   ##    ##   #     ## #       ###
                        ##        # ##        ####       #####        ##
                        #####      ##########################      #####
                         #####     ##########################     #####
                       ###       ##   ####################   #        ##
                        ##     ####   ####################  #####     ##
                        ###  ######## ## ############## ## ########  ##
                         ## # #########  ##############  ## ######## ##
                          ## #########   #           ##  #############
                          # ##########  ################ ############
                          ########   ###    ##    ##    ###  ########
                          # ######  ####  # ##  # ## ## ##   ########
                           #######   ###    ##    ##    ##   ########
                                  ######    ##    ##    ######
                                  ###########################
                                   ######################## #
                                   ###########    ###########

            #########                  ########          #  ########
            ##     ### ######  ###### ###       #######  #  ##     ## ###### #    #
            ##     ##  ##   ## ###### ###       ##   ## ##  ##     ## ###### ##  ##
            #########  ##   ##  #####  #######  ##   ## ##  ## ###### #####   ####
             #######    #####  #####    #######  #####   #  #######    #####   ##

                                     ######## ###  ########

```
