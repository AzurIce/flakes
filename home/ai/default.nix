inputs@{
  config,
  pkgs,
  lib,
  utils,
  osConfig,
  ...
}:

let
  secret = name: config.sops.secrets.${name}.path;

  # 环境变量名 <- sops secret 名
  keys = {
    POKE_API_KEY = "pokeKey";
    KIMI_API_KEY = "kimiCodeKey";
    TRIPO_API_KEY = "tripoKey";
    MACHGEN_API_KEY = "machgenKey";
    TYPESAFE_API_KEY = "typesafeKey";
    GMI_CLOUD_API_KEY = "gmiCloudKey";
    ZAI_CODING_CN_API_KEY = "zhipuKey";
    ZHIPUAI_API_KEY = "zhipuKey";
    MINIMAX_CN_API_KEY = "minimaxPlanKey";
    DEEPSEEK_API_KEY = "deepseekKey";
    OPENCODE_API_KEY = "opencodeGoKey";
    STEP_API_KEY = "qsklStepKey";
    QWEN_API_KEY = "qsklQwenKey";
    # Pi 内置 qwen-token-plan-individual provider 读的是这个名字（见 .pi/agent/models.json 的 baseUrl 覆盖）
    QWEN_TOKEN_PLAN_INDIVIDUAL_API_KEY = "qsklQwenKey";
    # OPENAI_API_KEY = "pokeKey";
    ANTHROPIC_AUTH_TOKEN = "pokeKey";
    QQ_IMAP = "qqIMAP";

    APIYI_KEY = "apiyiKey";
    APIYI_IMAGE_KEY = "apiyiImageKey";
  };

  # keys 之外的 key：本模块不 export，但需要 sops-nix 部署（给别处按路径直读）
  extraSecrets = [
    "aicodemirrorKey"
    "foxcodeKey"
    "rightcodeKey"
    "siliconflowKey"
    "zaiKey"
    "splitrailKey"
  ];
in
{
  imports = [
    ./splitrail.nix
  ];

  programs.opencode = {
    enable = true;
    # 全局 CLI 与 OpenChamber 使用同一个上游构建，避免共用配置和数据时版本分叉。
    package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.opencodeCli;
  };
  home.packages =
    with pkgs;
    [
      # vibe coding
      # gemini-cli
      antigravity-hub # Antigravity 桌面 app（非 IDE）
      claude-code
      codex

      rtk
      ripgrep
    ]
    ++ lib.optionals (pkgs.stdenv.hostPlatform.system == "x86_64-linux") [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.orca
      # inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.zcode
      # inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.kimi-code-desktop
    ]
    ++ [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.pi
      inputs.cc-statusline.packages.${pkgs.stdenv.hostPlatform.system}.default
      # inputs.kimi-code.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.splitrail
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.dsh
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.rea
      # inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.step-code
    ];

  home.file = utils.linkDotfiles [
    ".dsh"
    ".kimi-code"
    ".pi"
    ".agents"
  ];
  xdg.configFile = utils.linkDotfiles [
    "opencode"
    "rua"
    # OpenChamber（OpenCode 的 Web UI，见 packages/openchamber.nix）的配置/数据根目录。
    # 必须是「目录」链接：上游写 preferences.json/settings.json 用 tmp + rename
    # 原子替换（settings-runtime.js 的 writeJsonFileAtomic），单文件软链会被 rename
    # 直接换成普通文件。仓库里只跟踪 preferences.json（profile 作用域的偏好，跨机
    # 同步），其余由 .dotfiles/openchamber/.gitignore 通配排除——settings.json 含
    # desktopUiPassword / desktopLocalClientToken，还有 chats/、sqlite、语音模型。
    "openchamber"
  ];
  # xdg.desktopEntries = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  #   zcode = {
  #     name = "ZCode";
  #     comment = "ZCode Desktop App";
  #     exec = "${inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.zcode}/bin/zcode --no-sandbox %U";
  #     icon = "zcode";
  #     terminal = false;
  #     categories = [ "Development" ];
  #     mimeType = [ "x-scheme-handler/zcode" ];
  #     settings.StartupWMClass = "ZCode";
  #   };
  # };

  sops.secrets = lib.genAttrs (lib.unique (lib.attrValues keys ++ extraSecrets)) (_: { });

  # sops.templates."codex-auth.json" = {
  #   path = "${config.home.homeDirectory}/.codex/auth.json";
  #   content = builtins.toJSON {
  #     OPENAI_API_KEY = config.sops.placeholder.pokeKey;
  #   };
  # };

  programs.zsh.initContent = lib.mkMerge [
    (lib.concatStringsSep "\n" (
      lib.mapAttrsToList (var: key: ''export ${var}="$(cat ${secret key})"'') keys
      ++ [
        "export OPENCODE_ENABLE_EXA=1"
        # ''export OPENAI_BASE_URL="https://www.poke2api.com"''
        # ''export ANTHROPIC_BASE_URL="https://www.poke2api.com"''
        "export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1"
        "export CLAUDE_CODE_ATTRIBUTION_HEADER=0"
        "export CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1"
      ]
    ))
    (lib.mkIf (osConfig.networking.hostName == "aorus-nixos") (
      lib.mkOrder 1200 ''
        export CODE_DIR="/home/azurice/Files"
      ''
    ))
  ];
}
