-- leader key
vim.g.mapleader = " "

-- basic display
vim.opt.termguicolors = true

-- completion menu behaviour
vim.opt.completeopt = { "menuone", "noselect", "popup" }

-- plugin manager bootstrap
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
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

require("options")

require("lazy").setup({
	{
		"rcarriga/nvim-dap-ui",
		dependencies = {
			"mfussenegger/nvim-dap",
			"nvim-neotest/nvim-nio",
			"jay-babu/mason-nvim-dap.nvim"
		},
	},
	{
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            require("telescope").setup({
                pickers = {
                    find_files = {
                        hidden = true,
                        no_ignore = true,
                    },
                    live_grep = {
                        additional_args = { "--hidden", "--no-ignore" },
                    },
                },
            })
        end,
    },
    {
        "nvim-mini/mini.starter",
        opts = {
            header = [[
                       .,,uod8B8bou,,.
              ..,uod8BBBBBBBBBBBBBBBBRPFT?l!i:.
         ,=m8BBBBBBBBBBBBBBBRPFT?!||||||||||||||
         !...:!TVBBBRPFT||||||||||!!^^""'   ||||
         !.......:!?|||||!!^^""'            ||||
         !.........||||                     ||||
         !.........||||  ##                 ||||
         !.........||||                     ||||
         !.........||||                     ||||
         !.........||||                     ||||
         !.........||||                     ||||
         `.........||||                    ,||||
          .;.......||||               _.-!!|||||
   .,uodWBBBBb.....||||       _.-!!|||||||||!:'
!YBBBBBBBBBBBBBBb..!|||:..-!!|||||||!iof68BBBBBb....
!..YBBBBBBBBBBBBBBb!!||||||||!iof68BBBBBBRPFT?!::   `.
!....YBBBBBBBBBBBBBBbaaitf68BBBBBBRPFT?!:::::::::     `.
!......YBBBBBBBBBBBBBBBBBBBRPFT?!::::::;:!^"`;:::       `.
!........YBBBBBBBBBBRPFT?!::::::::::^''...::::::;         iBBbo.
`..........YBRPFT?!::::::::::::::::::::::::;iof68bo.      WBBBBbo.
  `..........:::::::::::::::::::::::;iof688888888888b.     `YBBBP^'
    `........::::::::::::::::;iof688888888888888888888b.     `
      `......:::::::::;iof688888888888888888888888888888b.
        `....:::;iof688888888888888888888888888888888899fT!
          `..::!8888888888888888888888888888888899fT|!^"'
            `' !!988888888888888888888888899fT|!^"'
                `!!8888888888888888899fT|!^"'
                  `!988888888899fT|!^"'
                    `!9899fT|!^"'
                      `!^"']],
            footer = "",
            query_updaters = "",
        },
    },
    { "williamboman/mason.nvim" },
    {
        "sudo-tee/opencode.nvim",
        dependencies = { "nvim-telescope/telescope.nvim" },
        opts = {
            preferred_picker = "telescope",
            default_mode = "plan",
        },
    },
    {
        "nvim-tree/nvim-tree.lua",
        opts = {
            hijack_netrw = false,
            git = {
                enable = false,
            },
            renderer = {
                icons = {
                    show = {
                        folder_arrow = false,
                    },
                    glyphs = {
                        default = "∗",
                        symlink = "∗",
                        folder = {
                            default      = "→",
                            open         = "↓",
                            empty        = "→",
                            empty_open   = "↓",
                            symlink      = "→",
                            symlink_open = "↓",
                        },
                    },
                },
            },
        },
    },
})

-- manager 
require("mason").setup()

require("mason-nvim-dap").setup({
    ensure_installed = {
        "netcoredbg",
        "codelldb"
    },
    handlers = {} -- required.
})

-- lsp (native 0.11+ api, no plugin needed).

-- snippet-capable client capabilities.
-- the html and css servers only send completions when the client
-- declares snippet support in the lsp handshake.
local web_capabilities = vim.lsp.protocol.make_client_capabilities()
web_capabilities.textDocument.completion.completionItem.snippetSupport = true

-- c / c++.

vim.lsp.config("clangd", {
	cmd = { "clangd" },
	root_markers = { ".clangd", "compile_commands.json", "compile_flags.txt", ".git" },
	filetypes = { "c", "cpp" },
})
vim.lsp.enable("clangd")

-- c#

vim.lsp.config("omnisharp", {
    cmd = { vim.fn.stdpath("data") .. "/mason/bin/OmniSharp", "--languageserver" },
    filetypes = { "cs" },
    root_markers = { ".git" }
})
vim.lsp.enable("omnisharp")

-- html.
-- install: npm i -g vscode-langservers-extracted
-- (same package that provides vscode-eslint-language-server).

vim.lsp.config("html", {
	cmd = { "vscode-html-language-server", "--stdio" },
	root_markers = { "package.json", ".git" },
	filetypes = { "html" },
	capabilities = web_capabilities,
	init_options = {
		provideFormatter = true,
		-- diagnostics for css/js inside <style> and <script> blocks.
		embeddedLanguages = { css = true, javascript = true },
		configurationSection = { "html", "css", "javascript" },
	},
})
vim.lsp.enable("html")

-- css.

vim.lsp.config("cssls", {
	cmd = { "vscode-css-language-server", "--stdio" },
	root_markers = { "package.json", ".git" },
	filetypes = { "css", "scss", "less" },
	capabilities = web_capabilities,
	init_options = {
		provideFormatter = true,
	},
	settings = {
		css = { validate = true },
		scss = { validate = true },
		less = { validate = true },
	},
})
vim.lsp.enable("cssls")

-- typescript / javascript.

vim.lsp.config("ts_ls", {
	cmd = { "typescript-language-server", "--stdio" },
	root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
	filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
})
vim.lsp.enable("ts_ls")

vim.lsp.config("eslint", {
	cmd = { "vscode-eslint-language-server", "--stdio" },
	root_markers = {
		".eslintrc",
		".eslintrc.js",
		".eslintrc.cjs",
		".eslintrc.yaml",
		".eslintrc.yml",
		".eslintrc.json",
		"eslint.config.js",
		"eslint.config.mjs",
		"eslint.config.cjs",
		"eslint.config.ts",
		"eslint.config.mts",
		"eslint.config.cts",
	},
	filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
	settings = {
		validate = "on",
		packageManager = nil,
		useESLintClass = false,
		experimental = {
			useFlatConfig = true,
		},
		codeActionOnSave = {
			enable = false,
			mode = "all",
		},
		format = true,
		quiet = false,
		onIgnoredFiles = "off",
		rulesCustomizations = {},
		run = "onType",
		problems = {
			shortenToSingleLine = false,
		},
		nodePath = "",
		workingDirectory = { mode = "location" },
		codeAction = {
			disableRuleComment = {
				enable = true,
				location = "separateLine",
			},
			showDocumentation = {
				enable = true,
			},
		},
	},
	handlers = {
		["eslint/openDoc"] = function(_, result)
			if result then
				vim.ui.open(result.url)
			end
			return {}
		end,
		["eslint/confirmESLintExecution"] = function()
			return 4 -- approved
		end,
		["eslint/probeFailed"] = function()
			vim.notify("ESLint probe failed.", vim.log.levels.WARN)
			return {}
		end,
		["eslint/noLibrary"] = function()
			vim.notify("Unable to find ESLint library.", vim.log.levels.WARN)
			return {}
		end,
	},
})
vim.lsp.enable("eslint")

-- lsp keymaps + autocompletion.

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local opts = { buffer = ev.buf, silent = true }
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
		vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
		vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)

		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client and client:supports_method("textDocument/completion") then
			-- c: autotrigger completion on letters, digits, and common punctuation.
			if client.name == "clangd" then
				local chars = {}
				-- letters + digits.
				for _, range in ipairs({ { "a", "z" }, { "A", "Z" }, { "0", "9" } }) do
					for cursor = string.byte(range[1]), string.byte(range[2]) do
						table.insert(chars, string.char(cursor))
					end
				end
				-- underscore + common c punctuation.
				for _, symbol in ipairs({
					"_", ".", ",", ";", ":", "(", ")", "{", "}", "[", "]",
					"<", ">", "\"", "'", "/", "\\", "*", "&", "-", "+", "=",
					"!", "~", "%", "^", "|", "?", "#", " ",
				}) do
					table.insert(chars, symbol)
				end
				client.server_capabilities.completionProvider.triggerCharacters = chars
			end
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end

		-- manual completion trigger.
		vim.keymap.set("i", "<C-Space>", function()
			vim.lsp.completion.get()
		end, opts)
	end,
})

