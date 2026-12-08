-- Terminal : toggleterm.nvim (terminal flottant/horizontal/vertical qui se cache et revient).
-- Config reprise de l'ancienne lua/plugins/terminal.lua ; lazygit et lazydocker y tournent
-- en plein écran flottant (remplace Snacks.terminal / Snacks.lazygit).

vim.pack.add({ { src = "https://github.com/akinsho/toggleterm.nvim", version = vim.version.range("2.*") } }, {
  confirm = false,
})

local M = {}

M.root = require("manu.root")

require("toggleterm").setup({
  size = function(term)
    if term.direction == "horizontal" then
      return 15
    elseif term.direction == "vertical" then
      return math.floor(vim.o.columns * 0.4)
    end
    return 20
  end,
  direction = "float",
  float_opts = {
    border = "rounded",
    width = function()
      return math.floor(vim.o.columns * 0.8)
    end,
    height = function()
      return math.floor(vim.o.lines * 0.8)
    end,
    winblend = 0,
  },
  persist_mode = true,
  persist_size = true,
  start_in_insert = true,
  shade_terminals = true,
  on_open = function(term)
    vim.cmd("startinsert!")
    local function tmap(lhs, rhs, desc)
      vim.keymap.set("t", lhs, rhs, { buffer = term.bufnr, silent = true, desc = desc })
    end
    tmap("<Esc>", "<C-\\><C-n><cmd>close<cr>", "Fermer le terminal")
    tmap("<C-Space>", "<C-\\><C-n>", "Mode normal (sans fermer)")
    tmap("<C-h>", "<C-\\><C-n><C-w>h", "Fenêtre de gauche")
    tmap("<C-j>", "<C-\\><C-n><C-w>j", "Fenêtre du dessous")
    tmap("<C-k>", "<C-\\><C-n><C-w>k", "Fenêtre du dessus")
    tmap("<C-l>", "<C-\\><C-n><C-w>l", "Fenêtre de droite")
  end,
})

local Terminal = require("toggleterm.terminal").Terminal

