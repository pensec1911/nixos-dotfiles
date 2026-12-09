{ pkgs, ...}:

{
  home.packages = with pkgs; [
    # C#
    dotnet-sdk
    omnisharp-roslyn

    # C
    gdb
    clang-tools

    # python
    python3
    python3Packages.pip
    pyright

    # Java (LSP for neovim)
    jdt-language-server
    # Java IDE (unified IntelliJ; free core features, Ultimate with student license)
    jetbrains.idea
  ];

  # Java (DHBW): JDK 21 LTS, also sets JAVA_HOME
  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  # IntelliJ: XWayland instead of native Wayland (laggy here), and no embedded
  # browser (cef_server crashes in a loop; costs the Markdown preview).
  # The path contains the IDE version: adjust it after a major IDEA update.
  xdg.configFile."JetBrains/IntelliJIdea2026.2/idea64.vmoptions" = {
    force = true;   # replace the hand-written file
    text = ''
      -Dawt.toolkit.name=XToolkit
      -Dide.browser.jcef.enabled=false
    '';
  };

  # VSCodium: VS Code without MS telemetry, for showing code / pairing
  programs.vscode = {
    enable = true;
    package = pkgs.vscodium;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      redhat.java
      vscjava.vscode-java-debug
    ];
  };
}
