local group = vim.api.nvim_create_augroup("config", { clear = true })

vim.filetype.add({
  filename = { [".env"] = "sh" },
  pattern = { ["%.env%..*"] = "sh" },
})

-- The final newline comes from Neovim's default 'fixendofline'.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  desc = "Trim trailing whitespace",
  callback = function(ev)
    if vim.bo[ev.buf].binary then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns silent! %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

-- VS Code's workbench.editor.limit = 5: when a sixth file opens, close the least
-- recently viewed file that is unmodified and not shown in any window.
local limit, tick = 5, 0
vim.api.nvim_create_autocmd("BufEnter", {
  group = group,
  desc = "Keep at most 5 open files",
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" then
      return
    end
    tick = tick + 1
    vim.b[ev.buf].last_seen = tick
    -- Deleting buffers inside BufEnter is fragile; do it once the event is done.
    vim.schedule(function()
      local files = vim.tbl_filter(function(b)
        return vim.bo[b.bufnr].buftype == ""
      end, vim.fn.getbufinfo({ buflisted = 1 }))
      local closable = vim.tbl_filter(function(b)
        return b.changed == 0 and #b.windows == 0
      end, files)
      table.sort(closable, function(a, b)
        return (a.variables.last_seen or 0) < (b.variables.last_seen or 0)
      end)
      for i = 1, math.min(#files - limit, #closable) do
        vim.api.nvim_buf_delete(closable[i].bufnr, {})
      end
    end)
  end,
})
