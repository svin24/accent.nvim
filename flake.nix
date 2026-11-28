{
  description = "accent.nvim: a mostly monochrome Neovim colorscheme with one accent color";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;

      mkPlugin =
        pkgs:
        pkgs.vimUtils.buildVimPlugin {
          pname = "accent.nvim";
          version = self.shortRev or self.dirtyShortRev or "dirty";
          src = self;
        };
    in
    {
      packages = forAllSystems (system: rec {
        accent-nvim = mkPlugin nixpkgs.legacyPackages.${system};
        default = accent-nvim;
      });

      # Adds pkgs.vimPlugins.accent-nvim, e.g. for home-manager's programs.neovim.
      overlays.default = final: prev: {
        vimPlugins = prev.vimPlugins // {
          accent-nvim = mkPlugin final;
        };
      };

      # nixvim:
      #   imports = [ inputs.accent-nvim.nixvimModules.default ];
      #   colorschemes.accent = {
      #     enable = true;
      #     settings = { accent_color = "orange"; no_bg = true; };
      #   };
      nixvimModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.colorschemes.accent;
        in
        {
          options.colorschemes.accent = {
            enable = lib.mkEnableOption "accent.nvim";
            package = lib.mkOption {
              type = lib.types.package;
              default = mkPlugin pkgs;
              defaultText = lib.literalMD "accent.nvim built from this flake";
              description = "The accent.nvim package to use.";
            };
            settings = lib.mkOption {
              type = with lib.types; attrsOf anything;
              default = { };
              example = {
                accent_color = "orange";
                no_bg = true;
                harmony = "triadic";
              };
              description = ''
                Options passed to `require('accent').setup()`, see the README.
                Use `lib.generators.mkLuaInline` for Lua functions such as `overrides`.
              '';
            };
          };

          config = lib.mkIf cfg.enable {
            extraPlugins = [ cfg.package ];
            # setup() must run before nixvim's `colorscheme` command, which is
            # emitted between extraConfigLuaPre and extraConfigLua.
            extraConfigLuaPre = ''
              require('accent').setup(${lib.generators.toLua { } cfg.settings})
            '';
            colorscheme = lib.mkDefault "accent";
          };
        };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
