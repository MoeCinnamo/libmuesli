# Muesli libc

Muesli libc は musl libc を基盤とする libc プロジェクトです。Muesli（ミューズリー）は、粒の形を保った穀物を自由に組み合わせる食品です。そのイメージを、明確に分かれた要素を組み合わせられる libc という設計の方向性に重ねています。

本プロジェクトは musl の configure/Make ビルドシステムと、アーキテクチャ別ソースの大部分を維持しています。非公開実装モジュールは責務ごとに `internal/` 直下へ配置し、公開ヘッダーは `include/`、アーキテクチャ固有コードは引き続き `arch/` に置きます。

## ドキュメント

- [ビルドとインストール](BUILDING.md)
- [ソース構成とアーキテクチャ](ARCHITECTURE.md)
- [実行時および musl アプリケーションとの互換性](COMPATIBILITY.md)
- [開発と CI](DEVELOPMENT.md)
- [セキュリティポリシーと上流の注意情報](SECURITY.md)

## ライセンス

Muesli は MIT License で配布されます。musl のライセンス、帰属表示、第三者ソフトウェアに関する通知はルートの [NOTICE](../../NOTICE) に保持しています。
