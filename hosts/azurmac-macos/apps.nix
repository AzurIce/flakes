{
  pkgs,
  system,
  chromium-darwin,
  ...
}:
{

  imports = [ ];

  environment.systemPackages =
    (with pkgs; [
      gh
      git
      git-lfs
      # vim
      helix
      imhex
      alacritty
      android-tools
      btop
      # arc-browser

      ripgrep
      eza
      just
      nushell
      ffmpeg
      fzf

      rust-analyzer
      nixd
      nixfmt
      bun
      typst
      pandoc
      # python3
      raycast
      # vscode
      cargo
      lua51Packages.luarocks
      lua51Packages.lua
      jdk25

      localsend
      sing-box
      lan-mouse
      # zotero

      clash-rs
      orbstack

      # pkgs.android-studio-full
      # clash-verge-rev
      # clash-nyanpasu
    ])
    ++ [
      chromium-darwin.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

  # nixpkgs.config.android_sdk.accept_license = true;

  # launchd.user.agents.clash = {
  #   serviceConfig.ProgramArguments = [ "${pkgs.clash-rs}/bin/clash" ];
  #   # serviceConfig.RunAtLoad = true;
  #   # serviceConfig.KeepAlive = true;
  # };

  # Node 24 的 fetch 默认不读 http(s)_proxy；OpenChamber 由 launchd 启动，
  # environment.variables 只进 shell，传不进去，所以在登录时设置 launchd 用户环境。
  launchd.user.agents.node-use-env-proxy = {
    serviceConfig = {
      ProgramArguments = [ "/bin/launchctl" "setenv" "NODE_USE_ENV_PROXY" "1" ];
      RunAtLoad = true;
    };
  };

  # services.postgresql = {
  #   enable = true;
  #   ensureDatabases = [ "mydatabase" ];
  #   authentication = pkgs.lib.mkOverride 10 ''
  #     #type database  DBuser  auth-method
  #     local all       all     trust
  #   '';
  # };

  environment.variables = {
    http_proxy = "http://127.0.0.1:7890";
    https_proxy = "http://127.0.0.1:7890";
    all_proxy = "socks5://127.0.0.1:7890";
  };

  # programs.zsh.enable = true;
  environment.shells = with pkgs; [
    zsh
    nushell
  ];

  services.yabai = {
    enable = false;
    enableScriptingAddition = false;
  };
  services.tailscale = {
    enable = true;
  };

  # services.sketchybar = {
  #   enable = true;
  # };

  services.skhd = {
    enable = false;
    skhdConfig = ''
      alt - return : open -na ghostty
      alt - q : yabai -m window --close

      alt - 1 : yabai -m space --focus 1
      alt - 2 : yabai -m space --focus 2
      alt - 3 : yabai -m space --focus 3
      alt - 4 : yabai -m space --focus 4
      alt - 5 : yabai -m space --focus 5

      shift + alt - 1 : yabai -m window --space 1; yabai -m space --focus 1
      shift + alt - 2 : yabai -m window --space 2; yabai -m space --focus 2
      shift + alt - 3 : yabai -m window --space 3; yabai -m space --focus 3
      shift + alt - 4 : yabai -m window --space 4; yabai -m space --focus 4

      alt - h : yabai -m window --focus west
      alt - j : yabai -m window --focus south
      alt - k : yabai -m window --focus north
      alt - l : yabai -m window --focus east

      alt + shift - h : yabai -m window west --resize right:-20:0 2> /dev/null || /opt/homebrew/bin/yabai -m window --resize right:-20:0
      alt + shift - l : yabai -m window east --resize left:20:0 2> /dev/null || /opt/homebrew/bin/yabai -m window --resize left:20:0

      alt + shift - space : yabai -m window --toggle float
      alt + shift - t : yabai -m window --toggle topmost

      alt - b : yabai -m space --layout bsp
      alt - m : yabai -m space --layout stack

      # Rotate windows clockwise and anticlockwise
      alt - r         : yabai -m space --rotate 270
      shift + alt - r : yabai -m space --rotate 90

      # Rotate on X and Y Axis
      shift + alt - x : yabai -m space --mirror x-axis
      shift + alt - y : yabai -m space --mirror y-axis

      # Make window native fullscreen
      alt - f         : yabai -m window --toggle zoom-fullscreen
      # shift + alt - f : yabai -m window --toggle native-fullscreen
    '';
  };

  # TODO To make this work, homebrew need to be installed manually, see https://brew.sh
  #
  # The apps installed by homebrew are not managed by nix, and not reproducible!
  # But on macOS, homebrew has a much larger selection of apps than nixpkgs, especially for GUI apps!
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false;
      # 'zap': uninstalls all formulae(and related files) not listed here.
      cleanup = "zap";
    };

    taps = [
      "homebrew/services"
      {
        name = "mocki-toki/formulae";
        trusted = true;
      }
    ];

    # `brew install`
    # TODO Feel free to add your favorite apps here.
    brews = [
      # "sing-box"
    ];

    # `brew install --cask`
    # TODO Feel free to add your favorite apps here.
    casks = [
      "neteasemusic"
      "qq"
      "barik"
      "wechat"
      "typora"
      "keycastr"
      # "orbstack"
      # "ghostty"
      "ghostty@tip"
      # "todesk"
      "github"
      # "karabiner-elements"
      # "sfm"
    ];
  };
}
