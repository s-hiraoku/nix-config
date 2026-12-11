-- Rex config migrated from Herdr and Ghostty.

-- Herdr のプレフィックス ctrl+a を 2 回押すと、ctrl+a そのものをプログラムに送る。
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

------------------------------------------------------------------------
-- Herdr (~/.config/herdr/config.toml)
------------------------------------------------------------------------
rex.bind("ctrl+a>,", "client.settings")
rex.bind("ctrl+a>r", "client.config.reload")
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+a>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+a>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+a>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+a>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+a>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+a>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+a>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+a>9", "client.tab.goto", { index = 9 })

-- キーから呼ぶアクションは Rex サーバーの最小 PATH (/usr/bin:/bin...) で動き、nix の PATH は
-- .zshrc でしか設定されないので、ghq・git が入っている場所を PATH の先頭に足してから実行する。
local function sh(...)
  return rex.exec{ "/bin/sh", "-c",
    'PATH="$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin:/opt/homebrew/bin:$PATH"; exec "$@"',
    "sh", ... }
end
local REX_CLI = os.getenv("HOME")
  .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"

-- Herdr の open-dir/worktree.sh (prefix+shift+w) の代わり。
-- ghq の repo を選び、ブランチ名を決めて git worktree を作り、そのディレクトリで新しいタブを開く。
rex.action{
  name  = "worktree_new",
  title = "New Worktree Tab…",
  run   = function(ctx, args)
    local list = sh("ghq", "list", "--full-path")
    if not list or not list.ok then
      error("ghq list に失敗しました: " .. (list and list.stderr or "ghq を実行できません"))
    end
    -- 選択画面は幅を変えられないので、フルパスではなく owner/repo を見出しにし、ホストは補足に回す
    local root = sh("ghq", "root").stdout:gsub("%s+$", "") .. "/"
    local repos = {}
    for path in list.stdout:gmatch("[^\n]+") do
      local rel = path:sub(1, #root) == root and path:sub(#root + 1) or path
      local host, rest = rel:match("^([^/]+)/(.+)$")
      repos[#repos + 1] = { id = path, title = rest or rel, subtitle = host }
    end
    if #repos == 0 then error("ghq のリポジトリが見つかりません") end

    local picked = rex.ui.pick{ title = "worktree を作る repo", placeholder = "owner/repo で検索", items = repos }
    local repo = type(picked) == "table" and picked.id or picked
    if not repo or repo == "" then return end

    local branch = rex.ui.input{
      title = "ブランチ名",
      value = "worktree/" .. os.date("%m%d-%H%M%S"),
    }
    if not branch or branch == "" then return end

    local leaf = branch:gsub("/", "-")
    local dir = os.getenv("HOME") .. "/.rex/worktrees/" .. repo:match("([^/]+)$") .. "/" .. leaf
    local add = sh("git", "-C", repo, "worktree", "add", "-b", branch, dir)
    if not add or not add.ok then
      error("git worktree add に失敗しました: " .. (add and add.stderr or "git を実行できません"))
    end

    rex.exec{ REX_CLI, "window", "new", leaf, "-s", ctx.session_id, "-c", dir }
  end,
}
rex.bind("ctrl+a>shift+w", "worktree_new")

rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("ctrl+a>shift+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

------------------------------------------------------------------------
-- Ghostty (~/.config/ghostty/config)
------------------------------------------------------------------------
rex.bind("alt+h", "pane.focus", { direction = "left" })
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("alt+l", "pane.focus", { direction = "right" })
rex.bind("alt+left", "pane.focus", { direction = "left" })
rex.bind("alt+down", "pane.focus", { direction = "down" })
rex.bind("alt+up", "pane.focus", { direction = "up" })
rex.bind("alt+right", "pane.focus", { direction = "right" })
rex.bind("alt+n", "pane.split", { direction = "auto" })
rex.bind("alt+f", "pane.zoom")
rex.bind("alt+=", "pane.balance")
rex.bind("alt+1", "client.tab.goto", { index = 1 })
rex.bind("alt+2", "client.tab.goto", { index = 2 })
rex.bind("alt+3", "client.tab.goto", { index = 3 })
rex.bind("alt+4", "client.tab.goto", { index = 4 })
rex.bind("alt+5", "client.tab.goto", { index = 5 })
rex.bind("alt+6", "client.tab.goto", { index = 6 })
rex.bind("alt+7", "client.tab.goto", { index = 7 })
rex.bind("alt+8", "client.tab.goto", { index = 8 })
rex.bind("alt+9", "client.tab.goto", { index = 9 })
rex.bind("ctrl+p>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+p>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+p>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+p>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+p>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+p>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+p>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+p>right", "pane.focus", { direction = "right" })
rex.bind("ctrl+p>n", "pane.split", { direction = "auto" })
rex.bind("ctrl+p>d", "pane.split", { direction = "down" })
rex.bind("ctrl+p>r", "pane.split", { direction = "right" })
rex.bind("ctrl+p>x", "pane.close")
rex.bind("ctrl+p>f", "pane.zoom")
rex.bind("ctrl+p>e", "pane.balance")
rex.bind("ctrl+t>h", "client.tab.previous")
rex.bind("ctrl+t>k", "client.tab.previous")
rex.bind("ctrl+t>left", "client.tab.previous")
rex.bind("ctrl+t>up", "client.tab.previous")
rex.bind("ctrl+t>l", "client.tab.next")
rex.bind("ctrl+t>j", "client.tab.next")
rex.bind("ctrl+t>right", "client.tab.next")
rex.bind("ctrl+t>down", "client.tab.next")
rex.bind("ctrl+t>n", "client.tab.new")
rex.bind("ctrl+t>x", "client.tab.close")
rex.bind("ctrl+t>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+t>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+t>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+t>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+t>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+t>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+t>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+t>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+t>9", "client.tab.goto", { index = 9 })
rex.bind("ctrl+t>shift+h", "client.tab.move", { direction = "backward" })
rex.bind("ctrl+t>shift+l", "client.tab.move", { direction = "forward" })
rex.bind("ctrl+t>shift+left", "client.tab.move", { direction = "backward" })
rex.bind("ctrl+t>shift+right", "client.tab.move", { direction = "forward" })
rex.bind("ctrl+n>e", "pane.balance")
