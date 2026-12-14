-- ========================================================================== --
-- ==                           BASIC SETTINGS                             == --
-- ========================================================================== --

-- Set <space> as the leader key (must happen before plugins are loaded)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Essential options
vim.opt.number = true             -- Show line numbers
vim.opt.relativenumber = true     -- Show relative line numbers for easy jumping
vim.opt.mouse = 'a'               -- Enable mouse mode
vim.opt.ignorecase = true         -- Ignore case in search patterns
vim.opt.smartcase = true          -- Override ignorecase if search contains capitals
vim.opt.tabstop = 4               -- Number of spaces tabs count for
vim.opt.shiftwidth = 4            -- Size of an indent
vim.opt.expandtab = true          -- Use spaces instead of tabs
vim.opt.termguicolors = true      -- True color support
vim.opt.clipboard = 'unnamedplus' -- Sync with system clipboard
vim.opt.wrap = false              -- Do not wrap lines
vim.opt.termguicolors = true

-- ========================================================================== --
-- ==                         PLUGIN MANAGER                               == --
-- ========================================================================== --
-- Bootstraps lazy.nvim (the package manager) if it's not already installed
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end


vim.opt.rtp:prepend(lazypath)

-- ========================================================================== --
-- ==                        DIAGNOSTIC SHORTCUTS                          == --
-- ========================================================================== --
-- Show the error message in a floating window
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show error message' })

-- Jump to the previous or next error
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, { desc = 'Go to previous error' })
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, { desc = 'Go to next error' })

-- Put all errors in the current file into a list at the bottom
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open error list' })

-- Robot Framework LSP settings must be registered before Mason auto-starts
-- the server. The libdoc subprocess strips PYTHONPATH unless these settings
-- are pushed via workspace/didChangeConfiguration.
local hwapi = vim.fn.expand('/var/fpwork/sjaniak/hwapi')
local robot_pythonpath = {
  hwapi .. '/ObjectModel/tests/system/helpers',
  hwapi .. '/HWR/Sct',
  hwapi .. '/build/python/iface',
  hwapi .. '/build_om/python/iface',
}
vim.lsp.config('robotframework_ls', {
  settings = {
    robot = {
      pythonpath = robot_pythonpath,
      python = {
        env = {
          PYTHONPATH = table.concat(robot_pythonpath, ':'),
        },
      },
    },
  },
  on_init = function(client)
    client:notify('workspace/didChangeConfiguration', {
      settings = client.config.settings,
    })
  end,
})

-- ========================================================================== --
-- ==                        WINDOW NAVIGATION                             == --
-- ========================================================================== --
-- Use Ctrl + hjkl to move quickly between windows
vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w>j', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w>k', { desc = 'Move focus to the upper window' })
vim.opt.clipboard = "unnamedplus"

vim.g.clipboard = {
  name = 'OSC 52',
  copy = {
    ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
    ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
  },
  paste = {
    ['+'] = require('vim.ui.clipboard.osc52').paste('+'),
    ['*'] = require('vim.ui.clipboard.osc52').paste('*'),
  },
}

