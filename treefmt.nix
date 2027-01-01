{
  projectRootFile = "flake.nix";
  settings.global.excludes = [
    "docs/example.svg"
    "tests/*/ref/*"
  ];

  programs.typos.enable = true;
  programs.typstyle.enable = true;
  programs.tombi.enable = true;

  programs.rumdl-check.enable = true;
  settings.formatter.rumdl-check.options = [
    "--no-cache"
    "--disable=MD013"
    "--unfixable=MD001,MD014,MD025,MD026,MD040"
  ];

  programs.nixfmt = {
    enable = true;
    strict = true;
    priority = 1;
  };
  programs.deadnix.enable = true;
  programs.statix.enable = true;
  programs.nixf-diagnose.enable = true;
  programs.flake-edit.enable = true;

  programs.prettier = {
    enable = true;
    includes = [
      "*.yaml"
      "*.yml"
    ];
  };
  programs.yamllint = {
    enable = true;
    settings.rules.key-duplicates = "enable";
  };
  programs.actionlint.enable = true;
  programs.zizmor.enable = true;
}
