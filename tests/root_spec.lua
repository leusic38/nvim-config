-- Racine du projet : celle du buffer, sauf pour un fichier hors du projet du dossier courant.
local t = require("helpers")
local root = require("manu.root")

local tmp = vim.uv.fs_realpath(vim.fn.tempname():match("(.*)/")) .. "/root_spec"
vim.fn.delete(tmp, "rf")
local proj = tmp .. "/projet"
vim.fn.mkdir(proj .. "/.git", "p")
vim.fn.mkdir(proj .. "/src", "p")
vim.fn.writefile({}, proj .. "/src/a.txt")

local config_real = vim.uv.fs_realpath(vim.fn.stdpath("config"))
vim.cmd.cd(proj)

vim.cmd.edit(proj .. "/src/a.txt")
t.eq(root(), proj, "fichier du projet : racine du projet")

vim.cmd.edit(config_real .. "/init.lua")
t.eq(root(), proj, "fichier de la config ouvert depuis le projet : reste sur le projet")

vim.cmd.cd(proj .. "/src")
vim.cmd.edit(proj .. "/src/a.txt")
t.eq(root(), proj, "dossier courant dans le projet : racine du projet")

vim.cmd.cd(config_real)
vim.cmd.edit(config_real .. "/init.lua")
t.eq(root(), config_real, "dans la config : racine de la config")

vim.fn.delete(tmp, "rf")
t.finish()
