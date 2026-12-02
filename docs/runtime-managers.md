# ランタイムマネージャ

Node を含むランタイムは mise で管理する。以前は Node を Volta、ruby / erlang / elixir を mise と分けていたが、2026-12 に Node も mise へ移した(移行の手順は末尾)。

| 管理対象 | 定義場所 |
|---|---|
| Node 本体、グローバル CLI(pnpm, codex, gemini, playwright-cli, clasp 等)、ruby / erlang / elixir | `modules/common.nix` の `programs.mise`(本体 + zsh 統合)+ `~/.config/mise/config.toml`(Nix 管理外) |

mise は `programs.mise.enableZshIntegration` で有効化している(以前は zshrc.sh に `eval "$(mise activate zsh)"` を手書きしていた)。`~/.config/mise/config.toml` のグローバル設定が既定になり、プロジェクトに `mise.toml` / `.mise.toml` があれば precmd フックでその版を PATH の先頭に差し込む。

グローバル CLI は npm バックエンドで入れる。パッケージマネージャはグローバルでは pnpm だけを入れ、yarn は repo の `mise.toml` で指定されたときだけ使う。

```sh
mise use -g npm:@google/clasp@3.4.1   # 追加
mise ls --global                       # 一覧
```

mise は `package.json` の `volta` フィールドを読まない。Volta で版を固定していて `mise.toml` が無い repo は、同じ版を書いた `mise.toml` を置く。commit しないなら `.git/info/exclude` に `mise.toml` を足して `mise trust` する。node 16 より古い版には Apple Silicon 向けのバイナリが無いので、`[settings]` に `arch = "x64"` を書いて Rosetta で動かす。

## mise の trust について

mise は `mise.toml` を**絶対パス単位**で信頼登録する(記録先は `~/.local/state/mise/trusted-configs`)。信頼されていない設定は読み込まれず、ディレクトリに入るたびにエラーが出る。

herdr のワークツリー(`~/.herdr/worktrees/<repo>/worktree-green-cloud-ed8b` のようにランダムな名前で毎回生成される)は、元のクローンを trust 済みでも別パスなので常に未信頼になる。`mise.toml` を持つ repo ではワークツリーに入るたびにエラーが出るため、その場で信頼させる:

```sh
mt        # = mise trust (modules/common.nix の home.shellAliases)
```

関連コマンド:

```sh
mise trust --show      # カレントから親までの信頼状態を表示
mise trust --untrust   # 信頼を取り消す(次回からまた確認される)
mise trust --ignore    # この設定を今後無視する(エラーも出さない)
```

### なぜ `MISE_TRUSTED_CONFIG_PATHS` でツリーごと信頼させないのか

`~/.herdr/worktrees` 配下をまとめて信頼させれば `mt` は不要になるが、**意図的に採用していない**。

`mise trust` は「その設定を dangerous features 有効で parse する」ことを意味し、`mise trust --help` は対象として環境変数・テンプレート・`path:` プラグインバージョンを挙げている。実際、信頼された `mise.toml` に

```toml
[env]
_.source = "./evil.sh"
```

があると、zsh 統合の chpwd フック経由で `cd` するだけで `evil.sh` が実行される(PoC で確認済み)。

ワークツリーは他者が書いたブランチから作ることもあり、さらに herdr はコーディングエージェントを動かすためのツールなので、ワークツリー内のエージェントが `mise.toml` を書けばエージェントの許可プロンプトを迂回して対話シェル側でコード実行できることになる。ワークツリー 1 つあたり `mt` 1 回の手間を払って per-config trust を維持する。

経緯は PR #38 を参照。

## Volta から mise へ移した手順

別のマシンで同じ移行をするときの手順。**順番を守らないと Node が一時的に消える。**

1. 現在の Volta 管理ツールを控える。

   ```sh
   volta list all
   ```

2. mise で Node を入れる(バージョンは volta list の default に合わせる)。

   ```sh
   mise use -g node@26.8.2
   ```

3. グローバル CLI を mise 側で入れ直す。版は volta list に合わせる。

   ```sh
   mise use -g npm:pnpm@9.12.2 npm:@openai/codex npm:@playwright/cli ...
   ```

4. Volta で版を固定していた repo に `mise.toml` を置く(上記)。

5. `modules/zsh/zshrc.sh` の Volta ブロックを削除して `home-manager switch`。

6. 新しい shell で `which node` / `which pnpm` が mise を指すことを確認する。

7. 動作確認後に `~/.volta` を削除する。

## 注意

- 会社 PC など別マシンでは mise の導入状況が違う可能性がある。
- Bun(`~/.bun`)・cargo(`~/.cargo`)は存在チェック付きで PATH に入る。
