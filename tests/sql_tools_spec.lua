-- SQL : complétion dadbod seulement en SQL, sqlfluff postgres (lint toujours, formatage avec
-- config projet ou dans un buffer de requête dadbod-ui).
local t = require("helpers")
local sql = require("manu.lang.sql")

local cfg = require("blink.cmp.config")
t.ok(vim.tbl_contains(cfg.sources.per_filetype.sql or {}, "dadbod"), "dadbod dans les sources SQL")
t.eq(cfg.sources.providers.dadbod.module, "vim_dadbod_completion.blink", "provider dadbod")
t.ok(cfg.sources.per_filetype.php == nil and not vim.tbl_contains(cfg.sources.default, "dadbod"), "pas de dadbod hors SQL")

t.ok(t.wait(function()
  return vim.fn.executable("sqlfluff") == 1
end, 120000), "sqlfluff disponible (Mason)")
t.eq(require("lint").linters_by_ft.sql, { "sqlfluff_pg" }, "sqlfluff en lint SQL")

local tmp = vim.fn.tempname() .. "-sqltools"
local ugly = { "select a,b from t where a=1" }
local function mk(name, files)
  local dir = tmp .. "/" .. name
  for path, lines in pairs(files) do
    vim.fn.mkdir(vim.fs.dirname(dir .. "/" .. path), "p")
    vim.fn.writefile(lines, dir .. "/" .. path)
  end
  return dir
end
local with = mk("with", { [".sqlfluff"] = { "[sqlfluff]", "dialect = postgres" }, ["q.sql"] = ugly })
local without = mk("without", { ["q.sql"] = ugly })

local function save(path, before)
  vim.cmd("edit! " .. path)
  if before then
    before()
  end
  vim.cmd("write")
  local lines = vim.fn.readfile(path)
  vim.cmd("bwipeout!")
  return lines
end

local formatted = save(with .. "/q.sql")
t.ok(not vim.deep_equal(formatted, ugly), "avec .sqlfluff : reformaté (" .. vim.inspect(formatted) .. ")")
t.eq(save(without .. "/q.sql"), ugly, "sans config : inchangé")
local q = save(without .. "/q.sql", function()
  vim.b.db = "postgresql://localhost/x" -- buffer de requête dadbod-ui
end)
t.ok(not vim.deep_equal(q, ugly), "buffer de requête dadbod-ui : formaté (postgres)")

-- Lint : dialecte postgres sans config, celui du projet sinon.
vim.cmd("edit " .. without .. "/q.sql")
t.ok(vim.tbl_contains(require("lint").linters.sqlfluff_pg().args, "--dialect=postgres"), "lint : --dialect=postgres sans config")
vim.cmd("edit " .. with .. "/q.sql")
t.ok(not vim.tbl_contains(require("lint").linters.sqlfluff_pg().args, "--dialect=postgres"), "lint : dialecte de la config du projet")
t.ok(t.wait(function()
  return vim.treesitter.get_parser(0, "sql", { error = false }) ~= nil
end, 60000), "parser sql")

t.finish()
