{
  pkgs,
  lib,
  dotfiles,
  ...
}:

let
  # Orca (orca.dev), the coding-agent IDE; not OrcaSlicer (orca.nix).
  # Bootstrap copy only: the app keeps itself current through its built-in
  # updater, so this version matters just for a fresh install.
  # stdenvNoCC: the phases need only shell, coreutils, and unzip.
  app = pkgs.stdenvNoCC.mkDerivation {
    pname = "orca-dev";
    version = "1.4.285";

    src = pkgs.fetchurl {
      url = "https://github.com/stablyai/orca/releases/download/v1.4.285/Orca-1.4.285-arm64-mac.zip";
      hash = "sha256-QN8WwdcE4X/eOEriEc8EUfzU1UpOmk5IqP6TutIBUtw=";
    };

    sourceRoot = "Orca.app";

    nativeBuildInputs = [ pkgs.unzip ];

    # The bundle is signed and notarized; fixup (strip, patchShebangs)
    # would rewrite files and invalidate the signature.
    dontFixup = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/Applications/Orca.app"
      cp -R . "$out/Applications/Orca.app"

      runHook postInstall
    '';

    meta = {
      description = "IDE for orchestrating parallel coding agents across worktrees";
      homepage = "https://orca.dev";
      license = pkgs.lib.licenses.mit;
      platforms = [ "aarch64-darwin" ];
      sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
    };
  };
in
{
  # Install only when missing and never replace an existing bundle: the
  # app's updater owns upgrades, and a store copy would downgrade it.
  home.activation.installOrcaDev = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dst="/Applications/Orca.app"
    if [[ ! -e "$dst" ]]; then
      # Store copies are read-only; the updater needs to rewrite the
      # bundle in place, so keep the installed copy writable.
      chmod -R u+w "$dst.new" 2>/dev/null || true
      rm -rf "$dst.new"
      cp -R "${app}/Applications/Orca.app" "$dst.new"
      chmod -R u+w "$dst.new"
      mv "$dst.new" "$dst"
    fi
  '';

  # Orca's Claude command (Settings > Agents > Claude > Command points here).
  # In repos whose committed Claude setup bots must not run with, it starts
  # Claude with user settings only; everywhere else it runs claude unchanged.
  home.file.".local/bin/orca-claude" = {
    source = "${dotfiles}/orca/bin/orca-claude";
    executable = true;
  };
}
