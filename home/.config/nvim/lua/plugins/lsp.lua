return {
  { "mason-org/mason.nvim", cmd = "Mason", opts = {} },

  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig", -- only provides the lsp/<server>.lua configs
      "b0o/SchemaStore.nvim",
      "saghen/blink.cmp", -- must register its capabilities before servers start
    },
    config = function()
      vim.lsp.config("vtsls", {
        settings = {
          vtsls = { autoUseWorkspaceTsdk = true }, -- prefer the project's node_modules/typescript
          typescript = { updateImportsOnFileMove = { enabled = "always" } },
          javascript = { updateImportsOnFileMove = { enabled = "always" } },
        },
      })
      -- ESLint fixes run only on <leader>cl, never as a formatter on save.
      vim.lsp.config("eslint", { settings = { format = false } })

      -- Tailwind's @apply, @theme, … are unknown to plain CSS.
      local css = { validate = true, lint = { unknownAtRules = "ignore" } }
      vim.lsp.config("cssls", { settings = { css = css, scss = css, less = css } })

      vim.lsp.config("jsonls", {
        settings = { json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } } },
      })
      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            schemaStore = { enable = false, url = "" }, -- SchemaStore.nvim provides the catalog
            schemas = require("schemastore").yaml.schemas(),
          },
        },
      })
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
          },
        },
      })

      require("mason-lspconfig").setup({
        ensure_installed = {
          "vtsls",
          "eslint",
          "tailwindcss",
          "lua_ls",
          "gopls",
          "rust_analyzer",
          "cssls",
          "html",
          "jsonls",
          "yamlls",
        },
        -- the old config's ts_ls is still installed; never run it next to vtsls
        automatic_enable = { exclude = { "ts_ls" } },
      })
    end,
  },

  {
    "saghen/blink.cmp",
    version = "1.*", -- release tags download the prebuilt fuzzy matcher
    opts = {
      keymap = { preset = "enter" }, -- VS Code: Enter accepts
      completion = {
        list = { selection = { preselect = true, auto_insert = false } },
        documentation = { auto_show = true },
      },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
  },
}
