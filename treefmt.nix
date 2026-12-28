{
  projectRootFile = "flake.nix";

  settings.global.excludes = [
    ".envrc"
    "docs/example.svg"
    "docs/manual.pdf"
    "tests/*/ref/*"
  ];

  programs.mdformat.enable = true;
  programs.nixfmt.enable = true;
  programs.taplo.enable = true;
  programs.typos.enable = true;
  programs.typstyle.enable = true;
}
