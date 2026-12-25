local M = {}

local function git(cwd, ...)
  local result = vim.system({ "git", ... }, { cwd = cwd, text = true }):wait()
  return result.code == 0 and vim.trim(result.stdout) or nil
end

local function review_directory()
  local file = vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) or ""
  return vim.fs.root(vim.uv.fs_realpath(file) or file, ".git") or vim.fn.getcwd()
end

local function local_default_base(cwd)
  local current = git(cwd, "branch", "--show-current")
  for _, branch in ipairs({ "main", "master" }) do
    local base = branch ~= current and git(cwd, "merge-base", "HEAD", "refs/heads/" .. branch)
    if base then
      return base, branch
    end
  end
end

function M.unpushed()
  local cwd = review_directory()
  local unpushed = git(cwd, "rev-list", "--first-parent", "HEAD", "--not", "--remotes")
  local oldest = unpushed and unpushed:match("%x+$")
  local base = oldest and git(cwd, "rev-parse", "--verify", "--quiet", oldest .. "^")
  if not base and unpushed ~= "" then
    local branch
    base, branch = local_default_base(cwd)
    if base then
      vim.notify("No pushed commit to compare with. Comparing with local " .. branch .. ".", vim.log.levels.WARN)
    else
      vim.notify("No pushed commit to compare with. Showing uncommitted changes only.", vim.log.levels.WARN)
    end
  end
  require("gitsigns").diff(base or "HEAD")
end

local function review_targets(cwd, branch, default, saved)
  local format = "--format=%(refname) %(ahead-behind:HEAD) %(symref)"
  local targets, pushed = {}, branch == ""
  local refs = git(cwd, "for-each-ref", format, "refs/remotes", "refs/heads") or ""
  for line in vim.gsplit(refs, "\n") do
    local ref, extra, commits = line:match("^(%S+) (%d+) (%d+) ?$")
    local remote = ref and ref:match("^refs/remotes/(.+)$")
    local local_name = ref and ref:match("^refs/heads/(.+)$")
    if remote and remote ~= default and remote:match("/(.+)$") == branch then
      pushed = true
    elseif remote or (local_name and local_name ~= branch) then
      table.insert(targets, {
        name = remote or "local: " .. local_name,
        ref = ref,
        extra = tonumber(extra),
        commits = tonumber(commits),
      })
    end
  end

  local function rank(target)
    if target.ref == saved then
      return -1
    end
    return pushed and target.commits == 0 and math.huge or target.commits
  end
  table.sort(targets, function(a, b)
    if rank(a) ~= rank(b) then
      return rank(a) < rank(b)
    end
    if (a.name == default) ~= (b.name == default) then
      return a.name == default
    end
    return a.extra < b.extra
  end)
  return targets
end

local function pick_target(targets, on_choice)
  local actions = require("telescope.actions")
  require("telescope.pickers")
    .new({}, {
      prompt_title = "Compare with which branch?",
      finder = require("telescope.finders").new_table({
        results = targets,
        entry_maker = function(target)
          local display = ("%s (commits to review: %d)"):format(target.name, target.commits)
          return { value = target, display = display, ordinal = target.name }
        end,
      }),
      sorter = require("telescope.config").values.generic_sorter({}),
      attach_mappings = function(prompt)
        actions.select_default:replace(function()
          local entry = require("telescope.actions.state").get_selected_entry()
          actions.close(prompt)
          if entry then
            on_choice(entry.value)
          end
        end)
        return true
      end,
    })
    :find()
end

function M.branch()
  local cwd = review_directory()
  local branch = git(cwd, "branch", "--show-current") or ""
  local default = git(cwd, "rev-parse", "--abbrev-ref", "origin/HEAD")
    or ((branch == "main" or branch == "master") and "origin/" .. branch)
  local setting = "branch." .. branch .. ".reviewTarget"

  local function review(target)
    local base = target and git(cwd, "merge-base", "HEAD", target)
    if not base then
      vim.notify("No branch to compare with.", vim.log.levels.WARN)
      return
    end
    require("gitsigns").diff(base, function(err)
      if not err then
        vim.notify("Compared with " .. target)
      end
    end)
  end

  local saved = git(cwd, "config", "--get", setting)
  local targets = review_targets(cwd, branch, default, saved)
  if #targets == 0 then
    local _, local_default = local_default_base(cwd)
    review(default or local_default)
  elseif #targets == 1 then
    review(targets[1].ref)
  else
    pick_target(targets, function(target)
      if branch ~= "" then
        git(cwd, "config", setting, target.ref)
      end
      review(target.ref)
    end)
  end
end

return M
