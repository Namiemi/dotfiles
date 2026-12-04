# Neovim Keyboard Shortcuts

My LazyVim setup. **`Space`** is the leader key: `Space f f` means press Space, then `f`, then `f`.

> Forgot something? Press `Space` and wait: a menu shows every key that can follow.
> `Space s k` searches all shortcuts by name.

---

## Everyday essentials

| Key | Does |
|---|---|
| `Space Space` | Find a file |
| `Space /` | Search text in all files |
| `Space e` | File explorer (opens on the right) |
| `Ctrl s` | Save |
| `Space b d` | Close current file |
| `Space q q` | Quit Neovim |
| `u` / `Ctrl r` | Undo / redo |
| `Esc` | Back to normal mode, clear search highlight |

---

## Moving around

### Between open files

| Key | Does |
|---|---|
| `Tab` / `Shift Tab` | Next / previous open file |
| `Shift L` / `Shift H` | Next / previous open file (same as above) |
| `Space ,` | List of open files |
| `` Space ` `` | Jump back to the last file you were in |
| `Space f r` | Recently opened files |

### Between windows (splits)

| Key | Does |
|---|---|
| `Ctrl h` / `Ctrl l` | Window to the left / right |
| `Ctrl j` / `Ctrl k` | Window below / above *(in a file these move the line instead, see Editing)* |
| `Alt h` `Alt j` `Alt k` `Alt l` | Window left / below / above / right (always) |
| `Space -` | Split below |
| `Space \|` | Split to the right |
| `Space w d` | Close window |
| `Space w m` | Zoom current window (toggle) |
| `Ctrl ↑` `Ctrl ↓` `Ctrl ←` `Ctrl →` | Resize window |

### Inside a file

| Key | Does |
|---|---|
| `Ctrl d` / `Ctrl u` | Half page down / up (keeps cursor centered) |
| `gg` / `G` | Top / bottom of file |
| `s` | **Flash**: type 2 letters, then the label that appears, to jump anywhere on screen |
| `*` | Highlight all uses of the word under cursor |
| `n` / `N` | Next / previous search match |
| `Ctrl o` / `Ctrl i` | Jump back / forward to previous cursor positions |
| `]d` / `[d` | Next / previous problem (diagnostic) |
| `]e` / `[e` | Next / previous error |
| `]f` / `[f` | Next / previous function |
| `]t` / `[t` | Next / previous TODO comment |

---

## Editing

| Key | Does |
|---|---|
| `Ctrl j` / `Ctrl k` | Move line (or selected lines) down / up |
| `Alt j` / `Alt k` | Move line down / up (also works while typing) |
| `Ctrl a` | Select all |
| `gcc` | Comment / uncomment line |
| `gc` + motion, or `gc` on a selection | Comment / uncomment a block |
| `gco` / `gcO` | New comment line below / above |
| `Space p` | Yank (copy) history: pick something you copied earlier |
| `Ctrl Space` | Select the code block around the cursor (press again to grow) |
| `Space u p` | Turn auto-closing brackets/quotes on/off |

### Change text inside things

Combine an action with a "target". The cursor just has to be on the line.

| Action | | Target | |
|---|---|---|---|
| `c` | change | `iw` | word |
| `d` | delete | `i"` / `i'` | inside quotes |
| `y` | copy | `i(` `i{` `i[` | inside brackets |
| `v` | select | `it` | inside an HTML/JSX tag |
|  |  | `if` / `af` | inside / whole function |
|  |  | `ia` | function argument |

Examples: `cit` changes `Change me` in `<Text>Change me</Text>`. `ci"` changes a string. `daf` deletes a whole function. Swap `i` for `a` to include the quotes/brackets/tags themselves.

### Wrap in brackets / quotes (surround)

| Key | Does | Example |
|---|---|---|
| `ys` + target + bracket | Wrap text | `ys$)` wraps to end of line: `for (let i = 0; i < 10; i++)` |
| select + `S` + bracket | Wrap the selection | `viw` then `S"` gives `"word"` |
| `ds` + bracket | Remove brackets around cursor | `ds(` turns `f(a, b)` into `fa, b` |
| `cs` + old + new | Swap bracket type | `cs({` turns `(x)` into `{ x }` |

Closing bracket `)` `}` `]` = tight, opening `(` `{` `[` = adds spaces. `gsa` / `gsd` / `gsr` do the same thing.

### Change every occurrence of a word

| Key | Does |
|---|---|
| `Space c r` | **Rename** the word under the cursor. Variables/functions: real rename, across files. Strings, JSX text, plain text: replaces every whole-word match in this file. `u` undoes it in one step. |
| `*` then `cgn`, type, `Esc`, then `.` `.` `.` | Change matches one at a time (`n` skips one) |
| `Space s r` | Find and replace across files, with preview |

---

## Coding (when a language server is running)

| Key | Does |
|---|---|
| `K` | Show info about the thing under the cursor |
| `gd` | Go to definition |
| `gr` | Show all references |
| `gy` | Go to type definition |
| `Space c a` | Code action / quick fix |
| `Space c r` | Rename |
| `Space c f` | Format file (also happens on save) |
| `Space c s` | Go to a symbol in this file |
| `Space c d` | Show the problem on this line |
| `Space x x` | List of all problems |

**JS / TS / React only:**

| Key | Does |
|---|---|
| `Space c o` | Organize imports |
| `Space c M` | Add missing imports |
| `Space c D` | Fix all problems |
| `Space c R` | Rename file (updates imports) |

---

## Typing (insert mode)

| Key | Does |
|---|---|
| `Tab` | Accept the selected suggestion / jump to next snippet field |
| `Enter` | Accept the selected suggestion |
| `↑` `↓` or `Ctrl p` `Ctrl n` | Move through suggestions |
| `Ctrl Space` | Show suggestions / docs |
| `Ctrl e` | Close the suggestion popup |
| `Shift Tab` | Previous snippet field |

**React snippets** (type, then accept): `rnf` component, `rnfs` component + styles, `rnfe` exported arrow component, `rafce` React arrow component, `imr` import React.

---

## File explorer (`Space e`)

| Key | Does |
|---|---|
| `Enter` / `l` | Open file / expand folder |
| `h` | Collapse folder |
| `Backspace` | Go up one folder |
| `a` | New file (end the name with `/` for a folder) |
| `A` | New folder |
| `r` | Rename |
| `d` | Delete |
| `c` / `x` / `p` | Copy / cut / paste (like VS Code) |
| `s` / `S` | Open beside / below |
| `o` | Open with the system app |
| `H` / `I` | Show hidden / git-ignored files |
| `P` | Toggle preview |
| `?` | Show all explorer keys |

---

## Pickers (file finder, search, lists)

| Key | Does |
|---|---|
| Type | Filter |
| `Ctrl j` / `Ctrl k` | Move down / up the list |
| `Enter` | Open |
| `Ctrl v` / `Ctrl s` | Open beside / below |
| `Tab` | Mark several items |
| `Alt h` / `Alt i` | Show hidden / git-ignored files |
| `Esc` | Close |

### Things you can search with `Space s ...`

| Key | Searches |
|---|---|
| `Space s g` | Text in all files |
| `Space s w` | The word under the cursor, in all files |
| `Space s b` | Lines in this file |
| `Space s d` | Problems |
| `Space s k` | Keyboard shortcuts |
| `Space s h` | Help pages |
| `Space s t` | TODO comments |
| `Space s u` | Undo history (tree) |
| `Space s R` | Reopen the last search |

---

## Terminal

| Key | Does |
|---|---|
| `Space '` | Show / hide terminal |
| `Ctrl /` | Show / hide terminal (works from inside it) |
| `Esc Esc` | Leave typing mode inside the terminal |
| `Space "` | Open a kitty window in the project folder |

---

## AI

| Key | Does |
|---|---|
| *(while typing)* | Copilot suggestions show in the popup, accept with `Tab` |
| **Claude** | |
| `Space a c` | Open / close Claude |
| select + `Space a s` | Send selection to Claude |
| `Space a b` | Add current file to Claude |
| `Space a a` / `Space a d` | Accept / reject Claude's edit |
| `Space a r` / `Space a C` | Resume old session / continue last one |
| **Local qwen (server)** | |
| select + `Space a e` | Explain selected code |
| `Space a i` | Open / close qwen chat (`ga` inside to switch model) |
| `Space a p` | qwen actions menu |

---

## Run JS / TS live (like RunJS)

Plain `.js` / `.ts` files only (no JSX / React Native). Results appear as grey text at the end of each line.

| Key | Does |
|---|---|
| `Space r j` | Run the file, show `console.log` results |
| `Space r v` | Run and also show variable values |
| `Space r c` | Clear results (and stop re-running) |
| *(save)* | After a run, every save re-runs it |

Runs in the background (about 2–3 seconds), so you can keep typing. Typos pop up an error message. If the code crashes while running, results stop at the line before the crash; to see that error, run it in the terminal (`Space '`, then `node file.js`).

---

## LeetCode

Start with `nvim leetcode.nvim` in the terminal, or `:Leet` inside Neovim.

| Key | Does |
|---|---|
| `Space L l` | Menu (dashboard) |
| `Space L p` / `Space L d` / `Space L R` | Problem list / today's / random |
| `Space L r` | Run against the test cases |
| `Space L s` | Submit |
| `Space L c` | Console (test cases / results) |
| `Space L g` | Change language |
| `Space L D` | Show / hide description |
| `Space L i` | Problem info |
| `Space L t` | Switch between open problems |
| `Space L o` | Open problem in browser |
| `Space L x` | Exit LeetCode |
| `L` (home page) | Open LeetCode |

Inside the console: `1`, `2`, … switch test case, `q` closes.

---

## Markdown

| Key | Does |
|---|---|
| `Space c p` | Preview in browser (toggle) |
| `Space u m` | Toggle formatted view inside Neovim |

---

## Git

| Key | Does |
|---|---|
| `Space g g` | Lazygit (full git interface) |
| `Space g s` | Changed files |
| `Space g b` | Who changed this line (blame) |
| `Space g f` | History of this file |
| `Space g d` | Changes in this file |
| `]h` / `[h` | Next / previous changed block |

---

## Toggles (`Space u ...`)

| Key | Toggles |
|---|---|
| `Space u w` | Line wrap |
| `Space u l` / `Space u L` | Line numbers / relative numbers |
| `Space u f` | Format on save |
| `Space u d` | Problem markers |
| `Space u h` | Inline type hints |
| `Space u s` | Spell check |
| `Space u z` | Zen mode |
| `Space u C` | Pick a colorscheme |

---

## Tabs, sessions & setup

| Key | Does |
|---|---|
| `Space Tab Tab` | New tab |
| `Space Tab ]` / `Space Tab [` | Next / previous tab |
| `Space Tab d` | Close tab |
| `Space q s` / `Space q l` | Restore session for this folder / last session |
| `Space f p` | Projects |
| `Space f c` | Open a Neovim config file |
| `Space l` | Lazy (plugins) |
| `Space c m` | Mason (language tools) |
| `Space n` | Notification history |
