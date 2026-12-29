-- « NEOVIMANU » écrit de plusieurs manières : l'accueil en tire une au sort à chaque
-- ouverture, jamais deux fois de suite la même (la dernière est notée dans stdpath("state")).
-- Ajouter un style = ajouter une liste de lignes à LOGOS ; la marge est égalisée toute seule.

local M = {}

M.LOGOS = {
  -- Fin : le seul qui tient partout, sert de repli
  {
    "┏┓╻┏━╸┏━┓╻ ╻╻┏┳┓┏━┓┏┓╻╻ ╻",
    "┃┗┫┣╸ ┃ ┃┃┏┛┃┃┃┃┣━┫┃┗┫┃ ┃",
    "╹ ╹┗━╸┗━┛┗┛ ╹╹ ╹╹ ╹╹ ╹┗━┛",
  },
  -- D'origine : pinceau
  {
    "      █   ███           █████      ██  ███   ███",
    "     ███ ███             █████          █████ █████",
    "    ██████████████████████████ ███  █████████ ███████ █████████  ██",
    "   █████████ ███    █████████████ █████ ████ █████ ███  ███ ███  ███ ███   ███",
    "  █████████████████ █████████ █████ ████   ████ ███  ███ ███   ███ ███   ███",
    " ███ ███ ███    ███ █████████ █████ ████     ████ ████████ ███   ███ ███  ███",
    "███   ███████████████████ ████ █████ ████     ████ ███  ███ ███   ███████████",
  },
  -- D'origine : blocs à liseré
  {
    "███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗ █████╗ ███╗   ██╗██╗   ██╗",
    "████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║██╔══██╗████╗  ██║██║   ██║",
    "██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║███████║██╔██╗ ██║██║   ██║",
    "██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║██╔══██║██║╚██╗██║██║   ██║",
    "██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║██║  ██║██║ ╚████║╚██████╔╝",
    "╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝ ╚═════╝",
  },
  -- Blocs avec ombre
  {
    "█   █  █████   ███   █   █  ███  █   █   ███   █   █  █   █",
    "██  █░ █░░░░░ █ ░░█  █░  █░  █░░ ██ ██░ █ ░░█  ██  █░ █░  █░",
    "█░█ █░ ████   █░  █░ █░  █░  █░  █░█ █░ █████░ █░█ █░ █░  █░",
    "█░ ██░ █░░░░  █░  █░  █ █ ░  █░  █░ ░█░ █░░░█░ █░ ██░ █░  █░",
    "█░  █░ █████   ███ ░   █ ░  ███  █░  █░ █░  █░ █░  █░  ███ ░",
    " ░   ░  ░░░░░   ░░░     ░    ░░░  ░   ░  ░   ░  ░   ░   ░░░",
  },
  -- Double trait
  {
    "╔╗╔╔═╗╔═╗╦  ╦╦╔╦╗╔═╗╔╗╔╦ ╦",
    "║║║║╣ ║ ║╚╗╔╝║║║║╠═╣║║║║ ║",
    "╝╚╝╚═╝╚═╝ ╚╝ ╩╩ ╩╩ ╩╝╚╝╚═╝",
  },
  -- Pavé
  {
    "░█▀█░█▀▀░█▀█░█░█░▀█▀░█▄█░█▀█░█▀█░█░█░",
    "░█░█░█▀▀░█░█░▀▄▀░░█░░█░█░█▀█░█░█░█░█░",
    "░▀░▀░▀▀▀░▀▀▀░░▀░░▀▀▀░▀░▀░▀░▀░▀░▀░▀▀▀░",
  },
}

-- Lignes complétées à la même largeur : l'accueil centre chaque ligne séparément.
for _, logo in ipairs(M.LOGOS) do
  logo.width = 0
  for _, l in ipairs(logo) do
    logo.width = math.max(logo.width, vim.fn.strdisplaywidth(l))
  end
  for i, l in ipairs(logo) do
    logo[i] = l .. string.rep(" ", logo.width - vim.fn.strdisplaywidth(l))
  end
end

local last_file = vim.fn.stdpath("state") .. "/manu_logo"

--- Le logo s'il tient dans la fenêtre, sinon le plus petit.
function M.fit(logo, width, height)
  -- 25 lignes : actions, fichiers récents et pied de page sous le logo.
  if logo.width <= width and #logo + 25 <= height then
    return logo
  end
  return M.LOGOS[1]
end

--- Tire un logo au sort parmi ceux qui tiennent, sauf le dernier affiché.
function M.pick(width, height)
  local ok, saved = pcall(vim.fn.readfile, last_file)
  local last = ok and tonumber(saved[1]) or nil
  local choices = {}
  for i, logo in ipairs(M.LOGOS) do
    if i ~= last and M.fit(logo, width, height) == logo then
      table.insert(choices, i)
    end
  end
  if #choices == 0 then
    return M.LOGOS[1]
  end
  local i = choices[vim.uv.hrtime() % #choices + 1]
  pcall(vim.fn.writefile, { tostring(i) }, last_file)
  return M.LOGOS[i]
end

return M
