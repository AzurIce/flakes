inputs@{ pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  voxtypePkgs = inputs.voxtype.packages.${system};
in
{
  imports = [
    inputs.voxtype.homeManagerModules.default
  ];

  programs.voxtype = {
    enable = true;
    engine = "sensevoice";
    # 使用 CPU ONNX 变体（包含 SenseVoice 等全部 ONNX 引擎；
    # SenseVoice 在 voxtype 中固定走 CPU EP，且避免 onnx-cuda 触发 CUDA onnxruntime 从源码编译）
    package = voxtypePkgs.onnx;
    service.enable = true;

    settings = {
      # 由 Hyprland 原生快捷键处理 push-to-talk，无需 evdev / input 组权限
      hotkey.enabled = false;

      # SenseVoice（阿里 FunAudioLLM）：中英混合 / 粤 / 日 / 韩，单次前向推理，CPU 友好
      # 切换系统后下载模型：voxtype setup --download --model sensevoice-small
      sensevoice = {
        model = "sensevoice-small";
        language = "auto";
        use_itn = true; # 逆文本正则化：自动补标点与数字格式
        # 空闲卸载：录音开始时按需加载、转写完成后释放内存（~239MB int8 模型加载很快）
        on_demand_loading = true;
      };

      # Wayland 输出：paste 模式 + Hyprland 原生 send_shortcut 驱动
      # - 通过 wl-copy + Hyprland 原生快捷键粘贴，避免 wtype 在 Electron/XWayland 下
      #   中文/CJK 丢字或首键误判为 Escape，且无需 uinput / input 组权限
      # - paste_keys = "auto"：终端发 ctrl+shift+v，GUI/Electron 发 ctrl+v
      # - restore_clipboard = true：粘贴后自动恢复原剪贴板内容
      output = {
        mode = "paste";
        paste_keys = "auto";
        restore_clipboard = true;
        restore_clipboard_delay_ms = 200;
        fallback_to_clipboard = true;
        driver_order = [
          "hyprland"
          "wtype"
          "eitype"
          "ydotool"
        ];
        # 可选：LLM 文本润色管道（默认关闭，需要时取消注释；可接本机 llama-serve / ollama）
        # post_process = {
        #   command = "ollama run qwen3:4b '修正口语转写中的错别字与标点，保持原意，只输出润色后的文本：'";
        #   timeout_ms = 30000;
        # };
      };

      # OSD 前端：auto 优先自动检测 PATH 上的 voxtype-osd-gtk4（GTK4 layer-shell 浮窗）
      osd = {
        frontend = "auto";
      };
    };
  };

  # 可选 OSD 前端（GTK4 + gtk4-layer-shell）；若不需要桌面录音浮窗可注释此行
  home.packages = [
    voxtypePkgs.osd-gtk4
  ];
}
