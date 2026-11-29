# pack-src web

フォルダを選ぶと、その中のソースコードを「ファイル名見出し付き」の1本のテキストにまとめる Web アプリです。AI にローカルのコードを読ませる（レビューさせる）ための道具で、PowerShell 版 pack-src のブラウザ版です。

**https://rinsan1120.github.io/pack-src-web/**

## 使い方

1. 上の URL をブラウザで開く
2. 「フォルダを選ぶ」から対象のフォルダを選ぶか、フォルダをページへドラッグ＆ドロップする（Chrome / Edge はフォルダピッカー、それ以外のブラウザはフォルダ選択欄から。ファイル単体のドロップも可）
3. 対象ファイルの一覧と件数が表示される
4. 「まとめてダウンロード」で `srcpack_日時_part1.txt` の形でダウンロードされる

## 仕様（PowerShell 版と同一）

- 対象の拡張子は初期値で kt, java, xml, gradle, kts, cs, swift, h, m, mm, c, cpp, py, js, ts, tsx, jsx, json, html, css, md, sh, bat, ps1, toml, yaml, yml, properties, shader, hlsl, cginc, glsl, vert, frag, asmdef, uxml, uss, hpp, cc, cmake（画面で変更可）
- `CMakeLists.txt` は拡張子でなくファイル名で対象にする（除外フォルダ内・上限超えは対象外のまま）
- `.git` / `build` / `node_modules` などの生成物フォルダは自動で除外
- 1ファイル512KB超は対象外（画面で変更可）
- 合計150万文字を超えたら part2, part3… に分割（画面で変更可）
- 各ファイルは `=== 相対パス ===` の見出し付きで連結され、先頭に生成情報のヘッダーが付く

## プライバシー

処理はすべてブラウザの中で完結します。選んだファイルが外部サーバーに送られることはありません（このページ自体も静的ファイル1枚だけです）。

## PowerShell 版

Windows でコマンドラインから使いたい場合は [pack-src](https://github.com/rinsan1120/pack-src)（Private）に `pack-src.ps1` があります。仕様は本アプリと同一です。
