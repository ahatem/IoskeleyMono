{
  description = "Ioskeley Mono: an Iosevka build that mimics Berkeley Mono";

  inputs.nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1";

  outputs =
    { self, nixpkgs }:
    let
      version = "2.2.0";

      # Attribute and package names match nixpkgs' `ioskeley-mono.*`.
      # Prebuilt release archives. Bump `version` and these hashes on release:
      #   nix store prefetch-file https://github.com/ahatem/IoskeleyMono/releases/download/v<version>/<name>.zip
      variants = {
        standard = {
          pname = "ioskeley-mono";
          zip = "IoskeleyMono";
          hash = "sha256-7DF2D4Yoa8DvbrthEP3+vTzVfn9WEsScKHD/pg+kuvs=";
        };
        nl = {
          pname = "ioskeley-mono-NL";
          zip = "IoskeleyMono-NL";
          hash = "sha256-GJHJj2lvTqvKJIbsbaGqVXaqk2/aXz7ySzYLSejliUg=";
        };
        term = {
          pname = "ioskeley-mono-Term";
          zip = "IoskeleyMono-Term";
          hash = "sha256-0zzJP/b7qw1lq7Bwc8qsxzn7NGmrXmLv9Fxg7BVHmJk=";
        };
        nf = {
          pname = "ioskeley-mono-NF";
          zip = "IoskeleyMono-NerdFont";
          hash = "sha256-bSFueT0+s+gMEPhfMw16TUYxfP1bDkxM1wIdHBCMFg4=";
        };
        nl-nf = {
          pname = "ioskeley-mono-NL-NF";
          zip = "IoskeleyMono-NL-NerdFont";
          hash = "sha256-LvAMG1mlhBUWsmfPgQ5SnxQIk98EyF3NHX3wlFUplQE=";
        };
        term-nf = {
          pname = "ioskeley-mono-Term-NF";
          zip = "IoskeleyMono-Term-NerdFont";
          hash = "sha256-JcYBsaVh9zy7A2aTEUiGFFGpckY3GNJedr+Gn9PVR1Q=";
        };
      };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      mkFont =
        pkgs:
        {
          pname,
          zip,
          hash,
        }:
        pkgs.stdenvNoCC.mkDerivation {
          inherit pname version;

          src = pkgs.fetchurl {
            url = "https://github.com/ahatem/IoskeleyMono/releases/download/v${version}/${zip}.zip";
            inherit hash;
          };

          nativeBuildInputs = [ pkgs.unzip ];
          sourceRoot = ".";

          installPhase = ''
            runHook preInstall
            # Plain builds ship Hinted/Unhinted copies: install only the hinted ones.
            find . -name '*.ttf' -not -path '*/Unhinted/*' \
              -exec install -Dm644 -t $out/share/fonts/truetype {} +
            runHook postInstall
          '';

          meta = {
            description = "Ioskeley Mono font (${zip})";
            homepage = "https://github.com/ahatem/IoskeleyMono";
            license = pkgs.lib.licenses.ofl;
            platforms = pkgs.lib.platforms.all;
          };
        };
    in
    {
      packages = forAllSystems (
        pkgs:
        let
          fonts = builtins.mapAttrs (_: mkFont pkgs) variants;
        in
        fonts // { default = fonts.standard; }
      );
    };
}
