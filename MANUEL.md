# 📘 Manuel de mon Neovim

> Base **LazyVim** + surcouche perso pour PHP/Symfony, JS/TS/Vue, Kotlin,
> Terraform, SQL, et Claude.
> **Leader** = `<espace>`. Ce manuel explique *comment ça marche et comment
> s'en servir* ; la liste exhaustive des raccourcis est dans
> [`KEYMAPS.md`](KEYMAPS.md) (ou `<leader>K` dans Neovim).

---

## Sommaire

1. [Survivre : les 10 raccourcis à connaître](#1-survivre--les-10-raccourcis-à-connaître)
2. [Trouver son chemin](#2-trouver-son-chemin)
3. [Fichiers et explorateur (Oil)](#3-fichiers-et-explorateur-oil)
4. [Fenêtres, buffers, onglets](#4-fenêtres-buffers-onglets)
5. [Éditer et coder](#5-éditer-et-coder)
6. [Formatage et lint automatiques](#6-formatage-et-lint-automatiques)
7. [Terminal](#7-terminal)
8. [Git](#8-git)
9. [PHP / Symfony](#9-php--symfony)
10. [Twig, XML, YAML (config Symfony)](#10-twig-xml-yaml-config-symfony)
11. [JavaScript / TypeScript / Vue](#11-javascript--typescript--vue)
12. [Kotlin](#12-kotlin)
13. [Terraform](#13-terraform)
14. [Base de données (façon DBeaver)](#14-base-de-données-façon-dbeaver)
15. [Client REST (.http)](#15-client-rest-http)
16. [Tests et debug](#16-tests-et-debug)
17. [Claude : IA et agents parallèles](#17-claude--ia-et-agents-parallèles)
18. [Docker](#18-docker)
19. [Config par projet : le dossier `.nvim/`](#19-config-par-projet--le-dossier-nvim)
20. [Entretien de la config](#20-entretien-de-la-config)
21. [Dépannage](#21-dépannage)

**Annexe — Neovim en général**

- [A.1 Les modes](#a1-les-modes)
- [A.2 La grammaire : opérateur + mouvement](#a2-la-grammaire--opérateur--mouvement)
- [A.3 Mouvements](#a3-mouvements)
- [A.4 Opérateurs](#a4-opérateurs)
- [A.5 Text objects](#a5-text-objects)
- [A.6 Mode insertion](#a6-mode-insertion)
- [A.7 Mode visuel](#a7-mode-visuel)
- [A.8 Registres](#a8-registres)
- [A.9 Macros](#a9-macros)
- [A.10 Marques, sauts, historique](#a10-marques-sauts-historique)
- [A.11 Rechercher et remplacer](#a11-rechercher-et-remplacer)
- [A.12 Ligne de commande (Ex)](#a12-ligne-de-commande-ex)
- [A.13 Petites astuces d'édition](#a13-petites-astuces-dédition)
- [A.14 Fenêtres, onglets, buffers (natif)](#a14-fenêtres-onglets-buffers-natif)
- [A.15 Plis (folds)](#a15-plis-folds)
- [A.16 Quickfix et location list](#a16-quickfix-et-location-list)
- [A.17 Se servir de l'aide](#a17-se-servir-de-laide)
- [A.18 Ce que ma config change par rapport à Vim](#a18-ce-que-ma-config-change-par-rapport-à-vim)
- [A.19 Recettes](#a19-recettes)

---

## 1. Survivre : les 10 raccourcis à connaître

| Raccourci         | Ce que ça fait                                   |
| ----------------- | ------------------------------------------------ |
| `<leader><space>` | Trouver un fichier                               |
| `<leader>/`       | Chercher du texte dans tout le projet            |
| `-`               | Ouvrir le dossier du fichier courant (Oil)       |
| `gd` / `gr`       | Aller à la définition / voir les références      |
| `K`               | Documentation sous le curseur                    |
| `<leader>ca`      | Actions de code (imports, quick-fix…)            |
| `<C-\>`           | Terminal flottant persistant                     |
| `<leader>gg`      | Lazygit                                          |
| `<leader>as`      | Claude du projet courant                         |
| `<leader>K`       | Afficher `KEYMAPS.md` dans une fenêtre flottante |
| `<leader>M` / `<leader>H` | Ce manuel, dans Neovim / dans le navigateur |

> 💡 **Le réflexe n°1** : appuyer sur `<leader>` et **attendre**. which-key
> affiche tous les raccourcis disponibles, groupés par lettre (`f` fichiers,
> `s` recherche, `g` git, `c` code, `t` tests, `a` IA, `D` base de données…).

---

## 2. Trouver son chemin

- **which-key** : tapez un préfixe (`<leader>`, `g`, `]`, `z`…) et attendez.
- **`<leader>sk`** : recherche floue dans *tous* les keymaps actifs
  (y compris ceux propres au type de fichier courant).
- **`<leader>K`** : `KEYMAPS.md` en lecture seule, `q` ou `Échap` pour fermer.
- **`<leader>M`** : ce manuel dans une fenêtre flottante de Neovim
  (`q` / `Échap` pour fermer, `/` pour chercher une section).
- **`<leader>H`** : ce manuel dans le navigateur (via `mdview`).
- **`<leader>sh`** : l'aide Neovim.
- **`<leader>tx`** : **NvimTrainer**, petits exercices de motions /
  text-objects / ex-commands (`<leader>tX` pour vos stats).

### Recherche

| Raccourci         | Recherche                                     |
| ----------------- | --------------------------------------------- |
| `<leader><space>` | Fichiers (racine du projet)                   |
| `<leader>fr`      | Fichiers récents                              |
| `<leader>/`       | Grep dans le projet                           |
| `<leader>sw`      | Le mot sous le curseur                        |
| `<leader>sr`      | Rechercher / remplacer dans le projet         |
| `<leader>ss`      | Symboles du fichier (classes, méthodes…)      |
| `<leader>sS`      | Symboles de tout le workspace                 |

La recherche de fichiers (fzf-lua) **inclut les fichiers cachés et ignorés
par git**, mais exclut `vendor`, `node_modules`, `dist`, `build`, `cache`,
`.git` et `.claude`. Elle est insensible à la casse et affiche le nom du
fichier avant son chemin.

---

## 3. Fichiers et explorateur (Oil)

Oil remplace neo-tree : **un dossier s'édite comme un buffer texte**.

- `-` ouvre le dossier parent dans la fenêtre courante, `<leader>e` en flottant.
- Renommer = éditer la ligne. Supprimer = `dd`. Créer = écrire une nouvelle
  ligne (finir par `/` pour un dossier). Déplacer = couper/coller une ligne.
- **Rien n'est appliqué tant qu'on n'a pas sauvegardé** (`:w` ou `<C-s>`),
  Oil demande alors confirmation.
- `<Entrée>` ouvre, `<Alt-v>` en split vertical, `<Alt-h>` en split horizontal.
- Les fichiers cachés sont visibles ; seul `.git` est toujours masqué.

Utilitaires :

| Raccourci    | Action                                       |
| ------------ | -------------------------------------------- |
| `<leader>fn` | Nouveau fichier (demande le nom)             |
| `<leader>yn` | Copier le nom du fichier                     |
| `<leader>yp` | Copier le chemin relatif                     |
| `<leader>yP` | Copier le chemin absolu                      |
| `<leader>yc` | Copier une référence `@fichier#L10-20` pour Claude |

---

## 4. Fenêtres, buffers, onglets

- **Fenêtres** : `<C-h/j/k/l>` pour se déplacer (marche aussi depuis le
  terminal), `<leader>-` / `<leader>|` pour splitter, `<leader>wd` pour
  fermer, `<leader>wm` pour zoomer.
- **Buffers** : `<S-h>` / `<S-l>` précédent/suivant, `<leader>,` pour choisir,
  `<leader>bd` fermer, `<leader>bo` fermer tous les autres.
- **Onglets** : utilisés surtout pour Claude et les **worktrees** — chaque
  onglet de worktree a son propre répertoire courant (`:tcd`), voir §17.

---

## 5. Éditer et coder

### Petits plus perso

| Raccourci      | Action                                          |
| -------------- | ----------------------------------------------- |
| `<Entrée>`     | Insérer une ligne vide en dessous (mode normal) |
| `<S-Entrée>`   | Insérer une ligne vide au-dessus                |
| `<C-a>`        | Tout sélectionner                               |
| `p` (visuel)   | Coller **sans** écraser le registre             |
| `<A-j>/<A-k>`  | Déplacer la ligne / sélection                   |
| `gcc` / `gc`   | Commenter ligne / sélection ou mouvement        |

### LSP (tous langages)

| Raccourci    | Action                         |
| ------------ | ------------------------------ |
| `gd`         | Définition                     |
| `gr`         | Références                     |
| `gI` / `gy`  | Implémentation / type          |
| `K`          | Documentation                  |
| `<leader>ca` | Actions de code                |
| `<leader>cr` | Renommer le symbole            |
| `<leader>cf` | Formater                       |
| `]d` `[d`    | Diagnostic suivant / précédent |
| `]e` `]w`    | Erreur / warning suivant       |
| `<leader>xx` | Liste des diagnostics (Trouble)|

### Refactoring (tous langages Treesitter)

Groupe `<leader>R` : `Rm` menu, `Re` extraire en fonction, `Rv` extraire en
variable, `Ri` inliner une variable, `Rf` extraire dans un fichier.
La plupart s'utilisent **en mode visuel** sur une sélection.

### Orthographe (FR + EN)

Désactivée par défaut, `<leader>us` pour l'activer. Puis `]s`/`[s` pour
naviguer, `z=` suggestions, `zg` ajouter au dictionnaire.

### Complétion IA

L'extra **Codeium** est activé : suggestions inline pendant la frappe.

---

## 6. Formatage et lint automatiques

**Tout est formaté et linté à la sauvegarde.** `<leader>uf` coupe le
format-on-save si besoin (ex. un fichier qu'on ne veut pas toucher).

| Langage       | Formatage                                   | Lint                       |
| ------------- | ------------------------------------------- | -------------------------- |
| PHP           | PHP CS Fixer                                | PHPStan                    |
| JS/TS/Vue/CSS | Prettier **seulement si le projet a une config Prettier** | ESLint (LSP) + `EslintFixAll` à la sauvegarde |
| Twig          | Twig-CS-Fixer **seulement si `.twig-cs-fixer(.dist).php`** | Twig-CS-Fixer |
| YAML          | toujours 2 espaces (même si `.editorconfig` dit 4) | yaml-language-server |
| SQL           | sqlfluff (dialecte postgres)                | sqlfluff                   |
| Markdown      | Prettier + markdownlint `--fix`             | markdownlint               |
| Terraform     | `terraform fmt`                             | `terraform validate`, TFLint |
| Kotlin        | ktlint                                      | ktlint                     |

> ⚠️ **Pourquoi « seulement si configuré »** : un projet sans Prettier (ex.
> lama) garde son style ESLint, et des templates Twig qui ne suivent pas le
> standard ne sont pas réécrits en masse à la première sauvegarde.

> ⚠️ PHP CS Fixer utilise une config **en dur** :
> `/home/manu/Projects/lama/.php-cs-fixer.dist.php`.

---

## 7. Terminal

- `<C-\>` ouvre/ferme un **terminal flottant persistant** : l'historique et la
  sortie restent quand on le ferme.
- `<leader>th` / `<leader>tv` : terminal en bas / à droite.
- Dans le terminal : `Échap` **ferme la fenêtre** (le terminal continue de
  tourner), `<C-Space>` passe en mode normal sans fermer (pour copier,
  utiliser `<leader>`…), `<C-h/j/k/l>` change de fenêtre.

### Agrandir / réduire un terminal en split

En mode terminal, les touches partent au shell : il faut **d'abord en
sortir**, puis redimensionner. ⚠️ Pas avec `Échap`, qui ferme le terminal.

1. **Sortir du mode terminal** : `<C-Space>` (ou `<C-\><C-n>`), ou bien
   `<C-h/j/k/l>` pour passer dans la fenêtre de code.
2. **Redimensionner** — ça agit sur **la fenêtre où est le curseur** :

   | Touche                      | Effet                                           |
   | --------------------------- | ----------------------------------------------- |
   | `<C-Haut>` / `<C-Bas>`      | Plus haute / moins haute (LazyVim)              |
   | `<C-Gauche>` / `<C-Droite>` | Moins large / plus large (LazyVim)              |
   | `<C-w>+` / `<C-w>-`         | Hauteur ±1 ligne, avec compte : `10<C-w>+`      |
   | `<C-w>>` / `<C-w><`         | Largeur ±1 colonne, avec compte : `20<C-w>>`    |
   | `<C-w>_` / `<C-w>\|`        | Maximiser en hauteur / en largeur               |
   | `<C-w>=`                    | Remettre les fenêtres à égalité                 |
   | `:resize 25`                | Hauteur exacte                                  |
   | `:vertical resize 80`       | Largeur exacte                                  |

   On peut aussi **glisser la séparation à la souris**.
3. **Revenir taper** : retourner dans la fenêtre du terminal, puis `i`.

> Exemple : terminal du bas (`<leader>th`, 15 lignes) trop petit →
> `<C-Space>` `10<C-w>+` `i`. Depuis la fenêtre de code, `10<C-w>-` donne le
> même résultat (le code rétrécit, le terminal grandit).

La taille est **mémorisée** (`persist_size`) : elle est gardée quand on ferme
et rouvre le terminal. Pour l'ouvrir directement à la bonne taille :
`:ToggleTerm size=25 direction=horizontal`.

---

## 8. Git

| Raccourci     | Action                                       |
| ------------- | -------------------------------------------- |
| `<leader>gg`  | **Lazygit** (le couteau suisse)              |
| `<leader>gd`  | Diffview : working tree vs HEAD (fichiers suivis seulement ; avec les non suivis : `:DiffviewOpen --untracked-files=all`) |
| `<leader>gD`  | Fermer Diffview                              |
| `<leader>gF`  | Historique du fichier avec diff (Diffview)   |
| `]h` / `[h`   | Hunk suivant / précédent                     |
| `<leader>ghs` | Stager le hunk                               |
| `<leader>gc`  | Dans un message de commit : choisir un type *Conventional Commit* |

Pour les **worktrees** (travail en parallèle sur plusieurs branches), voir §17.

### 8.1 Lazygit au quotidien

`<leader>gg` ouvre lazygit en plein écran **dans Neovim** (racine du dépôt ;
`<leader>gG` pour le répertoire courant). `q` pour quitter, **`?` affiche
l'aide du panneau courant** : en cas de doute, c'est le réflexe.

**Les panneaux** — `1` à `5` ou `Tab`/`h`/`l` pour passer de l'un à l'autre,
`j`/`k` pour se déplacer dedans :

| N° | Panneau     | Ce qu'on y fait                              |
| -- | ----------- | -------------------------------------------- |
| 1  | Status      | Dépôt courant, `Entrée` pour changer de dépôt |
| 2  | Files       | Stager, commiter, résoudre les conflits      |
| 3  | Branches    | Checkout, créer, merger, rebaser             |
| 4  | Commits     | Historique, reword, squash, fixup, revert    |
| 5  | Stash       | Appliquer / supprimer des stashs             |

**Commiter (panneau Files)**

| Touche    | Action                                                          |
| --------- | --------------------------------------------------------------- |
| `espace`  | Stager / déstager le fichier                                    |
| `a`       | Tout stager / tout déstager                                     |
| `Entrée`  | Entrer dans le fichier pour stager **ligne par ligne** : `espace` stage la ligne, `v` sélection de plusieurs lignes, `a` bascule ligne/hunk, `Tab` passe côté staged, `Échap` revient |
| `c`       | Commiter (message court dans la popup)                          |
| `C`       | Commiter dans l'éditeur (message long)                          |
| `A`       | Amender le dernier commit                                       |
| `d`       | Annuler les modifications du fichier (⚠️ définitif)             |
| `e`       | **Éditer le fichier dans Neovim** (lazygit se ferme, le fichier s'ouvre) |
| `s`       | Stasher les modifications                                       |

**Synchroniser** (depuis n'importe quel panneau) : `f` fetch, `p` pull,
`P` push. Si le push est refusé (historique divergent), lazygit propose un
`--force-with-lease`.

**Branches (panneau 3)**

| Touche    | Action                                          |
| --------- | ----------------------------------------------- |
| `espace`  | Checkout de la branche                          |
| `n`       | Nouvelle branche depuis la sélection            |
| `c`       | Checkout par nom (y compris branche distante)   |
| `M`       | **Merger** la branche sélectionnée dans la courante |
| `r`       | **Rebaser** la branche courante sur la sélection |
| `R`       | Renommer                                        |
| `d`       | Supprimer                                       |

**Réécrire l'historique (panneau 4)** — uniquement sur des commits pas encore
poussés (ou sur sa propre branche) :

| Touche          | Action                                            |
| --------------- | ------------------------------------------------- |
| `r` / `R`       | Reword (popup / éditeur)                          |
| `s`             | Squash dans le commit du dessous                  |
| `f`             | Fixup (squash en jetant le message)               |
| `d`             | Supprimer le commit                               |
| `Ctrl-j/k`      | Déplacer le commit vers le bas / le haut          |
| `e`             | Rebase interactif : s'arrêter sur ce commit pour le modifier |
| `t`             | Revert                                            |
| `g`             | Reset (soft / mixed / hard) jusqu'à ce commit     |

> 🛟 **`z` annule la dernière action** (et `Z` la refait), grâce au reflog.
> Pratique après un mauvais reset, squash ou checkout.

### 8.2 Résoudre un conflit

Un conflit arrive lors d'un **merge**, d'un **rebase**, d'un **pull** ou d'un
**cherry-pick**. Git s'arrête et laisse dans les fichiers des marqueurs :

```text
<<<<<<< HEAD
ma version (ours)
=======
leur version (theirs)
>>>>>>> feature/x
```

> ⚠️ **Ours / theirs s'inversent pendant un rebase** : en merge, *ours* = ta
> branche courante ; en rebase, *ours* = la branche **sur laquelle** tu
> rebases (ex. `main`) et *theirs* = **tes** commits rejoués.

#### Méthode 1 — directement dans lazygit (conflits simples)

1. Le panneau **Files** affiche les fichiers en conflit en rouge (`UU`).
2. `Entrée` sur un fichier ouvre la vue de fusion :

   | Touche       | Action                                              |
   | ------------ | --------------------------------------------------- |
   | `←` / `→`    | Conflit précédent / suivant                         |
   | `↑` / `↓`    | Choisir le bloc : ours ou theirs                    |
   | `espace`     | **Garder** le bloc sélectionné                      |
   | `b`          | Garder **les deux** blocs                           |
   | `z`          | Annuler le dernier choix                            |
   | `e`          | Ouvrir le fichier dans Neovim pour une résolution à la main |

   Pour trancher un fichier entier d'un coup : `M` sur le fichier dans
   **Files** → *use ours* / *use theirs*.
3. Quand il n'y a plus de marqueurs, le fichier est stagé automatiquement.
4. **Continuer** : `m` ouvre le menu merge/rebase → *continue*
   (ou *abort* pour tout annuler et revenir à l'état d'avant).
   En rebase, il peut y avoir un conflit **à chaque commit rejoué** :
   on recommence les étapes 2 à 4 jusqu'au bout.

#### Méthode 2 — Diffview dans Neovim (conflits complexes)

Quand il faut voir les deux versions côte à côte, ou mélanger les deux :

1. Quitter lazygit (`q`) et lancer **`<leader>gd`** : Diffview liste les
   fichiers en conflit dans *Conflicts*.
2. Chaque fichier s'ouvre en **3 colonnes** : *OURS* à gauche, le fichier
   **résultat** au centre (celui qu'on édite), *THEIRS* à droite.
3. Dans le fichier central :

   | Touche       | Action                                           |
   | ------------ | ------------------------------------------------ |
   | `]x` / `[x`  | Conflit suivant / précédent                      |
   | `<leader>co` | Garder **ours**                                  |
   | `<leader>ct` | Garder **theirs**                                |
   | `<leader>cb` | Garder la version **base** (ancêtre commun)      |
   | `<leader>ca` | Garder **tout** (les deux versions)              |
   | `dx`         | Supprimer le bloc de conflit (n'en garder aucun) |
   | `<leader>cO` / `cT` / `cA` | Pareil, mais pour **tout le fichier** |

   Pour un mélange des deux, on édite simplement le centre à la main et on
   supprime les marqueurs. `]d`/`[d` repèrent les marqueurs oubliés grâce aux
   diagnostics, et `/<<<<<<<` les retrouve.
4. Sauvegarder (`<C-s>`), puis `-` dans le panneau de fichiers de Diffview
   pour stager (ou revenir dans lazygit et `espace`).
5. `<leader>gD` ferme Diffview ; retour dans lazygit (`<leader>gg`) →
   `m` → *continue*.

> ⚠️ Ici `<leader>ca` / `<leader>co`… sont des raccourcis **propres à
> Diffview** : dans un buffer de conflit, `<leader>ca` ne fait donc pas
> « actions de code ».

#### Après la résolution

- Vérifier que ça compile et que les tests passent (`<leader>ta`) **avant**
  de faire *continue*.
- Rechercher les marqueurs oubliés : `<leader>/` puis `<<<<<<<`.
- En cas de panique : `m` → *abort* dans lazygit (ou `git merge --abort` /
  `git rebase --abort` dans le terminal) remet tout comme avant.

> 💡 Astuce : `git config --global merge.conflictstyle zdiff3` ajoute dans les
> marqueurs la version **de l'ancêtre commun** (`|||||||`), ce qui aide
> beaucoup à comprendre ce que chaque côté a changé.

---

## 9. PHP / Symfony

### La stack

- **Intelephense** : LSP principal (complétion, navigation, diagnostics).
- **symfony-lsp** (Symfony Language Tools) : second LSP, actif **seulement
  dans une vraie app Symfony** (`composer.json` + `bin/console` ou
  `config/bundles.php`). Il comprend services, paramètres, routes.
- **PHPActor** : refactoring avancé et génération de classes.
- **PHP CS Fixer** + **PHPStan** : format et analyse statique.
- **PHPUnit** via neotest, **Xdebug** via nvim-dap (port 9003).

### Raccourcis par groupe

| Groupe       | Contenu                                                          |
| ------------ | ---------------------------------------------------------------- |
| `<leader>l`  | `lf` format LSP, `lc` CS Fixer, `ll` PHPStan                     |
| `<leader>p`  | PHPActor (`pm` menu, `pn` nouvelle classe, `pi` import) et snippets (`pv` header, `pc` classe, `pe` entité, `pr` repository, `ps` service) |
| `<leader>pd` | Debug Xdebug (voir §16)                                          |
| `<leader>S`  | Console Symfony : `Sc` commande, `Sm` make, `Sd` doctrine, `Sr` routes, `Ss` services, `Se` config |
| `<leader>C`  | Composer : `Ci` install, `Cu` update, `Cr` require, `Cd` dump-autoload |

> Les majuscules (`S`, `C`) évitent les conflits avec LazyVim
> (`<leader>sr`, `<leader>cr`…).

### L'index Symfony

symfony-lsp construit un **index runtime** en exécutant `bin/console` (dump
du conteneur DI). C'est lui qui alimente la navigation YAML, les références,
les diagnostics.

- `<leader>Si` : état de l'index (racines, trust, source/runtime).
- `<leader>SR` : le reconstruire (après un ajout de service, un `composer install`…).
- `<leader>SE` : réindexer dans un autre environnement (`dev`, `test`).

Le projet est **automatiquement « trusté »** s'il contient un dossier `.nvim/`.
Pour un projet dockerisé, `.nvim/docker.lua` dit dans quel conteneur lancer
PHP (voir §19).

---

## 10. Twig, XML, YAML (config Symfony)

### `gd` intelligent

Dans les fichiers `xml`, `yaml` et `twig` d'un projet Symfony, **`gd` est
surchargé** :

1. Sur un **nom de template** (`'@Ns/dossier/page.html.twig'`) → ouvre le
   template, résolu sur le disque (`templates/bundles/<Ns>Bundle`,
   `ide-twig.json`, puis le dossier du bundle).
2. Sur une **classe** (FQCN) dans un `services.xml` → ouvre la classe via le
   mapping PSR-4 du `composer.json`.
3. En YAML/Twig → demande à symfony-lsp (services, paramètres, routes).
4. Sinon → `gd` standard (en Twig : twiggy, pour blocks, macros, templates vendor).

> Pourquoi ce bricolage en XML : symfony-lsp **n'offre aucune fonctionnalité
> au curseur dans un fichier XML** (le XML n'est qu'une *cible* de navigation).

### Les outils

- **XML** : lemminx valide les `Resources/config/*.xml` contre le XSD Symfony
  et complète balises/attributs.
- **YAML** : yaml-language-server + symfony-lsp.
- **Twig** : twiggy-language-server (fonctions, filtres, globales et routes de
  l'app réelle, via `bin/console debug:twig` / `debug:router`), coloration
  HTML dans les templates, Twig-CS-Fixer.

---

## 11. JavaScript / TypeScript / Vue

- **vtsls** (TypeScript) + **vue_ls** (Vue) ; **ESLint** uniquement via le LSP.
- Prettier seulement si le projet a une config Prettier (§6).
- Tests **Jest / Vitest** via neotest (`<leader>t…`, voir §16).

| Groupe       | Contenu                                                           |
| ------------ | ----------------------------------------------------------------- |
| `<leader>l`  | `lo` organiser imports, `lu` supprimer inutilisés, `la` ajouter manquants, `lf` tout corriger, `lr` renommer fichier, `le` ESLint fix |
| `<leader>n`  | `package.json` : infos/mise à jour des paquets, scripts npm        |
| `<leader>y`  | Commandes yarn                                                    |
| `<leader>j`  | Snippets JS, `jcl`/`jce`… pour insérer des `console.*`            |
| `<leader>v`  | Vue : actions, renommer, templates SFC Vue 2/3                    |

---

## 12. Kotlin

Kotlin Language Server, ktlint, JUnit (neotest) et Java Debug Adapter.
Tout est sous **`<leader>k`** :

| Groupe        | Contenu                                     |
| ------------- | ------------------------------------------- |
| `<leader>kt`  | Tests                                       |
| `<leader>kd`  | Debug                                       |
| `<leader>kl`  | Qualité (format / lint ktlint)              |
| `<leader>kg`  | Gradle                                      |
| `<leader>km`  | Maven                                       |
| `<leader>kb`  | Spring Boot                                 |
| `<leader>kc`, `kD`, `ki`, `ke`, `ks`… | Templates (classe, data class, interface, enum, sealed…) |

---

## 13. Terraform

terraform-ls, `terraform fmt`, `validate` et TFLint. Raccourcis sous
**`<leader>t`** dans les fichiers `.tf` uniquement :

| Raccourci                   | Action                               |
| --------------------------- | ------------------------------------ |
| `tf` / `tv` / `tl`          | fmt / validate / TFLint              |
| `ti` / `tp` / `ta`          | init / plan / apply                  |
| `tpt` / `tat`               | plan / apply ciblés                  |
| `ts…` (`tsl`, `tss`, `tsr`, `tsm`) | Manipulation du state         |
| `tw…` (`twl`, `tws`, `twn`) | Workspaces                           |
| `tdoc`                      | Chercher dans la doc Terraform       |
| `tg`                        | Graphe de dépendances (GraphViz)     |
| `tr` / `tm`                 | Squelette `resource` / `module`      |

> ⚠️ Dans un `.tf`, `<leader>t…` est pris par Terraform : les raccourcis de
> tests et de terminal (`<leader>tf`, `<leader>tv`) n'y sont pas les mêmes.
> Utilisez `<C-\>` pour le terminal.

---

## 14. Base de données (façon DBeaver)

vim-dadbod + dadbod-ui, complétion SQL, sqlfluff en dialecte PostgreSQL.

### Les connexions

- **Reprises automatiquement de DBeaver** : pas besoin de les ressaisir. Les
  mots de passe sont déchiffrés à la volée, jamais écrits sur disque.
- Ajoutez les connexions propres au projet dans `.nvim/dadbod.lua` (§19).
- Les connexions dont le nom commence par **`Prod`** sont marquées **`[RO]`**
  et ouvrent des transactions **en lecture seule**. 🛡️

### Utilisation

1. `<leader>Du` ouvre le panneau DBUI à gauche.
2. Dépliez une connexion (`o` / `<Entrée>`), choisissez une table : les
   *helpers* (`List`, `Columns`, `Indexes`…) s'exécutent directement.
3. Ouvrez un buffer de requête, écrivez du SQL, puis **`<leader>S`** pour
   exécuter (la requête entière, ou la sélection en visuel).
4. `<leader>W` sauvegarde la requête pour plus tard.

Fenêtre de résultat : 50 % de la hauteur, sans retour à la ligne.
`zh`/`zl` pour défiler horizontalement, `<C-w>_` pour maximiser,
`<C-w>=` pour rééquilibrer. `<leader>Dq` donne la durée de la dernière requête.

---

## 15. Client REST (.http)

kulala.nvim, actif dans les fichiers `.http` :

| Raccourci    | Action                                      |
| ------------ | ------------------------------------------- |
| `<leader>rs` | Envoyer la requête sous le curseur          |
| `<leader>rr` | Rejouer la dernière                         |
| `<leader>rc` | Copier en cURL                              |
| `<leader>re` | Changer d'environnement (local/staging/prod)|
| `<leader>rb` | Scratchpad de requêtes jetables             |

Environnement par défaut : `local`, surchargeable par projet (§19).

---

## 16. Tests et debug

### Tests (neotest : PHPUnit, Jest, Vitest, JUnit)

| Raccourci    | Action                     |
| ------------ | -------------------------- |
| `<leader>tn` | Test le plus proche        |
| `<leader>ta` | Tous les tests du fichier  |
| `<leader>ts` | Panneau résumé             |
| `<leader>to` | Sortie du test             |
| `<leader>tw` | Mode watch (JS)            |

### Debug PHP (Xdebug, port 9003)

1. Poser un breakpoint : `<leader>pdb` (**persistant** : il survit au
   redémarrage), `<leader>pdB` pour un breakpoint conditionnel.
2. Déclencher la requête / la commande avec Xdebug actif.
3. Naviguer : `<leader>pdc` continuer, `pds` step over, `pdi` step into,
   `pdo` step out, `pdt` terminer, `pdr` REPL.
4. Interface : `<leader>du` compacte (scopes + breakpoints), `<leader>dU`
   complète.

---

## 17. Claude : IA et agents parallèles

Deux façons de travailler avec Claude.

### a) Lancement ponctuel (onglet terminal)

| Raccourci     | Action                                                      |
| ------------- | ----------------------------------------------------------- |
| `<leader>aa`  | Claude dans un nouvel onglet                                |
| `<leader>ap`  | **Expert auto** : détecte les stacks du projet et se lance depuis sa racine (lit le `CLAUDE.md`) |
| `<leader>ae…` | Expert forcé : `aep` PHP, `aej` JS, `aek` Kotlin, `aet` Terraform |
| `<leader>aq`  | Envoyer la sélection (visuel)                               |
| `<leader>ar`  | Revue de code du fichier courant                            |

### b) Un agent par worktree (sidekick.nvim)

L'idée : **travailler sur plusieurs branches en même temps, avec un Claude
dédié à chacune**, sans qu'ils se marchent dessus.

- Chaque **worktree** git s'ouvre dans **son propre onglet**, avec son
  répertoire courant.
- Les raccourcis visent **toujours le Claude du répertoire de l'onglet
  courant**.
- Les sessions tournent dans **tmux** : elles **survivent à la fermeture de
  Neovim**, `<leader>as` les reprend.
- Une **notification de bureau** arrive quand Claude a fini ou attend une
  réponse (hooks dans `~/.claude/settings.json`).

**Workflow type :**

1. `<leader>aW` → nom de branche → crée `<repo>.worktrees/<branche>`, l'ouvre
   dans un onglet et y lance Claude.
2. Donner la tâche à Claude, revenir à l'onglet principal (`gt` / `gT`) et
   continuer à travailler.
3. Notification → `<leader>aw` pour revenir sur ce worktree.
4. Une fois mergé : `<leader>ax` supprime le worktree (refusé s'il reste des
   modifications non commitées ; la branche est conservée).

| Raccourci    | Action                                             |
| ------------ | -------------------------------------------------- |
| `<leader>as` | Afficher/masquer le Claude du répertoire courant   |
| `<leader>aS` | Choisir parmi toutes les sessions                  |
| `<leader>ad` | Détacher une session (elle continue dans tmux)     |
| `<leader>at` | Envoyer la position / sélection courante           |
| `<leader>af` | Envoyer le fichier                                 |
| `<leader>ai` | Prompts prédéfinis (expliquer, corriger, tester…)  |
| `<leader>aw` | Changer de worktree                                |
| `<leader>aW` | Nouveau worktree + Claude                          |
| `<leader>ax` | Supprimer un worktree                              |

Dans la fenêtre de l'agent : `<c-.>` ou `q` pour masquer, `<c-z>` pour revenir
à l'éditeur sans masquer, `<c-p>` pour insérer un prompt.

---

## 18. Docker

### Voir l'état des conteneurs : lazydocker

`<leader>od` ouvre **lazydocker** en plein écran dans Neovim, lancé à la
**racine du projet** : il y trouve le `docker-compose.yml` et affiche
directement les services du projet (puis les autres conteneurs).

Panneaux à gauche (`h` / `l` ou `Tab` pour passer de l'un à l'autre) :
*Project*, *Containers* (ou *Services* en compose), *Images*, *Volumes*,
*Networks*. Le panneau de droite montre, pour l'élément sélectionné,
**Logs**, **Stats** (CPU / mémoire), **Env**, **Config**, **Top**
(`[` / `]` pour changer d'onglet).

| Touche    | Action (sur un conteneur / service)                     |
| --------- | ------------------------------------------------------- |
| `j` / `k` | Conteneur suivant / précédent                           |
| `E`       | **Ouvrir un shell** dans le conteneur                   |
| `r`       | Redémarrer                                              |
| `s`       | Stopper                                                 |
| `u`       | Démarrer (*up*) un service compose                      |
| `d`       | Supprimer (demande confirmation)                        |
| `a`       | Attacher au conteneur                                   |
| `m`       | Voir les logs en grand                                  |
| `b`       | Commandes groupées (tout stopper, tout supprimer…)      |
| `x`       | Menu de toutes les actions disponibles                  |
| `?`       | Aide                                                    |
| `q`       | Quitter (retour dans Neovim)                            |

> Pas d'interface sous la main ? Dans le terminal flottant (`<C-\>`) :
> `docker compose ps`, `docker compose logs -f <service>`,
> `docker compose exec <service> sh`.

### Dockerfile et docker-compose

L'extra LazyVim `lang.docker` apporte :

- **dockerls** : complétion et documentation des instructions d'un
  `Dockerfile` ;
- **docker-compose-language-service** : complétion et validation des
  `docker-compose.yml` / `compose.yaml` ;
- **hadolint** (nvim-lint) : bonnes pratiques Dockerfile (`apt-get` sans
  `--no-install-recommends`, tag `latest`, `RUN` à regrouper…) ;
- la coloration Treesitter `dockerfile`.

Tout s'installe via Mason au premier usage.

### Exécuter les outils PHP dans le conteneur

C'est un autre sujet : `.nvim/docker.lua` (§19) indique à symfony-lsp,
twiggy et PHP CS Fixer dans quel service lancer PHP.

---

## 19. Config par projet : le dossier `.nvim/`

Créer un dossier **`.nvim/`** à la racine d'un projet active plusieurs
comportements :

| Fichier               | Rôle                                                                   |
| --------------------- | ---------------------------------------------------------------------- |
| *(le dossier lui-même)* | Le projet est automatiquement « trusté » par symfony-lsp            |
| `.nvim/docker.lua`    | Projet dockerisé : `service` + `container_root`. symfony-lsp et twiggy exécutent alors `bin/console` **dans le conteneur** |
| `.nvim/dadbod.lua`    | Connexions BDD du projet                                               |
| `.nvim/kulala.lua`    | Environnement REST par défaut                                          |

Exemples :

```lua
-- .nvim/dadbod.lua
return {
  dbs = {
    { name = "local", url = "postgresql://user:pass@127.0.0.1:5432/mydb" },
  },
}
```

```lua
-- .nvim/kulala.lua
return { default_env = "staging" }
```

---

## 20. Entretien de la config

- **Emplacement** : `~/dotfiles/nvim/.config/nvim` (stow).
- **Plugins** : `:Lazy` (ou `<leader>l`) pour voir, mettre à jour (`U`),
  synchroniser (`S`). Les versions sont figées dans `lazy-lock.json` :
  committez-le après une mise à jour.
- **Outils** (LSP, formatters, linters) : `:Mason`. La plupart s'installent
  tout seuls au premier besoin.
- **Extras LazyVim** : `:LazyExtras` (activés : codeium, dap, ansible, docker,
  git, java, json, kotlin, markdown, php, sql, typescript, vue, yaml).
- **Thème** : Catppuccin, *mocha* ou *latte* selon `~/.config/theme-mode`
  (`dark` / `light`).
- **Organisation des fichiers** :

```text
lua/config/     options, keymaps, autocmds, keymaps par langage,
                agent.lua / worktree.lua (Claude), symfony-goto.lua, dbeaver.lua
lua/plugins/    un fichier par domaine (php, javascript, twig, xml, database, docker…)
lsp/            surcharges de serveurs (symfony_lsp, twiggy_language_server)
KEYMAPS.md      LA référence des raccourcis
```

> 📌 **Règle** : tout nouveau raccourci doit être ajouté à `KEYMAPS.md`, après
> avoir vérifié qu'il n'entre pas en conflit avec un existant.

---

## 21. Dépannage

| Symptôme                                   | À vérifier                                                     |
| ------------------------------------------ | -------------------------------------------------------------- |
| Un LSP ne démarre pas                      | `:LspInfo` (ou `:checkhealth vim.lsp`), puis `:Mason`          |
| Rien ne se formate à la sauvegarde         | `:ConformInfo` ; `<leader>uf` n'a-t-il pas coupé l'autoformat ? Prettier/Twig-CS-Fixer : le projet a-t-il sa config ? |
| Pas de diagnostics                         | `:lua print(vim.inspect(require('lint').linters_by_ft))`, binaire dans le `PATH` (phpstan, ktlint…) |
| Navigation Symfony vide en YAML            | `<leader>Si` (index trusté ? runtime OK ?), puis `<leader>SR`  |
| `gd` ne trouve pas une classe en XML       | Le namespace est-il dans l'`autoload` PSR-4 du `composer.json` ? |
| Twig : fonctions de l'app inconnues        | Projet dockerisé → `.nvim/docker.lua` présent et conteneur lancé ? |
| Connexion DBeaver absente                  | Ouvrir DBUI depuis le bon répertoire ; `openssl` installé      |
| `<leader>od` : conteneurs du projet absents | Lazydocker part de la racine du projet : y a-t-il un `docker-compose.yml` / `compose.yaml` ? Le démon Docker tourne-t-il ? |
| Les raccourcis Claude visent le mauvais agent | Vérifier le répertoire de l'onglet : `:pwd`                 |
| Santé générale                             | `:checkhealth`                                                 |

---

# Annexe — Neovim en général

> Tout ce qui suit est du Vim/Neovim **standard** (plus flash et mini.ai,
> livrés par LazyVim). Les quelques touches que ma config redéfinit sont
> listées en [A.18](#a18-ce-que-ma-config-change-par-rapport-à-vim).
> Notation : `<C-x>` = Ctrl+x, `<A-x>` = Alt+x, `<S-x>` = Maj+x.

---

## A.1 Les modes

| Mode             | Indicateur  | Entrer                                  | Sortir            | Sert à                                   |
| ---------------- | ----------- | --------------------------------------- | ----------------- | ---------------------------------------- |
| **Normal**       | `NORMAL`    | `Échap` (ou `<C-[>`) depuis tout mode   | —                 | Se déplacer, lancer des commandes        |
| **Insertion**    | `INSERT`    | `i a I A o O s S c…`                    | `Échap`           | Taper du texte                           |
| **Visuel**       | `VISUAL`    | `v`                                     | `Échap` / `v`     | Sélection caractère par caractère        |
| **Visuel ligne** | `V-LINE`    | `V`                                     | `Échap` / `V`     | Sélection de lignes entières             |
| **Visuel bloc**  | `V-BLOCK`   | `<C-v>`                                 | `Échap`           | Sélection rectangulaire (colonnes)       |
| **Remplacement** | `REPLACE`   | `R`                                     | `Échap`           | Écraser le texte en tapant               |
| **Commande**     | `COMMAND`   | `:` `/` `?`                             | `Échap` / `Entrée`| Commandes Ex, recherche                  |
| **Terminal**     | `TERMINAL`  | `i` dans un buffer terminal             | `<C-\><C-n>`      | Taper dans le shell                      |
| **Opérateur en attente** | —   | après `d`, `c`, `y`…                    | mouvement / `Échap` | Attend *sur quoi* agir               |

### Entrer en insertion : où se place le curseur ?

| Touche | Position                                     |
| ------ | -------------------------------------------- |
| `i`    | Avant le curseur                             |
| `a`    | Après le curseur                             |
| `I`    | Début de ligne (premier caractère non blanc) |
| `A`    | Fin de ligne                                 |
| `o`    | Nouvelle ligne en dessous                    |
| `O`    | Nouvelle ligne au-dessus                     |
| `s`    | Supprime le caractère et insère *(⚠️ remplacé par flash, voir A.3)* |
| `S` / `cc` | Vide la ligne et insère (garde l'indentation) |
| `C`    | Supprime jusqu'à la fin de ligne et insère   |
| `gi`   | Reprend l'insertion là où on l'avait quittée |
| `r{c}` | Remplace un seul caractère, reste en normal  |

> 💡 `<C-o>` en mode insertion exécute **une** commande normale puis revient
> en insertion (ex. `<C-o>zz` pour recentrer sans sortir).

---

## A.2 La grammaire : opérateur + mouvement

Vim est un **langage**. Une commande se lit :

```text
[compteur] opérateur [compteur] mouvement-ou-text-object
```

| Commande | Se lit                                    |
| -------- | ----------------------------------------- |
| `dw`     | **d**elete **w**ord (jusqu'au mot suivant) |
| `d3w`    | supprimer 3 mots                          |
| `ciw`    | **c**hange **i**nner **w**ord             |
| `ci"`    | changer l'intérieur des guillemets        |
| `yap`    | **y**ank **a** **p**aragraph              |
| `gUiw`   | mettre le mot en majuscules               |
| `>ip`    | indenter le paragraphe                    |
| `dt,`    | supprimer **t**ill (jusqu'avant) la virgule |
| `=G`     | réindenter jusqu'à la fin du fichier      |

**Opérateur doublé = sur la ligne entière** : `dd`, `cc`, `yy`, `>>`, `==`,
`gUU`, `gcc`.

**`.` répète la dernière modification.** C'est la touche la plus rentable de
Vim : `ciw` + nouveau mot + `Échap`, puis `n.` `n.` `n.` pour l'appliquer
aux occurrences suivantes, une par une.

---

## A.3 Mouvements

### Caractères et lignes

| Touche          | Mouvement                                         |
| --------------- | ------------------------------------------------- |
| `h j k l`       | ← ↓ ↑ →                                            |
| `0`             | Début de ligne (colonne 0)                        |
| `^`             | Premier caractère non blanc                       |
| `$`             | Fin de ligne                                      |
| `g_`            | Dernier caractère non blanc                       |
| `gj` / `gk`     | Ligne *affichée* suivante (avec retour à la ligne) |
| `\|`            | Colonne N (`20\|`)                                |

### Mots

| Touche        | Mouvement                                                  |
| ------------- | ---------------------------------------------------------- |
| `w` / `b`     | Début du mot suivant / précédent                           |
| `e` / `ge`    | Fin du mot suivant / précédent                             |
| `W B E gE`    | Pareil pour les **MOTS** (séparés seulement par des espaces : `foo->bar()` = 1 MOT) |

### Dans la ligne : f / t

| Touche     | Mouvement                                         |
| ---------- | ------------------------------------------------- |
| `f{c}`     | **Sur** le prochain caractère `c`                 |
| `t{c}`     | Juste **avant** le prochain `c`                   |
| `F{c}` / `T{c}` | Pareil, vers la gauche                       |
| `;` / `,`  | Répéter le dernier f/t, dans le même sens / l'autre |

> Avec flash, `f t F T` surlignent les cibles et `f`/`t` répétés passent à la
> suivante.

### Blocs de texte et fichier

| Touche          | Mouvement                                         |
| --------------- | ------------------------------------------------- |
| `}` / `{`       | Paragraphe suivant / précédent (ligne vide)       |
| `)` / `(`       | Phrase suivante / précédente                      |
| `%`             | Parenthèse / accolade / crochet correspondant     |
| `gg` / `G`      | Début / fin du fichier                            |
| `42G` ou `:42`  | Ligne 42                                          |
| `50%`           | À la moitié du fichier                            |
| `]]` / `[[`     | Section / fonction suivante (selon le langage)    |
| `]m` / `[m`     | Début de méthode suivante / précédente            |

### Écran

| Touche          | Mouvement                                            |
| --------------- | ---------------------------------------------------- |
| `<C-d>` / `<C-u>` | Demi-page vers le bas / le haut                    |
| `<C-f>` / `<C-b>` | Page entière                                       |
| `<C-e>` / `<C-y>` | Défiler d'une ligne sans bouger le curseur         |
| `zz` / `zt` / `zb` | Mettre la ligne courante au centre / en haut / en bas |
| `M`             | Milieu de l'écran *(`H`/`L` sont pris, voir A.18)*   |

### Flash : sauter n'importe où

| Touche | Action                                                                     |
| ------ | -------------------------------------------------------------------------- |
| `s`    | Taper 1-2 caractères → des **étiquettes** apparaissent → taper l'étiquette |
| `S`    | Sélectionner un nœud Treesitter (fonction, bloc, argument…), `;`/`,` pour élargir/réduire |
| `r`    | (après un opérateur) **remote** : `yr` + cible + text object, copie à distance sans bouger |
| `R`    | (après un opérateur ou en visuel) sélection Treesitter à partir d'une recherche |

> Exemple du mode remote : `yr` → taper 2 lettres d'un mot visible ailleurs →
> son étiquette → `iw`. Le mot est copié et **le curseur revient où il
> était**. Marche aussi avec `d` et `c`.

---

## A.4 Opérateurs

| Opérateur | Effet                                             |
| --------- | ------------------------------------------------- |
| `d`       | Supprimer (coupe dans le registre)                |
| `c`       | Changer (supprime et passe en insertion)          |
| `y`       | Copier (*yank*)                                   |
| `>` / `<` | Indenter / désindenter                            |
| `=`       | Réindenter automatiquement                        |
| `gu` / `gU` / `g~` | Minuscules / majuscules / inverser la casse |
| `gq`      | Reformater (couper les lignes longues)            |
| `gw`      | Comme `gq` mais garde la position du curseur      |
| `gc`      | Commenter / décommenter                           |
| `!`       | Filtrer par une commande shell (`!ipsort`)        |
| `zf`      | Créer un pli                                      |

Raccourcis à une touche :

| Touche | Équivaut à | Touche | Équivaut à |
| ------ | ---------- | ------ | ---------- |
| `x`    | `dl`       | `X`    | `dh`       |
| `D`    | `d$`       | `C`    | `c$`       |
| `Y`    | `y$`       | `S`    | `cc`       |

---

## A.5 Text objects

Utilisables **après un opérateur** ou **en visuel**. `i` = *inner*
(l'intérieur), `a` = *around* (avec les délimiteurs / l'espace autour).

| Objet          | `i…`                              | `a…`                               |
| -------------- | --------------------------------- | ---------------------------------- |
| `w` / `W`      | mot / MOT                         | + l'espace qui suit                |
| `s`            | phrase                            | + espace                           |
| `p`            | paragraphe                        | + ligne vide                       |
| `"` `'` `` ` `` | contenu de la chaîne             | + les guillemets                   |
| `(` `)` `b`    | contenu des parenthèses           | + les parenthèses                  |
| `{` `}` `B`    | contenu des accolades             | + les accolades                    |
| `[` `]`        | contenu des crochets              | + les crochets                     |
| `<` `>`        | contenu des chevrons              | + les chevrons                     |
| `t`            | contenu d'une balise HTML/XML     | + les balises                      |

**Ajoutés par mini.ai (LazyVim)** :

| Objet | Cible                                              |
| ----- | -------------------------------------------------- |
| `f`   | Fonction (corps / fonction entière)                |
| `c`   | Classe                                             |
| `o`   | Bloc : `if`, boucle…                               |
| `a`   | Argument d'une fonction (`daa` supprime un argument et sa virgule) |
| `u` / `U` | Appel de fonction                              |
| `q`   | N'importe quelles guillemets                       |
| `d`   | Nombre                                             |
| `e`   | Partie de mot en camelCase / snake_case            |
| `g`   | Tout le buffer (`yag` copie tout le fichier)       |

> mini.ai cherche **aussi devant le curseur** : `ci"` marche même si le
> curseur est avant la chaîne sur la ligne. Ajouter `n` / `l` vise l'objet
> suivant / précédent : `cin(` = changer le contenu des **prochaines**
> parenthèses.

---

## A.6 Mode insertion

| Touche              | Action                                                      |
| ------------------- | ----------------------------------------------------------- |
| `<C-w>`             | Supprimer le mot avant le curseur                           |
| `<C-u>`             | Supprimer jusqu'au début de la ligne                        |
| `<C-h>`             | Retour arrière                                              |
| `<C-t>` / `<C-d>`   | Indenter / désindenter la ligne                             |
| `<C-r>{reg}`        | Coller le registre (`<C-r>"` dernier yank, `<C-r>+` presse-papier) |
| `<C-r>=`            | Insérer le résultat d'un calcul (`<C-r>=12*4<CR>` → `48`)   |
| `<C-o>{cmd}`        | Une commande en mode normal, puis retour en insertion       |
| `<C-v>{c}`          | Insérer littéralement (`<C-v><Tab>` = vraie tabulation)      |
| `<C-v>u00e9`        | Insérer un caractère Unicode (`é`)                          |
| `<C-k>{a}{b}`       | Digraphe (`<C-k>e'` → `é`, `<C-k>->` → `→`) — `:digraphs`   |
| `<C-a>`             | Réinsérer le dernier texte tapé                             |

---

## A.7 Mode visuel

| Touche        | Action                                                     |
| ------------- | ---------------------------------------------------------- |
| `o`           | Aller à l'autre bout de la sélection                       |
| `gv`          | Resélectionner la dernière sélection                       |
| `iw`, `ip`, `i(`… | Étendre la sélection à un text object                  |
| `J`           | Joindre les lignes                                         |
| `u` / `U` / `~` | Minuscules / majuscules / inverser                       |
| `>` / `<`     | Indenter (la sélection est gardée chez LazyVim, on peut répéter) |
| `:`           | Commande sur les lignes sélectionnées (`:'<,'>`)           |
| `g<C-a>`      | **Numéroter** : transforme `0 0 0` en `1 2 3`               |
| `<C-a>` / `<C-x>` | Incrémenter / décrémenter les nombres sélectionnés     |

### Visuel bloc (`<C-v>`) — édition en colonne

| Séquence                 | Résultat                                           |
| ------------------------ | -------------------------------------------------- |
| `<C-v>` `3j` `I` `// ` `Échap` | Ajoute `// ` au début de 4 lignes            |
| `<C-v>` `3j` `$` `A` `;` `Échap` | Ajoute `;` à la fin de 4 lignes (même de longueurs différentes) |
| `<C-v>` sélection `c` texte `Échap` | Remplace le bloc sur toutes les lignes   |
| `<C-v>` sélection `r-`   | Remplit le bloc de `-`                             |

> Le texte n'apparaît sur toutes les lignes **qu'après `Échap`**.

---

## A.8 Registres

Chaque copie / suppression va dans un **registre**. On en choisit un avec
`"` + nom **avant** la commande : `"ayy` copie la ligne dans `a`, `"ap` la colle.

| Registre    | Contenu                                                         |
| ----------- | --------------------------------------------------------------- |
| `""`        | Registre par défaut (dernier yank **ou** delete)                |
| `"0`        | Dernier **yank** — ne bouge pas quand on supprime               |
| `"1`…`"9`   | Les 9 dernières suppressions de lignes (historique)             |
| `"-`        | Dernière petite suppression (dans une ligne)                    |
| `"a`…`"z`   | Registres nommés, à vous                                        |
| `"A`…`"Z`   | **Ajoute** au registre a…z au lieu de l'écraser                 |
| `"+`        | Presse-papier système (`<C-c>`/`<C-v>` des autres applis)       |
| `"*`        | Sélection primaire X11 (clic du milieu)                         |
| `"_`        | Trou noir : supprimer sans rien écraser (`"_dd`)                |
| `".`        | Dernier texte inséré                                            |
| `":`        | Dernière commande Ex                                            |
| `"/`        | Dernière recherche                                              |
| `"%`        | Nom du fichier courant                                          |
| `"=`        | Registre expression (calcul)                                    |

- **`:reg`** (ou `<leader>s"` dans LazyVim) : voir le contenu des registres.
- Le presse-papier système est **synchronisé** par LazyVim
  (`clipboard=unnamedplus`) : `y` / `p` passent par `"+` automatiquement.
- **Piège classique** : on copie un mot, on supprime une ligne, `p` colle la
  ligne supprimée. Solution : `"0p` colle le dernier **yank**.

---

## A.9 Macros

| Touche      | Action                                                  |
| ----------- | ------------------------------------------------------- |
| `qa`        | Démarrer l'enregistrement dans le registre `a`          |
| `q`         | Arrêter l'enregistrement                                |
| `@a`        | Rejouer la macro `a`                                    |
| `@@`        | Rejouer la dernière macro jouée                         |
| `20@a`      | La rejouer 20 fois (s'arrête à la première erreur)      |
| `qA`        | **Ajouter** des actions à la fin de la macro `a`        |
| `Q`         | Rejouer la dernière macro enregistrée (Neovim)          |
| `:'<,'>norm @a` | Appliquer la macro à chaque ligne sélectionnée      |

**Écrire une bonne macro** :

1. Commencer par se positionner de façon **absolue** (`0`, `^`, `f,`…), pas
   avec `l` répété.
2. Finir en se plaçant **sur la ligne suivante** (`j0`) pour pouvoir enchaîner.
3. Utiliser des mouvements de recherche (`/`, `f`) plutôt que des comptes fixes.

**Corriger une macro** : `"ap` la colle comme texte, on l'édite, puis
`0"ay$` la recopie dans `a`.

---

## A.10 Marques, sauts, historique

### Marques

| Touche       | Action                                                  |
| ------------ | ------------------------------------------------------- |
| `ma`         | Poser la marque `a` (locale au fichier)                 |
| `mA`         | Marque **globale** `A` (saute aussi d'un fichier à l'autre) |
| `` `a ``     | Aller exactement à la marque                            |
| `'a`         | Aller au début de la ligne de la marque                 |
| `` `. ``     | Dernière modification                                   |
| `` `^ ``     | Dernière sortie du mode insertion                       |
| ` `` `       | Position avant le dernier saut                          |
| `` `[ `` / `` `] `` | Début / fin du dernier texte copié ou modifié    |
| `` `< `` / `` `> `` | Début / fin de la dernière sélection visuelle    |
| `:marks`     | Liste (ou `<leader>sm`)                                 |
| `:delm a`    | Supprimer une marque (`:delm!` toutes les minuscules)   |

### Liste des sauts et des changements

| Touche          | Action                                                 |
| --------------- | ------------------------------------------------------ |
| `<C-o>`         | Revenir à la position précédente (même dans un autre fichier) |
| `<C-i>` / `Tab` | Avancer                                                |
| `g;` / `g,`     | Modification précédente / suivante                     |
| `gi`            | Retourner insérer au dernier point d'insertion         |
| `<C-^>`         | Basculer avec le fichier précédent                     |

> Un « saut » = `G`, `/`, `n`, `%`, `gd`, `*`… pas `j`/`k`. Donc après un
> `gd`, `<C-o>` ramène toujours là d'où l'on vient.

### Annuler / refaire

| Touche / commande | Action                                        |
| ----------------- | --------------------------------------------- |
| `u` / `<C-r>`     | Annuler / refaire                             |
| `U`               | Annuler toutes les modifs de la dernière ligne |
| `:earlier 10m`    | Revenir à l'état d'il y a 10 minutes          |
| `:later 5m`       | Avancer de 5 minutes                          |
| `:earlier 1f`     | Revenir à la dernière sauvegarde              |

L'historique d'annulation est **persistant** : il survit à la fermeture du
fichier et de Neovim.

---

## A.11 Rechercher et remplacer

### Rechercher

| Touche         | Action                                                    |
| -------------- | --------------------------------------------------------- |
| `/motif`       | Chercher vers le bas (`?motif` vers le haut)              |
| `n` / `N`      | Occurrence suivante / précédente                          |
| `*` / `#`      | Mot exact sous le curseur, vers le bas / le haut          |
| `g*` / `g#`    | Pareil, mais en sous-chaîne                               |
| `Échap`        | Effacer le surlignage (ou `:noh`)                         |
| `/motif/e`     | Placer le curseur à la **fin** de l'occurrence            |
| `gn`           | Sélectionner l'occurrence suivante : `cgn` + texte, puis `.` `.` `.` |

La recherche est **insensible à la casse, sauf s'il y a une majuscule**
(`ignorecase` + `smartcase`). Forcer : `\c` (insensible) ou `\C` (sensible).

### Expressions régulières utiles

| Motif        | Signification                                      |
| ------------ | -------------------------------------------------- |
| `\v`         | Mode *very magic* : regex « normales » (`\v(foo\|bar)+`) |
| `\<mot\>`    | Mot entier                                         |
| `.*` `\s` `\d` `\w` | Comme partout                               |
| `\zs` / `\ze` | Début / fin de la partie réellement matchée (`foo\zsbar` ne matche que `bar`) |
| `\n`         | Fin de ligne (dans le motif)                       |
| `\r`         | Saut de ligne (dans le **remplacement**)           |

### Substituer

```vim
:s/ancien/nouveau/        " 1re occurrence de la ligne
:s/ancien/nouveau/g       " toute la ligne
:%s/ancien/nouveau/g      " tout le fichier
:%s/ancien/nouveau/gc     " tout le fichier, en demandant confirmation
:'<,'>s/a/b/g             " dans la sélection
:%s//nouveau/g            " motif vide = la dernière recherche (/ ou *)
:%s/\v(\w+) (\w+)/\2 \1/  " groupes : inverse deux mots
:%s/foo/\U&/g             " & = le match ; \U met en majuscules
:%s/\d\+/\=submatch(0)*2/g  " expression : double tous les nombres
```

Flags : `g` toutes les occurrences, `c` confirmer, `i` / `I` casse,
`n` compter sans remplacer (`:%s/foo//gn`).

> 💡 Taper `:%s/` affiche un **aperçu en direct** des remplacements.
> Pour du multi-fichiers avec aperçu, `<leader>sr` (grug-far).

### `:g` — la commande globale

Exécute une commande **sur chaque ligne qui matche** :

```vim
:g/TODO/d              " supprimer toutes les lignes contenant TODO
:v/\S/d                " (:v = inverse) supprimer les lignes vides
:g/^$/,/./-j           " réduire les lignes vides multiples à une seule
:g/dump(/normal gcc    " commenter toutes les lignes avec dump(
:g/pattern/m0          " déplacer les lignes trouvées en haut (inverse leur ordre)
:g/^/m0                " inverser tout le fichier
:g/use /t$             " copier toutes les lignes `use` à la fin
```

---

## A.12 Ligne de commande (Ex)

### Fichiers

| Commande        | Action                                               |
| --------------- | ---------------------------------------------------- |
| `:w` / `:wa`    | Sauvegarder / tout sauvegarder                       |
| `:q` / `:qa`    | Quitter / tout quitter (`!` pour forcer)             |
| `:x` ou `ZZ`    | Sauvegarder si modifié et quitter                    |
| `ZQ`            | Quitter sans sauvegarder                             |
| `:e fichier`    | Ouvrir                                               |
| `:e!`           | Recharger le fichier en jetant les modifications     |
| `:w nouveau`    | Écrire une copie sous un autre nom                   |
| `:sav nouveau`  | « Enregistrer sous » (on continue sur le nouveau)    |
| `:r fichier`    | Insérer le contenu d'un fichier sous le curseur      |
| `:r !cmd`       | Insérer la sortie d'une commande (`:r !date`)        |
| `:!cmd`         | Lancer une commande shell (`:!php -l %`)             |
| `:w !sudo tee %`| Sauvegarder un fichier root ouvert sans sudo         |

`%` = fichier courant, `%:h` son dossier, `%:t` son nom, `%:r` sans extension.

### Plages (ranges)

| Plage        | Lignes                                    |
| ------------ | ----------------------------------------- |
| `.`          | Ligne courante                            |
| `$`          | Dernière ligne                            |
| `%`          | Tout le fichier (= `1,$`)                 |
| `10,20`      | Lignes 10 à 20                            |
| `.,+5`       | La ligne courante et les 5 suivantes      |
| `'<,'>`      | La sélection visuelle                     |
| `'a,'b`      | Entre deux marques                        |
| `/début/,/fin/` | D'une recherche à une autre            |

### Commandes de lignes

| Commande          | Action                                              |
| ----------------- | --------------------------------------------------- |
| `:10,20d`         | Supprimer                                           |
| `:10,20t.`        | Copier les lignes 10-20 sous la ligne courante      |
| `:10,20m$`        | Les déplacer à la fin                               |
| `:t.`             | Dupliquer la ligne courante                         |
| `:'<,'>norm A;`   | Ajouter `;` à chaque ligne sélectionnée             |
| `:'<,'>norm .`    | Répéter la dernière modification sur chaque ligne   |
| `:sort` / `:sort u` / `:sort n` | Trier / trier sans doublons / trier numériquement |
| `:'<,'>!sort -u`  | Passer par une commande shell                       |
| `:retab`          | Convertir les tabulations selon `expandtab`         |

### Dans la ligne de commande

| Touche          | Action                                                 |
| --------------- | ------------------------------------------------------ |
| `<C-r><C-w>`    | Insérer le mot sous le curseur                         |
| `<C-r>"`        | Insérer le dernier yank                                |
| `<C-r>/`        | Insérer la dernière recherche                          |
| `↑` / `↓`       | Historique filtré par ce qui est déjà tapé             |
| `<C-f>`         | Ouvrir l'historique dans une fenêtre éditable          |
| `@:`            | Répéter la dernière commande Ex (`@@` ensuite)         |
| `q:`            | Fenêtre d'historique des commandes                     |

---

## A.13 Petites astuces d'édition

| Touche          | Action                                                  |
| --------------- | ------------------------------------------------------- |
| `J` / `gJ`      | Joindre la ligne suivante (avec / sans espace)          |
| `xp`            | Inverser deux caractères                                |
| `ddp`           | Inverser deux lignes (ou `<A-j>`)                       |
| `~`             | Inverser la casse du caractère                          |
| `<C-x>`         | Décrémenter le nombre sous le curseur                   |
| `gf`            | Ouvrir le fichier dont le chemin est sous le curseur    |
| `gx`            | Ouvrir l'URL sous le curseur dans le navigateur         |
| `ga`            | Code du caractère sous le curseur                       |
| `g<C-g>`        | Compter mots, caractères, lignes                        |
| `=ip` / `gg=G`  | Réindenter le paragraphe / tout le fichier              |
| `gqip`          | Reformater un paragraphe à la largeur `textwidth`       |
| `ciw<C-r>0`     | Remplacer un mot par le dernier yank (sans écraser `0`) |
| `yiw` puis `viwp` | Coller sur un mot sans perdre ce qu'on a copié (ma config : `p` visuel ne yank pas) |
| `:set list`     | Afficher les caractères invisibles                      |
| `:set ff=unix`  | Convertir les fins de ligne CRLF → LF                   |

---

## A.14 Fenêtres, onglets, buffers (natif)

Toutes les commandes de fenêtre commencent par **`<C-w>`** :

| Touche              | Action                                            |
| ------------------- | ------------------------------------------------- |
| `<C-w>s` / `<C-w>v` | Split horizontal / vertical                       |
| `<C-w>c` / `<C-w>q` | Fermer la fenêtre                                 |
| `<C-w>o`            | Garder **seulement** cette fenêtre                |
| `<C-w>w`            | Fenêtre suivante                                  |
| `<C-w>x`            | Échanger avec la fenêtre voisine                  |
| `<C-w>H J K L`      | Déplacer la fenêtre tout à gauche / bas / haut / droite |
| `<C-w>T`            | Envoyer la fenêtre dans un nouvel onglet          |
| `<C-w>=`            | Égaliser les tailles                              |
| `<C-w>_` / `<C-w>\|` | Maximiser en hauteur / largeur                   |
| `<C-w>+` / `<C-w>-` | Hauteur ±1 (`10<C-w>+`)                           |
| `<C-w>>` / `<C-w><` | Largeur ±1                                        |
| `<C-Haut/Bas/Gauche/Droite>` | Redimensionner (LazyVim)                 |

| Onglets           | Action                                    |
| ----------------- | ----------------------------------------- |
| `:tabnew`         | Nouvel onglet (`<leader><tab><tab>`)      |
| `gt` / `gT`       | Onglet suivant / précédent                |
| `3gt`             | Aller à l'onglet 3                        |
| `:tabc` / `:tabo` | Fermer l'onglet / fermer tous les autres  |
| `:tcd dossier`    | Répertoire courant propre à l'onglet      |

| Buffers           | Action                                    |
| ----------------- | ----------------------------------------- |
| `:ls`             | Lister                                    |
| `:b nom`          | Aller à un buffer (nom partiel, `Tab` complète) |
| `:bn` / `:bp`     | Suivant / précédent                       |
| `:bd`             | Fermer                                    |
| `:bufdo cmd`      | Commande sur tous les buffers (`:bufdo %s/a/b/ge \| update`) |

> Un **buffer** = un fichier en mémoire. Une **fenêtre** = une vue sur un
> buffer. Un **onglet** = une disposition de fenêtres. Fermer une fenêtre ne
> ferme pas le buffer.

---

## A.15 Plis (folds)

Les plis suivent la structure du code (Treesitter).

| Touche        | Action                                         |
| ------------- | ---------------------------------------------- |
| `za`          | Ouvrir / fermer le pli sous le curseur         |
| `zo` / `zc`   | Ouvrir / fermer                                |
| `zO` / `zC`   | Ouvrir / fermer récursivement                  |
| `zR` / `zM`   | Tout ouvrir / tout fermer                      |
| `zr` / `zm`   | Ouvrir / fermer un niveau de plus partout      |
| `zj` / `zk`   | Pli suivant / précédent                        |
| `zv`          | Ouvrir juste ce qu'il faut pour voir le curseur |

---

## A.16 Quickfix et location list

La **quickfix** est une liste de positions (résultats de grep, erreurs,
diagnostics…). La **location list** est la même chose, mais propre à une
fenêtre.

| Commande / touche     | Action                                          |
| --------------------- | ----------------------------------------------- |
| `:copen` / `:cclose`  | Ouvrir / fermer (`<leader>xq` dans LazyVim)     |
| `]q` / `[q`           | Entrée suivante / précédente                    |
| `:cfirst` / `:clast`  | Première / dernière                             |
| `:colder` / `:cnewer` | Liste précédente / suivante (historique de 10 listes) |
| `:cdo cmd`            | Commande sur **chaque entrée**                  |
| `:cfdo cmd`           | Commande sur **chaque fichier** de la liste     |
| `:grep motif`         | Remplir la quickfix avec un grep (ripgrep)      |

Depuis un picker (`<leader>/`, `<leader><space>`…), **`<C-q>`** envoie les
résultats dans la quickfix.

**Remplacer dans tout le projet, à la main** :

```vim
:grep "OldService"                    " ou <leader>/ puis <C-q>
:cdo s/OldService/NewService/g        " remplace dans chaque résultat
:cfdo update                          " sauvegarde les fichiers touchés
```

---

## A.17 Se servir de l'aide

| Commande                | Ce qu'on trouve                                   |
| ----------------------- | ------------------------------------------------- |
| `:h sujet`              | Aide (ou `<leader>sh` pour chercher)              |
| `:h ciw` / `:h i_CTRL-W` / `:h v_o` / `:h :s` | Touche normale / en insertion / en visuel / commande Ex |
| `:h text-objects`       | Tous les text objects                             |
| `:h motion.txt`         | Tous les mouvements                               |
| `:h registers`          | Les registres                                     |
| `:h pattern`            | Les expressions régulières                        |
| `:h quickref`           | Aide-mémoire officiel                             |
| `<C-]>` / `<C-o>`       | Suivre un lien de l'aide / revenir                |
| `:helpgrep mot`         | Chercher dans toute l'aide (résultats en quickfix) |
| `:Tutor`                | Le tutoriel interactif (désactivé ici, voir `lazy.lua`) |
| `:verbose map <touche>` | Qui a défini ce raccourci, et dans quel fichier   |
| `:verbose set option?`  | Qui a modifié cette option                        |
| `:messages`             | Messages passés (ou `<leader>snh` : historique Noice) |
| `:checkhealth`          | Diagnostic de l'installation                      |

---

## A.18 Ce que ma config change par rapport à Vim

Si un tuto Vim ne fait pas ce qu'il annonce, c'est peut-être une de ces
touches :

| Touche          | Vim standard                     | Ici                                   | Alternative pour le comportement standard |
| --------------- | -------------------------------- | ------------------------------------- | ------------------------------------------ |
| `<C-a>`         | Incrémenter le nombre            | Tout sélectionner                     | `<C-a>` marche toujours **en visuel** : `v` sur le nombre puis `<C-a>` |
| `<Entrée>`      | Ligne suivante                   | Insère une ligne vide en dessous      | `+` ou `j^`                                 |
| `<S-h>` / `<S-l>` | Haut / bas de l'écran          | Buffer précédent / suivant            | `<C-u>` / `<C-d>`, ou `zt`/`zb`             |
| `s`             | Supprimer le car. et insérer     | Saut flash                            | `cl`                                        |
| `S`             | Changer la ligne                 | Sélection Treesitter (flash)          | `cc`                                        |
| `p` en visuel   | Colle et **copie** le remplacé   | Colle **sans** toucher au registre    | `"ayiw` avant si l'on veut garder les deux  |
| `<C-s>`         | (rien)                           | Sauvegarder                           | —                                           |
| `<C-h/j/k/l>`   | Divers                           | Changer de fenêtre                    | `<C-w>h…`                                   |
| `<A-j>` / `<A-k>` | (rien)                         | Déplacer la ligne                     | —                                           |
| `Échap` (normal) | (rien)                          | Efface le surlignage de recherche     | —                                           |
| `Échap` (terminal flottant) | (rien)               | **Ferme** la fenêtre du terminal      | `<C-Space>` ou `<C-\><C-n>` pour passer en mode normal |

---

## A.19 Recettes

| Je veux…                                         | Je tape                                        |
| ------------------------------------------------ | ---------------------------------------------- |
| Changer le contenu d'une chaîne                  | `ci"`                                          |
| Changer les arguments d'un appel                 | `ci(` (marche même si le curseur est avant les parenthèses) |
| Supprimer un argument et sa virgule              | `daa`                                          |
| Copier une fonction entière                      | `yaf`                                          |
| Remplacer un mot, puis ses occurrences une à une | `*` puis `cgn` + texte + `Échap`, puis `.` `.` |
| Renommer partout (vraiment)                      | `<leader>cr` (LSP)                             |
| Commenter 5 lignes                               | `gc4j`                                         |
| Commenter un bloc                                | `gcip`                                         |
| Dupliquer une ligne                              | `yyp` ou `:t.`                                 |
| Dupliquer un paragraphe                          | `yapP`                                         |
| Ajouter `,` à la fin de 10 lignes                | `<C-v>9j$A,` `Échap`                           |
| Numéroter une liste                              | taper `0.` sur chaque ligne, `<C-v>` sélection, `g<C-a>` |
| Trier les `use` PHP                              | `vip` puis `:sort`                             |
| Supprimer les lignes vides                       | `:g/^\s*$/d`                                   |
| Supprimer les espaces en fin de ligne            | `:%s/\s\+$//e`                                 |
| Garder seulement les lignes contenant `ERROR`    | `:v/ERROR/d`                                   |
| Entourer un mot de guillemets                    | `ciw"<C-r>"<Échap>` (mini.pairs ferme le guillemet, `<C-r>"` recolle le mot) |
| Mettre une constante en majuscules               | `gUiw`                                         |
| Revenir après un `gd`                            | `<C-o>`                                        |
| Revenir à ma dernière modification               | `` `. `` ou `g;`                               |
| Coller depuis le navigateur en mode insertion    | `<C-r>+`                                       |
| Copier tout le fichier                           | `:%y` ou `yag`                                 |
| Voir le fichier tel qu'il était il y a 10 min    | `:earlier 10m` (puis `:later 10m`)             |
| Répéter une modif sur des lignes choisies        | sélection visuelle puis `:norm .`              |
| Trouver qui a défini une touche                  | `:verbose nmap <leader>M`                      |
