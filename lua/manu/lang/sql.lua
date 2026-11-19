-- SQL / PostgreSQL : un client de base de données « façon DBeaver » (modèle de lang/lua.lua).
--
-- vim-dadbod            : moteur (connexion, exécution des requêtes via psql / sqlite3).
-- vim-dadbod-ui         : panneau des connexions, tables, requêtes enregistrées.
-- vim-dadbod-completion : complétion des tables et colonnes (source blink, SQL seulement).
--
-- Connexions : celles du projet (.nvim/dadbod.lua) puis celles de DBeaver (manu.dbeaver,
-- mots de passe déchiffrés en mémoire). Les connexions « Prod… » sont en lecture seule.
-- Client SQL sur l'hôte : il se connecte par le réseau, comme DBeaver.

vim.pack.add({
  "https://github.com/tpope/vim-dadbod",
  "https://github.com/kristijanhusak/vim-dadbod-ui",
  "https://github.com/kristijanhusak/vim-dadbod-completion",
}, { confirm = false })

local M = {}

vim.g.db_ui_use_nerd_fonts = 1
-- Icônes de dépliage en dictionnaires (vides : icônes par défaut gardées). Sinon dadbod-ui
-- retire deux fois les mêmes clés (sous silent!) et laisse E716 dans v:errmsg au démarrage.
vim.g.db_ui_icons = { expanded = vim.empty_dict(), collapsed = vim.empty_dict() }
vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"
vim.g.db_ui_tmp_query_location = vim.fn.stdpath("data") .. "/db_ui/tmp"
vim.g.db_ui_show_database_icon = 1
vim.g.db_ui_auto_execute_table_helpers = 1
vim.g.db_ui_win_position = "left"
vim.g.db_ui_winwidth = 40
vim.g.db_ui_force_echo_notifications = 0
vim.g.db_ui_execute_on_save = 0

--- Connexions du projet : <cwd>/.nvim/dadbod.lua → { dbs = { { name =, url = } } }.
local function project_dbs()
  local path = assert(vim.uv.cwd()) .. "/.nvim/dadbod.lua"
  if not vim.uv.fs_stat(path) then
    return {}
  end
  local ok, config = pcall(dofile, path)
  if ok and type(config) == "table" and type(config.dbs) == "table" then
    return vim.deepcopy(config.dbs)
  end
  return {}
end

local loaded = false

--- Remplit vim.g.dbs : projet d'abord, puis DBeaver.
function M.load_dbs()
  local dbs = project_dbs()
  vim.list_extend(dbs, require("manu.dbeaver").connections())
  vim.g.dbs = dbs
  loaded = true
end

-- Le déchiffrement DBeaver n'a lieu qu'à la première ouverture du panneau, pas au démarrage.
local function ensure_loaded()
  if not loaded then
    M.load_dbs()
  end
end

vim.api.nvim_create_autocmd("DirChanged", {
  group = vim.api.nvim_create_augroup("manu_sql_dbs", { clear = true }),
  callback = function()
    if loaded then
      M.load_dbs()
    end
  end,
})

-- Fenêtre de résultats : la moitié de l'écran, sans retour à la ligne.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("manu_sql_dbout", { clear = true }),
  pattern = "dbout",
  callback = function()
    vim.cmd("resize " .. math.floor(vim.o.lines * 0.5))
    vim.opt_local.wrap = false
  end,
})

-- ─── Production : bandeau sur les requêtes en lecture seule ─────────────────

--- Connexion de production ? URL en transactions lecture seule, ou nom « Prod… » (connexion
--- ajoutée à la main, sans l'option).
function M.is_production(url, name)
  if type(url) == "string" and url:find("default_transaction_read_only", 1, true) then
    return true
  end
  for _, pattern in ipairs(require("manu.dbeaver").read_only_patterns) do
    if type(name) == "string" and name:match(pattern) then
      return true
    end
  end
  return false
end

--- Nom de la connexion d'une URL (vim.g.dbs), pour le bandeau.
local function db_name(url)
  for _, d in ipairs(vim.g.dbs or {}) do
    if d.url == url then
      return d.name
    end
  end
end

--- Pose ou retire le bandeau rouge de la fenêtre selon la connexion du buffer (b:db, posé
--- par dadbod-ui sur un buffer de requête).
function M.update_banner(win)
  win = win or vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local url = vim.b[buf].db
  local name = vim.b[buf].dbui_db_key_name or db_name(url)
  if type(url) == "string" and M.is_production(url, name) then
    vim.wo[win].winbar = "%#ManuDbProduction#  PRODUCTION — lecture seule"
      .. (name and ("  ·  " .. name:gsub("%%", "%%%%")) or "")
      .. " %*"
    vim.w[win].manu_db_banner = true
  elseif vim.w[win].manu_db_banner then
    vim.wo[win].winbar = ""
    vim.w[win].manu_db_banner = nil
  end
end

local function banner_hl()
  local err = vim.api.nvim_get_hl(0, { name = "DiagnosticError", link = false })
  vim.api.nvim_set_hl(0, "ManuDbProduction", { fg = "#ffffff", bg = err.fg or "#c0392b", bold = true })
end
banner_hl()

local banner_group = vim.api.nvim_create_augroup("manu_sql_production", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", { group = banner_group, callback = banner_hl })
vim.api.nvim_create_autocmd({ "BufWinEnter", "BufEnter", "FileType" }, {
  group = banner_group,
  callback = function()
    -- b:db est posé par dadbod-ui juste après l'ouverture du buffer.
    vim.schedule(function()
      M.update_banner()
    end)
  end,
})
vim.api.nvim_create_autocmd("User", {
  group = banner_group,
  pattern = "DBUIOpened",
  callback = function()
    M.update_banner()
  end,
})

local map = vim.keymap.set
local function with_dbs(cmd)
  return function()
    ensure_loaded()
    vim.cmd(cmd)
  end
end
map("n", "<leader>Du", with_dbs("DBUIToggle"), { desc = "Base de données : panneau" })
map("n", "<leader>Da", with_dbs("DBUIAddConnection"), { desc = "Base de données : ajouter une connexion" })
map("n", "<leader>Df", with_dbs("DBUIFindBuffer"), { desc = "Base de données : rattacher le buffer à une connexion" })
map("n", "<leader>Dr", "<cmd>DBUIRenameBuffer<cr>", { desc = "Base de données : renommer le buffer de requête" })
map("n", "<leader>Dq", "<cmd>DBUILastQueryInfo<cr>", { desc = "Base de données : infos de la dernière requête" })

require("manu.treesitter").install({ "sql" })

return M
