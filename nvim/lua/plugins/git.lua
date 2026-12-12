local headers = {
  files = "%#PmenuSel# Git review · Changed files %=",
  before = "%#PmenuSel# BEFORE %=",
  after = "%#PmenuSel# AFTER %=",
  preview = "%#PmenuSel# Comparison %=",
}

local function in_review_tab()
  return vim.t.git_review == true and vim.api.nvim_win_get_config(0).relative == ""
end

local function setup_review_keys(buf, panel)
  -- Gitsigns installs its panel mappings after setting the filetype.
  vim.schedule(function()
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    if vim.g.mapleader == " " then
      pcall(vim.keymap.del, "n", "<Space>", { buffer = buf })
    end
    local preview = vim.api.nvim_buf_call(buf, function()
      return vim.fn.maparg("<S-CR>", "n", false, true).buffer == 1
    end)
    if not preview then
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
          vim.cmd("normal! za")
          return
        end
      end
      vim.api.nvim_feedkeys(vim.keycode("<S-CR>"), "im", false)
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

local function setup_review()
  local review_group = vim.api.nvim_create_augroup("git_review_headers", { clear = true })
  vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "TabNewEntered" }, {
    group = review_group,
    callback = function()
      local options = vim.wo[vim.api.nvim_get_current_win()][0]
      if vim.tbl_contains(headers, options.winbar) and not in_review_tab() then
        if options.diff then
          local scrollopt = vim.o.scrollopt
          vim.cmd.diffoff()
          vim.o.scrollopt = scrollopt
        end
        options.winbar = ""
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
      setup_review_keys(event.buf, panel)
      local tab = vim.api.nvim_win_get_tabpage(panel)
      vim.t[tab].git_review = true
      local group = vim.api.nvim_create_augroup("git_review_headers_" .. tab, { clear = true })
      local pair

      local refresh = vim.schedule_wrap(function()
        pair = nil
        if not vim.api.nvim_tabpage_is_valid(tab) then
          return
        end

        local wins = vim.api.nvim_tabpage_list_wins(tab)
        local panes, diff, labels = {}, {}, {}
        if vim.api.nvim_win_is_valid(panel) and vim.api.nvim_win_get_buf(panel) == event.buf then
          labels[panel] = headers.files
        end
        for _, win in ipairs(wins) do
          local filetype = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
          if win ~= panel and filetype ~= "NvimTree" and vim.api.nvim_win_get_config(win).relative == "" then
            table.insert(panes, win)
            if vim.wo[win].diff then
              table.insert(diff, win)
            end
          end
        end
        if #diff == 2 then
          local left, right = diff[1], diff[2]
          if vim.api.nvim_win_get_position(left)[2] > vim.api.nvim_win_get_position(right)[2] then
            left, right = right, left
          end
          pair = { left, right }
          labels[left], labels[right] = headers.before, headers.after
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
      vim.api.nvim_create_autocmd("TabClosed", {
        group = group,
        callback = function()
          if not vim.api.nvim_tabpage_is_valid(tab) then
            vim.api.nvim_del_augroup_by_id(group)
          end
        end,
      })
      refresh()
    end,
  })
end

return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = "Gitsigns",
    init = setup_review,
    keys = {
      {
        "]c",
        function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            require("gitsigns").nav_hunk("next")
          end
        end,
        desc = "Next Git hunk",
      },
      {
        "[c",
        function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            require("gitsigns").nav_hunk("prev")
          end
        end,
        desc = "Previous Git hunk",
      },
      {
        "<leader>gh",
        function()
          require("gitsigns").preview_hunk()
        end,
        desc = "Git hunk preview",
      },
      {
        "<leader>gs",
        function()
          require("gitsigns").stage_hunk()
        end,
        desc = "Git stage hunk",
      },
      {
        "<leader>gS",
        function()
          require("gitsigns").stage_buffer()
        end,
        desc = "Git stage file",
      },
      {
        "<leader>gr",
        function()
          require("gitsigns").reset_hunk()
        end,
        desc = "Git reset hunk",
      },
      { "<leader>gd", "<cmd>vertical Gitsigns diffthis<cr>", desc = "Git: diff file" },
      { "<leader>gD", "<cmd>Gitsigns diff HEAD<cr>", desc = "Git: review repository changes" },
      { "<leader>gB", "<cmd>Gitsigns blame<cr>", desc = "Git: blame" },
    },
  },
}
