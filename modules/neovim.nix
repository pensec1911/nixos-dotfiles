{ config, pkgs, lib, ...}:

{

  home.packages = with pkgs; [
    ripgrep
    fd
    fzf

    lua-language-server
    nil
    nixpkgs-fmt

    nodejs
  ];

  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    # nvim config dir is an out-of-store symlink -> don't write init.lua into it
    sideloadInitLua = true;
    withRuby = false;
    withPython3 = false;

    # Java LSP (jdtls, installed in dev.nix). Root = project marker or, for
    # loose DHBW exercise files, the file's own directory. Each root gets its
    # own jdtls workspace under ~/.cache/nvim/jdtls.
    initLua = ''
      vim.lsp.config('jdtls', {
        filetypes = { 'java' },
        root_dir = function(bufnr, on_dir)
          local markers = { '.git', 'pom.xml', 'build.gradle', 'build.gradle.kts', 'mvnw', 'gradlew' }
          on_dir(vim.fs.root(bufnr, markers) or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
        end,
        cmd = function(dispatchers, config)
          local data = vim.fn.stdpath('cache') .. '/jdtls/' .. vim.fn.sha256(config.root_dir):sub(1, 16)
          return vim.lsp.rpc.start({ 'jdtls', '-data', data }, dispatchers, { cwd = config.root_dir })
        end,
      })
      vim.lsp.enable('jdtls')
    '';
  };
}
