{
  pkgs,
  lib,
  ...
}:

let
  # Bootstrap copy only: the app keeps itself current through its built-in
  # updater, so this version matters just for a fresh install.
  # stdenvNoCC: the phases need only shell, coreutils, and unzip.
  app = pkgs.stdenvNoCC.mkDerivation {
    pname = "cc-switch";
    version = "4.0.25";

    src = pkgs.fetchurl {
      url = "https://github.com/farion1231/cc-switch/releases/download/v4.0.25/CC-Switch-v4.0.25-macOS.zip";
      hash = "sha256-I0IUCL/t8kYAvYG3x/+4ax9FZW+kv3EXPf6uShlepzQ=";
    };

    # The bundle name has a space, so copy it explicitly instead of
    # relying on sourceRoot.
    sourceRoot = ".";

    nativeBuildInputs = [ pkgs.unzip ];

    # The bundle is signed and notarized; fixup (strip, patchShebangs)
    # would rewrite files and invalidate the signature.
    dontFixup = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/Applications"
      cp -R "CC Switch.app" "$out/Applications/"

      runHook postInstall
    '';

    meta = {
      description = "Provider and config switcher for Claude Code, Codex, and Gemini CLI";
      homepage = "https://github.com/farion1231/cc-switch";
      license = pkgs.lib.licenses.mit;
      platforms = [ "aarch64-darwin" ];
      sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
    };
  };
in
{
  # Install only when missing and never replace an existing bundle: the
  # app's updater owns upgrades, and a store copy would downgrade it.
  # User data lives in ~/.cc-switch, which this never touches.
  home.activation.installCCSwitch = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dst="/Applications/CC Switch.app"
    if [[ ! -e "$dst" ]]; then
      # Store copies are read-only; the updater needs to rewrite the
      # bundle in place, so keep the installed copy writable.
      chmod -R u+w "$dst.new" 2>/dev/null || true
      rm -rf "$dst.new"
      cp -R "${app}/Applications/CC Switch.app" "$dst.new"
      chmod -R u+w "$dst.new"
      mv "$dst.new" "$dst"
    fi
  '';
}
