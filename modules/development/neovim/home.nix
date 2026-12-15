{
  osConfig,
  lib,
  pkgs,
  ...
}:

let
  mkLuaPlugin = plugin: configFile: {
    inherit plugin;
    type = "lua";
    config = builtins.readFile ./config/plugins/${configFile};
  };
in
{
  custom.development.python.extraPackages =
    ps:
    lib.optionals osConfig.custom.development.enable (
      with ps;
      [
        black
        flake8
        isort
        python-lsp-server
        rope
      ]
    );

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    extraPackages =
      with pkgs;
      [
        tree-sitter
      ]
      ++ lib.optionals osConfig.custom.development.enable (
        with pkgs;
        [
          bash-language-server
          clang-tools
          cmake
          fd
          gcc
          gnumake
          lua-language-server
          nixd
          nixfmt
          prettier
          rust-analyzer
          rustfmt
          shellcheck
          stylua
        ]
      );
    initLua =
      builtins.readFile ./config/init.lua
      + builtins.readFile ./config/keybinds.lua
      + lib.optionalString osConfig.custom.development.enable (
        builtins.readFile ./config/keybindsext.lua
      );
    plugins =
      with pkgs.vimPlugins;
      [
        (mkLuaPlugin nordic-nvim "nordic.lua")
        (mkLuaPlugin barbar-nvim "barbar.lua")
        { plugin = nvim-web-devicons; } # required by barbar.nvim
        (mkLuaPlugin better-escape-nvim "betterescape.lua")
        (mkLuaPlugin gitsigns-nvim "gitsigns.lua")
        (mkLuaPlugin hop-nvim "hop.lua")
        (mkLuaPlugin indent-blankline-nvim "ibl.lua")
        (mkLuaPlugin lualine-nvim "lualine.lua")
        (mkLuaPlugin luasnip "luasnip.lua")
        { plugin = friendly-snippets; } # required by luasnip
        (mkLuaPlugin neoscroll-nvim "neoscroll.lua")
        (mkLuaPlugin nvim-autopairs "autopairs.lua")
        {
          plugin = nvim-cmp;
          type = "lua";
          config =
            builtins.replaceStrings
              [ "-- @extended_sources@" ]
              [
                (lib.optionalString osConfig.custom.development.enable ''{ name = "nvim_lsp", max_item_count = 240 },'')
              ]
              (builtins.readFile ./config/plugins/cmp.lua);
        }
        { plugin = cmp-buffer; } # required by cmp
        { plugin = cmp-path; } # required by cmp
        { plugin = cmp_luasnip; } # required by cmp
        { plugin = cmp-cmdline; } # required by cmp
        { plugin = cmp-nvim-lua; } # required by cmp
        { plugin = lspkind-nvim; } # required by cmp
        (mkLuaPlugin nvim-colorizer-lua "colorizer.lua")
        (mkLuaPlugin nvim-surround "surround.lua")
        (mkLuaPlugin (nvim-treesitter.withPlugins (
          p: with p; [
            bash
            c
            cpp
            css
            html
            ini
            json
            latex
            lua
            make
            markdown
            nix
            python
            rust
            toml
            vim
            xml
            yaml
          ]
        )) "treesitter.lua")
        (mkLuaPlugin toggleterm-nvim "toggleterm.lua")
        (mkLuaPlugin vim-illuminate "illuminate.lua")
      ]
      ++ lib.optionals osConfig.custom.development.enable (
        with pkgs.vimPlugins;
        [
          (mkLuaPlugin conform-nvim "conform.lua")
          { plugin = cmp-nvim-lsp; } # required by cmp
          (mkLuaPlugin nvim-lilypond-suite "nvls.lua")
          (mkLuaPlugin nvim-lspconfig "lsp.lua")
          (mkLuaPlugin telescope-nvim "telescope.lua")
          { plugin = plenary-nvim; } # required by telescope
          { plugin = telescope-fzf-native-nvim; } # required by telescope
        ]
      );
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
    withNodeJs = true;
    withPython3 = true;
    withRuby = false;
  };
}
