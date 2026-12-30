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

# (and again as a bash older than 4.4 has it, a Mac's own 3.2: no PS0, a
# command's start marked by a DEBUG trap)
test: cabemu
	tests/run.sh ./cabemu
	CABEMU_OLD_BASH=1 tests/run.sh ./cabemu

# Cabemu as a Mac app (Cabemu.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
Cabemu.app: cabemu data/cabemu.svg
	$(CABBY_MAC_APP) Cabemu ./cabemu data/cabemu.svg --files "To open and save your files there."

install: cabemu
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/bin/cabemu)
	install -m755 cabemu $(DESTDIR)$(PREFIX)/bin/cabemu
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/share/applications/cabemu.desktop)
	install -m644 cabemu.desktop $(DESTDIR)$(PREFIX)/share/applications/cabemu.desktop
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/share/cabby/settings/cabemu.settings)
	install -m644 data/cabemu.settings $(DESTDIR)$(PREFIX)/share/cabby/settings/cabemu.settings
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: Cabemu.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) Cabemu.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/Cabemu.app && \
		cp -R Cabemu.app $(DESTDIR)$(APPLICATIONS)/Cabemu.app && \
		echo "Cabemu is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No Cabemu.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/Cabemu.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabemu $(DESTDIR)$(PREFIX)/share/applications/cabemu.desktop $(DESTDIR)$(PREFIX)/share/cabby/settings/cabemu.settings

clean:
	rm -f cabemu
	rm -rf Cabemu.app

.PHONY: all check test install uninstall clean

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabemu: $(CABBY_BUILT)
