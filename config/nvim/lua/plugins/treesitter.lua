-- New language: :TSInstall <lang>, then reopen the buffer.
-- List here to also install on fresh machines.
require('nvim-treesitter').install({ 'elixir', 'heex', 'eex', 'gdscript', 'gdshader', 'godot_resource' })

-- Highlight any filetype with an installed parser; others keep regex syntax
vim.api.nvim_create_autocmd('FileType', {
  callback = function() pcall(vim.treesitter.start) end,
})
