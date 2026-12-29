-- Docker : lazydocker en flottant (état des conteneurs, logs, stats, shell).
-- Le support Dockerfile / compose (dockerls, docker_compose_language_service,
-- hadolint) vient de l'extra LazyVim `lang.docker` (lazyvim.json).
return {
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>od",
        function()
          if vim.fn.executable("lazydocker") == 0 then
            vim.notify("lazydocker introuvable dans le PATH", vim.log.levels.ERROR)
            return
          end
          -- Racine du projet : lazydocker y retrouve le docker-compose et
          -- affiche directement les services du projet.
          Snacks.terminal("lazydocker", {
            cwd = LazyVim.root(),
            win = { style = "lazygit" },
          })
        end,
        desc = "Lazydocker (conteneurs)",
      },
    },
  },
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>o", group = "ops" },
      },
    },
  },
}
