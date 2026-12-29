return {
  {
    "ibhagwan/fzf-lua",
    keys = {
      -- <leader>gd est à Diffview (lua/plugins/git.lua). Sans ça, l'extra fzf de
      -- LazyVim le reprend dès que fzf-lua se charge, et son git_diff échoue
      -- (« argument '{ref1}' ambigu » : placeholders non remplacés).
      { "<leader>gd", false },
    },
    opts = {
      fzf_opts = {
        ["--ignore-case"] = "",
      },
      defaults = {
        formatter = "path.filename_first",
      },
      files = {
        fd_opts = [[--color=never --type f --type l --hidden --no-ignore --exclude .git --exclude .jj --exclude node_modules --exclude vendor --exclude dist --exclude .next --exclude build --exclude cache --exclude .claude]],
      },
    },
  },
}
