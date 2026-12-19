inputs@{ user, pkgs, ... }:

let
  # # llama.cpp CUDA 后端构建（只编 sm_89，见 configuration.nix 的 cudaCapabilities）
  # llama-cpp-cuda = pkgs.llama-cpp.override { cudaSupport = true; };
  # hf CLI：python env 直接放进 home.packages 会触发新版 module system 的
  # package 类型检查误报（types.nix listOf v2 求值路径），symlinkJoin 包装后正常
  hf-cli = pkgs.symlinkJoin {
    name = "hf-cli";
    paths = [ (pkgs.python3.withPackages (ps: [ ps."huggingface-hub" ])) ];
  };
  # QQ 在 Hyprland + fcitx5 下需要显式补齐输入法环境；Wayland 剪贴板由
  # linuxqq-wayland-fix 在运行时注入修复，不改变 QQ 的 Wayland 后端。
  qq-imefix = pkgs.symlinkJoin {
    name = "qq-imefix";
    paths = [ pkgs.qq ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm $out/bin/qq
      makeWrapper ${pkgs.qq}/bin/qq $out/bin/qq \
        --set GTK_IM_MODULE fcitx \
        --set QT_IM_MODULE fcitx \
        --set SDL_IM_MODULE fcitx \
        --set XMODIFIERS "@im=fcitx" \
        --set NIXOS_OZONE_WL "" \
        --add-flags "--ozone-platform=wayland" \
        --add-flags "--enable-features=WaylandWindowDecorations" \
        --add-flags "--enable-wayland-ime=true" \
        --add-flags "--wayland-text-input-version=1"
      # 只保留 linuxqq-wayland-fix 提供的「QQ（Wayland修复版）」菜单项，
      # 避免误启动未修复的原生 QQ。
      rm -f $out/share/applications/qq.desktop
    '';
  };
  # 腾讯会议在 Hyprland + NVIDIA 下看他人共享屏幕会黑屏/透明：
  # 1. 原生 Wayland 下 Qt 的 QWidget::winId() 返回伪句柄，libxcast.so 调
  #    eglCreateWindowSurface 失败（0x3005 EGL_BAD_CONFIG）；
  # 2. 切到 wemeet-xwayland 后，wemeetapp 的 X11 窗口为 24-bit 无 Alpha Visual，
  #    而 libxcast.so 硬编码申请 32-bit RGBA EGLConfig，NVIDIA 专有 EGL
  #    （10_nvidia.json）严格拒绝该不匹配，仍报 0x3005。
  # 统一将 wemeet（及 wemeet-xwayland）包装到 wemeet-xwayland（保留
  # QT_QPA_PLATFORM=xcb、XDG_SESSION_TYPE=x11、unset WAYLAND_DISPLAY 以及
  # libhook.so / libwemeetwrap.so 预加载），清理 EGL_PLATFORM 并经 Mesa Zink
  # 走 Vulkan 渲染。
  wemeet-nvidia-fix = pkgs.symlinkJoin {
    name = "wemeet-nvidia-fix-${pkgs.wemeet.version}";
    paths = [ pkgs.wemeet ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm $out/bin/wemeet $out/bin/wemeet-xwayland
      for bin in wemeet wemeet-xwayland; do
        makeWrapper ${pkgs.wemeet}/bin/wemeet-xwayland "$out/bin/$bin" \
          --unset EGL_PLATFORM \
          --set __EGL_VENDOR_LIBRARY_FILENAMES /run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json \
          --set MESA_LOADER_DRIVER_OVERRIDE zink
      done
      rm $out/share/applications/wemeetapp.desktop
      install -Dm644 ${pkgs.wemeet}/share/applications/wemeetapp.desktop \
        $out/share/applications/wemeetapp.desktop
      substituteInPlace $out/share/applications/wemeetapp.desktop \
        --replace-fail "Exec=wemeet %u" "Exec=$out/bin/wemeet %u"
    '';
  };
in

{
  imports = [
    ../../home
    ../../home/fonts.nix
    ../../home/programs/zsh.nix
    ../../home/ai
    ../../home/wm/hyprland
    ../../home/programs/kitty.nix
    ../../home/programs/yazi.nix
    ../../home/programs/fcitx5.nix
    ../../home/programs/voxtype.nix
    ../../home/programs/herdr.nix
    ../../home/programs/webapp.nix
    inputs.linuxqq-wayland-fix.homeModules.default
    # ../../home/programs/nvim.nix

    ../../modules/programs/typora/home.nix
    ../../home/programs/git.nix
    ../../home/programs/helix.nix
    # ../../home/programs/nvim.nix
  ];

  home = {
    username = "${user}";
    homeDirectory = "/home/${user}";
    stateVersion = "24.11";
    packages = with pkgs; [
      qq-imefix
      wechat
      wemeet-nvidia-fix
      wpsoffice-cn
      kicad

      (callPackage ../../packages/bambu-studio.nix { })
      # (import inputs.nur-freegoxing { inherit pkgs; }).lceda-pro
      mold
      zed-editor
      # Obsidian 1.15.1 在 nixpkgs 中已固定使用 Electron 43。
      obsidian

      godot_4
      blender
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.photocraft
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.chatgpt
      # OpenChamber 桌面版（Electron，server 内嵌在主进程里）；
      # 服务模式见 modules/openchamber.nix，两者二选一，避免抢 3000 端口
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.openchamber-desktop
      # # Lightning：原生 Qt6 Matrix 客户端，上游 flake 的包
      # inputs.lightning.packages.${pkgs.stdenv.hostPlatform.system}.lightning-matrix-client
      chromium
      mpv
      gh
      # Zed Delta：hiPrio 占住 bin/delta（与 programs.delta 装的 git-delta 冲突时
      # 优先保留 Zed 的）；git 的 core.pager 用绝对 store 路径，diff 不受影响
      (lib.hiPrio inputs.delta.packages.${pkgs.stdenv.hostPlatform.system}.default)
      # inputs.notist.packages.${pkgs.stdenv.hostPlatform.system}.default

      # # 本地推理：llama.cpp（CUDA）+ hf 模型下载 + 起服务包装器
      # llama-cpp-cuda
      hf-cli
      # (writeShellScriptBin "llama-serve" ''
      #   # llama-server：OpenAI 兼容 API(http://127.0.0.1:8010/v1) + 内置 WebUI(/)
      #   # 参数原样透传给 llama-server，例如：
      #   #   llama-serve -m ~/models/Qwen3-30B-A3B-UD-Q3_K_XL.gguf
      #   # 下载模型（建议 --local-dir 存到 ~/models）：
      #   #   hf download unsloth/Qwen3-30B-A3B-Instruct-2507-GGUF --local-dir ~/models
      #   exec ${llama-cpp-cuda}/bin/llama-server \
      #     --n-gpu-layers 99 \
      #     --ctx-size 32768 \
      #     --flash-attn on \
      #     --jinja \
      #     --host 127.0.0.1 \
      #     --port 8010 \
      #     "$@"
      # '')
    ];
  };

  programs = {
    linuxqq-wayland-fix = {
      enable = true;
      qq = qq-imefix;
    };

    direnv = {
      enable = true;
      enableBashIntegration = true; # see note on other shells below
      nix-direnv.enable = true;
    };

    bash.enable = true; # see note on other shells below
  };

  programs.zed-editor.enable = true;

  programs.home-manager.enable = true;
  manual.manpages.enable = false;
}
