{
  description = "My personal flakes";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    nur-freegoxing = {
      url = "github:freegoxing/nur-packages";
      flake = false;
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    eza = {
      url = "github:eza-community/eza";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    lian-li-linux.url = "git+https://github.com/sgtaziz/lian-li-linux";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # firefox = {
    #   url = "github:nix-community/flake-firefox-nightly";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    hyprland.url = "github:hyprwm/Hyprland";
    awww = {
      url = "git+https://codeberg.org/LGFae/awww";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wayshot = {
      url = "github:waycrate/wayshot";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # hyprsession.url = "github:joshurtree/hyprsession";
    hyprcursor-phinger = {
      url = "github:jappie3/hyprcursor-phinger";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    chromium-darwin = {
      url = "github:lrworth/chromium-bin-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    paneru = {
      url = "github:karinushka/paneru";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-darwin.follows = "nix-darwin";
    };
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    codex-cli = {
      url = "github:sadjow/codex-cli-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    cc-statusline = {
      url = "github:AzurIce/cc-statusline";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    kimi-code = {
      url = "github:MoonshotAI/kimi-code";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    herdr = {
      url = "github:ogulcancelik/herdr";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    delta = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # # Matrix 客户端（Qt6 + matrix-rust-sdk，非 Electron）；上游自带 flake 与 HM 模块
    # lightning = {
    #   url = "github:Mizerd/lightning";
    #   inputs.nixpkgs.follows = "nixpkgs";
    #   inputs.flake-parts.follows = "flake-parts";
    # };

    linuxqq-wayland-fix = {
      url = "github:SHORiN-KiWATA/linuxqq-wayland-fix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # notist = {
    #   url = "github:AzurIce/notist";
    #   inputs.nixpkgs.follows = "nixpkgs";
    #   inputs.flake-utils.follows = "flake-utils";
    # };
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 本地离线语音转文字（Wayland/Hyprland + ONNX/SenseVoice），配置见 home/programs/voxtype.nix
    # 注意：不要 follow nixpkgs——新版 nixpkgs 的 cargo hook 强制 RUSTONIG_SYSTEM_LIBONIG=1，
    # 而上游 flake.nix 未把 oniguruma 放入 buildInputs，follow 会导致 onig_sys 编译失败
    voxtype = {
      url = "github:peteonrails/voxtype";
      inputs.flake-utils.follows = "flake-utils";
    };

    # 本地 ComfyUI（跑 MiniMax H3），模块用法见 modules/comfyui.nix
    comfyui-nix.url = "github:utensils/comfyui-nix";

    # OpenCode 的 Web UI，服务模式见 modules/openchamber.nix
    # 注意：不要 follow 任何 input——
    # - opencode：上游 pin 死的（有 throwIf 一致性检查）
    # - nixpkgs：OpenCode 依赖的 FOD 哈希是对着它自己 lock 的 nixpkgs 算的，
    #   follow 到我们的 unstable 会 hash mismatch
    # 另外钉 tag：main 上出现过 flake pin 与 electron pin 漂移导致 eval 直接 throw，tag 是配套好的
    openchamber.url = "github:openchamber/openchamber/v2.8.1";
  };

  outputs =
    inputs@{ self, ... }:
    let
      host-inputs = inputs // {
        user = "azurice";
        overlays = [
          inputs.claude-code.overlays.default
          inputs.codex-cli.overlays.default
        ];
      };
    in
    {

      nixosConfigurations.aorus-nixos = import ./hosts/aorus-nixos (
        host-inputs
        // {
          system = "x86_64-linux";
          mac = false;
        }
      );

      nixosConfigurations.nixos-wsl = import ./hosts/nixos-wsl (
        host-inputs
        // {
          system = "x86_64-linux";
          mac = false;
        }
      );

      nixosConfigurations.azurblade = import ./hosts/azurblade (
        host-inputs
        // {
          system = "x86_64-linux";
          mac = false;
        }
      );

      darwinConfigurations.azurmac-macos = import ./hosts/azurmac-macos (
        host-inputs
        // {
          system = "aarch64-darwin";
          mac = true;
        }
      );

      darwinConfigurations.azur-macmini = import ./hosts/azur-macmini (
        host-inputs
        // {
          system = "aarch64-darwin";
          mac = true;
        }
      );
    }
    // inputs.flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ] (
      system:
      let
        lib = inputs.nixpkgs.lib;
        pkgs = import inputs.nixpkgs {
          inherit system;
          config.allowUnfreePredicate =
            pkg:
            builtins.elem (pkg.pname or "") [
              "antigravity-cli"
              "zcode"
              "chatgpt"
              "kimi-code-desktop"
            ];
        };
        # generated by `just update` from packages/nvfetcher.toml
        sources = import ./packages/_sources/generated.nix {
          inherit (pkgs)
            fetchgit
            fetchurl
            fetchFromGitHub
            dockerTools
            ;
        };
      in
      {
        packages = {
          antigravity-cli = pkgs.antigravity-cli.overrideAttrs (
            prev:
            let
              source = sources."antigravity-cli-${system}";
            in
            {
              version = lib.head (lib.splitString "-" source.version);
              inherit (source) src;
              # nvfetcher owns the sources and updates for this build.
              passthru = { };
              meta = prev.meta // {
                platforms = [ system ];
              };
            }
          );
          splitrail = import ./packages/splitrail.nix {
            inherit lib sources;
            inherit (pkgs) stdenvNoCC unzip;
          };
          dsh = import ./packages/dsh.nix {
            inherit lib sources;
            inherit (pkgs)
              stdenv
              buildNpmPackage
              nodejs_24
              python3
              jq
              ;
          };
          rea = pkgs.callPackage ./packages/rea.nix { inherit sources; };
          # 官方 tar 包（Linux/darwin），见 packages/step-code.nix
          step-code = import ./packages/step-code.nix (
            {
              inherit lib sources;
              inherit (pkgs) stdenv;
            }
            // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
              inherit (pkgs) patchelf glibc gcc;
            }
          );
          opencodeCli = inputs.openchamber.packages.${system}.opencode-cli;
          pi = import ./packages/pi.nix {
            inherit lib sources;
            inherit (pkgs)
              stdenvNoCC
              autoPatchelfHook
              makeWrapper
              ripgrep
              fd
              libxcb
              ;
          };
        }
        // (
          if pkgs.stdenv.hostPlatform.isLinux then
            {
              clipvault = import ./packages/clipvault.nix {
                inherit lib sources;
                inherit (pkgs) stdenv autoPatchelfHook gcc;
              };
              photocraft = pkgs.callPackage ./packages/photocraft.nix { inherit sources; };
              chatgpt = pkgs.callPackage ./packages/chatgpt.nix { inherit sources; };
            }
          else
            { }
        )
        // (
          if system == "x86_64-linux" then
            # OpenChamber（server CLI + 桌面版）
            import ./packages/openchamber.nix { inherit inputs system; }
          else
            { }
        )
        // pkgs.lib.optionalAttrs (system == "x86_64-linux") {
          # 上游只发 Electron AppImage，见 packages/orca.nix
          orca = import ./packages/orca.nix {
            inherit lib sources;
            inherit (pkgs) appimageTools;
          };
          zcode = import ./packages/zcode.nix {
            inherit lib;
            inherit (pkgs) appimageTools fetchurl;
          };
          kimi-code-desktop = import ./packages/kimi-code-desktop.nix {
            inherit lib sources;
            inherit (pkgs) appimageTools;
          };
          # 官方安装器 + FHS 运行器，见 packages/papertracker.nix
          papertracker = pkgs.callPackage ./packages/papertracker.nix { inherit sources; };
          # 上游只支持 x64 Linux；自带 build.sh，见 packages/raddbg.nix
          raddbg = pkgs.callPackage ./packages/raddbg.nix { inherit sources; };
        };

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            nh
            sops
            ssh-to-age
            age
            # for `just update` / `just update-dsh` / `just update-rea` / `just update-zcode`
            nvfetcher
            curl
            jq
            nodejs_24
            prefetch-npm-deps
            aria2
          ];
        };
      }
    )
    // {
      templates = {
        base = {
          path = ./templates/base;
          description = "a basic flake with flake-utils";
        };
        rust = {
          path = ./templates/rust;
          description = "Rust nightly development shell with WASM support";
        };
        jai = {
          path = ./templates/jai;
          description = "Jai development shell based on jacket";
        };
      };
    };
}