-- ========================================================================== --
-- ==                               PLUGINS                                == --
-- ========================================================================== --
require("lazy").setup({
  -- 1. Theme (Tokyonight)
  {
    "folke/tokyonight.nvim",
    lazy = false, 
    priority = 1000, 
    config = function()
      vim.cmd([[colorscheme tokyonight]])
    end,
  },
	{
	  "miikanissi/modus-themes.nvim",
	  lazy = false,
	  priority = 1000,
	  config = function()
	    vim.cmd.colorscheme("modus_vivendi")
	  end,
	},

  -- 2. Syntax Highlighting (Treesitter)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "c", "lua", "vim", "vimdoc", "query", "javascript", "html", "python" },
        auto_install = true,
        highlight = { enable = true },
      })
    end,
  },

  -- 3. Fuzzy Finder (Telescope)
  {
    'nvim-telescope/telescope.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      local builtin = require('telescope.builtin')
      vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Find Files' })
      vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Live Grep' })
      vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Find Buffers' })
    end,
  },

  -- 4. LSP Config & Mason (For autocompletion and IDE features)
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        -- Add the language servers you want installed automatically here
        ensure_installed = { "lua_ls" } 
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      -- Setup the Lua language server using the modern Neovim 0.11+ API
      vim.lsp.config('lua_ls', {})
      vim.lsp.enable('lua_ls')

      vim.lsp.config('clangd', {
        cmd = {
          "clangd",
          "--query-driver=**",
        },
      })
      vim.lsp.enable('clangd')

      vim.lsp.enable('robotframework_ls')

      -- Global keybindings for LSP features
      vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = 'Hover Documentation' })
      vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = 'Go to Definition' })
      vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { desc = 'Rename Symbol' })
      vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, { desc = 'Code Action' })
    end,
    },

    -- 5. Autocompletion
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp", -- Connects the completion menu to your LSP servers
    },
    config = function()
      local cmp = require("cmp")
      
      cmp.setup({
        mapping = cmp.mapping.preset.insert({
          ['<C-Space>'] = cmp.mapping.complete(), -- Manually trigger completion
          ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Press Enter to confirm selection
          ['<Tab>'] = cmp.mapping.select_next_item(), -- Tab to go down
          ['<S-Tab>'] = cmp.mapping.select_prev_item(), -- Shift+Tab to go up
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" }, -- Get suggestions from clangd, lua_ls, etc.
        })
      })
    end,
      },
  -- 6. File Explorer Tree
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      -- Disable the built-in netrw to avoid conflicts with nvim-tree
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1

      require("nvim-tree").setup({
        update_focused_file = {
          enable = true,
        },
      })
      
      -- We already used <leader>e for errors, so let's use <leader>b for Browser
      vim.keymap.set('n', '<leader>b', ':NvimTreeToggle<CR>', { desc = 'Toggle File Explorer' })
    end,
  },
  -- 7. Git highlight
    {
      'lewis6991/gitsigns.nvim',
      event = { 'BufReadPre', 'BufNewFile' },
      opts = { linehl = true },
      on_attach = function(bufnr)
          local gs = require('gitsigns')
          local opts = { buffer = bufnr }
          vim.keymap.set('n', '<leader>hp', gs.preview_hunk, opts)
          vim.keymap.set('n', '<leader>hi', gs.preview_hunk_inline, opts)
          vim.keymap.set('n', '<leader>td', gs.toggle_deleted, opts)
          vim.keymap.set('n', ']c', function() gs.nav_hunk('next') end, opts)
          vim.keymap.set('n', '[c', function() gs.nav_hunk('prev') end, opts)
        end
    },

    -- 8. Scrollbar for editor and file explorer
    {
      "dstein64/nvim-scrollview",
      event = { "BufReadPost", "BufNewFile" },
      config = function()
        require("scrollview").setup({
          -- nvim-scrollview excludes nothing by default, so it works on NvimTree out of the box
          excluded_filetypes = {},
          current_only = false, -- false shows scrollbars on all visible windows, true only on active
          signs_on_startup = { "all" },
        })
      end,
    },

    -- 9. Harpoon2 (Quick buffer bookmarking and navigation)
    {
      "ThePrimeagen/harpoon",
      branch = "harpoon2",
      dependencies = { "nvim-lua/plenary.nvim" },
      config = function()
        local harpoon = require("harpoon")
        harpoon:setup()

        -- Keymaps
        vim.keymap.set("n", "<leader>a", function() harpoon:list():add() end, { desc = "Harpoon add file" })
        vim.keymap.set("n", "<leader>m", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "Harpoon quick menu" })

        -- Direct slot jumps
        vim.keymap.set("n", "<leader>1", function() harpoon:list():select(1) end, { desc = "Harpoon file 1" })
        vim.keymap.set("n", "<leader>2", function() harpoon:list():select(2) end, { desc = "Harpoon file 2" })
        vim.keymap.set("n", "<leader>3", function() harpoon:list():select(3) end, { desc = "Harpoon file 3" })
        vim.keymap.set("n", "<leader>4", function() harpoon:list():select(4) end, { desc = "Harpoon file 4" })

        -- Cycle through marked files
        vim.keymap.set("n", "<leader>p", function() harpoon:list():prev() end, { desc = "Harpoon prev file" })
        vim.keymap.set("n", "<leader>n", function() harpoon:list():next() end, { desc = "Harpoon next file" })
      end,
    },

    -- 10. Indentation Guides (indent-blankline)
    {
      "lukas-reineke/indent-blankline.nvim",
      main = "ibl",
      event = { "BufReadPost", "BufNewFile" },
      opts = {
        indent = {
          char = "│",
        },
        scope = {
          enabled = true,
          show_start = true,
          show_end = false,
          include = {
            node_type = {
              python = {
                "if_statement",
                "elif_clause",
                "else_clause",
                "for_statement",
                "while_statement",
                "try_statement",
                "except_clause",
                "except_group_clause",
                "finally_clause",
                "with_statement",
                "match_statement",
                "case_clause",
                "dictionary",
                "list",
                "tuple",
                "set",
                "parameters",
                "argument_list",
                "parenthesized_expression",
              },
            },
          },
          exclude = {
            node_type = {
              python = { "module" },
            },
          },
        },
      },
    },
})

