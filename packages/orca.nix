# Orca（agent IDE）：上游只发 Electron AppImage，用 appimageTools 包一层。
{
  lib,
  sources,
  appimageTools,
}:

let
  pname = "orca";
  version = sources.orca-x86_64-linux.version;
  src = sources.orca-x86_64-linux.src;
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm644 ${contents}/orca-ide.desktop ${placeholder "out"}/share/applications/orca-ide.desktop
    install -Dm644 ${contents}/orca-ide.png \
      ${placeholder "out"}/share/icons/hicolor/512x512/apps/orca-ide.png
    substituteInPlace ${placeholder "out"}/share/applications/orca-ide.desktop \
      --replace-fail "AppRun" "${placeholder "out"}/bin/orca"
  '';

  meta = {
    description = "Agent development environment for running coding agents in parallel";
    homepage = "https://orca.dev";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "orca";
    platforms = [ "x86_64-linux" ];
  };
}
