{
  lib,
  stdenvNoCC,
  python3Packages,
  atomicparsley,
  deno,
  jsRuntime ? deno,
  ffmpeg-headless,
  rtmpdump,
  atomicparsleySupport ? true,
  ffmpegSupport ? true,
  javascriptSupport ? true,
  rtmpSupport ? true,
  withSecretStorage ? !stdenvNoCC.hostPlatform.isDarwin,
  sources,
}:

let
  ytDlpSource = sources.yt-dlp;
  ejsSource = sources.yt-dlp-ejs;

  yt-dlp-ejs = python3Packages.buildPythonPackage {
    pname = "yt-dlp-ejs";
    version = ejsSource.version;
    format = "wheel";
    src = ejsSource.src;

    pythonImportsCheck = [ "yt_dlp_ejs" ];

    meta = with lib; {
      description = "External JavaScript challenge solver components for yt-dlp";
      homepage = "https://github.com/yt-dlp/ejs";
      license = licenses.unlicense;
      platforms = platforms.unix;
    };
  };

  optional-dependencies = {
    default =
      (with python3Packages; [
        brotli
        certifi
        mutagen
        pycryptodomex
        requests
        urllib3
        websockets
      ])
      ++ [ yt-dlp-ejs ];
    curl-cffi = lib.optionals (python3Packages ? curl-cffi) [ python3Packages.curl-cffi ];
    secretstorage = lib.optionals (python3Packages ? secretstorage) [ python3Packages.secretstorage ];
  };

  packagesToBinPath =
    lib.optional atomicparsleySupport atomicparsley
    ++ lib.optional ffmpegSupport ffmpeg-headless
    ++ lib.optional (javascriptSupport && jsRuntime != null) jsRuntime
    ++ lib.optional rtmpSupport rtmpdump;
in
python3Packages.buildPythonApplication {
  pname = "yt-dlp";
  version = ytDlpSource.version;
  format = "wheel";
  src = ytDlpSource.src;

  dependencies =
    optional-dependencies.default
    ++ optional-dependencies.curl-cffi
    ++ lib.optionals withSecretStorage optional-dependencies.secretstorage;

  inherit optional-dependencies;

  dontCheckRuntimeDeps = true;

  makeWrapperArgs = lib.optionals (packagesToBinPath != [ ]) [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath packagesToBinPath)
  ];

  pythonImportsCheck = [
    "yt_dlp"
    "yt_dlp_ejs"
  ];

  postInstallCheck = ''
    "$out/bin/yt-dlp" --version | grep -Fx "${ytDlpSource.version}" >/dev/null
  '';

  passthru = {
    inherit yt-dlp-ejs;
  };

  meta = with lib; {
    description = "Feature-rich command-line audio/video downloader (latest PyPI wheel with yt-dlp-ejs)";
    homepage = "https://github.com/yt-dlp/yt-dlp/";
    license = licenses.unlicense;
    mainProgram = "yt-dlp";
    platforms = platforms.unix;
  };
}
