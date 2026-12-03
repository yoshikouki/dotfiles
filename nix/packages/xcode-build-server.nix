{ lib, stdenvNoCC, fetchFromGitHub, python3, makeWrapper }:
stdenvNoCC.mkDerivation {
  pname = "xcode-build-server";
  version = "1.3.0-unstable-2026-11-28";
  src = fetchFromGitHub {
    owner = "SolaWing";
    repo = "xcode-build-server";
    rev = "f37cdbe3cf462dee88fba3465049daa1a568c34c";
    hash = "sha256-JRgU4syY4e1H1hN5Aak/GoVTnBKMnXPbR8MO35qO7e4=";
  };
  nativeBuildInputs = [ makeWrapper ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/libexec/xcode-build-server" "$out/bin"
    cp -R . "$out/libexec/xcode-build-server/"
    makeWrapper ${python3}/bin/python3 "$out/bin/xcode-build-server" \
      --add-flags "$out/libexec/xcode-build-server/xcode-build-server"
    runHook postInstall
  '';
  meta = {
    description = "Build Server Protocol support for Xcode projects";
    homepage = "https://github.com/SolaWing/xcode-build-server";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
    mainProgram = "xcode-build-server";
  };
}
