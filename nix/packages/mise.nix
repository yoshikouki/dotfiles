{ stdenvNoCC, fetchurl }:
let
  darwin = stdenvNoCC.hostPlatform.isDarwin;
  platform = if darwin then "macos-arm64" else "linux-arm64-musl";
in
stdenvNoCC.mkDerivation rec {
  pname = "mise";
  version = "2026.12.19";
  src = fetchurl {
    url = "https://github.com/jdx/mise/releases/download/v${version}/mise-v${version}-${platform}.tar.xz";
    sha256 = if darwin then "76990fe7c91b152b127230de11586220c3eca9b7f3c5fb3e73ac2eb5933dc77c" else "85f6e71d10970de8c21ff83124c18ce4a89807346fd9dd28a1fb327b3ccbf49e";
  };
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 bin/mise "$out/bin/mise"
    runHook postInstall
  '';
  meta.platforms = [ "aarch64-linux" "aarch64-darwin" ];
}
