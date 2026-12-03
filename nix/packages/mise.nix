{ stdenvNoCC, fetchurl }:
let
  darwin = stdenvNoCC.hostPlatform.isDarwin;
  platform = if darwin then "macos-arm64" else "linux-arm64-musl";
in
stdenvNoCC.mkDerivation rec {
  pname = "mise";
  version = "2026.12.0";
  src = fetchurl {
    url = "https://github.com/jdx/mise/releases/download/v${version}/mise-v${version}-${platform}.tar.xz";
    sha256 = if darwin then "7abd617b4e830d9d00fe431cc4268909c1894cc76ec554e503d72d561cc504dd" else "88b2ffcfb51343fbdcb9e5fc66f7493d1f7975d0da6f62bf53a213dfc88cbc1b";
  };
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 bin/mise "$out/bin/mise"
    runHook postInstall
  '';
  meta.platforms = [ "aarch64-linux" "aarch64-darwin" ];
}
