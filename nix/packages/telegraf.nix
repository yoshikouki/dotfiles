{ stdenvNoCC, fetchurl }:
stdenvNoCC.mkDerivation rec {
  pname = "telegraf";
  version = "1.40.4";
  src = fetchurl {
    url = "https://dl.influxdata.com/telegraf/releases/telegraf-${version}_darwin_arm64.tar.gz";
    sha256 = "5ac8973974bcbd3997a8b49d2195d71a4fb312a4a754b6873482b3ad512ff920";
  };
  dontBuild = true;
  dontStrip = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 usr/bin/telegraf "$out/bin/telegraf"
    runHook postInstall
  '';
  meta.platforms = [ "aarch64-darwin" ];
}
