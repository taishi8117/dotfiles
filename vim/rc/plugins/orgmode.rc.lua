-- orgmode installs and highlights its own tree-sitter grammar; no nvim-treesitter setup needed.
require('orgmode').setup({
    org_agenda_files = { '~/Dropbox/dotdata/orgfiles/**/*' },
    org_default_notes_file = '~/Dropbox/dotdata/orgfiles/default.org',
})
