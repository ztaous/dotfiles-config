local function in_review_tab()
  if vim.api.nvim_win_get_config(0).relative ~= "" then
    return false
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "gitsigns-diff" then
      return true
    end
  end
  return false
end

local function keep_panel_focus(buf, panel)
  -- Gitsigns installs its panel mappings after setting the filetype.
  vim.schedule(function()
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end

    local open = vim.api.nvim_buf_call(buf, function()
      return vim.fn.maparg("<S-CR>", "n", false, true).callback
    end)
    if not open then
      return
    end

    local function select_row()
      local line = vim.api.nvim_win_get_cursor(panel)[1]
      local folds = vim.b[buf].gitsigns_diff_folds or {}
      if vim.startswith(folds[line] or "", ">") then
        vim.cmd.normal({ args = { "za" }, bang = true })
      else
        open()
      end
    end

    vim.keymap.set("n", "<CR>", select_row, { buffer = buf, desc = "Open file or fold directory" })
    vim.keymap.set("n", "<LeftRelease>", function()
      local mouse = vim.fn.getmousepos()
      if mouse.winid == panel and mouse.line > 0 then
        select_row()
      end
    end, { buffer = buf, desc = "Open clicked file or fold directory" })
  end)
end

local function setup_review()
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
    group = vim.api.nvim_create_augroup("git_review_headers", { clear = true }),
    pattern = "gitsigns-diff",
    callback = function(event)
      local panel = vim.api.nvim_get_current_win()
      keep_panel_focus(event.buf, panel)
      local tab = vim.api.nvim_win_get_tabpage(panel)
      local group = vim.api.nvim_create_augroup("git_review_headers_" .. event.buf, {})
      local headers = {
        files = "%#PmenuSel# Git review · Changed files %=",
        before = "%#PmenuSel# Before %=",
        after = "%#PmenuSel# After %=",
        preview = "%#PmenuSel# Comparison %=",
      }

      local refresh = vim.schedule_wrap(function()
        if not vim.api.nvim_tabpage_is_valid(tab) then
          return
        end

        local wins = vim.api.nvim_tabpage_list_wins(tab)
        local panes, diff, labels = {}, {}, {}
        local reviewing = vim.api.nvim_win_is_valid(panel) and vim.api.nvim_win_get_buf(panel) == event.buf
        if reviewing then
          labels[panel] = headers.files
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
            labels[left], labels[right] = headers.before, headers.after
          elseif #panes == 1 then
            labels[panes[1]] = headers.preview
          end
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
      vim.api.nvim_create_autocmd("BufWipeout", {
        group = group,
        buffer = event.buf,
        once = true,
        callback = function()
          vim.api.nvim_del_augroup_by_id(group)
          refresh()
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
