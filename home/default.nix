{ config, ... }:
{
  imports = [ ./utils.nix ];

  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    age = {
      keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    };

    secrets = {
      # access-tokens = github.com=xxxxxx
      access-tokens = { };
      githubToken = { };
    };

    # nvchecker keyfile consumed by `just update` (nvfetcher) in the flakes repo;
    # rendered to ${config.xdg.configHome}/sops-nix/secrets/rendered/
    templates."nvchecker-keyfile.toml".content = ''
      [keys]
      github = "${config.sops.placeholder.githubToken}"
    '';
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "no";
        Compression = "no";
        ControlMaster = "no";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "no";
        ForwardAgent = "no";
        HashKnownHosts = "no";
        ServerAliveCountMax = 3;
        ServerAliveInterval = 0;
        UserKnownHostsFile = "~/.ssh/known_hosts";
      };
      lab = {
        hostname = "58.87.79.189";
        user = "user";
        port = 32222;
      };
      blade = {
        hostname = "192.168.2.55";
        user = "xiaob";
      };
      tencent = {
        hostname = "82.156.196.54";
        user = "azurice";
      };
    };
  };

  # https://github.com/NixOS/nix/issues/6536#issuecomment-1254858889
  nix.extraOptions = ''
    !include ${config.sops.secrets."access-tokens".path}
  '';
}
