-- ============================================================================
-- lua/config/ui_state.lua — Persistent UI preferences & Nerd Font toggle
-- ============================================================================
-- Stores user-toggled preferences in stdpath("state")/ui_state.json so choices
-- survive restarts across sessions:
--   - nerd_font   (toggle with <leader>un, or force off via NVIM_NO_NERD_FONT=1)
--   - colorscheme (pick with <leader>uc)
--   - autoformat  (toggle with <leader>uf)
-- ============================================================================

local M = {}

local state_path = vim.fn.stdpath("state") .. "/ui_state.json"

M.defaults = {
  nerd_font = true,
  colorscheme = "ayu-mirage",
  autoformat = true,
  copilot = false,
}

M.state = vim.deepcopy(M.defaults)

local function env_disables_nerd_font()
  local val = vim.env.NVIM_NO_NERD_FONT
  return val == "1" or val == "true" or val == "yes"
end

function M.load()
  M.state = vim.deepcopy(M.defaults)

  if vim.fn.filereadable(state_path) == 1 then
    local ok, lines = pcall(vim.fn.readfile, state_path)
    if ok and #lines > 0 then
      local decoded_ok, data = pcall(vim.json.decode, table.concat(lines, "\n"))
      if decoded_ok and type(data) == "table" then
        M.state = vim.tbl_deep_extend("force", M.state, data)
      end
    end
  end

  if env_disables_nerd_font() then
    M.state.nerd_font = false
  end

  vim.g.have_nerd_font = M.state.nerd_font
  return M.state
end

function M.save()
  vim.fn.mkdir(vim.fn.fnamemodify(state_path, ":h"), "p")
  local ok, encoded = pcall(vim.json.encode, M.state)
  if ok then
    pcall(vim.fn.writefile, { encoded }, state_path)
  end
end

function M.nerd_font()
  return M.state.nerd_font
end

function M.autoformat()
  return M.state.autoformat
end

function M.colorscheme()
  return M.state.colorscheme
end

function M.set_colorscheme(name)
  M.state.colorscheme = name
  M.save()
end

function M.copilot()
  return M.state.copilot == true
end

function M.set_copilot(enabled)
  M.state.copilot = enabled == true
  M.save()
end

function M.toggle_autoformat()
  M.state.autoformat = not M.state.autoformat
  M.save()
  vim.notify(
    "Format on save: " .. (M.state.autoformat and "ON" or "OFF"),
    vim.log.levels.INFO,
    { title = "Formatting" }
  )
end

-- Central icon table used by diagnostics, lualine, snacks, blink.cmp, etc.
function M.icons()
  if M.state.nerd_font then
    return {
      diagnostics = {
        error = " ",
        warn = " ",
        info = " ",
        hint = " ",
      },
      git = {
        branch = "",
        added = " ",
        modified = " ",
        removed = " ",
        staged = "●",
        unstaged = "○",
        untracked = "?",
      },
      ui = {
        folder_closed = " ",
        folder_open = " ",
        folder_empty = " ",
        file = "󰈚 ",
        modified = "●",
        readonly = "",
        separator = "│",
        prompt = " ",
      },
      kinds = {
        Text = "󰉿",
        Method = "󰊕",
        Function = "󰊕",
        Constructor = "󰒓",
        Field = "󰜢",
        Variable = "󰆦",
        Class = "󰠱",
        Interface = "",
        Module = "󰅩",
        Property = "󰖷",
        Unit = "󰪚",
        Value = "󰦨",
        Enum = "󰦨",
        Keyword = "󰻾",
        Snippet = "󱄽",
        Color = "󰏘",
        File = "󰈔",
        Reference = "󰬲",
        Folder = "󰉋",
        EnumMember = "󰦨",
        Constant = "󰏿",
        Struct = "󱡠",
        Event = "󱐋",
        Operator = "󰪚",
        TypeParameter = "󰬛",
      },
    }
  end

  -- Clean pure-ASCII fallback for unpatched university / SSH terminals
  return {
    diagnostics = {
      error = "E:",
      warn = "W:",
      info = "I:",
      hint = "H:",
    },
    git = {
      branch = "git:",
      added = "+",
      modified = "~",
      removed = "-",
      staged = "+",
      unstaged = "*",
      untracked = "?",
    },
    ui = {
      folder_closed = "[+] ",
      folder_open = "[-] ",
      folder_empty = "[ ] ",
      file = "    ",
      modified = "*",
      readonly = "RO",
      separator = "|",
      prompt = "> ",
    },
    kinds = {
      Text = "txt",
      Method = "mth",
      Function = "fn",
      Constructor = "new",
      Field = "fld",
      Variable = "var",
      Class = "cls",
      Interface = "ifc",
      Module = "mod",
      Property = "prp",
      Unit = "unt",
      Value = "val",
      Enum = "enm",
      Keyword = "kwd",
      Snippet = "snp",
      Color = "clr",
      File = "fil",
      Reference = "ref",
      Folder = "dir",
      EnumMember = "mem",
      Constant = "cst",
      Struct = "str",
      Event = "evt",
      Operator = "opr",
      TypeParameter = "typ",
    },
  }
end

function M.apply_diagnostics()
  local icons = M.icons().diagnostics
  vim.diagnostic.config({
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = {
      border = "rounded",
      source = "if_many",
    },
    virtual_text = {
      spacing = 2,
      source = "if_many",
      prefix = M.state.nerd_font and "●" or "*",
    },
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = icons.error,
        [vim.diagnostic.severity.WARN] = icons.warn,
        [vim.diagnostic.severity.INFO] = icons.info,
        [vim.diagnostic.severity.HINT] = icons.hint,
      },
    },
  })
end

function M.toggle_nerd_font()
  M.state.nerd_font = not M.state.nerd_font
  vim.g.have_nerd_font = M.state.nerd_font
  M.save()

  -- Live-update diagnostics signs & prefixes
  M.apply_diagnostics()

  -- Notify plugins (lualine, snacks, etc.) to refresh their icons live
  vim.api.nvim_exec_autocmds("User", { pattern = "NerdFontToggled" })

  vim.notify(
    "Nerd Font icons: "
      .. (M.state.nerd_font and "ON" or "OFF (ASCII mode)")
      .. " — saved for future sessions.",
    vim.log.levels.INFO,
    { title = "UI Icons" }
  )
end

return M
