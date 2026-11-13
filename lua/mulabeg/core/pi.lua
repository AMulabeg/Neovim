local M = {}

function M.open(mode, prompt)
  if vim.fn.executable("pi") ~= 1 then
    vim.notify("Pi is not on PATH", vim.log.levels.ERROR)
    return
  end

  local cwd = vim.fn.getcwd()
  if vim.env.TMUX and vim.fn.executable("pi-tmux") == 1 then
    local args = { "pi-tmux", mode, cwd }
    if prompt and prompt ~= "" then
      table.insert(args, prompt)
    end
    local job = vim.fn.jobstart(args, {
      on_stderr = function(_, data)
        local message = table.concat(data, "\n")
        if message:match("%S") then
          vim.schedule(function()
            vim.notify(message, vim.log.levels.WARN)
          end)
        end
      end,
      on_exit = function(_, code)
        if code ~= 0 then
          vim.schedule(function()
            vim.notify("Pi launcher exited with code " .. code, vim.log.levels.ERROR)
          end)
        end
      end,
    })
    if job <= 0 then
      vim.notify("Could not start pi-tmux", vim.log.levels.ERROR)
    end
    return
  end

  -- A PTY is required: without one Pi switches to non-interactive print mode.
  local args = { "pi", "--continue" }
  if prompt and prompt ~= "" then
    vim.list_extend(args, { "--", prompt })
  end
  vim.cmd("botright vnew")
  vim.bo.bufhidden = "hide"
  vim.fn.jobstart(args, { term = true, cwd = cwd })
  vim.keymap.set("t", "<C-\\><C-n>", "<C-\\><C-n>", { buffer = true, desc = "Leave Pi terminal mode" })
  vim.cmd("startinsert")
end

function M.selection()
  -- Read the active selection, not '< and '> (which describe the previous one).
  local anchor = vim.fn.getpos("v")
  local cursor = vim.fn.getpos(".")
  local first, last = math.min(anchor[2], cursor[2]), math.max(anchor[2], cursor[2])
  local region = vim.fn.getregion(anchor, cursor, {
    type = vim.fn.mode(),
    exclusive = vim.o.selection == "exclusive",
  })
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    file = "[unsaved buffer]"
  end
  local prompt = string.format(
    "Review this selection from %s:%d-%d (current buffer contents):\n\n```%s\n%s\n```",
    file, first, last, vim.bo.filetype, table.concat(region, "\n")
  )
  vim.cmd('execute "normal! \\<Esc>"')
  M.open("popup", prompt)
end

function M.ask()
  local file = vim.api.nvim_buf_get_name(0)
  local line = vim.fn.line(".")
  vim.ui.input({ prompt = "Ask Pi about this file: " }, function(question)
    if not question or not question:match("%S") then
      return
    end
    M.open("popup", string.format("%s\n\nContext: %s:%d. Read the file from disk; unsaved edits are not included.",
      question, file ~= "" and file or "[unsaved buffer]", line))
  end)
end

function M.setup()
  vim.api.nvim_create_user_command("Pi", function(opts)
    M.open("popup", opts.args)
  end, { nargs = "*", desc = "Open Pi (tmux popup or terminal)" })
  vim.api.nvim_create_user_command("PiSplit", function(opts)
    M.open("split", opts.args)
  end, { nargs = "*", desc = "Open Pi in a side pane" })

  vim.keymap.set("n", "<leader>ap", function() M.open("popup") end, { desc = "Open Pi popup" })
  vim.keymap.set("n", "<leader>aP", function() M.open("split") end, { desc = "Open Pi side pane" })
  vim.keymap.set("x", "<leader>ap", M.selection, { desc = "Ask Pi about selection" })
  vim.keymap.set("n", "<leader>aa", M.ask, { desc = "Ask Pi about current file" })

  local group = vim.api.nvim_create_augroup("PiChecktime", { clear = true })
  vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "TermLeave" }, {
    group = group,
    callback = function()
      if vim.bo.buftype == "" then
        vim.cmd("checktime")
      end
    end,
    desc = "Check for external edits when returning from Pi",
  })
end

return M
