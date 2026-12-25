local headers = {
  files = "%#PmenuSel# Git review · Changed files %=",
  before = "%#GitReviewBefore# BEFORE %=",
  after = "%#GitReviewAfter# AFTER %=",
  preview = "%#PmenuSel# Comparison %=",
}

local panel_width = 34
local file_list_toggles = {}

local function in_review_tab()
  return vim.t.git_review == true and vim.api.nvim_win_get_config(0).relative == ""
end

local function setup_review_keys(buf, panel)
  -- Gitsigns installs its panel mappings after setting the filetype.
  vim.schedule(function()
    if not vim.api.nvim_win_is_valid(panel) or vim.api.nvim_win_get_buf(panel) ~= buf then
      return
    end
    local mappings = vim.api.nvim_buf_call(buf, function()
      if vim.g.mapleader == " " and vim.fn.maparg("<Space>", "n", false, true).buffer == 1 then
        vim.keymap.del("n", "<Space>", { buffer = buf })
      end
      return {
        open = vim.fn.maparg("<CR>", "n", false, true),
        preview = vim.fn.maparg("<S-CR>", "n", false, true),
      }
    end)
    if type(mappings.open.callback) ~= "function" or type(mappings.preview.callback) ~= "function" then
      return
    end

    local function select_entry()
      local view = vim.fn.winsaveview()
      if view.lnum > 1 and vim.fn.foldlevel(view.lnum) > 0 then
        -- Find the start of the next fold without relying on the file list's format.
        vim.api.nvim_win_set_cursor(panel, { view.lnum - 1, 0 })
        vim.cmd("silent keepjumps normal! zj")
        local is_directory = vim.fn.line(".") == view.lnum
        vim.fn.winrestview(view)
        if is_directory then
          mappings.open.callback()
          return
        end
      end
      mappings.preview.callback()
    end

    vim.keymap.set("n", "<CR>", select_entry, { buffer = buf, desc = "Preview file or toggle directory" })
    vim.keymap.set("n", "<LeftRelease>", function()
      local mouse = vim.fn.getmousepos()
      if mouse.winid == panel and mouse.line > 0 then
        select_entry()
      end
    end, { buffer = buf, desc = "Preview clicked file or toggle directory" })
  end)
end

local function stack_panes(before, after)
  local before_pos, after_pos = vim.api.nvim_win_get_position(before), vim.api.nvim_win_get_position(after)
  if before_pos[1] == after_pos[1] then
    vim.api.nvim_win_set_config(after, { split = "below", win = before })
  end
end

local function clear_review_header(win)
  local options = vim.wo[win][0]
  if not vim.tbl_contains(headers, options.winbar) then
    return
  end
  if options.diff then
    local scrollopt = vim.o.scrollopt
    vim.api.nvim_win_call(win, vim.cmd.diffoff)
    vim.o.scrollopt = scrollopt
  end
  options.winbar = ""
end

local function set_header_colors()
  local background = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
  for header, source in pairs({ GitReviewBefore = "Removed", GitReviewAfter = "Added" }) do
    local color = vim.api.nvim_get_hl(0, { name = source, link = false }).fg
    vim.api.nvim_set_hl(0, header, { fg = color, bg = background, reverse = true, bold = true })
  end
end