-- dap (debugger)
local dap = require("dap")

-- dap c#

dap.adapters.coreclr = {
    type = "executable",
    command = vim.fn.stdpath("data") .. "/mason/bin/netcoredbg",
    args = { "--interpreter=vscode" },
}

dap.configurations.cs = {
    {
        type = "coreclr",
        name = "Launch - netcoredbg",
        request = "launch",
        program = function()
            return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug", "file")
        end,
    },
}

-- dap c/c++

dap.adapters.codelldb = {
	type = "server",
	port = "${port}",
	executable = {
		command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
		args = { "--port", "${port}" },
	},
}

dap.configurations.c = {
	{
		type = "codelldb",
		name = "launch - codelldb",
		request = "launch",
		program = function()
			return vim.fn.input("path: ", vim.fn.getcwd() .. "/", "file")
		end,
		cwd = "${workspaceFolder}",
        args = {},
        stopOnEntry = false,
        terminal = "integrated" -- required for stdin. (?)
	},
}

vim.fn.sign_define("DapBreakpoint", { text = "@", texthl = "DiagnosticError" })
vim.fn.sign_define("DapStopped", { text = ">", texthl = "DiagnosticWarn", linehl = "Visual" })

local dapui = require("dapui")
dapui.setup()
dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "dap continue." })
vim.keymap.set("n", "<leader>ds", dap.step_over, { desc = "dap step over." })
vim.keymap.set("n", "<leader>di", dap.step_into, { desc = "dap step into." })
vim.keymap.set("n", "<leader>do", dap.step_out, { desc = "dap step out." })
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "dap toggle breakpoint." })
vim.keymap.set("n", "<leader>dl", dap.run_last, { desc = "dap run last." })
vim.keymap.set("n", "<leader>dq", dap.terminate, { desc = "dap terminate." })
vim.keymap.set("n", "<leader>dr", dap.repl.toggle, { desc = "dap repl." })
vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "dap ui toggle." })
vim.keymap.set({ "n", "v" }, "<leader>de", dapui.eval, { desc = "dap eval" })
vim.keymap.set("n", "<leader>dbc", function()
    require("dap").clear_breakpoints()
    print("Breakpoints cleared")
end, { desc = "dap clear all breakpoints."})

