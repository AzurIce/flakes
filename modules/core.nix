inputs@{ pkgs, ... }:

{
  nixpkgs.overlays = [
    inputs.claude-code.overlays.default
    inputs.codex-cli.overlays.default

    # nixpkgs 的 xcb-imdkit 1.0.9 尚不含 fcitx/xcb-imdkit#18 的 XIM sync 修复。
    # 在打包版本包含该修复、并验证 Wine 下输入正常前，保留两个补丁。
    (final: prev: {
      xcb-imdkit = prev.xcb-imdkit.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ../patches/xcb-imdkit-xim-sync-freeze-fix.patch
        ];
      });
    })

    # fcitx/fcitx5#1641：仅修复销毁 IC 的竞态仍会随机吞键，禁用同步作为兜底。
    (final: prev: {
      fcitx5 = prev.fcitx5.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ../patches/fcitx5-disable-xim-sync.patch
        ];
      });
    })
  ];

  nix.settings = {
    extra-substituters = [
      "https://mirrors.zju.edu.cn/nix-channels/store"
      "https://nix-community.cachix.org"
      "https://noctalia.cachix.org"
    ];

    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  environment.systemPackages = [ pkgs.nh ];
}
