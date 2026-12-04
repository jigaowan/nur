{ lib, stdenvNoCC, sources, undmg }:
stdenvNoCC.mkDerivation {
  pname = "rex-app";
  inherit (sources.rex) version src;
  nativeBuildInputs = [ undmg ];
  sourceRoot = "Rex.app";
  dontBuild = true;
  dontFixup = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications/Rex.app"
    cp -R . "$out/Applications/Rex.app/"
    runHook postInstall
  '';
  meta = {
    description = "Native Rex terminal app for macOS";
    homepage = "https://www.superlogical.com/rex";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-darwin" "x86_64-darwin" ];
  };
}
