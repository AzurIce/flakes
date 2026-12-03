# OpenChamber：server CLI 与 Electron 桌面版，构建及依赖使用上游 flake。
# Electron 单独取本 flake 的 nixpkgs，保证其 glibc 能加载系统 Mesa 驱动；
# 大版本遵循上游 package.json，确保 API 和 node-pty ABI 匹配。
{
  inputs,
  system ? "x86_64-linux",
}:

let
  upstream = inputs.openchamber;
  pkgs = inputs.nixpkgs.legacyPackages.${system};
  electronSpec =
    (builtins.fromJSON (builtins.readFile "${upstream}/packages/electron/package.json"))
    .devDependencies.electron;
  electronMajor = pkgs.lib.versions.major (pkgs.lib.removePrefix "^" electronSpec);

  inherit (upstream.packages.${system}) openchamber;
  opencodeCli = upstream.packages.${system}.opencode-cli;
in
{
  inherit openchamber;
  # Linux launcher 只把配套 OpenCode 放进 PATH；登录 shell 可以改变其查找顺序。
  # 显式指定配套的 CLI；OpenChamber 设置里的手动路径仍优先。
  openchamber-desktop =
    (upstream.packages.${system}.openchamber-desktop.override {
      electron = pkgs."electron_${electronMajor}";
    }).overrideAttrs
      (old: {
        # 该包 dontFixup = true，postFixup 不跑，只能接着 installPhase 再包一层。
        installPhase = (old.installPhase or "") + ''
          wrapProgram "$out/bin/openchamber-desktop" \
            --set OPENCODE_BINARY "${opencodeCli}/bin/opencode"
        '';
      });
}
