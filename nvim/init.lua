vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")

local state_dir = vim.fn.stdpath("state")
vim.fn.mkdir(state_dir, "p")
local colorscheme_path = state_dir .. "/colorscheme"
local colorscheme = vim.fn.filereadable(colorscheme_path) == 1 and vim.fn.readfile(colorscheme_path)[1]
  or "rose-pine-main"

if not pcall(vim.cmd.colorscheme, colorscheme) then
  vim.cmd.colorscheme("default")
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("colorscheme_persistence", { clear = true }),
  callback = function(event)
    vim.fn.writefile({ event.match }, colorscheme_path)
  end,
})
