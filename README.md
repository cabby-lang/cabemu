# Cabemu

A terminal for [Cabpatch](https://github.com/cabby-lang/cabpatch), written in
[Cabby](https://github.com/cabby-lang/cabby), in the same look as
[cabbar](https://github.com/cabby-lang/cabbar) and
[CabRider](https://github.com/cabby-lang/cabrider).

- **Each command a card.** What you ran, how it ended (✓, or its exit
  code in red) and how long it took, with its output below: copy it, or
  fold it away. Scroll back through them, and the card you're reading
  keeps its header at the top.
- **The line you type in is apart**, at the bottom, with the folder you're
  in and the git branch. While a command runs, it waits: what you type
  goes to the command (a password, a yes or no), and **Ctrl+C** stops it.
- **Full-screen programs** (vim, htop, less) have the whole window, until
  they end.
- **A real terminal underneath**: colors (16, 256 and truecolor), the
  cursor moving, clearing, scrolling regions, the alternate screen;
  `TERM` is `xterm-256color`.

## Using it

| | |
|---|---|
| **Enter** | runs what's typed |
| **Shift+Enter** | a new line in what's typed |
| **Up**, **Down** | what you ran before (and your `~/.bash_history`) |
| **Tab** | finishes a file's or folder's name |
| **Left**, **Right**, **Home**, **End**, **Ctrl+A**, **Ctrl+E** | move in the line |
| **Ctrl+U**, **Ctrl+K**, **Ctrl+W** | take out what's before, after, the word before |
| **Ctrl+C** | stops what's running; with nothing running, clears the line |
| **Ctrl+L** | clears the cards (`clear` does too) |
| **Ctrl+D** | on an empty line: ends the shell, and Cabemu |
| **Ctrl+Shift+C** | copies what's chosen with the mouse, or else the last command's output |
| **Ctrl+Shift+V**, **Shift+Insert** | pastes |
| **Shift+Page Up**, **Shift+Page Down**, the wheel | scroll back; **Shift+End** to the end |

Drag over the output with the mouse to choose some of it (from one card's
rows into another's, if you like): it's lit, and **Copy what's chosen**
(or Ctrl+Shift+C) copies it. A click on its own lets it go.

`cabemu -e COMMAND` runs a command first.

**Its settings** are kept in `~/.config/cabemu/settings` and shown on
Cabsettings' Programs page too (`make install` puts its description in
`share/cabby/settings`): the text's size (8 to 32), the shell it runs
(none: bash, with its commands as cards; another shell has no cards), and
how many lines of output it keeps. Read as it starts.

## Its look

It's drawn with the desktop's look (Cabby's, `~/.config/cabby/look`, which
Cabpatch writes): in Cabpatch's Cabby style, cards apart and round, the
desktop showing between them; in its minimal style, one window, square and
plain. A change to the look (in Cabsettings, or `cabpatch.look` in
config.cby) shows within a couple of seconds.

## How it knows where a command starts and ends

Cabemu runs bash with settings of its own, after your `~/.bashrc`: a
prompt that shows nothing (the line at the bottom is the prompt) but says
where a command's output starts and ends, and how it ended (OSC 133, as
kitty and WezTerm have it), the folder it's in (OSC 7), and the git
branch. Without bash, it runs `sh`, as a plain terminal.

## Sessions: a program with prompts of its own

A program that marks its own prompts the same way is a session: its card
holds what it printed first, and each line typed to it, in Cabemu's own
line again, is a card of its own beneath, with its own time and whether
it worked. Cabby's interactive session (`cabby`, from Cabby 1.134.0) marks
its prompts when it's in Cabemu. Tab is a tab there, and Ctrl+D ends it.

Over ssh, bash marks its commands once the server's `~/.bashrc` has
Cabemu's line: run `ssh`, and Cabemu offers it ("Cards over ssh: copy the
line for the server") after a few seconds; put it at the end of
`~/.bashrc` there, and the next ssh is a session. (It goes by
`LC_TERMINAL`, which ssh sends and most servers take.)

A full-screen program (vim, top) has the whole window, as always.

## Building

Cabby 1.99.0 or newer (the look, pseudo-terminals, text typed as text, the
clipboard), with SDL 3; 1.134.0 for its interactive session's cards:

```
make
make test        # the terminal on its own, and its window run by a script
sudo make install
```

In Cabpatch's settings, so it's tiled with no border of Cabpatch's (it
draws its own cards):

```
cabpatch.rule "cabemu", "borderless"
cabpatch.bind "Alt+Return", "spawn cabemu"
```

## Not yet

- A list of the commands run, and searching the output (Ctrl+F)
- zsh and fish (bash, or a plain `sh`)
- Characters two columns wide (CJK, emoji) take one
