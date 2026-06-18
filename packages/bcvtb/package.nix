{
  lib,
  stdenvNoCC,
  fetchurl,
  jdk,
  makeWrapper,
}:

stdenvNoCC.mkDerivation {
  pname = "bcvtb";
  version = "1.6.0";

  src = fetchurl {
    url = "https://github.com/lbl-srg/bcvtb/releases/download/v1.6.0/bcvtb-install-linux64-v1.6.0.jar";
    hash = "sha256-PNE3VjBPoV7j6HJ9i2wVc7jiNjeVJZ7lrHKwymVEOYA=";
  };

  nativeBuildInputs = [
    jdk
    makeWrapper
  ];

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    cat > automated-install.xml <<EOF
    <AutomatedInstallation langpack="eng">
      <com.izforge.izpack.panels.HelloPanel id="UNKNOWN"/>
      <com.izforge.izpack.panels.HTMLInfoPanel id="UNKNOWN"/>
      <com.izforge.izpack.panels.HTMLLicencePanel id="UNKNOWN"/>
      <com.izforge.izpack.panels.TargetPanel id="UNKNOWN">
        <installpath>$out</installpath>
      </com.izforge.izpack.panels.TargetPanel>
      <com.izforge.izpack.panels.InstallPanel id="UNKNOWN"/>
      <com.izforge.izpack.panels.SimpleFinishPanel id="UNKNOWN"/>
    </AutomatedInstallation>
    EOF

    java -jar "$src" automated-install.xml || true

    if [ -z "$(find "$out" -mindepth 1 -print -quit)" ]; then
      echo "BCVTB installer did not produce any files" >&2
      exit 1
    fi

    chmod -R u+rwX,go+rX "$out"
    if [ -d "$out/bin" ]; then
      find "$out/bin" -type f -exec chmod +x {} \;
      patchShebangs "$out/bin"
      for exe in "$out/bin/bcvtb" "$out/bin/linkBCVTB.sh" "$out/bin/runDymola.sh" "$out/bin/setDevelopmentEnvironment.sh"; do
        if [ -f "$exe" ]; then
          wrapProgram "$exe" --prefix PATH : "${jdk}/bin"
        fi
      done
    fi

    runHook postInstall
  '';

  meta = {
    description = "Building Controls Virtual Test Bed";
    homepage = "https://simulationresearch.lbl.gov/bcvtb";
    license = lib.licenses.bsd3;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
  };
}
