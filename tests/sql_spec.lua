-- SQL : connexions DBeaver (faux magasin chiffré par le test) et projet, lecture seule des
-- connexions de production, panneau dadbod-ui.
local t = require("helpers")
local sql = require("manu.lang.sql")

local KEY = "babb4a9f774ab853c96c2d653dfe544a" -- clé publique de DBeaver
local IV = "00112233445566778899aabbccddeeff"

local tmp = vim.fn.tempname() .. "-sql"
local ws = tmp .. "/dbeaver"
vim.fn.mkdir(ws, "p")
vim.fn.writefile({ vim.json.encode({
  connections = {
    ["pg-local"] = { name = "local_lama", driver = "postgres-jdbc", configuration = { host = "127.0.0.1", port = "5432", database = "lama" } },
    ["pg-prod"] = { name = "Prod_x", driver = "postgres-jdbc", configuration = { host = "prod.example", port = "5432", database = "main" } },
    ["lite"] = { name = "t.db", driver = "sqlite_jdbc", configuration = { database = "/tmp/t.db" } },
  },
}) }, ws .. "/data-sources.json")
local creds = vim.json.encode({
  ["pg-local"] = { ["#connection"] = { user = "manu", password = "p@ss%" } },
  ["pg-prod"] = { ["#connection"] = { user = "ro", password = "secret" } },
})
local enc = vim.system({ "openssl", "enc", "-aes-128-cbc", "-K", KEY, "-iv", IV }, { stdin = creds }):wait()
t.eq(enc.code, 0, "chiffrement du faux magasin")
local iv_bytes = IV:gsub("..", function(h)
  return string.char(tonumber(h, 16))
end)
local fd = assert(io.open(ws .. "/credentials-config.json", "wb"))
fd:write(iv_bytes .. enc.stdout)
fd:close()
vim.g.manu_dbeaver_workspace = ws

-- Projet avec .nvim/dadbod.lua
vim.fn.mkdir(tmp .. "/proj/.nvim", "p")
vim.fn.writefile({ 'return { dbs = { { name = "projet", url = "postgresql://localhost/projet" } } }' }, tmp .. "/proj/.nvim/dadbod.lua")

t.eq(vim.g.dbs, nil, "pas de déchiffrement au démarrage")

vim.cmd.cd(tmp .. "/proj")
sql.load_dbs()
local dbs = vim.g.dbs
local by = {}
for i, d in ipairs(dbs) do
  by[d.name] = d.url
  by["#" .. d.name] = i
end
t.eq(dbs[1].name, "projet", "connexion du projet en premier")
t.eq(by["local_lama"], "postgresql://manu:p%40ss%25@127.0.0.1:5432/lama", "DBeaver : mot de passe déchiffré et encodé")
t.ok(by["Prod_x [RO]"] and by["Prod_x [RO]"]:find("options=-c%20default_transaction_read_only%3Don", 1, true), "prod : lecture seule et [RO]")
t.eq(by["t.db"], "sqlite:/tmp/t.db", "sqlite")

-- Sans openssl : pas de mot de passe, pas d'erreur.
local path = vim.env.PATH
vim.env.PATH = "/nonexistent"
local ok = pcall(sql.load_dbs)
vim.env.PATH = path
t.ok(ok, "sans openssl : pas d'erreur")
local nopw
for _, d in ipairs(vim.g.dbs) do
  if d.name == "local_lama" then
    nopw = d.url
  end
end
t.eq(nopw, "postgresql://127.0.0.1:5432/lama", "sans openssl : URL sans mot de passe")

t.ok(vim.g.db_ui_save_location:find(vim.fn.stdpath("data"), 1, true) == 1, "requêtes enregistrées sous stdpath(data)")
t.eq(vim.fn.exists(":DBUI"), 2, ":DBUI existe")
local maps = {}
for _, m in ipairs(vim.api.nvim_get_keymap("n")) do
  maps[vim.fn.keytrans(m.lhsraw):gsub("^<Space>", "<leader>")] = true
end
for _, k in ipairs({ "<leader>Du", "<leader>Da", "<leader>Df", "<leader>Dr", "<leader>Dq" }) do
  t.ok(maps[k], "raccourci " .. k)
end
t.ok(not maps["<leader>D"], "<leader>D est un groupe, pas un raccourci")

-- Bandeau production
local prod_url
for _, d in ipairs(dbs) do
  if d.name == "Prod_x [RO]" then
    prod_url = d.url
  end
end
vim.g.dbs = dbs
vim.cmd("enew")
vim.bo.filetype = "sql"
vim.b.db = prod_url
sql.update_banner()
t.ok(vim.wo.winbar:find("PRODUCTION", 1, true), "bandeau PRODUCTION sur une requête de prod")
t.ok(vim.wo.winbar:find("Prod_x", 1, true), "bandeau : nom de la connexion")
t.ok(vim.wo.winbar:find("ManuDbProduction", 1, true), "bandeau : surlignage rouge")
vim.b.db = "postgresql://manu@127.0.0.1:5432/lama"
sql.update_banner()
t.eq(vim.wo.winbar, "", "pas de bandeau sur local_lama")
t.ok(sql.is_production("postgresql://x@h/db", "prod_manuelle"), "nom prod… sans option : production")
t.ok(not sql.is_production("postgresql://x@h/db", "Sandbox_main"), "Sandbox : pas production")

-- Panneau dans son propre onglet
vim.cmd("silent! %bwipeout!")
vim.cmd("vsplit")
local code_tab = vim.api.nvim_get_current_tabpage()
local code_wins = vim.api.nvim_tabpage_list_wins(0)
local function dbui_wins(tab)
  return vim.tbl_filter(function(w)
    return vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "dbui"
  end, vim.api.nvim_tabpage_list_wins(tab))
end
local function press()
  vim.api.nvim_feedkeys(vim.keycode("<leader>Du"), "x", false)
end
local before = #vim.api.nvim_list_bufs()
press()
local panel_tab = vim.api.nvim_get_current_tabpage()
t.ok(panel_tab ~= code_tab, "panneau : nouvel onglet")
t.eq(#dbui_wins(panel_tab), 1, "panneau ouvert dans cet onglet")
t.eq(vim.api.nvim_tabpage_list_wins(code_tab), code_wins, "fenêtres de code inchangées")
vim.api.nvim_set_current_tabpage(code_tab)
press()
t.eq(vim.api.nvim_get_current_tabpage(), panel_tab, "depuis le code : retour au même onglet")
t.eq(#vim.api.nvim_list_tabpages(), 2, "pas de deuxième onglet de base")
vim.cmd("DBUIClose")
press()
t.eq(#dbui_wins(panel_tab), 1, "panneau fermé avec q : rouvert dans son onglet")
press()
t.eq(vim.api.nvim_list_tabpages(), { code_tab }, "depuis l'onglet : fermé, retour au code")
t.eq(#vim.api.nvim_list_bufs(), before, "pas de buffer vide laissé")
press()
vim.cmd("tabonly")
press()
t.eq(#vim.api.nvim_list_tabpages(), 1, "seul onglet : fermé sans erreur")
t.eq(#dbui_wins(0), 0, "seul onglet : plus de panneau")

t.finish()
