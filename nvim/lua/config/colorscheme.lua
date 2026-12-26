local state_dir = vim.fn.stdpath("state")
vim.fn.mkdir(state_dir, "p")
local path = state_dir .. "/colorscheme"
local theme = vim.fn.filereadable(path) == 1 and vim.fn.readfile(path)[1] or "rose-pine-main"

if not pcall(vim.cmd.colorscheme, theme) then
  vim.cmd.colorscheme("default")
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("colorscheme_persistence", { clear = true }),
  callback = function(event)
    vim.fn.writefile({ event.match }, path)
  end,
})
