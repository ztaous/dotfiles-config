#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"
export XDG_DATA_HOME="$work" XDG_STATE_HOME="$work" XDG_CONFIG_HOME="$work" XDG_CACHE_HOME="$work"
export NVIM_LOG_FILE="$work/nvim.log" REVIEW_ROOT="$root/nvim"
git init -q -b main "$work/repo"
cd "$work/repo"
git config user.name Test
git config user.email test@example.invalid
git commit -qm base --allow-empty
git update-ref refs/remotes/origin/main "$(git commit-tree 'HEAD^{tree}' -p HEAD -m 'advance remote')"
git switch -qc dev
git commit -qm development --allow-empty
git switch -qc fix/example
git commit -qm fix --allow-empty

nvim --headless -u NONE -i NONE -n --noplugin -l - <<'LUA'
vim.opt.rtp:prepend(vim.env.REVIEW_ROOT)
local plugin = require("plugins.git")[1]
local comparison, selected, select_default, choice
package.loaded.gitsigns = { diff = function(base) comparison = base end }
package.loaded["telescope.actions"] = {
  select_default = { replace = function(_, fn) select_default = fn end },
  close = function() end,
}
package.loaded["telescope.actions.state"] = { get_selected_entry = function() return selected end }
package.loaded["telescope.config"] = { values = { generic_sorter = function() end } }
package.loaded["telescope.finders"] = { new_table = function(opts)
  local labels, entry = {}, nil
  for i, target in ipairs(opts.results) do
    local item = opts.entry_maker(target)
    assert(not labels[item.ordinal], "ambiguous target " .. item.ordinal)
    labels[item.ordinal] = true
    if choice == target.ref or (not choice and i == 1) then entry = item end
  end
  return assert(entry)
end }
package.loaded["telescope.pickers"] = { new = function(_, opts)
  return { find = function()
    selected = opts.finder
    opts.attach_mappings(1)
    select_default()
  end }
end }
local function git(...)
  local result = vim.system({ "git", ... }):wait()
  assert(result.code == 0, result.stderr)
  return vim.trim(result.stdout)
end
local keys = {}
for _, mapping in ipairs(plugin.keys) do
  keys[mapping[1]] = mapping[2]
end
local function check(key, expected)
  comparison = nil
  keys["<leader>" .. key]()
  assert(comparison == expected, ("%s: expected %s, got %s"):format(key, expected, comparison))
end
local dev, main = git("rev-parse", "dev"), git("rev-parse", "main")
check("gR", main)
check("gP", dev)
git("branch", "origin/main", "dev")
choice = "refs/remotes/origin/main"
check("gP", main)
choice = nil
check("gP", main)
choice = "refs/heads/origin/main"
check("gP", dev)
choice = nil
check("gP", dev)
assert(selected.value.ref == "refs/heads/origin/main")
git("update-ref", "refs/remotes/origin/dev", "dev")
check("gR", dev)
git("update-ref", "refs/remotes/origin/fix/example", "HEAD")
check("gR", "HEAD")
git("branch", "-D", "origin/main")
git("remote", "add", "origin", ".")
git("remote", "remove", "origin")
check("gR", main)
check("gP", dev)

plugin.init()
vim.cmd.tabnew()
local panel = vim.api.nvim_get_current_win()
local buf = vim.api.nvim_get_current_buf()
vim.bo.bufhidden = "wipe"
vim.bo.filetype = "gitsigns-diff"
local previewed = false
vim.keymap.set("n", "<CR>", function() end, { buffer = buf })
vim.keymap.set("n", "<S-CR>", function() previewed = true end, { buffer = buf })
vim.opt.splitright = true
vim.cmd.vnew()
local before = vim.api.nvim_get_current_win()
assert(vim.wait(500, function() return vim.wo[before].winbar:find("Comparison") ~= nil end))
vim.cmd.diffthis()
vim.cmd.vnew()
local after = vim.api.nvim_get_current_win()
vim.cmd.diffthis()
assert(vim.wait(500, function() return vim.wo[before].winbar:find("BEFORE") ~= nil end))
assert(vim.wo[after].winbar:find("AFTER"))
assert(vim.api.nvim_win_get_position(after)[1] > vim.api.nvim_win_get_position(before)[1])
vim.api.nvim_set_current_win(panel)
vim.fn.maparg("<CR>", "n", false, true).callback()
assert(previewed)
vim.cmd.GitReviewToggleFiles()
assert(vim.api.nvim_win_get_width(panel) == 1)
assert(vim.api.nvim_get_current_win() ~= panel)
vim.cmd.GitReviewToggleFiles()
assert(vim.api.nvim_get_current_win() == panel and vim.api.nvim_win_get_width(panel) > 1)
vim.api.nvim_win_close(after, true)
assert(vim.wait(500, function() return vim.wo[before].winbar:find("Comparison") ~= nil end))
vim.cmd.GitReviewClose()
assert(#vim.api.nvim_list_tabpages() == 1 and not vim.t.git_review)
vim.cmd.GitReviewToggleFiles()
assert(vim.wo.winbar == "" and not vim.wo.diff)
LUA
echo 'Neovim review targets, keys and layout OK'
