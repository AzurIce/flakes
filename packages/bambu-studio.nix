{
  bambu-studio,
  makeBinaryWrapper,
  symlinkJoin,
}:

symlinkJoin {
  inherit (bambu-studio) pname version meta;
  paths = [ bambu-studio ];
  nativeBuildInputs = [ makeBinaryWrapper ];

  # 1. 上游 withNvidiaGLWorkaround 仅在 wrapper 中追加 4 个 Mesa Zink 环境变量，
  #    但通过 .override 启用会改变主 derivation 哈希并触发全量 C++ 重编；
  #    下沉到外层 wrapper 即可直接复用上游 Hydra 缓存（上游已自带 device_page）。
  # 2. Mesa 26.3.2 Zink + NVIDIA 620.85.02 下 VK_EXT_descriptor_buffer 会导致
  #    samplerBuffer (GL_TEXTURE_BUFFER) 的 texelFetch 返回全 0，使高级 G-code
  #    预览（走线层）不可见；同时在外层注入 ZINK_DEBUG=nodb 绕过。
  postBuild = ''
    rm "$out/bin/bambu-studio"
    rm -f "$out/bin/.bambu-studio-wrapped"
    makeWrapper "${bambu-studio}/bin/bambu-studio" "$out/bin/bambu-studio" \
      --inherit-argv0 \
      --set __GLX_VENDOR_LIBRARY_NAME mesa \
      --set __EGL_VENDOR_LIBRARY_FILENAMES /run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json \
      --set MESA_LOADER_DRIVER_OVERRIDE zink \
      --set GALLIUM_DRIVER zink \
      --set ZINK_DEBUG nodb
  '';

  passthru = (bambu-studio.passthru or { }) // {
    unwrapped = bambu-studio;
  };
}