--- Lance `cmd` dans un terminal flottant (90 %, bordure arrondie) qui se ferme quand le
--- programme se termine normalement ; s'il échoue, la fenêtre reste pour lire l'erreur (`q`).
--- Les touches (dont <Esc>) vont au programme. <C-q> (et <C-c> hors mode terminal) arrête le
--- programme et ferme la fenêtre ; fermer la fenêtre (:q) l'arrête aussi : rien ne continue en
--- arrière-plan (e1s garde des droits AWS tant qu'il tourne). Erreur si `cmd` n'est pas exécutable.
---@param cmd string
---@param opts? { cwd?: string }
function M.float_cmd(cmd, opts)
  opts = opts or {}
  local exe = vim.split(cmd, " ", { trimempty = true })[1]
  if vim.fn.executable(exe) == 0 then
    vim.notify(exe .. " introuvable dans le PATH", vim.log.levels.ERROR)
    return
  end
  local term
  local function stop()
    pcall(vim.fn.jobstop, term.job_id)
    if term.window and vim.api.nvim_win_is_valid(term.window) then
      pcall(vim.api.nvim_win_close, term.window, true)
    end
    if term.bufnr and vim.api.nvim_buf_is_valid(term.bufnr) then
      pcall(vim.api.nvim_buf_delete, term.bufnr, { force = true })
    end
  end
  term = Terminal:new({
    cmd = cmd,
    dir = opts.cwd or M.root(),
    direction = "float",
    hidden = true,
    close_on_exit = false,
    float_opts = {
      border = "rounded",
      width = math.floor(vim.o.columns * 0.9),
      height = math.floor(vim.o.lines * 0.9),
    },
    on_exit = function(_, _, code)
      vim.schedule(function()
        if code == 0 then
          stop()
        elseif term.bufnr and vim.api.nvim_buf_is_valid(term.bufnr) then
          vim.cmd("stopinsert")
          vim.keymap.set("n", "q", stop, { buffer = term.bufnr, desc = "Fermer" })
          vim.notify(exe .. " a échoué (code " .. code .. ") : q pour fermer", vim.log.levels.WARN)
        end
      end)
    end,
    on_open = function(t)
      vim.cmd("startinsert!")
      vim.keymap.set({ "t", "n" }, "<C-q>", stop, { buffer = t.bufnr, desc = "Arrêter et fermer" })
      -- Sorti du mode terminal (clic, retour du navigateur…) : <C-c> ferme quand même, et
      -- revenir dans la fenêtre rend les touches au programme (s'il tourne encore).
      vim.keymap.set("n", "<C-c>", stop, { buffer = t.bufnr, desc = "Arrêter et fermer" })
      vim.api.nvim_create_autocmd({ "WinEnter", "FocusGained" }, {
        buffer = t.bufnr,
        callback = function()
          if vim.api.nvim_get_current_buf() == t.bufnr and vim.fn.jobwait({ t.job_id }, 0)[1] == -1 then
            vim.cmd("startinsert")
          end
        end,
      })
      vim.api.nvim_create_autocmd("WinClosed", {
        pattern = tostring(t.window),
        once = true,
        callback = function()
          vim.schedule(stop)
        end,
      })
    end,
  })
  term:open()
  return term
end

--- Lance une commande (argv) dans un terminal flottant qui reste ouvert après la fin, pour
--- lire la sortie (console Symfony, composer, yarn…). `q` ou <Esc> le ferme ensuite.
---@param argv string[]
---@param opts? { cwd?: string, title?: string }
function M.run(argv, opts)
  opts = opts or {}
  local term = Terminal:new({
    cmd = table.concat(vim.tbl_map(vim.fn.shellescape, argv), " "),
    dir = opts.cwd or M.root(),
    direction = "float",
    hidden = true,
    close_on_exit = false,
    display_name = opts.title,
    float_opts = {
      border = "rounded",
      width = math.floor(vim.o.columns * 0.9),
      height = math.floor(vim.o.lines * 0.9),
      title = opts.title,
    },
    on_open = function(t)
      vim.cmd("startinsert!")
      vim.keymap.set("n", "q", function()
        t:shutdown()
      end, { buffer = t.bufnr, desc = "Fermer" })
    end,
  })
  term:open()
  return term
end

-- Terminaux shell par dossier : <leader>ft (racine du projet), <leader>fT (dossier courant).
local by_dir = {}
local function toggle_in(dir)
  if not by_dir[dir] then
    by_dir[dir] = Terminal:new({ dir = dir, direction = "float", hidden = true })
  end
  by_dir[dir]:toggle()
end

local map = vim.keymap.set
map({ "n", "t" }, "<C-\\>", "<cmd>ToggleTerm direction=float<cr>", { desc = "Terminal flottant" })
map("n", "<leader>tf", "<cmd>ToggleTerm direction=float<cr>", { desc = "Terminal flottant" })
map("n", "<leader>th", "<cmd>ToggleTerm direction=horizontal<cr>", { desc = "Terminal horizontal" })
map("n", "<leader>tv", "<cmd>ToggleTerm direction=vertical<cr>", { desc = "Terminal vertical" })
map("n", "<leader>ft", function()
  toggle_in(M.root())
end, { desc = "Terminal (racine du projet)" })
map("n", "<leader>fT", function()
  toggle_in(vim.uv.cwd())
end, { desc = "Terminal (dossier courant)" })
-- <C-/> : certains terminaux envoient <C-_> pour la même touche.
for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
  map({ "n", "t" }, lhs, function()
    toggle_in(M.root())
  end, { desc = "Terminal (racine du projet)" })
end

map("n", "<leader>gg", function()
  M.float_cmd("lazygit", { cwd = M.root() })
end, { desc = "Lazygit (racine du projet)" })
map("n", "<leader>gG", function()
  M.float_cmd("lazygit", { cwd = vim.uv.cwd() })
end, { desc = "Lazygit (dossier courant)" })
-- Lazydocker à la racine du projet : il y retrouve le docker-compose.
map("n", "<leader>od", function()
  M.float_cmd("lazydocker", { cwd = M.root() })
end, { desc = "Lazydocker (conteneurs)" })

--- Commande shell qui lance e1s (ECS) avec les droits de `profile`, via aws-vault : les
--- credentials n'existent que dans ce sous-process (rien dans le shell ni dans Neovim).
---@param profile string
---@return string
function M.e1s_cmd(profile)
  return "aws-vault exec " .. vim.fn.shellescape(profile) .. " -- e1s --region eu-west-3"
end

--- Profils proposés à e1s : ceux de l'humain (human-*, puis admin-*). Jamais les agent-* :
--- avec aws-vault, ils ouvriraient la connexion SSO sous l'identité humaine.
---@param profiles string[]
---@return string[]
function M.e1s_profiles(profiles)
  local human, admin = {}, {}
  for _, p in ipairs(profiles) do
    if p:match("^human%-") then
      table.insert(human, p)
    elseif p:match("^admin%-") then
      table.insert(admin, p)
    end
  end
  return vim.list_extend(human, admin)
end

-- e1s (console AWS ECS) : choix du profil AWS, puis aws-vault exec … -- e1s en plein écran.
map("n", "<leader>oa", function()
  for _, exe in ipairs({ "e1s", "aws", "aws-vault" }) do
    if vim.fn.executable(exe) == 0 then
      vim.notify(exe .. " introuvable dans le PATH", vim.log.levels.ERROR)
      return
    end
  end
  local profiles = M.e1s_profiles(vim.fn.systemlist({ "aws", "configure", "list-profiles" }))
  if #profiles == 0 then
    vim.notify("Aucun profil AWS human-* ou admin-* dans ~/.aws/config", vim.log.levels.ERROR)
    return
  end
  vim.ui.select(profiles, { prompt = "Profil AWS (aws-vault)" }, function(choice)
    if choice then
      M.float_cmd(M.e1s_cmd(choice))
    end
  end)
end, { desc = "e1s (AWS ECS)" })

return M
