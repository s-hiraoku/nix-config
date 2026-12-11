{ config, ... }:

{
  # Rex: ターミナルマルチプレクサ。本体はアプリとして入れ、ここでは設定だけを管理する。
  #
  # 設定ファイルは ~/.config/rex/init.lua。実体はこの repo の modules/rex/init.lua で、
  # herdr.nix と同じく mkOutOfStoreSymlink で作業コピーへのリンクだけを宣言する。
  # - その場で編集して Rex の Reload Config (ctrl+a → r) で即反映できる(nix store は読み取り専用のため)
  # - 新マシンは ghq get s-hiraoku/nix-config + home-manager switch で再現
  xdg.configFile."rex/init.lua".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/ghq/github.com/s-hiraoku/nix-config/modules/rex/init.lua";
}