return function()
  local review_group = vim.api.nvim_create_augroup("git_review_headers", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", { group = review_group, callback = set_header_colors })
  vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "TabNewEntered" }, {
    group = review_group,
    callback = function()
      if not in_review_tab() then
        clear_review_header(vim.api.nvim_get_current_win())
      end
    end,
  })

  vim.api.nvim_create_user_command("GitReviewClose", function(command)
    if not in_review_tab() then
      return
    end
    if #vim.api.nvim_list_tabpages() == 1 then
      vim.cmd.tabnew()
      vim.cmd.tabprevious()
    end
    vim.cmd.tabclose({ bang = command.bang })
  end, { bang = true, desc = "Close the Git review tab" })

  vim.api.nvim_create_user_command("GitReviewToggleFiles", function()
    local toggle = file_list_toggles[vim.api.nvim_get_current_tabpage()]
    if toggle then
      toggle()
    end
  end, { desc = "Hide or show the changed-file list" })

  vim.keymap.set("n", "q", function()
    return in_review_tab() and "<Cmd>GitReviewClose<CR>" or "q"
  end, { expr = true, desc = "Close Git review or record macro" })

  for _, key in ipairs({ "q", "quit" }) do
    vim.keymap.set("ca", key, function()
      if vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == key and in_review_tab() then
        return "GitReviewClose"
      end
      return key
    end, { expr = true })
  end

  vim.api.nvim_create_autocmd("FileType", {
    group = review_group,
    pattern = "gitsigns-diff",
    callback = function(event)
      local panel = vim.api.nvim_get_current_win()
      if vim.api.nvim_win_get_buf(panel) ~= event.buf then
        return
      end
      setup_review_keys(event.buf, panel)
      local tab = vim.api.nvim_win_get_tabpage(panel)
      vim.t[tab].git_review = true
      local group = vim.api.nvim_create_augroup("git_review_" .. event.buf, { clear = true })
      local pair
      local width, alone = panel_width, true
      vim.wo[panel][0].winfixwidth = true

      file_list_toggles[tab] = function()
        if alone or not vim.api.nvim_win_is_valid(panel) then
          return
        end
        local current = vim.api.nvim_win_get_width(panel)
        if current == 1 then
          vim.api.nvim_win_set_width(panel, width)
          vim.api.nvim_set_current_win(panel)
          return
        end
        width = current
        vim.api.nvim_win_set_width(panel, 1)
        if vim.api.nvim_get_current_win() == panel then
          vim.cmd.wincmd("b")
        end
      end

      local refresh = vim.schedule_wrap(function()
        pair = nil
        if not vim.api.nvim_win_is_valid(panel) or vim.api.nvim_win_get_buf(panel) ~= event.buf then
          return
        end

        local wins = vim.api.nvim_tabpage_list_wins(tab)
        local panes, diff = {}, {}
        for _, win in ipairs(wins) do
          local filetype = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
          if win ~= panel and filetype ~= "NvimTree" and vim.api.nvim_win_get_config(win).relative == "" then
            table.insert(panes, win)
            if vim.wo[win].diff then
              table.insert(diff, win)
            end
          end
        end
        if #panes == 0 then
          alone = true
        elseif alone then
          vim.api.nvim_win_set_width(panel, width)
          alone = false
        elseif vim.api.nvim_win_get_width(panel) > 1 then
          width = vim.api.nvim_win_get_width(panel)
        end
        local labels = { [panel] = headers.files }
        if #diff == 2 then
          table.sort(diff, function(first, second)
            local a, b = vim.api.nvim_win_get_position(first), vim.api.nvim_win_get_position(second)
            return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2])
          end)
          stack_panes(diff[1], diff[2])
          pair = diff
          labels[diff[1]], labels[diff[2]] = headers.before, headers.after
        elseif #panes == 1 then
          labels[panes[1]] = headers.preview
        end
        for _, win in ipairs(wins) do
          local options = vim.wo[win][0]
          if options.winbar ~= labels[win] and (labels[win] or vim.tbl_contains(headers, options.winbar)) then
            options.winbar = labels[win] or ""
          end
        end
      end)

      -- Run after Gitsigns switches the preview buffers and enables diff mode.
      vim.api.nvim_create_autocmd({ "BufWinEnter", "WinClosed" }, {
        group = group,
        callback = refresh,
      })
      vim.api.nvim_create_autocmd("WinScrolled", {
        group = group,
        callback = function()
          if not pair or vim.api.nvim_get_current_tabpage() ~= tab then
            return
          end

          local scrolled
          for _, win in ipairs(pair) do
            if not vim.api.nvim_win_is_valid(win) or not vim.wo[win].diff then
              return
            end
            local change = vim.v.event[tostring(win)]
            if change and (change.topline ~= 0 or change.topfill ~= 0) then
              if scrolled then
                return
              end
              scrolled = win
            end
          end

          -- Neovim skips scroll binding when the mouse scrolls an unfocused window.
          if scrolled and scrolled ~= vim.api.nvim_get_current_win() then
            vim.api.nvim_win_call(scrolled, vim.cmd.syncbind)
          end
        end,
      })
      vim.api.nvim_create_autocmd("BufWipeout", {
        group = group,
        buffer = event.buf,
        once = true,
        callback = function()
          vim.api.nvim_del_augroup_by_id(group)
          pair = nil
          file_list_toggles[tab] = nil
          if vim.api.nvim_tabpage_is_valid(tab) then
            vim.t[tab].git_review = nil
          end
          vim.schedule(function()
            if vim.api.nvim_tabpage_is_valid(tab) and not vim.t[tab].git_review then
              for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
                clear_review_header(win)
              end
            end
          end)
        end,
      })
      refresh()
    end,
  })
end
