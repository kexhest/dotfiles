return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = true, -- the terminal (Ghostty/cmux) shows through
      auto_integrations = true,
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  {
    "nvim-mini/mini.icons",
    lazy = false,
    config = function()
      require("mini.icons").setup()
      -- bufferline, lualine and trouble ask for nvim-web-devicons
      MiniIcons.mock_nvim_web_devicons()
    end,
  },

  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    opts = function()
      return {
        highlights = require("catppuccin.special.bufferline").get_theme(),
        options = {
          diagnostics = "nvim_lsp",
          close_command = function(buf)
            Snacks.bufdelete(buf)
          end,
          offsets = { { filetype = "snacks_layout_box" } }, -- keep tabs clear of the explorer
        },
      }
    end,
    keys = {
      { "H", "<cmd>BufferLineCyclePrev<cr>", desc = "Previous tab" },
      { "L", "<cmd>BufferLineCycleNext<cr>", desc = "Next tab" },
      {
        "<leader>bd",
        function()
          Snacks.bufdelete()
        end,
        desc = "Close tab",
      },
      {
        "<leader>bo",
        function()
          Snacks.bufdelete.other()
        end,
        desc = "Close other tabs",
      },
    },
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = { options = { globalstatus = true } },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = {
        { "<leader>f", group = "find" },
        { "<leader>s", group = "search" },
        { "<leader>c", group = "code" },
        { "<leader>g", group = "git" },
        { "<leader>x", group = "problems" },
        { "<leader>b", group = "buffers" },
        { "<leader>q", group = "session" },
        { "<leader>m", group = "markdown" },
      },
    },
  },

  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" }, -- its project search (the TODO list) needs plenary
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
    keys = {
      { "<leader>xt", "<cmd>Trouble todo toggle<cr>", desc = "TODO list" },
    },
  },

  {
    "brenoprata10/nvim-highlight-colors",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      -- a small swatch next to the colour, like VS Code's Color Highlight outline
      render = "virtual",
      virtual_symbol_position = "inline",
      enable_tailwind = true,
    },
  },
}
