# make          build rice-switcher
# make install  put it in ~/.local/bin
PKGS   = wayland-client wayland-egl egl glesv2 pangocairo
WP    := $(shell pkg-config --variable=pkgdatadir wayland-protocols)
PROTO  = wlr-layer-shell-unstable-v1 xdg-shell cursor-shape-v1 tablet-v2
VPATH  = .:$(WP)/stable/xdg-shell:$(WP)/stable/tablet:$(WP)/staging/cursor-shape
CFLAGS = -std=gnu17 -O2 -Wall -Wextra -Wno-unused-parameter -Ibuild $(shell pkg-config --cflags $(PKGS))

build/rice-switcher: switcher.c $(PROTO:%=build/%.c) $(PROTO:%=build/%.h)
	$(CC) $(CFLAGS) -o $@ $(filter %.c,$^) $(shell pkg-config --libs $(PKGS)) -lm -pthread
build/%.h: %.xml
	@mkdir -p build
	wayland-scanner client-header $< $@
build/%.c: %.xml
	@mkdir -p build
	wayland-scanner private-code $< $@
install: build/rice-switcher
	install -Dm755 $< $(HOME)/.local/bin/rice-switcher
clean:
	rm -rf build
.PHONY: install clean
