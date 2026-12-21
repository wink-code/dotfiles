return {
  {
    'nvim-lspconfig',
    lazy = false,
    config = function()
      -- 从项目根往上找虚拟环境的解释器
      local function find_venv(root)
        if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= '' then
          local p = vim.env.VIRTUAL_ENV .. '/bin/python'
          if vim.uv.fs_stat(p) then return p end
        end
        local dir = root or vim.fn.getcwd()
        for _ = 1, 8 do
          for _, name in ipairs({ '.venv', 'venv', 'env' }) do
            local p = dir .. '/' .. name .. '/bin/python'
            if vim.uv.fs_stat(p) then return p end
          end
          local parent = vim.fn.fnamemodify(dir, ':h')
          if parent == dir then break end
          dir = parent
        end
      end

      -- LSP Configuration - pyright for Python files
      vim.lsp.config('pyright', {
        cmd = { vim.fn.expand('$HOME/.local/share/uv/tools/pyright/bin/pyright-langserver'), '--stdio' },
        filetypes = { 'python' },
        root_markers = { '.git', 'pyproject.toml', 'pyrightconfig.json', 'setup.py', 'setup.cfg', 'requirements.txt', '.venv' },
        settings = { python = {} },
        before_init = function(_, config)
          local python = find_venv(config.root_dir)
          if python then
            config.settings.python.pythonPath = python
          end
        end,
      })
    -- 在 pyright 配置块之后添加
    vim.lsp.config('clangd', {
      cmd = { 'clangd' },   -- 直接使用系统 PATH 中的 clangd（你在本机已安装）
      filetypes = { 'c', 'cpp', 'objc', 'objcpp' },
      root_markers = { '.git', 'compile_commands.json', 'compile_flags.txt' },
    })

    -- 启用 clangd（当打开 .c/.cpp 文件时自动 attach）
    vim.api.nvim_create_autocmd('FileType', {
      pattern = { 'c', 'cpp' },
      callback = function()
        vim.lsp.enable('clangd')
      end,
    })
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'python',
        callback = function()
          vim.lsp.enable('pyright')
        end,
      })

      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(args)
          local bufnr = args.buf

          vim.keymap.set('n', 'gd', vim.lsp.buf.definition,       { buffer = bufnr, desc = 'Go to definition' })
          vim.keymap.set('n', 'gr', vim.lsp.buf.references,       { buffer = bufnr, desc = 'Find references' })
          vim.keymap.set('n', 'gs', require('fzf-lua').lsp_document_symbols, { buffer = bufnr, desc = 'Document symbols' })
          vim.keymap.set('n', 'K',  vim.lsp.buf.hover,            { buffer = bufnr, desc = 'Hover' })

          vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename,               { buffer = bufnr, desc = 'Rename' })
          vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action,          { buffer = bufnr, desc = 'Code action' })
          vim.keymap.set('n', '<leader>dl', vim.diagnostic.open_float,        { buffer = bufnr, desc = 'Show diagnostic line' })
          vim.keymap.set('n', '[d',         vim.diagnostic.goto_prev,         { buffer = bufnr, desc = 'Previous diagnostic' })
          vim.keymap.set('n', ']d',         vim.diagnostic.goto_next,         { buffer = bufnr, desc = 'Next diagnostic' })
        end,
      })
    end,
  },
  {
    'ibhagwan/fzf-lua',
    lazy = false,
    config = function()
      require('fzf-lua').setup({
        fzf_colors = true,
        keymap = {
          fzf = {
            ['ctrl-j'] = 'down',
            ['ctrl-k'] = 'up',
            ['down'] = 'down',
            ['up'] = 'up',
          },
        },
      })
    end,
  },
  {
    'nvim-mini/mini.completion',
    lazy = false,
    config = function()
      require('mini.completion').setup {}
    end,
  },
  {
    'stevearc/quicker.nvim',
    lazy = false,
    config = function()
      require('quicker').setup {}
    end,
  },
  {
    'lewis6991/gitsigns.nvim',
    lazy = false,
    config = function()
      require('gitsigns').setup {}
    end,
  },
  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    opts = {},
  },
  {
    'sphamba/smear-cursor.nvim',
    lazy = false,
    config = function()
      require('smear_cursor').setup({
        -- when switching buffer
        smear_between_buffers = true,

        -- between lines
        smear_between_neighbor_lines = true,

        -- when scrolling buffers
        scroll_buffer_space = true,

        -- Set to true if your font supports legacy computing symbols (block unicode symbols).
        -- Smears will blend better on all backgrounds.
        legacy_computing_symbols_support = true,

        -- insert mode
        smear_insert_mode = false,

        -- 【性能优化】调整运动参数让拖尾更丝滑
        stiffness = 0.85,                    -- 头部移动速度 (默认0.6)
        trailing_stiffness = 0.6,           -- 尾部跟随速度 (默认0.45)
        damping = 0.9,                      -- 阻尼系数 (默认0.85)
        distance_stop_animating = 0.5,      -- 提前终止动画，避免长跳转拖尾
        trailing_exponent = 2.5,            -- 尾部分布指数 (默认3.0)

        -- 插入模式专用优化
        stiffness_insert_mode = 0.5,
        trailing_stiffness_insert_mode = 0.3,
        damping_insert_mode = 0.95,

        -- 视觉效果增强
        cursor_color = '#89ddff',           -- 鲜艳青蓝色
        color_levels = 20,                  -- 颜色渐变级别 (默认16)
        gamma = 2.0,                        -- 色彩伽马校正 (默认2.2)
        gradient_exponent = 1.1,            -- 纵向梯度指数 (默认1.0)
        max_length = 28,                    -- 最大拖尾长度 (默认25)

        -- 性能平衡
        time_interval = 15,                 -- 动画帧间隔毫秒 (默认17)
      })
    end,
  },
  -- File Tree Plugin (floating)
  {
    'nvim-tree/nvim-tree.lua',
    lazy = false,
    dependencies = {
      'nvim-tree/nvim-web-devicons', -- Optional: for file icons
    },
    config = function()
      local HEIGHT_RATIO = 0.8
      local WIDTH_RATIO = 0.5

      require('nvim-tree').setup({
        view = {
          float = {
            enable = true,
            open_win_config = function()
              local screen_w = vim.opt.columns:get()
              local screen_h = vim.opt.lines:get() - vim.opt.cmdheight:get()
              local window_w = screen_w * WIDTH_RATIO
              local window_h = screen_h * HEIGHT_RATIO
              local window_w_int = math.floor(window_w)
              local window_h_int = math.floor(window_h)
              local center_x = (screen_w - window_w) / 2
              local center_y = ((vim.opt.lines:get() - window_h) / 2) - vim.opt.cmdheight:get()
              return {
                border = 'rounded',
                relative = 'editor',
                row = center_y,
                col = center_x,
                width = window_w_int,
                height = window_h_int,
              }
            end,
          },
          width = function()
            return math.floor(vim.opt.columns:get() * WIDTH_RATIO)
          end,
        },
        renderer = {
          group_empty = true,
        },
        filters = {
          dotfiles = false,
        },
        git = {
          enable = true,
          ignore = true,
        },
      })
    end,
  },

  {
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = false,
    priority = 1000,
    config = function()
        require('catppuccin').setup({
            flavour = 'mocha',
            transparent_background = false,
            term_colors = true
        })
        vim.cmd.colorscheme('catppuccin')
    end,
  },
  {
    'folke/edgy.nvim',
    event = 'VeryLazy',
    opts = {
      right = {
        { ft = 'dapui_scopes',      title = 'Scopes' },
        { ft = 'dapui_breakpoints', title = 'Breakpoints' },
        { ft = 'dapui_stacks',      title = 'Stacks' },
        { ft = 'dapui_watches',     title = 'Watches' },
      },
      bottom = {
        { ft = 'dapui_console', title = 'Console' },
      },
      options = {
        right  = { size = 40 },
        bottom = { size = 10 },
      },
    },
    config = function(_, opts)
      require('edgy').setup(opts)
      
    end,
  },
  {
    'akinsho/bufferline.nvim',
    lazy = false,
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
        -- 关闭 buffer 但保留窗口布局（:bdelete 默认会关掉所有显示它的窗口）
        local function close_buffer(buf, force)
            buf = (buf and buf > 0) and buf or vim.api.nvim_get_current_buf()
            if not vim.api.nvim_buf_is_valid(buf) then return end

            local wins = vim.fn.win_findbuf(buf)
            local repl, created
            if #wins > 0 then
                -- 替补 buffer：最近使用过的其它 listed buffer，没有就新建空 buffer
                local newest
                for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
                    if info.bufnr ~= buf and (not newest or info.lastused > newest.lastused) then
                        newest = info
                    end
                end
                if newest then
                    repl = newest.bufnr
                else
                    repl = vim.api.nvim_create_buf(true, false)
                    created = true
                end
                for _, win in ipairs(wins) do
                    vim.api.nvim_win_set_buf(win, repl)
                end
            end

            local ok, err = pcall(vim.cmd, (force and 'bdelete! ' or 'bdelete ') .. buf)
            -- 删除失败（例如保存提示里点 Cancel）：还原窗口
            if not ok and repl and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
                for _, win in ipairs(wins) do
                    if vim.api.nvim_win_is_valid(win) then
                        vim.api.nvim_win_set_buf(win, buf)
                    end
                end
                if created then vim.api.nvim_buf_delete(repl, { force = true }) end
                -- E516 是保存提示里点了 Cancel，不算错误
                if err and not err:match('E516') then
                    vim.api.nvim_echo({ { err, 'ErrorMsg' } }, true, {})
                end
            end
        end
        require('bufferline').setup({
            options = {
                mode = 'buffers',
                numbers = 'ordinal',
                close_command = function(buf) close_buffer(buf, true) end,
                right_mouse_command = function(buf) close_buffer(buf, true) end,
                diagnostics = 'nvim_lsp',
            },
        })
        vim.keymap.set('n', ']b', ':BufferLineCycleNext<CR>', { desc = 'Next buffer' })
        vim.keymap.set('n', '[b', ':BufferLineCyclePrev<CR>', { desc = 'Prev buffer' })
        vim.keymap.set('n', '<leader>bp', ':BufferLinePick<CR>', { desc = 'Pick buffer' })
        vim.keymap.set('n', '<leader>bq', function() close_buffer() end, { desc = 'Close buffer' })
        vim.keymap.set('n', '<A-1>', '<Cmd>BufferLineGoToBuffer 1<CR>', { desc = 'Buffer 1' })
        vim.keymap.set('n', '<A-2>', '<Cmd>BufferLineGoToBuffer 2<CR>', { desc = 'Buffer 2' })
        vim.keymap.set('n', '<A-3>', '<Cmd>BufferLineGoToBuffer 3<CR>', { desc = 'Buffer 3' })
        vim.keymap.set('n', '<A-4>', '<Cmd>BufferLineGoToBuffer 4<CR>', { desc = 'Buffer 4' })
        vim.keymap.set('n', '<A-5>', '<Cmd>BufferLineGoToBuffer 5<CR>', { desc = 'Buffer 5' })
        vim.keymap.set('n', '<A-6>', '<Cmd>BufferLineGoToBuffer 6<CR>', { desc = 'Buffer 6' })
        vim.keymap.set('n', '<A-7>', '<Cmd>BufferLineGoToBuffer 7<CR>', { desc = 'Buffer 7' })
        vim.keymap.set('n', '<A-8>', '<Cmd>BufferLineGoToBuffer 8<CR>', { desc = 'Buffer 8' })
        vim.keymap.set('n', '<A-9>', '<Cmd>BufferLineGoToBuffer 9<CR>', { desc = 'Buffer 9' })
    end,
  },
  {
    'ThePrimeagen/harpoon',
    lazy = false,
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
        require('harpoon').setup({})
        local mark = require('harpoon.mark')
        local ui = require('harpoon.ui')
        vim.keymap.set('n', '<leader>a', function() mark.add_file() end, { desc = 'Harpoon add file' })
        vim.keymap.set('n', '<leader>m', function() ui.toggle_quick_menu() end, { desc = 'Harpoon menu' })
        vim.keymap.set('n', '<leader>1', function() ui.nav_file(1) end, { desc = 'Harpoon file 1' })
        vim.keymap.set('n', '<leader>2', function() ui.nav_file(2) end, { desc = 'Harpoon file 2' })
        vim.keymap.set('n', '<leader>3', function() ui.nav_file(3) end, { desc = 'Harpoon file 3' })
        vim.keymap.set('n', '<leader>4', function() ui.nav_file(4) end, { desc = 'Harpoon file 4' })
    end,
  },
  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    opts = {
      modes = {
        char = {
          enabled = true,
          jump_labels = true,
          keys = { 'f', 'F', 't', 'T', ';', ',' },
          label = { exclude = 'hjkliardc' },
        },
      },
    },
    keys = {
      { 's', mode = { 'n', 'x', 'o' }, function() require('flash').jump() end, desc = 'Flash' },
      { 'S', mode = { 'n', 'x', 'o' }, function() require('flash').treesitter() end, desc = 'Flash Treesitter' },
      { 'r', mode = 'o', function() require('flash').remote() end, desc = 'Remote Flash' },
      { 'R', mode = { 'o', 'x' }, function() require('flash').treesitter_search() end, desc = 'Treesitter Search' },
      { '<c-s>', mode = { 'c' }, function() require('flash').toggle() end, desc = 'Toggle Flash Search' },
    },
  },
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = function()
        require('nvim-treesitter').install { 'python', 'lua', 'vim', 'bash', 'c', 'markdown', 'javascript', 'html', 'vue', 'css' }
    end,
  },
  {
    'mfussenegger/nvim-lint',
    lazy = false,
    config = function()
        local lint = require('lint')
        lint.linters_by_ft = {
            sh = { 'shellcheck' },
            python = { 'ruff' },
        }
        vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost' }, {
            callback = function()
                lint.try_lint()
            end,
        })
    end,
  },
  {
    'stevearc/conform.nvim',
    lazy = false,
    config = function()
        require('conform').setup({
            formatters_by_ft = {
                python = { 'ruff_format' },
            },
            format_on_save = false,
        })
        vim.keymap.set('n', '<leader>cf', function()
            require('conform').format({ async = true })
        end, { desc = 'Format code' })
    end,
  },
  {
    'mfussenegger/nvim-dap',
    lazy = false,
    dependencies = {
      'mfussenegger/nvim-dap-python',
      {
        'rcarriga/nvim-dap-ui',
        dependencies = { 'nvim-neotest/nvim-nio' },
      },
      'theHamsta/nvim-dap-virtual-text',
    },
    config = function()
      local dap = require('dap')
      local dapui = require('dapui')

      require('dap-python').setup(vim.fn.expand('~/.local/bin/debugpy-adapter'))

      dap.adapters.gdb = {
        type = 'executable',
        command = 'gdb',
        args = { '--interpreter=dap', '--quiet' },
      }
      dap.configurations.c = {
        {
          name = 'Launch',
          type = 'gdb',
          request = 'launch',
          program = function()
            return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
          end,
          cwd = '${workspaceFolder}',
          stopAtBeginningOfMain = true,
        },
      }
      dap.configurations.cpp = dap.configurations.c

      dapui.setup({
        layouts = {
          {
            elements = {
              { id = 'scopes',      size = 0.25 },
              { id = 'breakpoints', size = 0.25 },
              { id = 'stacks',      size = 0.25 },
              { id = 'watches',     size = 0.25 },
            },
            position = 'right',
            size = 40,
          },
          {
            elements = {
              { id = 'console', size = 1 },
            },
            position = 'bottom',
            size = 10,
          },
        },
      })
      

      require('nvim-dap-virtual-text').setup({ commented = true })

      dap.listeners.after.event_initialized['dapui_config'] = function()
        dapui.open()
      end
      dap.listeners.after.event_terminated['dapui_config'] = function()
        dapui.close()
      end
      dap.listeners.after.event_exited['dapui_config'] = function()
        dapui.close()
      end
    end,
  },
  {
    'rmagatti/auto-session',
    lazy = false,
    config = function()
      require('auto-session').setup({
        log_level = 'error',
      })
    end,
  },
  -- 新增：render-markdown 插件
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter' }, -- 必须依赖 Treesitter
    ---@module 'render-markdown'
    ---@type render.md.UserConfig
    opts = {
      -- 默认配置即可满足多数需求，也可按需调整
      -- 例如：启用代码块高亮、表格对齐等
      render_modes = true,          -- 在普通/可视模式下渲染
      heading = {
        enabled = true,
        sign = true,               -- 在行号旁显示图标
        position = 'inline',       -- 'inline' 或 'overlay'
        -- 自定义标题图标等
      },
      code = {
        enabled = true,
        sign = true,
        width = 'block',
        min_width = 70,
      },
      dash = {
        enabled = true,
        width = 50,
      },
      -- 更多选项可查阅文档
    },
    -- 以下方式可确保仅对 Markdown 文件启用（可选）
    ft = { 'markdown' },           -- 文件类型触发加载
    -- 如果想在打开所有文件时都可用，可以去掉 ft，并添加 config 函数手动 enable
  },
    {
      "williamboman/mason.nvim",
      cmd = "Mason",
      build = ":MasonUpdate", -- 可选，更新注册表
      config = function()
        require("mason").setup()
      end,
    },
    {
      "williamboman/mason-lspconfig.nvim",
      dependencies = {
        "williamboman/mason.nvim",
        "neovim/nvim-lspconfig", -- 如果你用 lspconfig，推荐保留
      },
      config = function()
        require("mason-lspconfig").setup({
          ensure_installed = { "clangd", "pyright" }, -- 自动安装
          automatic_installation = true,
        })
      end,
    },
  }
