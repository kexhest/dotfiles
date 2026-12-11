local prettier = { "prettier" }

return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    opts = {
      formatters_by_ft = {
        javascript = prettier,
        javascriptreact = prettier,
        typescript = prettier,
        typescriptreact = prettier,
        css = prettier,
        json = prettier,
        jsonc = prettier,
        yaml = prettier,
        markdown = prettier,
        html = prettier,
        graphql = prettier,
        lua = { "stylua" },
        -- Go and Rust: gopls (gofmt) and rust_analyzer (rustfmt) via the LSP fallback
      },
      formatters = {
        -- Only the project's prettier; without one the buffer falls back to its LSP formatter.
        prettier = {
          command = function(self, ctx)
            return require("conform.util").find_executable({ "node_modules/.bin/prettier" }, "")(self, ctx)
          end,
        },
      },
      default_format_opts = { lsp_format = "fallback" },
      format_on_save = { timeout_ms = 2000 },
      notify_no_formatters = false,
    },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format()
        end,
        desc = "Format",
      },
    },
  },

  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
    keys = {
      {
        "]h",
        function()
          require("gitsigns").nav_hunk("next")
        end,
        desc = "Next hunk",
      },
      {
        "[h",
        function()
          require("gitsigns").nav_hunk("prev")
        end,
        desc = "Previous hunk",
      },
      {
        "<leader>gb",
        function()
          require("gitsigns").blame_line({ full = true })
        end,
        desc = "Blame line",
      },
    },
  },

  { "nvim-mini/mini.pairs", event = "InsertEnter", opts = {} },

  {
    "folke/flash.nvim",
    -- f/t stay plain Vim motions; flash is only on s
    opts = { modes = { char = { enabled = false } } },
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
    },
  },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Problems" },
    },
  },

  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    init = function()
      local stdin = false
      vim.api.nvim_create_autocmd("StdinReadPre", {
        callback = function()
          stdin = true
        end,
      })
      vim.api.nvim_create_autocmd("VimEnter", {
        nested = true, -- let the restored buffers fire their FileType/LSP autocmds
        callback = function()
          if vim.fn.getcwd() == vim.env.HOME then
            require("persistence").stop()
          elseif vim.fn.argc() == 0 and not stdin then
            require("persistence").load()
          end
        end,
      })
    end,
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "Restore session",
      },
      {
        "<leader>qd",
        function()
          require("persistence").stop()
        end,
        desc = "Don't save this session",
      },
    },
  },
}
