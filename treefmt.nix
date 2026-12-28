{
  projectRootFile = "flake.nix";

  settings.global.excludes = [
    ".envrc"
    "LICENSE.txt"
    "example.svg"
    "manual.pdf"
  ];

  programs.mdformat.enable = true;
  programs.nixfmt.enable = true;
  programs.taplo.enable = true;
  programs.typos.enable = true;
  programs.typstyle.enable = true;
}
