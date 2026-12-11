return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  keys = {
    { "<leader>e", "<cmd>NvimTreeFindFileToggle<cr>", desc = "File tree (reveal current file)" },
  },
  opts = {
    hijack_netrw = false, -- keep <leader>pv opening netrw
    update_focused_file = { enable = true },
    renderer = { group_empty = true },
  },
}
