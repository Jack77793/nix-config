{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  devEnabled = config.custom.development.enable;

  mkLuaPlugin = plugin: configFile: {
    inherit plugin;
    type = "lua";
    config = builtins.readFile ./config/plugins/${configFile};
  };

  extraPackages =
    with pkgs;
    [
      tree-sitter
    ]
    ++ lib.optionals devEnabled (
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

  wrappedNeovim = pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
    luaRcContent =
      builtins.readFile ./config/init.lua
      + builtins.readFile ./config/keybinds.lua
      + lib.optionalString devEnabled (builtins.readFile ./config/keybindsext.lua);
    plugins =
      with pkgs.vimPlugins;
      [
        (mkLuaPlugin nordic-nvim "nordic.lua")
        (mkLuaPlugin barbar-nvim "barbar.lua")
        nvim-web-devicons # required by barbar.nvim
        (mkLuaPlugin better-escape-nvim "betterescape.lua")
        (mkLuaPlugin gitsigns-nvim "gitsigns.lua")
        (mkLuaPlugin hop-nvim "hop.lua")
        (mkLuaPlugin indent-blankline-nvim "ibl.lua")
        (mkLuaPlugin lualine-nvim "lualine.lua")
        (mkLuaPlugin luasnip "luasnip.lua")
        friendly-snippets # required by luasnip
        (mkLuaPlugin neoscroll-nvim "neoscroll.lua")
        (mkLuaPlugin nvim-autopairs "autopairs.lua")
        {
          plugin = nvim-cmp;
          type = "lua";
          config =
            builtins.replaceStrings
              [ "-- @extended_sources@" ]
              [ (lib.optionalString devEnabled ''{ name = "nvim_lsp", max_item_count = 240 },'') ]
              (builtins.readFile ./config/plugins/cmp.lua);
        }
        cmp-buffer # required by cmp
        cmp-path # required by cmp
        cmp_luasnip # required by cmp
        cmp-cmdline # required by cmp
        cmp-nvim-lua # required by cmp
        lspkind-nvim # required by cmp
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
      ++ lib.optionals devEnabled (
        with pkgs.vimPlugins;
        [
          (mkLuaPlugin conform-nvim "conform.lua")
          cmp-nvim-lsp # required by cmp
          (mkLuaPlugin nvim-lilypond-suite "nvls.lua")
          (mkLuaPlugin nvim-lspconfig "lsp.lua")
          (mkLuaPlugin telescope-nvim "telescope.lua")
          plenary-nvim # required by telescope
          telescope-fzf-native-nvim # required by telescope
        ]
      );
    viAlias = true;
    vimAlias = true;
    waylandSupport = _class == "nixos";
    withNodeJs = true;
    withPython3 = true;
    withRuby = false;
    wrapRc = true;
    wrapperArgs = [
      "--suffix"
      "PATH"
      ":"
      (lib.makeBinPath extraPackages)
    ];
  };

  vimdiffWrapper = pkgs.writeShellScriptBin "vimdiff" ''
    exec ${wrappedNeovim}/bin/nvim -d "$@"
  '';
in
lib.mkMerge [
  {
    custom.development.python.extraPackages =
      ps:
      lib.optionals devEnabled (
        with ps;
        [
          black
          flake8
          isort
          python-lsp-server
          rope
        ]
      );

    home-manager.users.${config.custom.mainUser}.home = {
      packages = [
        wrappedNeovim
        vimdiffWrapper
      ];
      sessionVariables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
      };
    };
  }
  (lib.optionalAttrs (_class == "nixos") {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };
  })
]
