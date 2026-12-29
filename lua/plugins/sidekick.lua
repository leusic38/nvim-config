-- Sidekick : agents IA en CLI (Claude Code) dans Neovim, un par worktree.
-- Pas l'extra LazyVim `ai.sidekick` : il active les next edit suggestions
-- (Copilot) et prend <tab>, <leader>aa et <leader>ap.
-- Glue Claude ↔ cwd : lua/config/agent.lua ; worktrees : lua/config/worktree.lua

local function agent(fn, ...)
  local args = { ... }
  return function()
    require("config.agent")[fn](unpack(args))
  end
end

local function worktree(fn)
  return function()
    require("config.worktree")[fn]()
  end
end

return {
  {
    "folke/sidekick.nvim",
    opts = {
      nes = { enabled = false },
      cli = {
        -- Sessions dans tmux : les agents survivent à la fermeture de Neovim
        -- et sont repris par <leader>as dans le même répertoire
        mux = { enabled = true, backend = "tmux" },
        tools = { claude = {} },
      },
    },
    keys = {
      { "<leader>as", agent("toggle"), desc = "Claude (sidekick) du worktree" },
      {
        "<leader>aS",
        function()
          require("sidekick.cli").select({ filter = { installed = true } })
        end,
        desc = "Sidekick: choisir une session",
      },
      {
        "<leader>ad",
        function()
          require("sidekick.cli").close()
        end,
        desc = "Sidekick: détacher une session",
      },
      { "<leader>at", agent("send", { msg = "{this}" }), mode = { "n", "x" }, desc = "Claude: envoyer ceci" },
      { "<leader>af", agent("send", { msg = "{file}" }), desc = "Claude: envoyer le fichier" },
      { "<leader>av", agent("send", { msg = "{selection}" }), mode = "x", desc = "Claude: envoyer la sélection" },
      { "<leader>ai", agent("prompt"), mode = { "n", "x" }, desc = "Claude: prompts" },
      { "<leader>aw", worktree("switch"), desc = "Worktree: changer" },
      { "<leader>aW", worktree("create"), desc = "Worktree: créer + Claude" },
      { "<leader>ax", worktree("remove"), desc = "Worktree: supprimer" },
    },
  },
}
