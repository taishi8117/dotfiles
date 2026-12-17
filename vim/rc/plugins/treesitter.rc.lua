-- nvim-treesitter 'main' branch API (the old 'master' branch breaks on Neovim >= 0.12).
-- Same parsers as before; 'org' is installed by orgmode itself. install() is async
-- and skips parsers that are already installed.
require('nvim-treesitter').install {
  "c", "lua", "vim", "javascript", "typescript",
  "bash", "css", "dockerfile", "go", "html", "jq", "make", "markdown", "markdown_inline",
  "python", "regex", "rust", "toml", "yaml", "solidity", "sql", "terraform",
}

-- highlight = { enable = true }: start treesitter highlighting wherever a parser exists.
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})
