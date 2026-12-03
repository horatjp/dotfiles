#!/usr/bin/env bash

set -e

# sudo
# 途中で何度もパスワードを聞かれないよう、実行中だけパスワードなしの sudo を許す。
# 終わったら(途中で失敗しても)消す。常に残すと、エージェントからも確認なしで root に届くため
SUDOERS_FILE="/etc/sudoers.d/$(whoami)"
echo "$(whoami) ALL=(root) NOPASSWD:ALL" | sudo tee "$SUDOERS_FILE" > /dev/null
trap 'sudo rm -f "$SUDOERS_FILE"' EXIT

# not macOS
if [ "$(uname)" != 'Darwin' ]; then
  # apt
  echo "# apt"
  sudo apt-get update
  sudo apt install -y build-essential curl dnsutils file fonts-noto-cjk git jq locales nfs-client rsync tree wget whois zip zsh

  ## apt GUI
  sudo apt-get install -y libgtk-3-0t64 libgtk-3-common libnotify-dev libnss3 libxss1 libasound2t64 libxtst6 libgbm-dev wl-clipboard xauth xvfb feh

  ## apt Chromium
  sudo apt-get install -y chromium

  ## apt Python build
  sudo apt-get install -y libffi-dev libssl-dev libbz2-dev libsqlite3-dev libreadline-dev libncurses-dev liblzma-dev tk-dev zlib1g-dev

  # locale
  echo "# locale"
  sudo sed -i -E 's/# (ja_JP.UTF-8)/\1/' /etc/locale.gen
  sudo locale-gen
  sudo update-locale LANG=ja_JP.UTF-8
fi

# macOS
if [ "$(uname)" == 'Darwin' ]; then
  if [ -n "$(which xhost)" ]; then
    # Allow X11 connections
    xhost + localhost
  fi
fi

# WSL
if [ -n "$(which explorer.exe)" ]; then

  echo "# WSL setting"
  if [ ! -d ~/dotfiles ]; then
    ln -sf /mnt/c/Users/$(/mnt/c/Windows/System32/cmd.exe /c "<nul set /p=%UserName%" 2>/dev/null)/dotfiles ~/dotfiles
  fi

  if [ ! -d ~/.ssh ]; then
    ln -sf /mnt/c/Users/$(/mnt/c/Windows/System32/cmd.exe /c "<nul set /p=%UserName%" 2>/dev/null)/.ssh ~/.ssh
  fi

  # 既存の wsl.conf(systemd や既定ユーザーの設定)を消さないよう、[automount] が無いときだけ追記する
  if ! grep -qs '^\[automount\]' /etc/wsl.conf; then
    echo -e "[automount]\noptions = \"metadata,umask=22,fmask=11\"" | sudo tee -a /etc/wsl.conf
  fi

  # DNS
  echo "nameserver 8.8.8.8" | sudo tee /etc/resolv.conf > /dev/null
  echo "nameserver 8.8.4.4" | sudo tee -a /etc/resolv.conf > /dev/null
fi

# Homebrew
if [ ! -n "$(which brew)" ]; then

  echo "# Homebrew"
  export NONINTERACTIVE=1
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  mkdir -p ~/.config/zsh
  if [ "$(uname)" == 'Darwin' ]; then
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.config/zsh/.zprofile
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ "$(uname)" == 'Linux' ]; then
    echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.config/zsh/.zprofile
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  fi
fi

ln -sf ~/dotfiles/homebrew/Brewfile ~/Brewfile
brew bundle install --file=~/Brewfile --verbose

# git
mkdir -p ~/.config/git
ln -sf ~/dotfiles/git/config ~/.config/git/config
ln -sf ~/dotfiles/git/ignore ~/.config/git/ignore

# Create config.local if it doesn't exist
if [ ! -f ~/.config/git/config.local ]; then
  cat >~/.config/git/config.local <<EOF
[user]
    name = YOUR_NAME
    email = YOUR_EMAIL
EOF
  echo "Created ~/.config/git/config.local - Please edit it to set your name and email"
fi

# vim
mkdir -p ~/.config/vim
ln -sf ~/dotfiles/vim/vimrc ~/.config/vim/vimrc

