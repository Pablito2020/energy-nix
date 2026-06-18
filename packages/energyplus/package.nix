{
  lib,
  stdenv,
  fetchzip,
  runCommand,
  autoPatchelfHook,
  bzip2,
  cairo,
  fontconfig,
  freetype,
  gdbm,
  gdk-pixbuf,
  gfortran,
  glib,
  gtk2,
  libcxx,
  libffi_3_3,
  libnsl,
  libuuid,
  libxcrypt-legacy,
  ncurses,
  openssl_1_1,
  pango,
  readline,
  sqlite,
  tcl,
  tk,
  libX11,
  libXext,
  libXi,
  xz,
  zlib,
}:

let
  version = "9.5.0";
  releaseId = "de239b2e5f";
  archiveName = "EnergyPlus-${version}-${releaseId}-Linux-Ubuntu20.04-x86_64";

  energyplus = stdenv.mkDerivation {
    pname = "energyplus";
    inherit version;

    src = fetchzip {
      url = "https://github.com/NatLabRockies/EnergyPlus/releases/download/v${version}/${archiveName}.tar.gz";
      hash = "sha256-5Jqj5XD/pZ5wpGU+2iq7JkZ4E1wXLYbt3OTm6RSUzIg=";
      stripRoot = false;
    };

    nativeBuildInputs = [
      autoPatchelfHook
    ];

    buildInputs = [
      bzip2
      cairo
      fontconfig
      freetype
      gdbm
      gdk-pixbuf
      gfortran.cc.lib
      glib
      gtk2
      libcxx
      libffi_3_3
      libnsl
      libuuid
      libxcrypt-legacy
      ncurses
      openssl_1_1
      pango
      readline
      sqlite
      stdenv.cc.cc.lib
      tcl
      tk
      libX11
      libXext
      libXi
      xz
      zlib
    ];

    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out"
      cp -R "${archiveName}/." "$out/"
      chmod -R u+rwX,go+rX "$out"

      mkdir -p "$out/bin"
      for exe in energyplus energyplus-${version} ExpandObjects EPMacro; do
        ln -s "../$exe" "$out/bin/$exe"
      done
      ln -s ../PostProcess/ReadVarsESO "$out/bin/ReadVarsESO"

      runHook postInstall
    '';

    passthru.appsDir = runCommand "energyplus-apps-dir" { } ''
      mkdir -p "$out"
      ln -s ${energyplus} "$out/EnergyPlus-9-5-0"
    '';

    meta = {
      description = "Whole building energy simulation program";
      homepage = "https://energyplus.net/";
      license = lib.licenses.bsd3;
      mainProgram = "energyplus";
      platforms = [ "x86_64-linux" ];
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    };
  };
in
energyplus
