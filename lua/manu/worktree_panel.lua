-- Panneau latéral des worktrees du dépôt courant : on voit d'un coup d'œil sur quelles
-- branches on travaille, lesquelles ont des modifications, et où tourne un Claude.
--
--   ● feature-x                     ● = worktree de l'onglet courant
--     ~/Projects/lama.worktrees/…
--     ±3  ↑1  onglet  claude        modifs · en avance/retard · ouvert · agent sidekick
--
-- Il suit l'onglet courant (chaque worktree a son onglet, :tcd) : ouvert, il réapparaît
-- dans chaque onglet. Il s'ouvre tout seul quand un 2e worktree est ouvert, sauf si on l'a
-- fermé. Touches dans le panneau : <CR> aller au worktree, a y aller avec Claude, c créer,
-- d supprimer, r rafraîchir, q fermer.

local M = {}

local NAME = "manu://worktrees"
local WIDTH = 36
local ns = vim.api.nvim_create_namespace("manu_worktree_panel")

local state = {
  open = false, -- panneau voulu (suit les onglets)
  closed_by_user = false, -- fermé à la main : pas de réouverture automatique
  buf = nil,
  rows = {}, -- ligne → worktree
}

local function worktree()
  return require("manu.worktree")
end

-- ─── Données ───────────────────────────────────────────────────────────────

--- Dossiers des onglets ouverts (worktree affiché dans un onglet ?).
local function tab_dirs()
  local dirs = {}
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    dirs[vim.fs.normalize(vim.fn.getcwd(-1, vim.api.nvim_tabpage_get_number(tab)))] = true
  end
  return dirs
end

--- Dossiers où tourne une session Claude (sidekick, tmux comprise).
local function claude_dirs()
  local dirs = {}
  local ok, states = pcall(function()
    return require("sidekick.cli.state").get({ name = "claude" })
  end)
  for _, st in ipairs(ok and states or {}) do
    local cwd = st.session and st.session.cwd
    if cwd then
      dirs[vim.fs.normalize(cwd)] = st.attached and "attaché" or "actif"
    end
  end
  return dirs
end

--- Modifications non commitées, avance/retard sur la branche suivie.
local function git_status(path)
  local git = worktree().git
  local out = git({ "status", "--porcelain" }, path) or ""
  local dirty = 0
  for _ in out:gmatch("[^\n]+") do
    dirty = dirty + 1
  end
  local ab = git({ "rev-list", "--left-right", "--count", "@{upstream}...HEAD" }, path)
  local behind, ahead = (ab or ""):match("(%d+)%s+(%d+)")
  return dirty, tonumber(ahead), tonumber(behind)
end

--- Worktrees du dépôt de l'onglet courant, enrichis.
function M.collect()
  local items = worktree().list({ quiet = true })
  local tabs, claude = tab_dirs(), claude_dirs()
  local cwd = vim.fs.normalize(vim.fn.getcwd())
  for _, wt in ipairs(items) do
    local path = vim.fs.normalize(wt.path)
    wt.current = path == cwd
    wt.in_tab = tabs[path] or false
    wt.claude = claude[path]
    wt.dirty, wt.ahead, wt.behind = git_status(path)
  end
  return items
end

-- ─── Rendu ─────────────────────────────────────────────────────────────────

