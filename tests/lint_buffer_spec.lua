-- Lint : l'anti-rebond lance les linters sur le buffer qui les a déclenchés, pas sur celui
-- devenu courant entre-temps (un terminal Claude ouvert juste après un .sql recevait sqlfluff).
local t = require("helpers")
local lint = require("lint")

local seen = {}
local original = lint.try_lint
lint.try_lint = function(names)
  table.insert(seen, { buf = vim.api.nvim_get_current_buf(), names = names })
end

local path = vim.fn.tempname() .. ".sql"
vim.fn.writefile({ "SELECT 1;" }, path)
vim.cmd("edit " .. path)
local sql_buf = vim.api.nvim_get_current_buf()
vim.bo[sql_buf].filetype = "sql"
vim.wait(300)
seen = {}

vim.api.nvim_exec_autocmds("InsertLeave", { buffer = sql_buf })
vim.cmd("tabnew")
vim.cmd.terminal("sleep 5")
local term_buf = vim.api.nvim_get_current_buf()
vim.wait(400)

t.eq(#seen, 1, "un seul lint")
t.eq(seen[1] and seen[1].buf, sql_buf, "lint sur le buffer SQL, pas sur le terminal")
t.eq(vim.api.nvim_get_current_buf(), term_buf, "le terminal reste le buffer courant")

-- Buffer supprimé avant la fin du délai : rien à linter, pas d'erreur.
seen = {}
vim.api.nvim_exec_autocmds("InsertLeave", { buffer = sql_buf })
vim.api.nvim_buf_delete(sql_buf, { force = true })
vim.wait(400)
t.eq(#seen, 0, "buffer supprimé : pas de lint")

lint.try_lint = original
t.finish()
