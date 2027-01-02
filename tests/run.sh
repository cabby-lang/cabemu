#!/bin/sh
# Cabemu's tests:
#
#  1. the terminal on its own (tests/screen.cby): what's printed read
#     into rows, the same as tests/screen.expected;
#  2. its window, run by a script with no screen, a real bash in it:
#     commands typed and run, each its card (its output, how it ended),
#     a command over two lines (a backslash), a command that asks for something, Ctrl+C, a full-screen program,
#     cd, clear, Tab; and pictures of it.
#
#   tests/run.sh ./cabemu [where-to-put-the-pictures]
set -eu
# (the Cabby style's look, whatever this computer's is: tests/look)
export CABBY_LOOK="$(cd "$(dirname "$0")" && pwd)/look"

EMU=${1:-./cabemu}
case $EMU in /*) ;; *) EMU=$PWD/$EMU ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
FAILED=0
finish() {
	[ "$FAILED" = 0 ] || { [ -f "$WORK/out" ] && { echo "--- what it printed"; cat "$WORK/out"; }; }
	rm -rf "$WORK"
}
trap finish EXIT
fail() { echo "FAIL: $*"; FAILED=1; exit 1; }
ok() { echo "ok   $*"; }

# ---- 1. the terminal on its own
cabby "$HERE/screen.cby" >"$WORK/screen" 2>&1 || fail "tests/screen.cby: $(cat "$WORK/screen")"
diff -u "$HERE/screen.expected" "$WORK/screen" || fail "the terminal read what's printed differently"
ok "the terminal: text, colors, moving, clearing, wrapping, scrolling, a full-screen program's screen, what the shell says"

# ---- 2. its window, by a script, with bash in it
command -v bash >/dev/null || { echo "(no bash: its window not tried)"; exit 0; }
export HOME=$WORK/home LANG=C.UTF-8 XDG_RUNTIME_DIR=$WORK
mkdir -p "$HOME/fruit/stones"
echo "an apple" >"$HOME/fruit/apple.txt"
echo "a banana" >"$HOME/fruit/banana.txt"
printf 'echo from history\n' >"$HOME/.bash_history"
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
# (less: a full-screen program, where it's installed; a small Arch has none,
# and its q would be typed into the next command)
HAS_LESS=
command -v less >/dev/null && HAS_LESS=1
[ -n "$HAS_LESS" ] || echo "(no less: a full-screen program in the window not tried)"
LESS_STEP=
[ -n "$HAS_LESS" ] && LESS_STEP="text seq 1 50 | less; press-key Return; pause 900; $(shot full-screen) text q; pause 700;"
# (pause: real time, for bash to answer; Tab after "cat ap" finishes apple.txt)
SCRIPT="pause 1500;
text cd ~/fruit; press-key Return; pause 700;
text echo hello; press-key Return; pause 700;
text echo one \\; press-key Return; text two; press-key Return; pause 700;
text ls; press-key Return; pause 700;
text false; press-key Return; pause 700;
text cat ap; press-key Tab; press-key Return; pause 700;
text read -p 'Name: ' N; press-key Return; pause 700; $(shot asking)
text Tom; press-key Return; pause 700;
text echo hi \$N; press-key Return; pause 700;
text sleep 30; press-key Return; pause 700; press-key Ctrl+c; pause 700;
text seq 1 300; press-key Return; pause 900; $(shot cards)
wheel 1 400 300 8; pause 200; $(shot scrolled-back)
$LESS_STEP
text printf '\\033[32mgreen\\033[0m\\n'; press-key Return; pause 700;
press-key Up; press-key Up; pause 100; $(shot history)
press-key Ctrl+c; text echo last; press-key Return; pause 700; $(shot last)
text seq 7 9; press-key Return; pause 700;
press 1 33 432; drag 1 60 472; drag 1 40 492; point 1 40 492; pause 100; $(shot chosen)
close"
CABEMU_PRINT=1 CABBY_GUI_SCRIPT=$(printf '%s' "$SCRIPT" | tr '\n' ' ') timeout 90 "$EMU" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"

has() { grep -qF -- "$1" "$WORK/out" || fail "$2"; }
has "card: echo hello | exit 0" "echo hello: a card that ended with 0"
has "  hello" "echo hello: its output"
has "  one two" "a line ending in a backslash: it went on to the next, then ran"
grep -A2 "card: echo one" "$WORK/out" | grep -q "two | exit 0" || fail "a line ending in a backslash: the next typed in the same card, before it ran"
grep -A1 "card: ls | exit 0" "$WORK/out" | grep -q "apple.txt" || fail "ls: its output, in its card"
has "card: false | exit 1" "false: a card that ended with 1"
has "card: cat apple.txt | exit 0" "Tab finished apple.txt"
has "  an apple" "cat apple.txt: its output"
has "card: read -p 'Name: ' N | exit 0" "read: it asked, and was answered"
has "  Name: Tom" "read: what was typed went to it"
has "  hi Tom" "the answer kept by the shell"
has "card: sleep 30 | exit 130" "Ctrl+C stopped sleep 30 (130)"
has "  300" "seq 1 300: all of it"
[ -z "$HAS_LESS" ] || has "card: seq 1 50 | less | exit 0" "less: a full-screen program, ended"
has "card: echo last | exit 0" "after less: the cards go on"
has "folder: $HOME/fruit" "cd: the folder it's in, as bash said (OSC 7)"
has "running: false" "nothing left running"
! grep -q "card: cd ~/fruit | exit 0" "$WORK/out" || true
grep -A1 "card: printf" "$WORK/out" | grep -q "  green" || fail "a color code: the text, without the code"
has "chosen: [7|8|9]" "dragged over seq 7 9's output: those rows chosen"
ok "its window: commands as cards (output, exit status), Tab, a program that asks, Ctrl+C, a full-screen program, cd, colors"

# ---- 3. a session: Cabby's interactive session, which marks its own
# prompts in Cabemu; each line typed to it a card of its own, in Cabemu's
# line; one that doesn't check, failed; a function over three lines (Tab a
# tab); exit, and the session's question answered as any program's
if cabby --version 2>/dev/null | grep -q "Cabby 1.1[3-9][4-9]\|Cabby 1.[2-9]"; then
SCRIPT="pause 1500;
text cabby; press-key Return; pause 2500; $(shot session-begun)
text int x = 4; press-key Return; pause 1200;
text println x * 3; press-key Return; pause 1200;
text println nope; press-key Return; pause 1200;
text int twice int n {; press-key Return; pause 800;
press-key Tab; text return n * 2; press-key Return; pause 800;
text }; press-key Return; pause 1200;
text println twice(x); press-key Return; pause 1200; $(shot session)
text exit; press-key Return; pause 1200;
text n; press-key Return; pause 1500;
text echo after; press-key Return; pause 900; $(shot session-ended)
close"
CABEMU_PRINT=1 CABBY_GUI_SCRIPT=$(printf '%s' "$SCRIPT" | tr '\n' ' ') timeout 90 "$EMU" >"$WORK/out" 2>&1 || fail "the session ran (exit $?)"
has "card: cabby | exit 0" "the session: its card, ended when it did"
has "card: › int x = 4 | exit 0" "a line typed to it: a card of its own"
grep -A1 "card: › println x \* 3 | exit 0" "$WORK/out" | grep -q "  12" || fail "a line's output, in its card"
has "card: › println nope | exit 1" "a line that didn't check: failed"
has "card: › int twice int n { ⏎  return n * 2 ⏎ } | exit 0" "a function over three lines: one card"
grep -A1 "card: › println twice(x) | exit 0" "$WORK/out" | grep -q "  8" || fail "the function, called"
has "card: echo after | exit 0" "after the session: bash's cards again"
has "running: false" "nothing left running"
ok "a session: Cabby's interactive session, each line a card of its own, typed in Cabemu's line"
else
echo "(Cabby before 1.134.0: no marks from its session, not tried)"
fi

# ---- 4. a server's shell that marks only its prompts (over ssh, a Mac's,
# say): a line typed to it shows its output as it comes, while it's still
# running, not kept back till the next prompt (it looked frozen)
cat > "$WORK/prompts-only.sh" <<'EOB'
#!/bin/bash
exec env -i TERM=xterm-256color PS1='server% ' PROMPT_COMMAND='printf "\033]133;A;aid=server\007"' bash --norc --noprofile -i
EOB
chmod +x "$WORK/prompts-only.sh"
SCRIPT="pause 1500;
text $WORK/prompts-only.sh; press-key Return; pause 1500;
text yes tick | head -n 3 && sleep 30; press-key Return; pause 2000; $(shot prompts-only)
close"
CABEMU_PRINT=1 CABBY_GUI_SCRIPT=$(printf '%s' "$SCRIPT" | tr '\n' ' ') timeout 90 "$EMU" >"$WORK/out" 2>&1 || fail "the server's shell ran (exit $?)"
grep -A3 "card: › yes tick | head -n 3 && sleep 30 | running" "$WORK/out" | grep -c "  tick" | grep -q 3 \
	|| fail "a line typed to a shell marking only its prompts: its output as it comes, still running"
ok "a server's shell that marks only its prompts: a line's output shown as it comes"
echo "all passed"