-- theme
require("colors.terminal").setup()
vim.cmd.colorscheme("terminal")

vim.api.nvim_set_hl(0, "Normal", { bg = "NONE" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "NONE" })

-- keymaps

-- visual surround: opening brackets add padding; closing brackets fit tightly.
vim.keymap.set("x", "<C-s>", function()
    local key = vim.fn.getcharstr()
    if vim.fn.strchars(key) ~= 1 or key:match("%c") then return end

    local left, right = key, key
    for open, close in pairs({ ["("] = ")", ["["] = "]", ["{"] = "}", ["<"] = ">" }) do
        if key == open then left, right = open .. " ", " " .. close end
        if key == close then left, right = open, close end
    end

    local mode = vim.fn.mode()
    local rows = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."), {
        type = mode, exclusive = vim.o.selection == "exclusive",
    })
    vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
    if mode ~= "\22" then rows = { { rows[1][1], rows[#rows][2] } } end
    for i, row in ipairs(rows) do
        local first, last = row[1], row[2]
        if i > 1 then vim.cmd.undojoin() end
        local end_row = last[2] - 1
        vim.api.nvim_buf_set_text(0, end_row, last[3], end_row, last[3], { right })
        vim.cmd.undojoin()
        local start_row, col = first[2] - 1, math.max(first[3] - 1, 0)
        vim.api.nvim_buf_set_text(0, start_row, col, start_row, col, { left })
    end
end, { desc = "Surround selection" })

-- clipboard
vim.keymap.set("n", "<leader>yd", function()
    vim.fn.setreg("+", vim.fn.expand("%:p"))
end, { desc = "Copy current file path" })

-- telescope
vim.keymap.set("n", "ge", vim.diagnostic.open_float, { desc = "Diagnostic float" })
vim.keymap.set("n", "ff", "<cmd>Telescope find_files<cr>", { desc = "Find files" })
vim.keymap.set("n", "fg", "<cmd>Telescope live_grep<cr>", { desc = "Live grep" })
vim.keymap.set("n", "fb", "<cmd>Telescope buffers<cr>", { desc = "Buffers" })

-- tabs
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = false

-- buffers
vim.keymap.set('n', '<leader>ll', ':bnext<CR>')
vim.keymap.set('n', '<leader>hh', ':bprev<CR>')
vim.keymap.set('n', '<leader>ls', ':ls<CR>') -- list all buffer

-- nvim windows
-- nav
vim.keymap.set("n", "<leader>h", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<leader>j", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<leader>k", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<leader>l", "<C-w>l", { desc = "Window right" })
-- reorder
vim.keymap.set("n", "<leader>H", "<C-w>H", { desc = "Swap window left" })
vim.keymap.set("n", "<leader>J", "<C-w>J", { desc = "Swap window down" })
vim.keymap.set("n", "<leader>K", "<C-w>K", { desc = "Swap window up" })
vim.keymap.set("n", "<leader>L", "<C-w>L", { desc = "Swap window right" })
-- split
vim.keymap.set("n", "<leader>v", "<C-w>v", { desc = "Split vertical" })
vim.keymap.set("n", "<leader>-", "<C-w>s", { desc = "Split horizontal" })
-- resize
vim.keymap.set("n", "<leader>=", "<C-w>=", { desc = "Equalize windows" })
vim.keymap.set("n", "<leader>[", "<cmd>vertical resize -5<cr>", { desc = "Narrower" })
vim.keymap.set("n", "<leader>]", "<cmd>vertical resize +5<cr>", { desc = "Wider" })
vim.keymap.set("n", "<leader><", "<cmd>resize -3<cr>", { desc = "Shorter" })
vim.keymap.set("n", "<leader>>", "<cmd>resize +3<cr>", { desc = "Taller" })
-- fullscreen
vim.keymap.set("n", "<leader><CR>", function()
    if vim.fn.tabpagenr("$") > 1 and vim.t.zoomed then
        vim.cmd("tabclose")
    else
        vim.cmd("tab split")
        vim.t.zoomed = true
    end
end, { desc = "Zoom window" })
-- close
vim.keymap.set("n", "<leader>q", "<C-w>q", { desc = "Close window" })
vim.keymap.set("n", "<leader>Q", "<C-w>o", { desc = "Close other windows" })
-- close buffer page
vim.keymap.set("n", "<leader>ww", "<cmd>bprevious<bar>bdelete #<cr>", { desc = "Close file, keep window" })

-- terminal

-- terminal-mode is the mode where every key goes to the shell instead of nvim.
-- <C-\><C-n> leaves it; this adds <Esc><Esc> as a shorter alias and lets
-- window navigation work without leaving terminal-mode first.
vim.keymap.set("t", "<Esc>",  "<C-\\><C-n>",       { desc = "terminal: to normal mode." })
vim.keymap.set("t", "<C-w>h", "<C-\\><C-n><C-w>h", { desc = "terminal: window left." })
vim.keymap.set("t", "<C-w>j", "<C-\\><C-n><C-w>j", { desc = "terminal: window down." })
vim.keymap.set("t", "<C-w>k", "<C-\\><C-n><C-w>k", { desc = "terminal: window up." })
vim.keymap.set("t", "<C-w>l", "<C-\\><C-n><C-w>l", { desc = "terminal: window right." })

-- TermOpen fires when a terminal job starts; used here to enter terminal-mode
-- immediately instead of landing in normal mode.
vim.api.nvim_create_autocmd("TermOpen", {
    callback = function()
        vim.cmd.startinsert()
    end,
})

-- single reusable shell. the buffer (and the process attached to it) survives
-- hiding the window, so toggling does not restart the shell.
local terminal = { buf = nil, win = nil }

local function terminal_toggle(split)
    if terminal.win and vim.api.nvim_win_is_valid(terminal.win) then
        vim.api.nvim_win_close(terminal.win, false)
        terminal.win = nil
        return
    end

    vim.cmd(split) -- "split" or "vsplit".
    terminal.win = vim.api.nvim_get_current_win()

    if terminal.buf and vim.api.nvim_buf_is_valid(terminal.buf) then
        vim.api.nvim_win_set_buf(terminal.win, terminal.buf)
    else
        vim.cmd.terminal()
        terminal.buf = vim.api.nvim_get_current_buf()
    end

    vim.cmd.startinsert()
end

vim.keymap.set("n", "<leader>tt", function() terminal_toggle("botright split") end, { desc = "terminal toggle (horizontal)." })
vim.keymap.set("n", "<leader>tv", function() terminal_toggle("botright vsplit") end, { desc = "terminal toggle (vertical)." })
vim.keymap.set("n", "<leader>tk", function()
    if terminal.buf and vim.api.nvim_buf_is_valid(terminal.buf) then
        vim.api.nvim_buf_delete(terminal.buf, { force = true })
    end
    terminal.buf, terminal.win = nil, nil
end, { desc = "terminal kill." })


-- keybindings
vim.keymap.set("n", "<leader>fe", ":Ex<CR>", { desc = "Open netrw explorer" })
vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file tree" })
vim.api.nvim_create_autocmd("User", {
    pattern = "MiniStarterOpened",
    callback = function(ev)
        vim.keymap.set("n", "j", function() MiniStarter.update_current_item("next") end, { buffer = ev.buf, desc = "Starter next item" })
        vim.keymap.set("n", "k", function() MiniStarter.update_current_item("prev") end, { buffer = ev.buf, desc = "Starter prev item" })
    end,
})

-- Reapply after filetype plugins and EditorConfig set buffer-local options.
vim.api.nvim_create_autocmd({ "FileType", "BufReadPost", "BufNewFile" }, {
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.shiftwidth = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.expandtab = false
  end,
})
