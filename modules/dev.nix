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