local function render()
  local buf = state.buf
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then
    return
  end
  local items = M.collect()
  local lines, hls, rows = {}, {}, {}
  local function add(text, spans)
    table.insert(lines, text)
    for _, sp in ipairs(spans or {}) do
      table.insert(hls, { #lines - 1, sp[1], sp[2], sp[3] })
    end
  end

  if #items == 0 then
    add(" Pas de dépôt git ici.", { { 0, -1, "Comment" } })
  else
    local repo = vim.fn.fnamemodify(items[1].path, ":t")
    local head = (" %s · %d worktree%s"):format(repo, #items, #items > 1 and "s" or "")
    add(head, { { 0, -1, "Title" } })
    add("")
    for _, wt in ipairs(items) do
      local mark = wt.current and "●" or (wt.main and "◆" or " ")
      local l1 = (" %s %s"):format(mark, wt.branch)
      add(l1, {
        { 1, 1 + #mark, wt.current and "DiagnosticOk" or "Comment" },
        { 2 + #mark, -1, wt.current and "Title" or "Normal" },
      })
      rows[#lines] = wt
      local path = vim.fn.fnamemodify(wt.path, ":~")
      if #path > WIDTH - 4 then
        -- Garder la fin du chemin, coupée sur un « / » (pas au milieu d'un nom).
        local tail = path:sub(-(WIDTH - 5))
        path = "…" .. (tail:match("^[^/]*(/.*)$") or tail)
      end
      add("   " .. path, { { 0, -1, "Comment" } })
      rows[#lines] = wt
      -- État : modifications, avance/retard, onglet, Claude.
      local parts, spans, col = {}, {}, 3
      local function part(text, hl)
        table.insert(parts, text)
        table.insert(spans, { col, col + #text, hl })
        col = col + #text + 2
      end
      if wt.dirty and wt.dirty > 0 then
        part("±" .. wt.dirty, "DiagnosticWarn")
      end
      if wt.ahead and wt.ahead > 0 then
        part("↑" .. wt.ahead, "DiagnosticInfo")
      end
      if wt.behind and wt.behind > 0 then
        part("↓" .. wt.behind, "DiagnosticHint")
      end
      if wt.in_tab then
        part("onglet", "Directory")
      end
      if wt.claude then
        part("claude " .. wt.claude, "Special")
      end
      if #parts == 0 then
        part("propre", "Comment")
      end
      add("   " .. table.concat(parts, "  "), spans)
      rows[#lines] = wt
      add("")
    end
  end
  add(" <CR> aller  a +Claude  c créer", { { 0, -1, "Comment" } })
  add(" d suppr.  r rafraîchir  q fermer", { { 0, -1, "Comment" } })

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, h in ipairs(hls) do
    local line = lines[h[1] + 1] or ""
    vim.api.nvim_buf_set_extmark(buf, ns, h[1], h[2], {
      end_col = h[3] < 0 and #line or math.min(h[3], #line),
      hl_group = h[4],
    })
  end
  state.rows = rows
end

-- ─── Fenêtre ───────────────────────────────────────────────────────────────

local function panel_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_buf(win) == state.buf then
      return win
    end
  end
end

local function selected()
  return state.rows[vim.api.nvim_win_get_cursor(0)[1]]
end

--- Revenir dans la fenêtre principale de l'onglet (hors panneau).
local function main_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if win ~= panel_win() and vim.api.nvim_win_get_config(win).relative == "" then
      return win
    end
  end
end

local function ensure_buf()
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    return state.buf
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_name(buf, NAME)
  vim.bo[buf].filetype = "manu-worktrees"
  vim.bo[buf].bufhidden = "hide"
  vim.bo[buf].swapfile = false
  vim.bo[buf].modifiable = false
  local function bmap(lhs, fn, desc)
    vim.keymap.set("n", lhs, fn, { buffer = buf, nowait = true, silent = true, desc = desc })
  end
  local function go(agent)
    return function()
      local wt = selected()
      if not wt then
        return
      end
      local win = main_win()
      if win then
        vim.api.nvim_set_current_win(win)
      end
      worktree().open(wt.path, { agent = agent })
    end
  end
  bmap("<CR>", go(false), "Worktrees : aller au worktree")
  bmap("a", go(true), "Worktrees : aller au worktree avec Claude")
  bmap("c", function()
    worktree().create()
  end, "Worktrees : créer")
  bmap("d", function()
    local wt = selected()
    if wt then
      worktree().remove_one(wt, M.refresh)
    end
  end, "Worktrees : supprimer")
  bmap("r", M.refresh, "Worktrees : rafraîchir")
  bmap("q", function()
    M.close(true)
  end, "Worktrees : fermer le panneau")
  state.buf = buf
  return buf
end

--- Affiche le panneau dans l'onglet courant (sans y déplacer le curseur).
local function show_here()
  if panel_win() then
    return
  end
  local cur = vim.api.nvim_get_current_win()
  ensure_buf()
  vim.cmd("topleft vertical " .. WIDTH .. "split")
  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win, state.buf)
  for opt, val in pairs({
    number = false,
    relativenumber = false,
    signcolumn = "no",
    foldcolumn = "0",
    wrap = false,
    list = false,
    cursorline = true,
    winfixwidth = true,
    spell = false,
  }) do
    vim.wo[win][0][opt] = val
  end
  if vim.api.nvim_win_is_valid(cur) then
    vim.api.nvim_set_current_win(cur)
  end
end

function M.is_open()
  return state.open
end

function M.open()
  state.open = true
  state.closed_by_user = false
  show_here()
  render()
end

--- Ferme le panneau dans tous les onglets. by_user : ne plus le rouvrir automatiquement.
function M.close(by_user)
  state.open = false
  if by_user then
    state.closed_by_user = true
  end
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
      if vim.api.nvim_win_get_buf(win) == state.buf and #vim.api.nvim_tabpage_list_wins(tab) > 1 then
        vim.api.nvim_win_close(win, true)
      end
    end
  end
end

function M.toggle()
  if state.open then
    M.close(true)
  else
    M.open()
  end
end

function M.refresh()
  if state.open then
    render()
  end
end

--- Plusieurs worktrees ouverts dans des onglets → ouvrir le panneau, sauf s'il a été fermé
--- à la main.
function M.auto_open()
  if state.open or state.closed_by_user then
    return
  end
  local tabs, n = tab_dirs(), 0
  for _, wt in ipairs(worktree().list({ quiet = true })) do
    if tabs[vim.fs.normalize(wt.path)] then
      n = n + 1
    end
  end
  if n >= 2 then
    M.open()
  end
end

-- ─── Suivi ─────────────────────────────────────────────────────────────────

local group = vim.api.nvim_create_augroup("manu_worktree_panel", { clear = true })
-- Suivre l'onglet courant : le panneau réapparaît dans chaque onglet, contenu à jour.
vim.api.nvim_create_autocmd({ "TabEnter", "DirChanged" }, {
  group = group,
  callback = function()
    if state.open then
      vim.schedule(function()
        show_here()
        render()
      end)
    end
  end,
})
-- Modifications, sessions Claude : rafraîchir de temps en temps (anti-rebond).
local timer = vim.uv.new_timer()
vim.api.nvim_create_autocmd({ "BufWritePost", "FocusGained", "TermClose", "User" }, {
  group = group,
  callback = function(ev)
    if not state.open or (ev.event == "User" and not tostring(ev.match):find("^Sidekick")) then
      return
    end
    timer:stop()
    timer:start(300, 0, vim.schedule_wrap(render))
  end,
})
-- Fermé avec :q dans un onglet : on considère que le panneau n'est plus voulu.
vim.api.nvim_create_autocmd("WinClosed", {
  group = group,
  callback = function(ev)
    local win = tonumber(ev.match)
    if state.open and win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == state.buf then
      vim.schedule(function()
        if not panel_win() then
          M.close(true)
        end
      end)
    end
  end,
})

vim.keymap.set("n", "<leader>al", M.toggle, { desc = "Worktrees : panneau latéral" })

return M
