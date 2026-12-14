{ pkgs, pkgs-unstable }:

# Web Engineering (Uni): HTML/CSS/JS + Angular
# Usage: nix develop ~/nixos-dotfiles#webeng
pkgs.mkShell {
  packages = with pkgs; [
    nodejs_22   # LTS, includes npm/npx
  ];

  # Angular CLI telemetry prompt off
  NG_CLI_ANALYTICS = "false";
  NPM_CONFIG_UPDATE_NOTIFIER = "false";   # npm comes from Nix, no self-update

  # npm -g cannot write to the read-only Nix store, so global installs go to
  # ~/.npm-global. angular-cli is not in nixpkgs, so install it there once.
  # Update later with: npm i -g @angular/cli@latest
  shellHook = ''
    export NPM_CONFIG_PREFIX="$HOME/.npm-global"
    export PATH="$NPM_CONFIG_PREFIX/bin:$PATH"
    if ! command -v ng >/dev/null 2>&1; then
      echo "webeng: installing @angular/cli to $NPM_CONFIG_PREFIX ..."
      npm i -g @angular/cli >/dev/null && echo "webeng: done"
    fi
    echo "webeng: node $(node --version), npm $(npm --version), ng $(ng version 2>/dev/null | sed -n 's/^Angular CLI *: *//p')"
  '';
}
