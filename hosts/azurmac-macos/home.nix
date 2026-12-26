inputs@{
  user,
  pkgs,
  config,
  ...
}:

let
  dotfilesPath = "${config.home.homeDirectory}/flakes/.dotfiles";
in
{
  imports = [
    ../../home
    ../../home/fonts.nix
    ../../home/programs/zsh.nix
    ../../home/ai
    ../../home/programs/alacritty.nix
    ../../home/programs/yazi.nix
    ../../home/programs/herdr.nix

    ../../modules/programs/typora/home.nix
    ../../home/programs/git.nix
    ../../home/programs/helix.nix
    ../../home/programs/nvim.nix

    #../../modules/programs/maa/home.nix
    # ../../modules/programs/kitty.nix
    #../../modules/programs/rime.nix
    # ../../modules/programs/obs-studio/home.nix
  ];

  programs.omniwm.enable = true;
  # Link the whole directory so GUI saves remain writable in the dotfiles checkout.
  # Leave programs.omniwm.settings unset: OmniWM creates its complete defaults.
  xdg.configFile."omniwm".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/omniwm";

  xdg.configFile."ghostty".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/ghostty";

  home = {
    username = "${user}";
    homeDirectory = "/Users/${user}";
    packages = with pkgs; [
      btop
      sketchybar
      eza
      gh
      # inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.cc-switch
      # inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.revelo
      # inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mlx-vlm
      # 上游 flake 的测试把缓存写到 Linux 沙箱专属的 /build，darwin 沙箱只读会挂，暂时跳过 check
      # (inputs.notist.packages.${pkgs.stdenv.hostPlatform.system}.default)
    ];
  };

  # home.file.".config/sketchybar".source = ../../home/wm/sketchybar;
  home.file.".barik-config.toml".source = ../../home/wm/.barik-config.toml;

  home.file.".yabairc".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesPath}/.yabairc";
  # home.file.".aerospace.toml".source = ./aerospace.toml;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };

  # programs.ghostty = {
  #   # enable = true;
  #   settings = {
  #     font-family = "JetBrains Mono";
  #     font-size = 16;
  #     background-opacity = 0.8;
  #   };
  # };

  # home.file.".config/ghostty/config".text = ''
  #   font-family = JetBrainsMono Nerd Font
  #   font-size = 16
  #   background-opacity = 0.8
  #   theme = catppuccin-mocha
  #   quit-after-last-window-closed = true
  #   shell-integration-features = ssh-terminfo
  # '';

  # programs.starship = {
  #   enable = true;
  #   # 自定义配置
  #   settings = {
  #     add_newline = false;
  #     # aws.disabled = true;
  #     # gcloud.disabled = true;
  #     # line_break.disabled = true;
  #   };
  # };

  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
}
