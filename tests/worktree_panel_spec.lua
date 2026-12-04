-- Panneau latéral des worktrees : liste, worktree courant, état (modifs, onglet), suivi des
-- onglets, ouverture automatique au 2e worktree ouvert, <CR> pour y aller.
local t = require("helpers")
local panel = require("manu.worktree_panel")

-- Dépôt temporaire avec un worktree lié et une modification non commitée.
local tmp = vim.uv.fs_realpath(vim.fn.tempname():match("^(.*)/") or "/tmp") .. "/wt-" .. vim.uv.os_getpid()
local repo, linked = tmp .. "/depot", tmp .. "/depot.worktrees/feature-x"
local function sh(cmd)
  local r = vim.system({ "sh", "-c", cmd }, { text = true }):wait()
  assert(r.code == 0, cmd .. " : " .. (r.stderr or ""))
end
sh(("mkdir -p %s && cd %s && git init -q -b main && git config user.email t@t && git config user.name t"):format(repo, repo))
sh(("cd %s && echo a > a.txt && git add a.txt && git commit -qm init"):format(repo))
sh(("cd %s && git worktree add -q -b feature-x %s"):format(repo, linked))
sh(("echo modif >> %s/a.txt"):format(linked))

vim.cmd.cd(repo)
local maps = {}
for _, m in ipairs(vim.api.nvim_get_keymap("n")) do
  maps[vim.fn.keytrans(m.lhsraw):gsub("^<Space>", "<leader>")] = true
end
t.ok(maps["<leader>al"], "raccourci <leader>al")

local function panel_win()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w)) == "manu://worktrees" then
      return w
    end
  end
end
-- Ouvrir un 2e worktree dans un onglet : le panneau apparaît tout seul.
t.ok(not panel_win(), "pas de panneau avec un seul worktree ouvert")
require("manu.worktree").open(linked)
t.ok(t.wait(function()
  return panel_win() ~= nil
end, 3000), "2e worktree ouvert : panneau ouvert automatiquement")
vim.cmd("tabclose")
panel.open()
t.ok(panel_win(), "panneau ouvert dans l'onglet")
local function text()
  return table.concat(vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(panel_win()), 0, -1, false), "\n")
end
t.ok(text():find("2 worktrees", 1, true), "en-tête : 2 worktrees")
t.ok(text():find("● main", 1, true), "worktree courant marqué ●")
t.ok(text():find("feature-x", 1, true), "worktree lié listé")
t.ok(text():find("±1", 1, true), "modification non commitée du worktree lié")
t.ok(vim.api.nvim_get_current_win() ~= panel_win(), "le curseur reste dans la fenêtre principale")

-- <CR> sur feature-x : onglet du worktree, panneau suivi, ● déplacé.
vim.api.nvim_set_current_win(panel_win())
vim.fn.search("feature-x")
local cr
for _, m in ipairs(vim.api.nvim_buf_get_keymap(0, "n")) do
  if m.lhs == "<CR>" then
    cr = m.callback
  end
end
cr()
t.ok(t.wait(function()
  return vim.fs.normalize(vim.fn.getcwd()) == vim.fs.normalize(linked)
end, 3000), "<CR> ouvre l'onglet du worktree (:tcd)")
t.ok(t.wait(function()
  return panel_win() ~= nil and text():find("● feature-x", 1, true) ~= nil
end, 3000), "panneau présent dans le nouvel onglet, ● sur feature-x")
t.ok(text():find("onglet", 1, true), "worktrees ouverts marqués « onglet »")

-- Fermeture à la main : plus de réouverture automatique.
panel.close(true)
t.ok(not panel_win(), "panneau fermé")
panel.auto_open()
t.ok(not panel_win(), "fermé à la main : pas de réouverture auto")

t.finish()
