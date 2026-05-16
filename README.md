# claude-starter

GitHub上で新しいリポジトリを作成するときに使用する **Claude Code 用テンプレートリポジトリ**。

このテンプレートから作ったリポジトリは、Anthropic クラウド上（Claude Code の GitHub コネクタや web 版）で動作する Claude セッションに、自動的にチーム共通の設定（CLAUDE.md・サブエージェント定義・トークン節約設定）が反映されます。

## 何が起きるか

1. このテンプレートからリポジトリを作成する。
2. そのリポジトリで Claude Code セッションが始まると、`.claude/settings.json` の `SessionStart` フックが起動。
3. フックが [watapon-euco/Environment](https://github.com/watapon-euco/Environment) から最新の dotfiles を取得し、`setup.sh` を実行して `~/.claude/` を構築。
4. メインのコンダクター（Opus）と専門サブエージェント（Haiku / Sonnet）のマルチモデル委譲ワークフローが利用可能になる。

## ファイル構成

```
.claude/
├── settings.json              # SessionStart フックの登録
└── hooks/
    └── session-start.sh       # Environment リポジトリから設定を取得
```

ローカル環境（`CLAUDE_CODE_REMOTE` が未設定）ではフックは即時 `exit 0` するため、ローカルの `~/.claude/` は書き換えません。

## 使い方

1. GitHub 上でこのリポジトリを開き、**"Use this template"** ボタンから新規リポジトリを作成。
2. 作成されたリポジトリで Claude Code を起動すれば、初回セッション開始時に自動で設定が反映されます。

## 設定の更新

共通設定を変更したい場合は [watapon-euco/Environment](https://github.com/watapon-euco/Environment) 側を更新してください。テンプレートから既に派生したリポジトリにも、次回セッション開始時に最新版が反映されます（テンプレート自体の更新は不要）。
