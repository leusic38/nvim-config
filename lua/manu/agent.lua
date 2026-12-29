-- Claude via sidekick, toujours celui du répertoire courant (:tcd de l'onglet).
-- Les helpers de sidekick prennent n'importe quelle session attachée : avec un
-- Claude par worktree, ils viseraient (ou demanderaient) le mauvais.

local M = {}

local TOOL = "claude"

local function here_attached()
  return require("sidekick.cli.state").get({ name = TOOL, cwd = true, attached = true })
end

-- Le serveur tmux garde le dossier depuis lequel il a démarré. Lancé par sidekick depuis un
-- worktree supprimé ensuite, il ignore `-c` : toute nouvelle session démarre dans ce dossier
-- disparu et Claude s'arrête aussitôt (« The current directory no longer exists »). On démarre
-- donc le serveur depuis $HOME, gardé en vie sans session (exit-empty off) pour que sidekick
-- s'y raccroche au lieu d'en lancer un autre.
local function ensure_tmux_server()
  if vim.system({ "tmux", "display-message", "-p", "#{pid}" }):wait().code == 0 then
    return
  end
  vim.system({
    "tmux", "new-session", "-d", "-s", "sidekick-boot",
    ";", "set-option", "-g", "exit-empty", "off",
    ";", "kill-session", "-t", "sidekick-boot",
  }, { cwd = vim.env.HOME }):wait()
end

-- Affiche/masque le Claude du cwd ; le démarre, ou reprend sa session tmux, s'il n'est pas attaché
function M.toggle()
  if #here_attached() > 0 then
    return require("sidekick.cli").toggle({ name = TOOL, filter = { cwd = true } })
  end
  ensure_tmux_server()
  local State = require("sidekick.cli.state")
  local cwd = require("sidekick.cli.session").cwd()
  -- triés par sidekick : session existante du cwd d'abord, sinon l'outil non démarré
  for _, state in ipairs(State.get({ name = TOOL })) do
    if not state.session or state.session.cwd == cwd then
      State.attach(state, { show = true, focus = true })
      return
    end
  end
end

---@param opts sidekick.cli.Send
function M.send(opts)
  if #here_attached() == 0 then
    vim.notify("Pas de Claude dans ce répertoire : je le démarre, renvoie ensuite.", vim.log.levels.WARN)
    return M.toggle()
  end
  require("sidekick.cli").send(vim.tbl_extend("force", opts, { name = TOOL, filter = { cwd = true } }))
end

function M.prompt()
  require("sidekick.cli").prompt(function(_, text)
    if text then
      M.send({ text = text })
    end
  end)
end

return M
