return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- the main branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      -- a no-op for parsers already installed
      require("nvim-treesitter").install({
        "typescript",
        "tsx",
        "javascript",
        "jsdoc",
        "json",
        "yaml",
        "toml",
        "css",
        "html",
        "markdown",
        "markdown_inline",
        "lua",
        "luadoc",
        "vim",
        "vimdoc",
        "query",
        "bash",
        "go",
        "gomod",
        "rust",
        "graphql",
        "prisma",
        "dockerfile",
        "sql",
        "regex",
        "diff",
        "gitcommit",
      })
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
        callback = function(ev)
          -- fails quietly for filetypes without a parser
          pcall(vim.treesitter.start, ev.buf)
        end,
      })
    end,
  },
  { "windwp/nvim-ts-autotag", event = { "BufReadPre", "BufNewFile" }, opts = {} },
  { "folke/ts-comments.nvim", event = "VeryLazy", opts = {} },
}
