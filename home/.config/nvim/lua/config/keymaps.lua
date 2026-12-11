-- Plugin keys live with their plugin in lua/plugins/; these use only built-ins.
local map = vim.keymap.set

map("n", "<leader>cl", function()
  vim.lsp.buf.code_action({ context = { only = { "source.fixAll.eslint" }, diagnostics = {} }, apply = true })
end, { desc = "ESLint fix all" })

map("n", "<leader>mp", function()
  if vim.fn.executable("cmux") == 0 then
    return vim.notify("Markdown preview needs cmux (not available here)", vim.log.levels.WARN)
  end
  vim.system({ "cmux", "open", vim.api.nvim_buf_get_name(0) })
end, { desc = "Markdown preview (cmux)" })
