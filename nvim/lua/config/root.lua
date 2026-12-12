local M = {}

local markers = {
  ".git",
  "package.json",
  "pyproject.toml",
  "go.mod",
  "Cargo.toml",
  "CMakeLists.txt",
}

function M.get(bufnr)
  bufnr = bufnr or 0
  if vim.bo[bufnr].filetype == "NvimTree" then
    local ok, tree = pcall(require, "nvim-tree.core")
    if ok then
      return tree.get_cwd() or vim.fn.getcwd()
    end
  end
  local name = vim.api.nvim_buf_get_name(bufnr)
  if name == "" or vim.bo[bufnr].buftype ~= "" then
    return vim.fn.getcwd(0, 0)
  end
  local dir = vim.fs.dirname(name)
  return vim.fs.root(dir, markers) or dir
end

return M
