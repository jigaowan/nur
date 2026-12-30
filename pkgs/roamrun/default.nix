{
  lib,
  stdenvNoCC,
  _7zz,
  sources,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "roamrun";
  inherit (sources.roamrun) version src;

  # The upstream DMG uses APFS.
  nativeBuildInputs = [ _7zz ];
  sourceRoot = "RoamRun.app";
  dontBuild = true;
  # Preserve the upstream signature on the app bundle.
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications/RoamRun.app" "$out/bin"
    cp -R . "$out/Applications/RoamRun.app/"
    ln -s ../Applications/RoamRun.app/Contents/MacOS/RoamRun "$out/bin/roamrun"

    runHook postInstall
  '';

  meta = {
    description = "Run and debug iOS devices from Xcode over Tailscale";
    homepage = "https://github.com/mh-mobile/RoamRun";
    changelog = "https://github.com/mh-mobile/RoamRun/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "roamrun";
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
