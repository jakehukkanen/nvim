-- ============================================================================
-- lua/config/agy.lua — Antigravity CLI (`agy`) Right-Side Agent Drawer
-- ============================================================================
-- Mirrors Zed's Agent Panel using the native `agy` TUI so you get 100% of
-- Antigravity's slash commands, tool permissions, and MCP integrations without
-- brittle third-party protocol wrappers.
--
-- Keymaps:
--   <leader>aa  Toggle right-side agy drawer (keeps session alive when hidden)
--   <leader>ac  Continue most recent agy conversation (`agy -c`)
--   <leader>an  Start a brand-new agy session
--   <leader>as  Send current file:line or visual selection range to agy
--   <leader>ad  Send current line's LSP diagnostics to agy
-- ============================================================================

local M = {}

local state = {
  buf = nil,
  win = nil,
  job = nil,
}

local function has_agy()
  if vim.fn.executable("agy") == 1 then
    return true
  end
  vim.notify(
    "Antigravity CLI (`agy`) was not found on PATH.\nInstall it or add it to PATH to use the agent drawer.",
    vim.log.levels.WARN,
    { title = "Antigravity (agy)" }
  )
  return false
end

local function project_root()
  local root = vim.fs.root(0, { ".git", "pyproject.toml", "Cargo.toml", "package.json", "flake.nix" })
  return root or vim.fn.getcwd()
end

local function is_buf_alive()
  return state.buf ~= nil
    and vim.api.nvim_buf_is_valid(state.buf)
    and state.job ~= nil
    and vim.fn.jobwait({ state.job }, 0)[1] == -1
end

local function is_win_open()
  return state.win ~= nil and vim.api.nvim_win_is_valid(state.win)
end

local function open_drawer_win(buf)
  local width = math.max(54, math.floor(vim.o.columns * 0.42))
  vim.cmd("botright vertical " .. width .. "split")
  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win, buf)

  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].winfixwidth = true
  vim.wo[win].winbar = ""
  vim.wo[win].spell = false

  state.win = win
  return win
end

local function start_session(extra_args)
  if not has_agy() then
    return false
  end

  local root = project_root()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "hide"
  vim.bo[buf].filetype = "agy"

  open_drawer_win(buf)

  local cmd = { "agy" }
  for _, arg in ipairs(extra_args or {}) do
    table.insert(cmd, arg)
  end

  local job = vim.fn.jobstart(cmd, {
    term = true,
    cwd = root,
    on_exit = function()
      vim.schedule(function()
        if state.buf == buf then
          state.job = nil
        end
      end)
    end,
  })

  if job <= 0 then
    vim.notify("Failed to launch `agy` terminal session.", vim.log.levels.ERROR, { title = "Antigravity" })
    return false
  end

  state.buf = buf
  state.job = job
  vim.cmd("startinsert")
  return true
end

function M.toggle()
  if is_win_open() then
    vim.api.nvim_win_close(state.win, true)
    state.win = nil
    return
  end

  if is_buf_alive() then
    open_drawer_win(state.buf)
    vim.cmd("startinsert")
    return
  end

  start_session({})
end

function M.continue_last()
  if is_buf_alive() then
    if not is_win_open() then
      open_drawer_win(state.buf)
    else
      vim.api.nvim_set_current_win(state.win)
    end
    vim.cmd("startinsert")
    return
  end
  start_session({ "-c" })
end

function M.new_session()
  if is_win_open() then
    vim.api.nvim_win_close(state.win, true)
    state.win = nil
  end
  if state.job and vim.fn.jobwait({ state.job }, 0)[1] == -1 then
    pcall(vim.fn.jobstop, state.job)
  end
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    pcall(vim.api.nvim_buf_delete, state.buf, { force = true })
  end
  state.buf = nil
  state.job = nil
  start_session({})
end

function M.send_text(text)
  if not is_buf_alive() then
    if not start_session({}) then
      return
    end
    -- Give the TUI a brief moment to initialize before injecting text
    vim.defer_fn(function()
      if is_buf_alive() then
        vim.api.nvim_chan_send(state.job, text)
      end
    end, 600)
    return
  end

  if not is_win_open() then
    open_drawer_win(state.buf)
  else
    vim.api.nvim_set_current_win(state.win)
  end

  vim.api.nvim_chan_send(state.job, text)
  vim.cmd("startinsert")
end

local function relative_file()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return nil
  end
  return vim.fn.fnamemodify(file, ":.")
end

function M.send_context(is_visual)
  local rel = relative_file()
  if not rel then
    vim.notify("Current buffer has no file path to reference.", vim.log.levels.WARN, { title = "Antigravity" })
    return
  end

  local ref
  if is_visual then
    local start_line = vim.fn.line("v")
    local end_line = vim.fn.line(".")
    if start_line > end_line then
      start_line, end_line = end_line, start_line
    end
    -- Leave visual mode cleanly before focusing the drawer
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    ref = string.format("@%s:L%d-L%d ", rel, start_line, end_line)
  else
    local line = vim.api.nvim_win_get_cursor(0)[1]
    ref = string.format("@%s:L%d ", rel, line)
  end

  M.send_text(ref)
end

function M.send_diagnostics()
  local rel = relative_file()
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local diags = vim.diagnostic.get(0, { lnum = row - 1 })

  if #diags == 0 then
    vim.notify("No diagnostics on the current line.", vim.log.levels.INFO, { title = "Antigravity" })
    return
  end

  local msgs = {}
  for _, d in ipairs(diags) do
    local msg = (d.message or ""):gsub("%s+", " ")
    table.insert(msgs, msg)
  end

  local prefix = rel and string.format("@%s:L%d", rel, row) or ("Line " .. row)
  M.send_text(string.format("%s — diagnostic: %s ", prefix, table.concat(msgs, "; ")))
end

function M.setup()
  local map = vim.keymap.set

  map({ "n", "t" }, "<leader>aa", M.toggle, { desc = "Toggle Antigravity (agy) drawer" })
  map("n", "<leader>ac", M.continue_last, { desc = "Continue last agy conversation" })
  map("n", "<leader>an", M.new_session, { desc = "New agy session" })
  map("n", "<leader>as", function()
    M.send_context(false)
  end, { desc = "Send file:line reference to agy" })
  map("v", "<leader>as", function()
    M.send_context(true)
  end, { desc = "Send visual range reference to agy" })
  map("n", "<leader>ad", M.send_diagnostics, { desc = "Send line diagnostics to agy" })
end

return M
