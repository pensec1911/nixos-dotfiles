# LaTeX for office work (letters, documents) and studies (papers, theses).
# scheme-medium as the base; add missing CTAN packages to the list below.
{ pkgs, ... }:

let
  tex = pkgs.texlive.combine {
    inherit (pkgs.texlive)
      scheme-medium
      collection-langgerman # babel-german, German hyphenation
      koma-script           # scrartcl / scrreprt / scrbook, scrlttr2 for letters
      biblatex
      biber
      csquotes
      latexmk;
  };
in
{
  home.packages = [
    tex
    pkgs.texlab # LaTeX language server for nvim
  ];
}
