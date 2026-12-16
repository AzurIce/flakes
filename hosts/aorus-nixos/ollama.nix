# Ollama 本地小模型服务（Vulkan GPU 加速，供 voxtype-polish 等本地任务按需调用）
# - 选用 pkgs.ollama-vulkan：命中 nixpkgs 官方二进制缓存（避免从源码重编 CUDA），
#   在 RTX 4070 Ti SUPER (16GB) 上通过 Vulkan 推理 3B–4B 模型响应在百毫秒级。
# - OLLAMA_KEEP_ALIVE = "5m"：空闲 5 分钟后自动释放全部显存，不与游戏/ComfyUI 争抢。
# - 模型目录放在 /persist/var/lib/ollama：aorus-nixos 冷启动会重置 @root，
#   持久化目录避免每次重启重新下载模型。
{
  config,
  lib,
  pkgs,
  ...
}:
let
  proxy = config.networking.proxy.default;
  noProxy = config.networking.proxy.noProxy;
in
{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    host = "127.0.0.1";
    port = 11434;
    user = "ollama";
    group = "ollama";
    home = "/persist/var/lib/ollama";
    environmentVariables = {
      OLLAMA_KEEP_ALIVE = "5m";
      OLLAMA_VULKAN = "1";
    }
    // lib.optionalAttrs (proxy != null) {
      http_proxy = proxy;
      https_proxy = proxy;
    }
    // lib.optionalAttrs (noProxy != null) {
      no_proxy = noProxy;
    };
  };

  # 确保 ReadWritePaths 指向的持久化目录在服务启动前存在且归属 ollama:ollama
  systemd.tmpfiles.rules = [
    "d /persist/var/lib/ollama 0750 ollama ollama -"
    "d /persist/var/lib/ollama/models 0750 ollama ollama -"
  ];

  # 等 /persist 挂载完成后再启动，避免冷启动时误写到临时根目录
  systemd.services.ollama.unitConfig.RequiresMountsFor = [ "/persist" ];
}
