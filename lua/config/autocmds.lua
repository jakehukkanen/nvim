-- ============================================================================
-- lua/config/autocmds.lua — Quality-of-life & agentic workflow autocommands
-- ============================================================================

local augroup = vim.api.nvim_create_augroup("UserCoreAutocmds", { clear = true })

-- Auto-reload buffers when an external agent (e.g. `agy`) modifies files on disk
vim.api.nvim_create_autocmd({ "FocusGained", "TermLeave", "BufEnter", "CursorHold", "CursorHoldI" }, {
  group = augroup,
  callback = function()
    if vim.fn.mode() ~= "c" and vim.bo.buftype == "" then
      vim.cmd("silent! checktime")
    end
  end,
  desc = "Auto-reload buffers edited externally",
})

-- Notify when a buffer was reloaded from disk by checktime
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = augroup,
  callback = function(ev)
    local name = vim.fn.fnamemodify(ev.file, ":~:.")
    vim.notify("Reloaded from disk: " .. name, vim.log.levels.INFO, { title = "Auto-Reload" })
  end,
  desc = "Notify when external edits reload a buffer",
})

-- Brief highlight on yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
  desc = "Highlight yanked text",
})

-- Press `q` to close read-only / utility windows quickly
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = {
    "help",
    "man",
    "qf",
    "checkhealth",
    "lspinfo",
    "notify",
    "startuptime",
  },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = ev.buf, silent = true, desc = "Close window" })
  end,
  desc = "Close utility buffers with q",
})

-- Restore last cursor position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  callback = function(ev)
    local exclude = { gitcommit = true, gitrebase = true }
    if exclude[vim.bo[ev.buf].filetype] then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local lcount = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
  desc = "Restore cursor position",
})

-- Resize splits evenly when the terminal window resizes
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
  desc = "Equalize splits on terminal resize",
})

-- 2-space indentation for Lua, Nix, Web, JSON, YAML, Markdown
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = {
    "lua",
    "nix",
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "json",
    "jsonc",
    "yaml",
    "toml",
    "html",
    "css",
    "markdown",
    "sh",
    "bash",
    "zsh",
  },
  callback = function()
    vim.bo.shiftwidth = 2
    vim.bo.tabstop = 2
    vim.bo.softtabstop = 2
  end,
  desc = "Use 2-space indentation for config/web/shell filetypes",
})

-- Warn once on interactive startup if `rg` or `fd` is missing from PATH
vim.api.nvim_create_autocmd("VimEnter", {
  group = augroup,
  callback = function()
    if #vim.api.nvim_list_uis() == 0 then
      return
    end
    local missing = {}
    if vim.fn.executable("rg") == 0 then
      table.insert(missing, "ripgrep (`rg`)")
    end
    if vim.fn.executable("fd") == 0 and vim.fn.executable("fdfind") == 0 then
      table.insert(missing, "`fd`")
    end
    if #missing > 0 then
      vim.notify(
        "Missing search tools on PATH: "
          .. table.concat(missing, ", ")
          .. ".\nSee ~/.config/nvim/README.md for zero-sudo tarball install commands.",
        vim.log.levels.WARN,
        { title = "Missing Dependencies" }
      )
    end
  end,
  desc = "Warn if ripgrep or fd is missing from PATH",
})