# ディレクトリへのリンクは -n を付ける(無いと、再実行時に既存リンクの先=リポジトリ内へリンクを作ってしまう)
# Neovim
mkdir -p ~/.config
# 以前の install.sh は ~/.config/nvim を実ディレクトリで作っていた。そのままだとリンクが中に作られるので退避する
[ -d ~/.config/nvim ] && [ ! -L ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.bak.$(date +%Y%m%d%H%M%S)
ln -sfn ~/dotfiles/nvim ~/.config/nvim

# scripts
ln -sfn ~/dotfiles/scripts ~/scripts
chmod +x ~/dotfiles/scripts/*

# zsh
mkdir -p ~/.config/zsh
ln -sf ~/dotfiles/zsh/.zshenv ~/.zshenv
# ~/.env(git 管理外)から API キーを読み込む。実体はマシンごとに自分で用意する
#  - Mac: 1Password Environments を ~/.env にマウントする(名前付きパイプ。平文はディスクに残らない)
#  - WSL 等: op:// 参照を書いた通常ファイルを置く(.zshrc が op inject で展開してキャッシュする)
# パイプを -f で判定すると「無い」扱いになるため、種類を問わず存在で判定する
if [ ! -e ~/.env ]; then
  echo "~/.env がありません。1Password Environments をマウントするか、op:// 参照を書いたファイルを作成してください"
fi
ln -sf ~/dotfiles/zsh/.zshrc ~/.config/zsh/.zshrc
ln -sf ~/dotfiles/zsh/.zshrc.alias ~/.config/zsh/.zshrc.alias
ln -sf ~/dotfiles/zsh/.zshrc.history ~/.config/zsh/.zshrc.history

# WSL
ln -sf ~/dotfiles/zsh/.zshrc.wsl ~/.config/zsh/.zshrc.wsl

# Znap
ln -sf ~/dotfiles/zsh/.zshrc.znap ~/.config/zsh/.zshrc.znap
ln -sf ~/dotfiles/zsh/.zshrc.fzf ~/.config/zsh/.zshrc.fzf

# starship
ln -sf ~/dotfiles/starship/starship.toml ~/.config/starship.toml

# tmux
mkdir -p ~/.config/tmux
ln -sf ~/dotfiles/tmux/tmux.conf ~/.config/tmux/tmux.conf

# herdr
# 設定ディレクトリにはログ・ソケットも作られるため config.toml のみリンクする
mkdir -p ~/.config/herdr
ln -sf ~/dotfiles/herdr/config.toml ~/.config/herdr/config.toml
# 通知音(config.toml から相対参照)。リンク元基準で解決されても見つかるよう置く
ln -sfn ~/dotfiles/herdr/sounds ~/.config/herdr/sounds
command -v herdr >/dev/null && herdr plugin install smarzban/herdr-file-viewer --yes
# herdr-agent-usage の設定(プラグイン本体は go が使えるようになる末尾で入れる)。
# 実ファイルがあればアカウント別の設定などを失わないよう退避してからリンクする
usagebar_conf=~/.config/herdr/plugins/config/usagebar/config.toml
mkdir -p "$(dirname "$usagebar_conf")"
[ -f "$usagebar_conf" ] && [ ! -L "$usagebar_conf" ] && mv "$usagebar_conf" "$usagebar_conf.bak.$(date +%Y%m%d%H%M%S)"
ln -sf ~/dotfiles/herdr/plugins/usagebar.toml "$usagebar_conf"

# herdr-app(Herdr のデスクトップアプリ。試用中)。入っているマシンだけ設定をリンクする。
# ~/.config/herdr-app には Herdr が書く状態のファイル(view.json・shared.json・data/ など)や生成物(AGENTS.md・*.d.ts)もあるため、
# 自分で変えた settings.json と自作のレイアウト(layouts/mine.json。main の写しに terminal_opacity などを足したもの)をリンクする。
# TUI の herdr と同じ通知音を使うため、sounds も ~/dotfiles/herdr/sounds へリンクする。
# Herdr は settings.json をリンク先へそのまま書き込む(2026-11-03 に拡大・縮小で確かめた。リンクは外れない)。
# CLI(herdr-app)が PATH に無くても、アプリ本体か設定フォルダがあれば入っているとみなす
if command -v herdr-app >/dev/null || [ -d ~/Applications/Herdr.app ] || [ -d /Applications/Herdr.app ] || [ -d ~/.config/herdr-app ]; then
  # 作成や退避・リンクが失敗しても、set -e でインストール全体を止めずに警告する
  if mkdir -p ~/.config/herdr-app/layouts; then
    for f in settings.json layouts/mine.json; do
      dst=~/.config/herdr-app/$f
      # 通常ファイルでもリンクでもないもの(フォルダなど)は、中にリンクを作らないよう触らずに飛ばす
      if [ -e "$dst" ] && [ ! -f "$dst" ] && [ ! -L "$dst" ]; then
        echo "warning: $dst is not a file; skipped" >&2
        continue
      fi
      # 実ファイルだけ退避する
      if [ -f "$dst" ] && [ ! -L "$dst" ]; then
        if ! backup_stamp=$(date +%Y%m%d%H%M%S); then
          echo "warning: could not name backup for $dst; skipped" >&2
          continue
        fi
        backup="$dst.bak.$backup_stamp.$$"
        # 退避先がフォルダやリンクだと mv が中へ移すことがあるため、存在すれば触らずに飛ばす
        if [ -e "$backup" ] || [ -L "$backup" ]; then
          echo "warning: backup already exists: $backup; skipped" >&2
          continue
        fi
        # -n の競合回避による成功扱いもあるので、終了状態と元ファイルが残っていないことの両方を見る
        if ! mv -n "$dst" "$backup"; then
          echo "warning: could not back up $dst; skipped" >&2
          continue
        fi
        if [ -e "$dst" ] || [ -L "$dst" ]; then
          echo "warning: could not back up $dst; skipped" >&2
          continue
        fi
      fi
      # -n: すでにあるリンクがフォルダを指していても、その中でなくリンク自体を置き換える
      if ! ln -sfn ~/dotfiles/herdr-app/$f "$dst"; then
        echo "warning: could not link $dst; skipped" >&2
      fi
    done
    # sounds はフォルダへのリンクなので、既存の実ファイルや実フォルダを退避せず保護する
    dst=~/.config/herdr-app/sounds
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
      echo "warning: $dst is not a symlink; skipped" >&2
    elif ! ln -sfn ~/dotfiles/herdr/sounds "$dst"; then
      echo "warning: could not link $dst; skipped" >&2
    fi
    # 自作の mod もフォルダごとリンクする(いずれも mine.json が使う)。pane-named: 端末の名前・ラベル role を出すペインの見出し。
    # agents-named: 同じ役名を出す左の Agents 一覧(同梱の agents の写し)。
    # spaces-compact: 左の Spaces 一覧(同梱の spaces の写し)。余白と行の高さだけ詰める。
    # tabs-graph: 上のタブバー(同梱の tabs の写し)。git-graph mod があれば Graph ボタンを出す。git-graph 自体は管理外
    # 同梱の mod は Herdr が置き直すので管理しない。sounds と同じく、実フォルダがあれば触らずに飛ばす
    if mkdir -p ~/.config/herdr-app/mods; then
      for m in pane-named agents-named tabs-graph spaces-compact; do
        dst=~/.config/herdr-app/mods/$m
        if [ -e "$dst" ] && [ ! -L "$dst" ]; then
          echo "warning: $dst is not a symlink; skipped" >&2
        elif ! ln -sfn ~/dotfiles/herdr-app/mods/$m "$dst"; then
          echo "warning: could not link $dst; skipped" >&2
        fi
      done
    else
      echo "warning: could not create ~/.config/herdr-app/mods; skipped" >&2
    fi
  else
    echo "warning: could not create ~/.config/herdr-app/layouts; skipped" >&2
  fi
fi

# druk
mkdir -p ~/.config/druk
ln -sf ~/dotfiles/druk/config.json ~/.config/druk/config.json

# mise
mkdir -p ~/.config/mise
ln -sf ~/dotfiles/mise/mise.toml ~/.config/mise/config.toml
mise install
# 以降の npm / npx は mise が入れた node を使う(非対話の bash では mise が有効になっていない)
eval "$(mise activate bash --shims)"

# EditorConfig
ln -sf ~/dotfiles/editorconfig/.editorconfig ~/.editorconfig


# Claude
mkdir -p ~/.claude
ln -sf ~/dotfiles/claude/AGENTS.md ~/.claude/CLAUDE.md
# settings.json はツール(herdr 連携や /config)が書き込む実ファイルとして各マシンに持ち、
# 共有ベース(settings.base.json)を jq でマージして反映する。
# スカラーはベース優先、配列は和集合(ローカル分を先に保ち重複は落とす)、ローカルだけのキーは残す。
# マシン固有の絶対パスを含むフック等はベースに入れず、ローカル側に書く。
# ベースの permissions.defaultMode = auto で、ただの `claude` 起動も auto モードになる。いつもの確認の代わりに判定役のモデルが
# 実行前に操作を見て、元に戻せない・壊す・環境の外へ向く・読んだ内容に動かされた操作を止める。deny と明示の ask は先に効く。
# skipDangerousModePermissionPrompt は bypass に切り替えたときの初回の同意で、--dangerously-skip-permissions を使うときのために残す。
# advisorModel = fable は、契約によっては Fable の助言の分が usage credits から引かれ、同意が要る場合は /model fable で同意しないと効かない。
# マージはキーを足すだけなので、ベースから消しても各マシンの ~/.claude/settings.json の値は残る。解除は各マシンでも消す。
[ -L ~/.claude/settings.json ] && rm ~/.claude/settings.json  # 旧 symlink 方式からの移行
[ -f ~/.claude/settings.json ] || echo '{}' > ~/.claude/settings.json
jq -s '
  def merge($a; $b):
    if ($a | type) == "object" and ($b | type) == "object" then
      reduce (($a | keys) + ($b | keys) | unique | .[]) as $k ({}; .[$k] = merge($a[$k]; $b[$k]))
    elif ($a | type) == "array" and ($b | type) == "array" then $a + ($b - $a)
    elif $b == null then $a
    else $b end;
  merge(.[0]; .[1])
' ~/.claude/settings.json ~/dotfiles/claude/settings.base.json > ~/.claude/settings.json.tmp
mv ~/.claude/settings.json.tmp ~/.claude/settings.json
ln -sfn ~/dotfiles/claude/agents ~/.claude/agents
# hooks のスクリプト(settings.json の hooks から呼ばれる)。~/.claude はバックアップ対象外なので実体は dotfiles に置く。
# 既存の実ディレクトリがあると ln が中にリンクを作るため退避する
[ -d ~/.claude/hooks ] && [ ! -L ~/.claude/hooks ] && mv ~/.claude/hooks ~/.claude/hooks.bak.$(date +%Y%m%d%H%M%S)
ln -sfn ~/dotfiles/claude/hooks ~/.claude/hooks
# 実ディレクトリがあると ln が中にリンクを作るため、既存スキルを退避する
[ -d ~/.claude/skills ] && [ ! -L ~/.claude/skills ] && mv ~/.claude/skills ~/.claude/skills.bak.$(date +%Y%m%d%H%M%S)
ln -sfn ~/dotfiles/agents/skills ~/.claude/skills
# ~/.claude.json はログイン情報やプロジェクトごとの状態も持つ実ファイルなので、mcpServers だけを差し替える
[ -s ~/.claude.json ] || echo '{}' > ~/.claude.json
jq -s '.[0] * {mcpServers: ((.[0].mcpServers // {}) + .[1].mcpServers)}' ~/.claude.json ~/dotfiles/claude/mcp.json > ~/.claude.json.tmp
mv ~/.claude.json.tmp ~/.claude.json
curl -fsSL https://claude.ai/install.sh | bash

# Codex
mkdir -p ~/.codex
ln -sf ~/dotfiles/codex/AGENTS.md ~/.codex/AGENTS.md
# 実ディレクトリがあると ln が中にリンクを作るため、既存スキルを退避する
[ -d ~/.codex/skills ] && [ ! -L ~/.codex/skills ] && mv ~/.codex/skills ~/.codex/skills.bak.$(date +%Y%m%d%H%M%S)
ln -sfn ~/dotfiles/agents/skills ~/.codex/skills
# config.toml は Codex が projects.* / hooks.state 等を書き込むユーザー層(~/.codex/config.toml)には置かず、
# 共有分を system 層(/etc/codex/config.toml、ユーザー層より低優先でキー単位に深くマージされる)へリンクする。
# 配列キー(writable_roots 等)は層をまたいで置換されるため、共有側とローカル側の両方に書かない。
sudo mkdir -p /etc/codex
sudo ln -sfn ~/dotfiles/codex/config.toml /etc/codex/config.toml
if [ -L ~/.codex/config.toml ]; then  # 旧 symlink 方式からの移行: Codex の書き込みがリポジトリへ混ざらないよう実ファイル化
  target="$(readlink -f ~/.codex/config.toml)"
  rm ~/.codex/config.toml && cp "$target" ~/.codex/config.toml
fi
npm install -g @openai/codex

# Pi (earendil-works/pi)
# 共有スキルは ~/.claude/skills 経由で読む。
# settings.json は Pi も書き込むため dotfiles では管理せず、skills の1項目だけを冪等に追加する。
npm install -g @earendil-works/pi-coding-agent
mkdir -p ~/.pi/agent
[ -f ~/.pi/agent/settings.json ] || echo '{}' > ~/.pi/agent/settings.json
jq '.skills = ((.skills // []) | if index(["~/.claude/skills"]) then . else . + ["~/.claude/skills"] end)' ~/.pi/agent/settings.json > ~/.pi/agent/settings.json.tmp
mv ~/.pi/agent/settings.json.tmp ~/.pi/agent/settings.json
# 拡張(確認ダイアログ・保護パス)はディレクトリごとリンクする。実ディレクトリがあると ln が中にリンクを作るので退避する
[ -d ~/.pi/agent/extensions ] && [ ! -L ~/.pi/agent/extensions ] && mv ~/.pi/agent/extensions ~/.pi/agent/extensions.bak.$(date +%Y%m%d%H%M%S)
ln -sfn ~/dotfiles/pi/extensions ~/.pi/agent/extensions
# Pi は OpenCode Go(キーは $OPENCODE_GO_API_KEY)と OpenRouter だけで使う。Pi にはプロバイダーを止める設定がなく、環境変数にキーがあるプロバイダーは
# すべて使える扱いになる。models.json で ~/.env にキーがある他のプロバイダー(と従量課金の OpenCode Zen)のキーを、定義しない変数 $PI_DISABLED_KEY に向けて外す
# (シェルの ANTHROPIC_API_KEY などは他のツール用にそのまま残る)。
# また OpenRouter の振り分けモデル(auto など)は文脈の上限が 2M と大きく、自動圧縮がほぼ掛からない。
# 長い会話で OpenRouter の利用中の残高の枠(in_flight_budget_exhausted、402)を超えるため、上限を 128K に下げて早めに圧縮させる。
# models.json は Pi が書き込まないのでリンクする
ln -sf ~/dotfiles/pi/models.json ~/.pi/agent/models.json
# Pi パッケージ(版を固定。入れた記録は settings.json の packages に残る)
#   pi-web-access: Web 検索・取得 / rpiv-ask-user-question: 選択式の質問
#   cc-safety-net: 危険なコマンドと秘密ファイルの読み取りを止める / context-mode: ツール出力を会話に入れず索引に逃がす
for pkg in pi-web-access@0.41.0 @juicesharp/rpiv-ask-user-question@2.13.8 cc-safety-net@2.6.12 context-mode@1.0.169; do
  pi install "npm:$pkg"
done
# Node のメジャー版を変えると、Pi に残った旧版向けの better-sqlite3 が開けなくなる。
(
  [ -d "$HOME/.pi/agent/npm" ] || exit 0
  cd "$HOME/.pi/agent/npm" || exit 0
  sqlite_probe='
    const load = require("node:module").createRequire(require.resolve("context-mode"));
    new (load("better-sqlite3"))(":memory:").close();
  '
  if ! node -e "$sqlite_probe" >/dev/null 2>&1; then
    printf 'Pi の better-sqlite3 を組み立て直します（Node %s）\n' "$(node -v)"
    if ! npm rebuild better-sqlite3 || ! node -e "$sqlite_probe" >/dev/null 2>&1; then
      printf '警告: Pi の better-sqlite3 を開けません。python3、make、C++ コンパイラを確認してください。\n' >&2
    fi
  fi
)
# context-mode は MCP サーバー本体を別に入れる。postinstall が ~/.claude/settings.json の enabledPlugins に
# 勝手に true を書くため、settings.base.json で false(明示的な opt-out は書き換えない)を先に入れておく
npm install -g context-mode@1.0.169
jq -e '.mcpServers["context-mode"]' ~/.pi/agent/mcp.json >/dev/null 2>&1 || pi mcp add context-mode -- context-mode

# OpenCode (anomalyco/opencode。v2 の npm パッケージは @opencode/cli、コマンドは opencode。旧 v1 は opencode-ai)
npm install -g @opencode/cli
# 共有スキル(~/.claude/skills)とグローバル指示(~/.claude/CLAUDE.md)は OpenCode が自動で読む。
# 設定は OpenCode Go だけを使うようにプロバイダーを絞る。Codex と同じく、利用者の設定より強い system 層へリンクする。
# 利用者の層(~/.config/opencode。OPENCODE_CONFIG_DIR・XDG_CONFIG_HOME で場所が変わる)に古い opencode.json が残っていても、
# プロジェクトの設定があっても policies を上書きされない。opencode mcp add --global などの書き込みは利用者の層(git 管理外)に入る
if [ "$(uname)" = Darwin ]; then oc_sys="/Library/Application Support/opencode"; else oc_sys=/etc/opencode; fi
oc_link="$oc_sys/opencode.jsonc"
sudo mkdir -p "$oc_sys"
# system 層は opencode.json と opencode.jsonc の両方を読むので、管理外の opencode.json があれば知らせる
[ ! -e "$oc_sys/opencode.json" ] || printf '警告: %s があり、OpenCode の制限を上書きするおそれがあります。中身を確かめてください\n' "$oc_sys/opencode.json" >&2
if [ -L "$oc_link" ] && [ "$(readlink "$oc_link")" != "$HOME/dotfiles/opencode/opencode.jsonc" ]; then
  # 別の管理元のリンクは置き換えない
  printf '警告: %s は別の場所(%s)を指すため、OpenCode の設定をリンクしませんでした\n' "$oc_link" "$(readlink "$oc_link")" >&2
elif [ -L "$oc_link" ] || [ ! -e "$oc_link" ]; then
  sudo ln -sfn ~/dotfiles/opencode/opencode.jsonc "$oc_link"
elif [ -f "$oc_link" ]; then
  sudo mv "$oc_link" "$oc_link.bak.$(date +%Y%m%d%H%M%S).$$"
  sudo ln -sfn ~/dotfiles/opencode/opencode.jsonc "$oc_link"
else
  # フォルダなどの上では ln が中にリンクを作ってしまうので触らない
  printf '警告: %s が通常のファイルでないため、OpenCode の設定をリンクしませんでした\n' "$oc_link" >&2
fi
# 裏で動くサーバーは起動時の設定と環境変数を持ち続けるため、動いているときだけ読み直させる。
# status は止まっていても終了コード 0 で stopped を出すので、出力が URL のときだけ再起動する
if oc_status="$(opencode service status 2>/dev/null)"; then
  case "$oc_status" in
    http://*|https://*) opencode service restart >/dev/null ;;
  esac
else
  printf '警告: OpenCode のサーバーの状態を読めません。動いていれば opencode service restart で読み直させてください\n' >&2
fi
# ステータス行のプラグイン(opencode/statusline)。cli.json は OpenCode の画面側も書き込むのでリンクせず、plugins に1項目だけ冪等に足す
mkdir -p ~/.config/opencode
[ -f ~/.config/opencode/cli.json ] || echo '{}' > ~/.config/opencode/cli.json
jq --arg p "$HOME/dotfiles/opencode/statusline" '.plugins = ((.plugins // []) | if index([$p]) then . else . + [$p] end)' ~/.config/opencode/cli.json > ~/.config/opencode/cli.json.tmp
mv ~/.config/opencode/cli.json.tmp ~/.config/opencode/cli.json

# Antigravity CLI (Google。コマンドは agy)
# 公式スクリプトは ~/.local/bin/agy に置き、既にあれば何もせず終わる(以後は agy 自身が裏で更新する)。
(agy_installer="$(curl -fsSL https://antigravity.google/cli/install.sh)" && bash <<< "$agy_installer")
# スキルは Antigravity のアプリと CLI が共通で読むグローバルの置き場(~/.gemini/config/skills)を共有スキルへリンクする
mkdir -p ~/.gemini/config
[ -d ~/.gemini/config/skills ] && [ ! -L ~/.gemini/config/skills ] && mv ~/.gemini/config/skills ~/.gemini/config/skills.bak.$(date +%Y%m%d%H%M%S)
ln -sfn ~/dotfiles/agents/skills ~/.gemini/config/skills
# agy も設定を書き込むため、実ファイルの statusLine だけを更新する。
(
  agy_settings=~/.gemini/antigravity-cli/settings.json
  mkdir -p "$(dirname "$agy_settings")"
  if [ -L "$agy_settings" ] || { [ -e "$agy_settings" ] && [ ! -f "$agy_settings" ]; }; then
    printf '通常のファイルではありません: %s\n' "$agy_settings" >&2
    exit 1
  fi
  agy_tmp="$(mktemp "${agy_settings}.XXXXXX")"
  trap 'rm -f "$agy_tmp"' EXIT
  # shellcheck disable=SC2016 # チルダの展開は statusLine を実行するシェルに任せる。
  agy_filter='
    if length == 1 and (.[0] | type == "object") then
      .[0] | .statusLine = (((.statusLine | objects) // {}) +
        {"type":"command","command":"sh ~/dotfiles/agy/statusline.sh"})
    else error("settings.json must contain one JSON object") end
  '
  if [ -f "$agy_settings" ]; then
    jq -se "$agy_filter" "$agy_settings" > "$agy_tmp"
    if cmp -s "$agy_settings" "$agy_tmp"; then
      exit 0
    fi
    agy_mode="$(stat -c '%a' "$agy_settings" 2>/dev/null || stat -f '%Lp' "$agy_settings")"
    chmod "$agy_mode" "$agy_tmp"
  else
    jq -se "$agy_filter" > "$agy_tmp" <<< '{}'
  fi
  mv -f "$agy_tmp" "$agy_settings"
)

# Cloudflare cf (Wrangler 後継の統合CLI。beta)
npm install -g cf

# Dev Container CLI
npm install -g @devcontainers/cli

# Third-party skills (gitでは追跡しない / .gitignore 参照)
# --all は「全スキルを全エージェント(約50個の ~/.<agent>/ を生成)へ配布」なので使わない。
# 相対リンクは ~/.claude/skills(symlink)経由だと壊れるため --copy で実体を置く。
# Claude Code と Codex の skills は同じ agents/skills を指すため、Claude Code 向けのコピーだけを置く。
# Pi も ~/.claude/skills 経由でこの共有先を読む。
npx -y skills add cloudflare/skills -g -a claude-code -s '*' --copy -y
npx -y skills add herdrdev/herdr --skill herdr -g -a claude-code --copy -y
# Runpod 公式スキル(Claude Code はプラグイン経由で持つため Codex / Pi 用に ~/.agents/skills へ)
npx -y skills add runpod/runpod-plugins-official -g -a codex -s '*' --copy -y

# ax (Web取得CLI + スキル)
curl -fsSL https://ax.yusuke.run/install | sh
npx -y skills add yusukebe/ax -g -a claude-code --copy -y

# Context7 (ctx7 CLI + find-docs スキル + ~/.claude/rules/context7.md を生成 / 対話プロンプトあり)
npx -y ctx7 setup

# Change default shell
# 以前はここで exec zsh していたが、それより後ろが実行されなくなるため最後に置き、再ログインは案内だけにする
[ "$(basename "$SHELL")" = zsh ] || sudo chsh -s "$(which zsh)" "$USER"

# herdr のエージェント連携(状態の報告。herdr-agent-usage がペインとセッションを結び付けるのにも使う)。
# claude・pi は dotfiles へのリンク先(claude/hooks・pi/extensions)に書くので、それらのリンクを張った後に置く。
# 中身が同じなら差分は出ない。設定ファイル(~/.claude/settings.json・~/.codex/hooks.json)はマシンごとのものに書く
if command -v herdr >/dev/null; then
  for agent in claude codex pi; do
    herdr integration install "$agent"
  done
fi

# herdr-agent-usage(サイドバーに文脈・利用上限の残りを出す。config.toml の [ui.sidebar.agents] が前提)
# 第三者のコードが herdr の起動・ペインの切り替えのたびに動くため、中身を確かめたコミット(v0.5.23)に固定し、
# 自分で clone・ビルドしてから herdr plugin link で登録する。herdr plugin install はビルドに失敗すると
# 確かめていないビルド済みバイナリを落として使うので使わない(link 時のビルドフックは bin/usagebar があれば何もしない)。
# link は herdr サーバーが動いていなくても登録できる。失敗したら set -e でここで止める(go は mise の shims を有効にした後にある)。
# 置き場所はコミットごとに分け、一時ディレクトリで clone・ビルドを終えてから移す。登録中の版を途中で書き換えず、
# 失敗しても今の登録はそのまま残る。上げるときは差分を読んでから usagebar_ref を書き換える(herdr plugin update では上げない)
usagebar_ref=511622e976a6c666a429809dd0db7a7b8e6e59d5
usagebar_src=~/.local/share/herdr-agent-usage/$usagebar_ref
if command -v herdr >/dev/null && command -v go >/dev/null; then
  if [ ! -d "$usagebar_src" ]; then
    mkdir -p "$(dirname "$usagebar_src")"
    usagebar_tmp=$(mktemp -d "$usagebar_src.tmp.XXXXXX")
    git clone -q https://github.com/senna-lang/herdr-agent-usage.git "$usagebar_tmp"
    git -C "$usagebar_tmp" checkout -q --detach "$usagebar_ref"
    mv "$usagebar_tmp" "$usagebar_src"
  fi
  # 既にあった場合も含め、固定したコミットのまま手が入っていないことを確かめる。
  # git が失敗したら代入で set -e が止める(条件式の中の $(...) だと失敗が「変更なし」に見える)
  usagebar_head=$(git -C "$usagebar_src" rev-parse HEAD)
  usagebar_status=$(git -C "$usagebar_src" status --porcelain --untracked-files=all)
  if [ "$usagebar_head" != "$usagebar_ref" ] || [ -n "$usagebar_status" ]; then
    echo "$usagebar_src が固定したコミットと違うか手が入っているため herdr-agent-usage を登録しません" >&2
    exit 1
  fi
  # バイナリは git の管理外で、確かめたソースから作られたとは限らないため、毎回ビルドし直して置き換える
  (cd "$usagebar_src" && go build -o bin/usagebar.new ./cmd/usagebar && mv bin/usagebar.new bin/usagebar)
  herdr plugin link "$usagebar_src" --enabled >/dev/null
else
  echo "herdr か go が無いため herdr-agent-usage を入れませんでした"
fi

echo "完了しました。新しいターミナルを開くか、exec zsh -l で再ログインしてください"
# .zshrc の環境変数(USAGEBAR_DISABLE_BROWSER_COOKIES など)は、動いている herdr サーバーには再起動するまで届かない
if command -v herdr >/dev/null; then
  echo "herdr サーバーが動いていたら、新しいシェルから herdr server stop して起動し直してください(.zshrc の環境変数を届けるため)"
fi
