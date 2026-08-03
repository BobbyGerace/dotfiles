local map = require('util').map

-- Neoformat's bundled fantomas definition uses `--stdin`, which fantomas 7 removed.
-- Format the temp file in place instead and let neoformat read it back.
vim.g.neoformat_fsharp_fantomas = {
  exe = 'fantomas',
  args = {},
  replace = 1,
}

map("n", "<leader>df", ':Neoformat<CR>', 'format file')
