# actions-format-json-yml

JSONとYAMLを整形し、差分を修正PRにまとめます。
[整形スクリプト](scripts/action/format.sh)は`.json`、`.geojson`、`.yaml`、`.yml`を対象に、ルートの`node_modules/`を除いて検索します。
`yq`で整形結果が安定するまで最大10回処理し、最後に[アクション定義](action.yml)で`npx prettier --write`を実行します。

## 使い方

`yq`と`npm`が使えるランナーで実行します。以下はPrettierを開発依存に含めたリポジトリの例です。
`FIX_PR_TOKEN`には、対象リポジトリのContentsとPull requestsに書き込めるトークンを設定します。
ワークフローのYAMLも整形するため、Workflowsの書き込み権限も必要です。

```yaml
on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read

jobs:
  format:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - run: npm ci
      - uses: dev-hato/actions-format-json-yml@184ced0d946b992fe9cfff42cbb3eff0482c185d # v0.0.113
        with:
          github-token: ${{ secrets.FIX_PR_TOKEN }}
```

差分があると[修正PRの管理アクション](https://github.com/dev-hato/actions-diff-pr-management)がPRを作成または更新し、ジョブは失敗します。
差分がなくなると、対応する修正PRを閉じます。
`git add -A`で他のステップの変更も含めるため、整形専用のジョブで実行してください。

## 開発

[pre-commit](https://pre-commit.com/)の導入後、リポジトリのルートで`pre-commit install`を実行します。
コミット時に[Gitleaks](.pre-commit-config.yaml)が認証情報の混入を検査します。
