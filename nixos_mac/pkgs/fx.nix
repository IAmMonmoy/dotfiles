{ lib
, stdenvNoCC
, fetchurl
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "fx";
  version = "0.0.21";

  # This repository targets Apple Silicon macOS. The upstream release tarball
  # contains the prebuilt arm64 Mach-O binary, license, and notices.
  src = fetchurl {
    url = "https://github.com/vercel-labs/fx/releases/download/v${finalAttrs.version}/fx-macos-aarch64.tar.gz";
    hash = "sha256-ofeZy3jUMZjeIKoeykkv28yaKR2/oksqGDovgPqB0+s=";
  };

  dontConfigure = true;
  dontBuild = true;
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/share/licenses/fx" "$out/share/doc/fx"
    install -m755 fx "$out/bin/fx"
    install -m644 LICENSE "$out/share/licenses/fx/LICENSE"
    install -m644 THIRD_PARTY_NOTICES.md "$out/share/doc/fx/THIRD_PARTY_NOTICES.md"

    runHook postInstall
  '';

  meta = {
    description = "Tiny, open, native coding agent";
    homepage = "https://fx.sh/";
    changelog = "https://github.com/vercel-labs/fx/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-darwin" ];
    mainProgram = "fx";
  };
})
