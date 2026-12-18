# Cabemu: a terminal for Cabpatch, in Cabby.
#
#   make            cabemu, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): the terminal on its own, and
#                   its window run by a script with no screen, bash in it
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#
# Needs Cabby 1.99.0 or newer (its settings: the settings library; the look, pseudo-terminals, text typed as text, the
# clipboard, a canvas's clipping).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabemu

cabemu: $(SOURCES)
	$(CABBY) -c src/cabemu.cby -o $@

check:
	$(CABBY) --check src/cabemu.cby
	$(CABBY) --style src/cabemu.cby
	$(CABBY) --check tests/screen.cby

test: cabemu
	tests/run.sh ./cabemu

install: cabemu
	install -Dm755 cabemu $(DESTDIR)$(PREFIX)/bin/cabemu
	install -Dm644 cabemu.desktop $(DESTDIR)$(PREFIX)/share/applications/cabemu.desktop
	install -Dm644 data/cabemu.settings $(DESTDIR)$(PREFIX)/share/cabby/settings/cabemu.settings

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabemu $(DESTDIR)$(PREFIX)/share/applications/cabemu.desktop $(DESTDIR)$(PREFIX)/share/cabby/settings/cabemu.settings

clean:
	rm -f cabemu

.PHONY: all check test install uninstall clean
