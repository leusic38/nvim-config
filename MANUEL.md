# 📘 Manuel de neovimanu

> Neovim 0.12 **sans LazyVim** : `vim.pack`, LSP natif, une config qu'on lit de bout en bout.
> Ce manuel couvre le **socle** (édition générale, Lua, navigation, Git, terminal, IA) ;
> les langages (PHP/Symfony, JS/TS/Vue, SQL, Docker…) arrivent avec les plans suivants.
> **Leader** = `<Space>` (espace). La liste exhaustive des raccourcis est dans
> [`KEYMAPS.md`](KEYMAPS.md) (ou `<leader>K` dans Neovim).
> Lancer : `nvim` (ou son alias `nn`). L'ancienne config LazyVim : `nl`.

---

## Sommaire

1. [Survivre : les raccourcis à connaître](#1-survivre--les-raccourcis-à-connaître)
2. [Trouver son chemin](#2-trouver-son-chemin)
3. [Fichiers et explorateur (Oil)](#3-fichiers-et-explorateur-oil)
4. [Fenêtres, buffers, onglets](#4-fenêtres-buffers-onglets)
5. [Éditer et coder](#5-éditer-et-coder)
6. [Formatage et lint](#6-formatage-et-lint)
7. [Terminal](#7-terminal)
8. [Git](#8-git)
9. [PHP / Symfony](#9-php--symfony)
10. [Twig, XML, YAML, JSON](#10-twig-xml-yaml-json)
11. [JavaScript / TypeScript / Vue](#11-javascript--typescript--vue)
12. [Tests et débogage](#12-tests-et-débogage)
13. [Base de données (façon DBeaver)](#13-base-de-données-façon-dbeaver)
14. [Config par projet : le dossier `.nvim/`](#14-config-par-projet--le-dossier-nvim)
15. [Claude : IA et agents parallèles](#15-claude--ia-et-agents-parallèles)
16. [Entretien de la config](#16-entretien-de-la-config)
17. [Ajouter un langage](#17-ajouter-un-langage)
18. [Dépannage](#18-dépannage)

---

## 0. Démarrer

| Commande                  | Ce qui s'ouvre                                              |
| ------------------------- | ----------------------------------------------------------- |
| `nn`                      | La **page d'accueil**, dans le dossier courant              |
| `nn ~/Projects/lama/`     | Neovim **se place dans `lama`** (`:cd`) et affiche l'accueil |
| `nn fichier.php`          | Le fichier, directement (pas d'accueil)                     |

Sur l'accueil, une lettre lance l'action (`f` fichier, `r` récents, `g` grep, `s` session,
`e` Oil, `G` lazygit, `d` lazydocker, `a` Claude, `q` quitter…) et `1` à `5` rouvrent les
derniers fichiers du dossier. Le « NEOVIMANU » du haut change à chaque
ouverture (styles dans `lua/manu/logos.lua`). `:Accueil` la rouvre à tout moment, et elle revient d'elle-même
quand on ferme le dernier buffer (plutôt qu'un `[No Name]` vide).

---

## 1. Survivre : les raccourcis à connaître

| Raccourci                 | Ce que ça fait                                   |
| ------------------------- | ------------------------------------------------ |
| `<leader><Space>`         | Trouver un fichier                               |
| `<leader>/`               | Chercher du texte dans tout le projet            |
| `-`                       | Ouvrir le dossier du fichier courant (Oil)       |
| `gd` / `gr`               | Aller à la définition / voir les références      |
| `K`                       | Documentation sous le curseur                    |
| `<leader>ca`              | Actions de code (imports, quick-fix…)            |
| `<C-Bslash>`              | Terminal flottant persistant (`Ctrl+\`)          |
| `<leader>gg`              | Lazygit                                          |
| `<leader>od`              | Lazydocker (conteneurs du projet)                |
| `<leader>oa`              | e1s : services ECS sur AWS (choix du profil)     |
| `<leader>as`              | Claude du projet courant                         |
| `<leader>K`               | Afficher `KEYMAPS.md` dans une fenêtre flottante |
| `<leader>M` / `<leader>H` | Ce manuel, dans Neovim / dans le navigateur      |

> 💡 **Le réflexe n°1** : appuyer sur `<leader>` et **attendre**. which-key affiche les
> suites possibles, groupées par lettre (`f` fichiers, `s` recherche, `g` git, `c` code,
> `x` diagnostics, `u` interface, `a` IA, `b` buffers, `q` sessions…).

---

## 2. Trouver son chemin

- **which-key** : taper un préfixe (`<leader>`, `g`, `]`, `z`…) et attendre.
  `<leader>?` montre les raccourcis propres au buffer courant.
- **`<leader>sk`** : recherche floue dans *tous* les raccourcis actifs.
- **`<leader>K`** : `KEYMAPS.md` en lecture seule, `q` ou `Échap` pour fermer.
- **`<leader>M`** : ce manuel en flottant (`/` pour chercher une section).
- **`<leader>H`** : ce manuel dans le navigateur (via `mdview`) ; sur un fichier
  Markdown, c'est ce fichier qui s'ouvre.
- **`<leader>sh`** : l'aide de Neovim.

### Recherche (fzf-lua)

| Raccourci         | Recherche                                     |
| ----------------- | --------------------------------------------- |
| `<leader><Space>` | Fichiers (racine du projet)                   |
| `<leader>fr`      | Fichiers récents                              |
| `<leader>/`       | Grep dans le projet                           |
| `<leader>sw`      | Le mot sous le curseur (ou la sélection)      |
| `<leader>sr`      | Rechercher / remplacer dans le projet         |
| `<leader>ss`      | Symboles du fichier (classes, méthodes…)      |
| `<leader>sS`      | Symboles de tout le projet                    |
| `<leader>sR`      | Reprendre la dernière recherche               |

La **racine du projet** est le premier dossier parent qui contient `.git`,
`composer.json` ou `package.json` (sinon le dossier courant). Elle suit le fichier ouvert,
sauf s'il est hors du projet du dossier courant : un fichier de la config Neovim ouvert
depuis lama (`<leader>fc`, `c` sur l'accueil) ne fait pas basculer `<leader>ff` sur la config.

La recherche de fichiers **inclut les fichiers cachés et ignorés par git**, mais exclut
`vendor`, `node_modules`, `dist`, `build`, `cache`, `.git` et `.claude`. Elle est
insensible à la casse et affiche le nom du fichier avant son chemin.

Toutes les listes de choix de Neovim (actions de code, worktrees…) passent aussi par fzf-lua.

---

## 3. Fichiers et explorateur (Oil)

Oil remplace netrw et neo-tree : **un dossier s'édite comme un buffer texte**.

- `-` ouvre le dossier parent dans la fenêtre courante, `<leader>e` en flottant.
- Renommer = éditer la ligne. Supprimer = `dd`. Créer = écrire une nouvelle ligne
  (finir par `/` pour un dossier). Déplacer = couper/coller une ligne.
- **Rien n'est appliqué tant qu'on n'a pas enregistré** (`:w` ou `<C-s>`), Oil demande
  alors confirmation.
- `Entrée` ouvre, `<A-v>` en découpage vertical, `<A-h>` en horizontal, `g?` l'aide.
- Les fichiers cachés sont visibles ; seul `.git` est toujours masqué.

| Raccourci    | Action                                       |
| ------------ | -------------------------------------------- |
| `<leader>fn` | Nouveau fichier (demande le nom)             |
| `<leader>yn` | Copier le nom du fichier                     |
| `<leader>yp` | Copier le chemin relatif                     |
| `<leader>yP` | Copier le chemin absolu                      |
| `<leader>yc` | Copier une référence `@fichier#L10-20` pour Claude |

---

## 4. Fenêtres, buffers, onglets

- **Fenêtres** : `<C-h>` `<C-j>` `<C-k>` `<C-l>` pour se déplacer (marche aussi depuis le
  terminal), `<leader>-` / `<leader><Bar>` (`|`) pour découper, `<leader>wd` pour fermer,
  `<C-Up>` `<C-Down>` `<C-Left>` `<C-Right>` pour redimensionner. `<C-w><Space>` garde le
  menu des fenêtres ouvert pour enchaîner plusieurs commandes.
- **Buffers** : `<S-h>` / `<S-l>` précédent/suivant, `<leader>,` pour choisir dans une
  liste, `<leader>bj` pour choisir par lettre, `<leader>bd` fermer (la fenêtre reste),
  `<leader>bo` fermer tous les autres, `<leader>bp` épingler.
- **Onglets** (`<leader><Tab><Tab>` nouveau, `<leader><Tab>]` suivant…) : utilisés surtout pour Claude et les **worktrees** —
  chaque onglet de worktree a son propre dossier courant (`:tcd`), voir §15.
- **Sessions** : `<leader>qs` restaure la session du dossier courant (buffers, fenêtres),
  `<leader>ql` la dernière, `<leader>qd` n'enregistre pas celle-ci.

---

## 5. Éditer et coder

### Petits plus perso

| Raccourci      | Action                                          |
| -------------- | ----------------------------------------------- |
| `<CR>`         | Insérer une ligne vide en dessous (mode normal) |
| `<S-CR>`       | Insérer une ligne vide au-dessus                |
| `<C-a>`        | Tout sélectionner                               |
| `p` (visuel)   | Coller **sans** écraser le registre             |
| `<A-j>`/`<A-k>` | Déplacer la ligne / la sélection               |
| `gcc` / `gc`   | Commenter ligne / sélection ou mouvement (natif) |
| `gco` / `gcO`  | Ajouter un commentaire en dessous / au-dessus   |
| `<C-s>`        | Enregistrer                                     |

### Se déplacer vite (flash) et sélectionner

- `s` + 2 lettres : des étiquettes apparaissent, taper celle de la cible.
- `S` : choisir un nœud Treesitter (fonction, bloc, argument…) par étiquette.
- `<C-Space>` : sélection incrémentale, chaque `<C-Space>` étend au nœud parent, `<BS>`
  revient en arrière.
- `f` `t` `F` `T` sautent aussi sur les lignes suivantes ; `;` / `,` répètent.
- Objets textuels (mini.ai) : `af`/`if` fonction, `ac`/`ic` classe, `aa`/`ia` argument,
  `ao` bloc, `at` balise, `au` appel de fonction, `ag` tout le buffer. Exemple : `vaf`
  sélectionne la fonction, `dia` supprime un argument.
- Treesitter : `]f`/`[f` fonction suivante/précédente, `]c`/`[c` classe, `]a`/`[a` paramètre.

### LSP (tous langages)

Les touches natives de Neovim 0.12 restent : `grn` renommer, `gra` actions, `grr`
références, `gri` implémentation, `grt` type, `gO` symboles. S'y ajoutent les touches de
LazyVim :

| Raccourci    | Action                         |
| ------------ | ------------------------------ |
| `gd`         | Définition                     |
| `gr`         | Références                     |
| `gI` / `gy`  | Implémentation / type          |
| `K`          | Documentation                  |
| `<leader>ca` | Actions de code                |
| `<leader>cr` | Renommer le symbole            |
| `<leader>cR` | Renommer le fichier (les imports suivent) |
| `<leader>co` | Organiser les imports          |
| `<leader>cf` | Formater                       |
| `]d` `[d`    | Diagnostic suivant / précédent |
| `]e` `]w`    | Erreur / avertissement suivant |
| `<leader>cd` | Diagnostics de la ligne        |
| `<leader>xx` | Liste des diagnostics (Trouble) |
| `]]` `[[`    | Occurrence suivante / précédente du symbole |

Les diagnostics s'affichent **en fin de ligne**. `<leader>ud` les masque,
`<leader>uh` bascule les indices inline (types, noms de paramètres).

### Complétion

blink.cmp propose LSP, chemins, snippets et mots du buffer. `<CR>` accepte,
`<C-Space>` ouvre le menu, `<C-n>`/`<C-p>` naviguent, `<Tab>` saute au champ suivant d'un
snippet. Pas d'IA dans la complétion : l'IA passe par Claude (§15).

### Refactoring (langages Treesitter)

Groupe refactoring, surtout **en mode visuel** sur une sélection : `<leader>Rm` menu,
`<leader>Re` extraire en fonction, `<leader>Rf` extraire dans un fichier,
`<leader>Rv` extraire en variable, `<leader>Ri` inliner une variable.

### Rechercher / remplacer dans le projet

`<leader>sr` ouvre grug-far (prérempli avec l'extension du fichier courant) : taper la
recherche et le remplacement, l'aperçu se met à jour, puis appliquer depuis le buffer.

### TODO

`]t` / `[t` parcourent les `TODO:`, `FIX:`, `NOTE:`… ; `<leader>st` les liste (fzf),
`<leader>xt` dans Trouble.

### Markdown

Les fichiers `.md` s'affichent **mis en forme dans le buffer** (titres, listes, tableaux,
cases à cocher, blocs de code) ; la ligne où se trouve le curseur reste brute pour
l'édition. `<leader>um` coupe/rétablit ce rendu. `<leader>H` ouvre le fichier dans le
**navigateur** (via `mdview`, après l'avoir enregistré) ; F5 dans le navigateur après un
nouveau `<leader>H` montre la nouvelle version.

### Orthographe (FR + EN)

Désactivée par défaut (activée d'office en Markdown et dans les messages de commit),
`<leader>us` pour l'activer. Puis `]s`/`[s` pour naviguer, `z=` suggestions, `zg`
ajouter au dictionnaire.

---

## 6. Formatage et lint

**Règle : on ne formate à l'enregistrement que si le projet contient la config du
formateur.** Un projet sans `stylua.toml` garde son style : rien n'est réécrit en masse à
la première sauvegarde.

| Langage | Formatage                                  | Lint |
| ------- | ------------------------------------------ | ---- |
| Lua     | stylua **si `stylua.toml` / `.stylua.toml`** | lua_ls (diagnostics LSP) |
| PHP     | php-cs-fixer **si `.php-cs-fixer(.dist).php`** (dans le conteneur) | PHPStan **si `phpstan(.dist).neon`**, à l'enregistrement |
| Twig    | Twig-CS-Fixer **si `.twig-cs-fixer(.dist).php`** | Twig-CS-Fixer |
| XML     | `<leader>cf` (lemminx)                      | lemminx (schémas XSD) |
| JS/TS/Vue, CSS, HTML | Prettier **si config Prettier** ; ESLint corrige à l'enregistrement | ESLint |
| JSON, YAML | Prettier **si config Prettier** (YAML toujours à 2 espaces) | json-lsp / yaml-language-server (schémas) |
| Markdown | Prettier si config, puis markdownlint `--fix` si le projet a sa config | markdownlint (config de neovimanu) |

SQL : sqlfluff (§13).

- `<leader>uf` coupe/rétablit le formatage à l'enregistrement **partout** ;
  `<leader>uF` **pour le buffer courant** seulement (prioritaire sur le global).
- `<leader>cf` formate à la demande (via le serveur LSP s'il n'y a pas de formateur).
- Le lint (nvim-lint) tourne à l'ouverture, à l'enregistrement et en quittant l'insertion.
- YAML : toujours 2 espaces, même si le `.editorconfig` du projet dit 4.

---

## 7. Terminal

- `<C-Bslash>` (`Ctrl+\`) ouvre/ferme un **terminal flottant persistant** : l'historique
  et la sortie restent quand on le ferme.
- `<leader>th` / `<leader>tv` : terminal en bas / à droite. `<leader>ft` terminal à la
  racine du projet, `<leader>fT` dans le dossier courant.
- Dans le terminal : `Échap` **ferme la fenêtre** (le terminal continue de tourner),
  `<C-Space>` passe en mode normal sans fermer (pour copier, utiliser `<leader>`…),
  `<C-h>` `<C-j>` `<C-k>` `<C-l>` changent de fenêtre.
- `<leader>od` ouvre **lazydocker** en plein écran, à la racine du projet (voir §7.1).
- `<leader>oa` ouvre **e1s** (console AWS ECS) en plein écran : choix d'un profil
  `human-*` ou `admin-*`, lancé par `aws-vault exec <profil> -- e1s` (les droits AWS
  n'existent que dans e1s). Au premier appel, aws-vault ouvre la connexion SSO dans le
  navigateur. `human-sessionmanager-prod` pour la prod (ECS exec compris), `admin-sandbox`
  pour la sandbox. Dans e1s, `?` affiche l'aide, `Échap` remonte d'un écran.
- **`<C-q>`** arrête et ferme ces fenêtres plein écran (e1s, lazygit, lazydocker), tout comme
  `<C-c>` si la fenêtre est sortie du mode terminal. Fermer la fenêtre autrement (`:q`) arrête
  aussi le programme : rien ne reste en arrière-plan. Si le programme échoue (connexion AWS
  refusée…), la fenêtre reste ouverte pour lire l'erreur : `q` la ferme.

### 7.1 Lazydocker au quotidien

`<leader>od` ouvre lazydocker en plein écran **dans Neovim**, à la racine du projet : il
y trouve le `docker-compose.yml` et affiche les services du projet. `q` pour revenir,
**`?` affiche l'aide du panneau courant**. `Échap` va à lazydocker (sortir du panneau
principal), pas à Neovim.

**Les panneaux** — `1` à `6` ou `Tab`/`h`/`l` pour passer de l'un à l'autre, `j`/`k`
pour se déplacer dedans, `/` pour filtrer la liste :

| N° | Panneau    | Ce qu'on y fait                                        |
| -- | ---------- | ------------------------------------------------------ |
| 1  | Project    | Projet compose courant, logs de tout le projet (`m`)   |
| 2  | Services   | Les services du `docker-compose.yml` : le plus utile   |
| 3  | Containers | Tous les conteneurs de la machine                      |
| 4  | Images     | Images locales                                         |
| 5  | Volumes    | Volumes                                                |
| 6  | Networks   | Réseaux                                                |

À droite, le **panneau principal** montre logs, stats, config… de l'élément sélectionné :
`[` / `]` changent d'onglet, `Entrée` y entre (pour défiler), `Échap` en sort.
`+` / `_` agrandissent / réduisent la vue.

**Services (panneau 2)** et **Containers (panneau 3)** :

| Touche | Action                                                     |
| ------ | ---------------------------------------------------------- |
| `u`    | Démarrer le service (`docker compose up`) — Services seul  |
| `S`    | Relancer un service arrêté — Services seul                 |
| `s`    | Arrêter                                                    |
| `r`    | Redémarrer (`R` : choix du redémarrage, Services seul)     |
| `p`    | Mettre en pause / reprendre                                |
| `m`    | Logs en continu                                            |
| `E`    | **Shell dans le conteneur**                                |
| `a`    | S'attacher au processus principal                          |
| `w`    | Ouvrir dans le navigateur (premier port exposé)            |
| `d`    | Supprimer le(s) conteneur(s) (⚠️ confirmation demandée)     |
| `e`    | Afficher / masquer les conteneurs arrêtés — Containers seul |

**Tout le projet (panneau 2)** : `U` up, `D` down.

**Ménage (panneaux 4 à 6)** : `d` supprime l'image / le volume / le réseau, `b` ouvre les
commandes groupées (ex. *prune* des images inutilisées). ⚠️ Supprimer un volume efface
ses données (base de données comprise).

---

## 8. Git

| Raccourci     | Action                                       |
| ------------- | -------------------------------------------- |
| `<leader>gg`  | **Lazygit** (racine du projet)               |
| `<leader>gd`  | Diffview : fichiers modifiés vs HEAD (suivis seulement ; avec les non suivis : `:DiffviewOpen --untracked-files=all`) |
| `<leader>gD`  | Fermer Diffview                              |
| `<leader>gF`  | Historique du fichier avec diff (Diffview)   |
| `<leader>gf`  | Historique du fichier (fzf)                  |
| `<leader>gs`  | Statut (fzf)                                 |
| `<leader>gb`  | Blame de la ligne                            |
| `]h` / `[h`   | Hunk suivant / précédent                     |
| `<leader>ghs` | Indexer le hunk (`<leader>ghr` l'annuler, `<leader>ghp` l'aperçu) |
| `<leader>gc`  | Dans un message de commit : choisir un type *Conventional Commits* |

### 8.1 Lazygit au quotidien

`<leader>gg` ouvre lazygit en plein écran **dans Neovim** (racine du dépôt ;
`<leader>gG` pour le dossier courant). `q` pour quitter, **`?` affiche l'aide du panneau
courant** : en cas de doute, c'est le réflexe.

**Les panneaux** — `1` à `5` ou `Tab`/`h`/`l` pour passer de l'un à l'autre, `j`/`k`
pour se déplacer dedans :

| N° | Panneau  | Ce qu'on y fait                               |
| -- | -------- | --------------------------------------------- |
| 1  | Status   | Dépôt courant, `Entrée` pour changer de dépôt |
| 2  | Files    | Indexer, commiter, résoudre les conflits      |
| 3  | Branches | Checkout, créer, merger, rebaser              |
| 4  | Commits  | Historique, reword, squash, fixup, revert     |
| 5  | Stash    | Appliquer / supprimer des stashs              |

**Commiter (panneau Files)** : `espace` indexe/désindexe le fichier, `a` tout,
`Entrée` entre dans le fichier pour indexer **ligne par ligne**, `c` commit (popup),
`C` commit dans l'éditeur, `A` amender, `d` annuler les modifications (⚠️ définitif),
`e` éditer le fichier dans Neovim, `s` stasher.

**Synchroniser** : `f` fetch, `p` pull, `P` push.

**Branches (panneau 3)** : `espace` checkout, `n` nouvelle branche, `M` merger dans la
courante, `r` rebaser la courante dessus, `R` renommer, `d` supprimer.

**Réécrire l'historique (panneau 4)**, seulement sur des commits non poussés :
`r`/`R` reword, `s` squash, `f` fixup, `d` supprimer, `Ctrl-j/k` déplacer, `e` s'arrêter
dessus (rebase interactif), `t` revert, `g` reset.

> 🛟 **`z` annule la dernière action** (et `Z` la refait), grâce au reflog.

### 8.2 Résoudre un conflit

Git laisse dans les fichiers des marqueurs `<<<<<<<`, `=======`, `>>>>>>>`.

> ⚠️ **Ours / theirs s'inversent pendant un rebase** : en merge, *ours* = la branche
> courante ; en rebase, *ours* = la branche **sur laquelle** on rebase (ex. `main`) et
> *theirs* = **ses** commits rejoués.

**Dans lazygit (conflits simples)** : panneau Files, `Entrée` sur un fichier en conflit,
`←`/`→` conflit précédent/suivant, `↑`/`↓` choisir le bloc, `espace` le garder, `b`
garder les deux. Puis `m` → *continue* (ou *abort*).

**Dans Diffview (conflits complexes)** : `<leader>gd`, chaque fichier en conflit s'ouvre
en 3 colonnes (*ours*, résultat au centre, *theirs*). Dans le fichier central : `]x`/`[x`
conflit suivant/précédent, `<leader>co` garder ours, `<leader>ct` theirs, `<leader>cb`
base, `<leader>ca` les deux, `dx` aucun (majuscules `<leader>cO`… pour tout le fichier).
Enregistrer, `-` dans le panneau de fichiers pour indexer, `<leader>gD` pour fermer, puis
`m` → *continue* dans lazygit.

> ⚠️ Dans un buffer de conflit Diffview, `<leader>ca` / `<leader>co` sont les touches de
> Diffview, pas « actions de code » / « organiser les imports ».

> 💡 `git config --global merge.conflictstyle zdiff3` ajoute la version de l'ancêtre
> commun dans les marqueurs : très utile pour comprendre ce que chaque côté a changé.

---

## 9. PHP / Symfony

### La stack

- **Intelephense** : serveur PHP principal (complétion, navigation, diagnostics). Il lit
  `vendor/` sur l'hôte : `gd` sur une classe Symfony ou Doctrine ouvre sa source.
- **symfony-lsp** (Symfony Language Tools) : second serveur, actif **seulement dans une
  vraie appli Symfony** (`composer.json` + `bin/console` ou `config/bundles.php`). Il
  comprend services, paramètres et routes.
- **phpactor** : refactoring PHP (nouvelle classe, import, transformation).
- **php-cs-fixer** et **PHPStan** : formatage et analyse statique.
- **PHPUnit / Pest** via neotest, **Xdebug** via nvim-dap (§12).

### Le conteneur d'abord

Quand le projet a un `.nvim/docker.lua` (§14), **ses outils tournent dans le conteneur**,
avec les binaires du projet (`bin-dir` du `composer.json`, `bin/` pour lama) : la même
version de PHP et des outils que la CI. Si le conteneur est arrêté, rien ne tourne sur
l'hôte à sa place : un message indique la commande pour le démarrer
(`docker compose up -d php`).

**`:Projet`** affiche ce que la config a détecté pour le fichier courant : racine,
framework, conteneur (en marche ou non), et la commande exacte de chaque outil.

### Formatage et analyse

- Enregistrer un PHP lance **php-cs-fixer** si le projet a `.php-cs-fixer(.dist).php`
  (sinon rien n'est réécrit), puis **PHPStan** si le projet a `phpstan(.dist).neon`.
- PHPStan ne tourne **qu'à l'enregistrement** (il est lent sur un gros projet).
- `<leader>plc` formate avec php-cs-fixer, `<leader>plf` avec le LSP,
  `<leader>pll` lance PHPStan.

### Raccourcis par groupe

| Groupe       | Contenu                                                          |
| ------------ | ---------------------------------------------------------------- |
| `<leader>pl…` | `<leader>plf` format LSP, `<leader>plc` php-cs-fixer, `<leader>pll` PHPStan |
| `<leader>p…` | phpactor (`<leader>pm` menu, `<leader>pn` nouvelle classe, `<leader>pi` import) et snippets (`<leader>pv` en-tête, `<leader>pc` classe, `<leader>pe` entité, `<leader>pr` repository, `<leader>ps` service) |
| `<leader>pt…` | Tests du fichier PHP (§12)                                        |
| `<leader>pd…` | Débogage Xdebug (§12)                                             |
| `<leader>S…` | Console Symfony : `<leader>Sc` commande, `<leader>Sm` make, `<leader>Sd` doctrine, `<leader>Sr` routes, `<leader>Ss` services, `<leader>Se` config |
| `<leader>C…` | Composer : `<leader>Ci` install, `<leader>Cu` update, `<leader>Cr` require, `<leader>Cd` dump-autoload |

Console et Composer s'ouvrent dans un **terminal flottant** (dans le conteneur), qui reste
ouvert pour lire la sortie : `q` le ferme.

### L'index Symfony

symfony-lsp construit un **index runtime** en exécutant `bin/console` (dans le conteneur) :
c'est lui qui alimente la navigation YAML, les références et les diagnostics.

- `<leader>Si` : état de l'index (racines, confiance, source/runtime).
- `<leader>SR` : le reconstruire (après un ajout de service, un `composer install`…).
- `<leader>SE` : réindexer dans un autre environnement (`dev`, `test`).

Le projet est **automatiquement « de confiance »** s'il contient un dossier `.nvim/`.

---

## 10. Twig, XML, YAML, JSON

### `gd` dans la config Symfony

Dans les fichiers `xml`, `yaml` et `twig` d'une appli Symfony, `gd` cherche dans cet ordre :

1. sur un **nom de template** (`'@Ns/dossier/page.html.twig'`) → le template, résolu sur le
   disque (`templates/bundles/<Ns>Bundle`, `ide-twig.json`, puis le dossier du bundle) ;
2. sur une **classe** (nom complet) dans un `services.xml` → la classe, via le PSR-4 du
   `composer.json` ;
3. en YAML/Twig → symfony-lsp (services, paramètres, routes) ;
4. sinon → le `gd` du serveur (en Twig : twiggy, pour blocks, macros, templates vendor).

> En XML, symfony-lsp ne propose rien au curseur (le XML n'est qu'une *cible* de
> navigation) : d'où la résolution PSR-4.

Quand plusieurs serveurs répondent (Intelephense et symfony-lsp en PHP) ou qu'une classe
existe en plusieurs exemplaires, `gd` garde l'emplacement du projet courant et saute
directement ; une liste n'apparaît que s'il reste plusieurs choix réels.

### Les outils

- **Twig** : twiggy-language-server (fonctions, filtres, globales et routes de l'appli
  réelle, via `bin/console debug:twig` / `debug:router` dans le conteneur), coloration HTML
  dans les templates, **Twig-CS-Fixer** en lint partout, en formatage seulement si le projet
  a `.twig-cs-fixer(.dist).php`.
- **XML** : lemminx valide les `Resources/config/*.xml` contre les XSD Symfony et complète
  balises et attributs.
- **YAML / JSON** : yaml-language-server et json-lsp, avec les schémas du catalogue
  SchemaStore (`composer.json`, `package.json`, `docker-compose.yml`, `.gitlab-ci.yml`…).
  Les tags Symfony (`!tagged_iterator`, `!php/const`…) sont reconnus.

---

## 11. JavaScript / TypeScript / Vue

### La stack

- **vtsls** : serveur TypeScript/JavaScript, y compris le `<script>` des `.vue` (plugin
  TypeScript de Vue). Vérifié sur lama (Vue 2.7, sans `jsconfig.json`).
- **vue_ls** : templates et styles Vue, en mode hybride avec vtsls.
- **ESLint** (eslint-lsp) : diagnostics, et **corrections appliquées à l'enregistrement**
  (sauf si `<leader>uf` / `<leader>uF` a coupé le formatage). Sur un projet sans Prettier
  (lama), c'est ESLint qui « formate », comme dans PhpStorm.
- **Prettier** : seulement si le projet a une config Prettier (`.prettierrc*`,
  `prettier.config.*` ou clé `prettier` du `package.json`). Jamais de formatage par le LSP.
- **cssls**, **html** : CSS/SCSS/LESS et HTML.

Les outils du projet (`node_modules/.bin` : jest, prettier…) tournent **dans le conteneur
Node** s'il y en a un. Pour lama, c'est le conteneur `php` : Node et yarn y sont installés
par nvm, détecté tout seul (`:Projet` → « Outils node : php → /var/app/lama, via nvm »).

### Raccourcis

| Raccourci | Action |
| --------- | ------ |
| `gd` / `gD` | Définition / définition **source** (le vrai code, pas le `.d.ts`) |
| `gR` | Fichiers qui utilisent le fichier courant |
| `<leader>cM` / `<leader>jla` | Ajouter les imports manquants |
| `<leader>jlo` / `<leader>jlu` | Organiser / retirer les imports inutilisés |
| `<leader>cD` | Corriger tous les diagnostics TS |
| `<leader>jle` | Corriger tous les problèmes ESLint |
| `<leader>jlr` | Renommer le fichier (les imports suivent) |
| `<leader>jt…` | Tests Jest/Vitest (§12) |
| `<leader>jni` / `<leader>yi` … | npm / yarn (install, run, test, build, dev) dans un terminal flottant |
| `<leader>jcl` … | `console.log` / `error` / `warn` / `info` |
| `<leader>vs` / `<leader>v3` | Modèles de composant Vue (Options / Composition API) |

Dans un `package.json`, les versions installées et les dernières s'affichent à côté des
dépendances ; `<leader>jpu` met à jour, `<leader>jpd` supprime, `<leader>jpv` change de
version.

> `<leader>jc` (modèle de composant) est aussi le début de `<leader>jcl`… : il attend une
> demi-seconde avant de partir.

**Imports par alias webpack** (`Theia/…`, `lamaAlert`…) : vtsls ne les connaît que par un
`jsconfig.json` avec `compilerOptions.paths`. `bin/jsconfig-from-webpack <projet> [--vue2]`
le génère depuis `webpack.config.js` (pour lama : fait, gardé local via
`.git/info/exclude`). À relancer avec `--force` quand les alias changent.

---

## 12. Tests et débogage

### Tests (neotest)

PHPUnit et Pest (PHP), Jest et Vitest (JS) du projet, **dans le conteneur** si le projet est
dockerisé : neotest les lance via `bin/docker-test`, qui traduit les chemins et rapatrie le
rapport. Seuls les fichiers ouverts sont analysés (pas tout le dépôt).

| PHP           | JS            | Action                     |
| ------------- | ------------- | -------------------------- |
| `<leader>ptn` | `<leader>jtn` | Test le plus proche        |
| `<leader>pta` | `<leader>jta` | Tous les tests du fichier  |
| `<leader>pts` | `<leader>jts` | Panneau résumé             |
| `<leader>pto` | `<leader>jto` | Sortie du test             |
|               | `<leader>jtw` | Surveiller (relance à chaque modification) |

### Débogage (nvim-dap)

1. **Point d'arrêt** : `<leader>db` (**persistant** : il survit au redémarrage),
   `<leader>dB` conditionnel. En PHP, `<leader>pdb` / `<leader>pdB` font de même.
2. **Lancer** : `<leader>dc`. En JS/TS : « Launch Node.js Program », « Attach to Node.js
   Process » ou « Debug Jest Tests » (js-debug-adapter). En PHP, « Listen for Xdebug » écoute le
   port 9003 ; déclencher ensuite la requête ou la commande avec Xdebug actif. Projet
   dockerisé : la correspondance des chemins conteneur ↔ hôte est posée d'office.
3. **Avancer** : `<leader>dO` pas suivant, `<leader>di` entrer, `<leader>do` sortir,
   `<leader>dC` jusqu'au curseur, `<leader>dt` arrêter, `<leader>dr` REPL,
   `<leader>de` évaluer.
4. **Interface** : compacte à l'ouverture d'une session (variables + points d'arrêt),
   `<leader>du` pour la basculer, `<leader>dU` complète (pile, surveillance, console).

---

## 13. Base de données (façon DBeaver)

vim-dadbod et son panneau dadbod-ui, complétion des tables et colonnes, sqlfluff
(PostgreSQL).

### Les connexions

- **Reprises de DBeaver** : pas besoin de les ressaisir. Les mots de passe sont déchiffrés
  en mémoire à la première ouverture du panneau, jamais écrits sur disque.
- Les connexions propres au projet se mettent dans `.nvim/dadbod.lua` (§14) ; elles
  apparaissent en premier.
- Les connexions dont le nom commence par **`Prod`** sont marquées **`[RO]`** et ouvrent des
  transactions **en lecture seule** : un `UPDATE` y est refusé par PostgreSQL. Un buffer de
  requête attaché à l'une d'elles affiche un **bandeau rouge « PRODUCTION — lecture
  seule »**. 🛡️

### Utilisation

1. `<leader>Du` ouvre le panneau dans **son propre onglet** (`<leader>D` seul montre le menu
   du groupe) : les requêtes et les résultats s'y ouvrent aussi, le code ne bouge pas. `gt` /
   `gT` changent d'onglet en le gardant ouvert ; `<leader>Du` depuis le code y retourne, et
   depuis cet onglet le ferme.
2. Dépliez une connexion (`o` / `<CR>`), choisissez une table : les *helpers*
   (`List`, `Columns`, `Indexes`…) s'exécutent directement.
3. Dans un buffer de requête, écrivez du SQL (complétion des tables et colonnes), puis
   **`<leader>S`** pour exécuter (la requête entière, ou la sélection en visuel).
4. `<leader>W` enregistre la requête ; `<leader>Df` rattache un fichier `.sql` quelconque à
   une connexion ; `<leader>Dq` donne la durée de la dernière requête.

Fenêtre de résultat : la moitié de l'écran, sans retour à la ligne. `zh`/`zl` pour défiler
horizontalement, `<C-]>` suit une clé étrangère, `vic` copie une cellule.

### Lint et formatage

sqlfluff (dialecte PostgreSQL) **lint toujours**. Il **formate à l'enregistrement** les
buffers de requête de dadbod-ui (des brouillons, hors projet), et les `.sql` d'un projet
seulement si celui-ci a sa config sqlfluff (`.sqlfluff`, ou section `[sqlfluff]` d'un
`setup.cfg` / `pyproject.toml`).

---

## 14. Config par projet : le dossier `.nvim/`

Un dossier **`.nvim/`** à la racine d'un projet active plusieurs comportements :

| Fichier               | Rôle                                                                   |
| --------------------- | ---------------------------------------------------------------------- |
| *(le dossier lui-même)* | Le projet est automatiquement « de confiance » pour symfony-lsp      |
| `.nvim/docker.lua`    | Projet dockerisé : les outils tournent **dans le conteneur** (§9)      |
| `.nvim/dap.lua`       | Configurations de débogage du projet, à la place de celles par défaut |
| `.nvim/dadbod.lua`    | Connexions de base de données du projet (en tête du panneau)          |

```lua
-- .nvim/docker.lua (lama)
return {
  service = "php",                  -- service docker compose des outils PHP
  container_root = "/var/app/lama", -- racine du projet dans ce conteneur
  -- node = { service = "…", container_root = "…" }, -- outils JS ailleurs (facultatif)
  -- node = false,                                   -- outils JS sur l'hôte
}
```

Sans entrée `node`, les outils JS vont dans le conteneur PHP s'il contient Node (c'est le
cas de lama : Node et yarn installés par nvm dans l'image `php`).

```lua
-- .nvim/dadbod.lua
return {
  dbs = {
    { name = "local", url = "postgresql://user:pass@127.0.0.1:5432/mydb" },
  },
}
```

```lua
-- .nvim/dap.lua : une table par filetype, ou une fonction function(dap) … end
return {
  php = {
    { type = "php", request = "launch", name = "lama", port = 9003,
      pathMappings = { ["/var/app/lama"] = "${workspaceFolder}" } },
  },
}
```

---

## 15. Claude : IA et agents parallèles

### a) Lancement ponctuel (onglet terminal)

| Raccourci     | Action                                                      |
| ------------- | ----------------------------------------------------------- |
| `<leader>aa`  | Claude dans un nouvel onglet                                |
| `<leader>ap`  | **Expert auto** : détecte les stacks du projet et se lance depuis sa racine (lit le `CLAUDE.md`) |
| `<leader>aep` | Expert forcé PHP (`<leader>aej` JS, `<leader>aek` Kotlin, `<leader>aet` Terraform) |
| `<leader>aq`  | Envoyer la sélection (visuel)                               |
| `<leader>ar`  | Revue de code du fichier courant                            |

### b) Un agent par worktree (sidekick.nvim)

Travailler sur plusieurs branches en même temps, avec **un Claude dédié à chacune** :

- chaque **worktree** git s'ouvre dans **son propre onglet**, avec son dossier courant ;
- les raccourcis visent **toujours le Claude du dossier de l'onglet courant** ;
- les sessions tournent dans **tmux** : elles **survivent à la fermeture de Neovim**,
  `<leader>as` les reprend ;
- la fenêtre de Claude **suit sa progression même quand on travaille ailleurs** (pas besoin
  d'y revenir en insertion pour voir la suite).

**Workflow type :**

1. `<leader>aW` → nom de branche → crée `<repo>.worktrees/<branche>`, l'ouvre dans un
   onglet et y lance Claude.
2. Donner la tâche, revenir à l'onglet principal (`gt` / `gT`) et continuer à travailler.
3. `<leader>aw` pour revenir sur un worktree (le courant est marqué `●`).
4. Une fois mergé : `<leader>ax` supprime le worktree (refusé s'il reste des
   modifications ; la branche est conservée).

| Raccourci    | Action                                             |
| ------------ | -------------------------------------------------- |
| `<leader>as` | Afficher/masquer le Claude du dossier courant      |
| `<leader>aS` | Choisir parmi toutes les sessions                  |
| `<leader>ad` | Détacher une session (elle continue dans tmux)     |
| `<leader>at` | Envoyer la position / sélection courante           |
| `<leader>af` | Envoyer le fichier                                 |
| `<leader>av` | Envoyer la sélection                               |
| `<leader>ai` | Prompts prédéfinis (expliquer, corriger, tester…)  |
| `<leader>al` | Panneau latéral des worktrees                      |

Dans le panneau Claude, `<C-S-Up>` `<C-S-Down>` `<C-S-Left>` `<C-S-Right>` le redimensionnent
sans quitter la saisie (kitty doit laisser passer ces touches : `map ctrl+shift+left no_op`, etc.).

**Panneau des worktrees** : dès qu'un 2e worktree est ouvert dans un onglet, un panneau à
gauche les liste tous, avec pour chacun le nombre de fichiers modifiés (`±3`), l'avance ou le
retard sur la branche suivie (`↑1`), s'il est ouvert dans un onglet et si un Claude y tourne.
`●` marque celui de l'onglet courant, `◆` le dépôt principal. Dans le panneau : `<CR>` y va,
`a` y va et affiche son Claude, `c` en crée un, `d` le supprime, `r` rafraîchit, `q` ferme
(il ne se rouvre plus tout seul ensuite ; `<leader>al` le rouvre). Il suit l'onglet courant.

---

## 16. Entretien de la config

- **Où** : branche `main` du dépôt nvim-config, dans `~/dotfiles/nvim/.config/nvim`
  (`~/.config/nvim` y pointe). L'ancienne config LazyVim est sur la branche `with-lazyvim`,
  montée en worktree dans `~/dotfiles/with-lazyvim/.config/with-lazyvim` (alias `nl`).
- **Structure** : `init.lua` fixe l'ordre de chargement ; chaque `lua/manu/<module>.lua`
  ajoute ses plugins (`vim.pack.add`) puis les configure, avec en tête **pourquoi** chaque
  plugin est là.
- **Mettre à jour les plugins** : `:lua vim.pack.update()` ouvre un buffer de revue
  (`]]`/`[[` d'un plugin à l'autre, `K` pour le détail) ; `:write` applique, `:quit`
  annule. Puis lancer les tests et **commiter `nvim-pack-lock.json`**.
- **Revenir en arrière** : `git checkout HEAD -- nvim-pack-lock.json` puis
  `:lua vim.pack.update(nil, { target = "lockfile" })`.
- **Retirer un plugin** : enlever sa ligne de `vim.pack.add`, redémarrer, puis
  `:lua vim.pack.del({ "nom" })`.
- **Outils externes** (serveurs LSP, formateurs) : installés par Mason
  (`require("manu.mason").ensure({ … })` dans le fichier du langage), `<leader>cm` ouvre
  Mason.
- **Tests** :
  - `tests/run.sh` lance tous les tests headless (`tests/run.sh keymaps` pour un seul) ;
  - `tests/first_run.sh` réinstalle tout dans un dossier vide et vérifie le second
    démarrage (réseau, lent).
- **Règle des raccourcis** : un raccourci = **une déclaration** dans `lua/manu/*.lua`
  (avec une `desc`) **+ une ligne dans `KEYMAPS.md`**. `tests/run.sh keymaps` échoue si
  les deux divergent, ou si un plugin pose un raccourci global non déclaré (en le
  nommant). La liste blanche (mini.ai, flash, mini.pairs) est en tête du test.
- **Thème** : catppuccin mocha ou latte selon `~/.config/theme-mode` (`dark`/`light`).
  Après un changement de mode : `:lua require("manu.ui").apply_theme()`.

---

## 17. Ajouter un langage

Un langage = un fichier `lua/manu/lang/<langage>.lua`, requis à la fin de `init.lua`.
Modèle : `lua/manu/lang/lua.lua`, dans cet ordre :

```lua
-- 1. Plugins propres au langage (s'il y en a), avec la raison en commentaire
vim.pack.add({ "https://github.com/…" }, { confirm = false })

-- 2. Outils à installer par Mason
require("manu.mason").ensure({ "mon-serveur", "mon-formateur" })

-- 3. Surcharge de la config du serveur (ou fichier lsp/<serveur>.lua)
vim.lsp.config("mon_serveur", { settings = { … } })

-- 4. Activation
vim.lsp.enable({ "mon_serveur" })

-- 5. Formateur, seulement si le projet a sa config
local format = require("manu.format")
require("conform").formatters.mon_formateur = {
  condition = function(_, ctx)
    return format.project_has({ ".mon-formateur.toml" }, ctx.buf)
  end,
}
require("conform").formatters_by_ft.monft = { "mon_formateur" }

-- 6. Linter
require("lint").linters_by_ft.monft = { "mon_linter" }

-- 7. Parsers Treesitter
require("manu.treesitter").install({ "monft" })
```

Puis : raccourcis propres au langage dans une section `(buffer)` de `KEYMAPS.md`, un test
`tests/<langage>_spec.lua` (ouvrir une fixture avec `-- args:`), et une section ici.

---

## 18. Dépannage

| Symptôme                                   | À vérifier                                                     |
| ------------------------------------------ | -------------------------------------------------------------- |
| Un LSP ne démarre pas                      | `<leader>cl` (`:checkhealth vim.lsp`), puis `:Mason` : l'outil est-il installé ? |
| Rien ne se formate à l'enregistrement      | `:ConformInfo` ; le projet a-t-il la config du formateur ? `<leader>uf`/`<leader>uF` ont-ils coupé le formatage ? |
| Pas de diagnostics de lint                 | `:lua print(vim.inspect(require('lint').linters_by_ft))`, binaire dans le `PATH` |
| Pas de coloration                          | `:checkhealth nvim-treesitter` ; le parser est-il installé ? (`:TSInstall <langage>`) |
| Un plugin manque au démarrage              | `:lua vim.print(vim.pack.get())`, puis `tests/first_run.sh`    |
| Un raccourci a changé après une mise à jour | `tests/run.sh keymaps` nomme le plugin et la touche           |
| `<leader>od` : conteneurs du projet absents | Y a-t-il un `docker-compose.yml` à la racine ? Le démon Docker tourne-t-il ? |
| Les raccourcis Claude visent le mauvais agent | Vérifier le dossier de l'onglet : `:pwd`                    |
| PHP : rien ne se formate / pas de PHPStan  | `:Projet` : config trouvée ? conteneur en marche ? commande exacte |
| `gd` Symfony vide en YAML                  | `<leader>Si` (index de confiance ? runtime prêt ?), puis `<leader>SR` |
| `gd` ne trouve pas une classe en XML       | Le namespace est-il dans l'`autoload` PSR-4 du `composer.json` ? |
| Twig : fonctions de l'appli inconnues      | Projet dockerisé : `.nvim/docker.lua` présent, conteneur lancé ? |
| Un test PHP ne se lance pas                | Conteneur en marche ? `phpunit.xml(.dist)` à la racine ?       |
| Rien ne se corrige à l'enregistrement en JS | ESLint attaché ? (`:Projet`, `<leader>cl`) Le projet a-t-il une config ESLint et son `node_modules` ? |
| `gd` ne suit pas un import par alias (webpack) | Générer un `jsconfig.json` depuis les alias : `~/.config/nvim/bin/jsconfig-from-webpack <projet> [--vue2]` (fait pour lama, exclu via `.git/info/exclude`) |
| Connexion DBeaver absente du panneau        | `openssl` installé ? DBeaver a-t-il enregistré la connexion (`data-sources.json`) ? Les connexions sont relues à chaque `:cd` |
| Une requête de prod n'a pas le bandeau rouge | Le nom de la connexion commence-t-il par `Prod` ? (`<leader>Df` pour la rattacher) |
| Santé générale                             | `:checkhealth`                                                 |
