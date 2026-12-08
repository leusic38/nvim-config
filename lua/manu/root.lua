-- Racine du projet (remplace LazyVim.root) : premier dossier parent contenant .git,
-- composer.json ou package.json ; sinon le dossier courant.
-- Utilisé par fzf-lua (recherches « Root Dir »), le terminal, lazygit.
--
-- Celle du buffer courant, sauf s'il est hors du projet du dossier courant (un fichier de
-- la config Neovim ouvert depuis un autre projet) : on reste alors sur le projet du
-- dossier courant, pour que <leader>ff & co. ne basculent pas sur la config.
local MARKERS = { ".git", "composer.json", "package.json" }

local function real(path)
  return vim.uv.fs_realpath(path) or vim.fs.normalize(path)
end

--- `a` est `b` ou l'un de ses sous-dossiers.
local function within(a, b)
  return a == b or a:sub(1, #b + 1) == b .. "/"
end

---@param bufnr? integer
---@return string
return function(bufnr)
  local cwd = real(vim.uv.cwd())
  local buf_root = vim.fs.root(bufnr or 0, MARKERS)
  if buf_root then
    buf_root = real(buf_root)
    -- Sous-projet du dossier courant, ou dossier courant dans le projet du buffer.
    if within(buf_root, cwd) or within(cwd, buf_root) then
      return buf_root
    end
  end
  local cwd_root = vim.fs.root(cwd, MARKERS)
  return cwd_root and real(cwd_root) or cwd
end
