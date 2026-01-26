-- [[ Basic Autocommands ]]
local api = vim.api

api.nvim_create_autocmd('FileType', {
  group = api.nvim_create_augroup('roblox-rojo-sourcemap', { clear = true }),
  pattern = { 'luau' },
  callback = function()
    require('utils.rojo_sourcemap').start()
  end,
})

api.nvim_create_autocmd('VimLeavePre', {
  group = api.nvim_create_augroup('roblox-rojo-sourcemap-stop', { clear = true }),
  callback = function()
    pcall(function()
      require('utils.rojo_sourcemap').stop()
    end)
  end,
})

-- Highlight on yank
api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})
