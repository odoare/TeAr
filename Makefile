# TeAr: build and install on Linux, around the CMake build.
#
#   make              build the plugins (Release), in ./build
#   make install      build, then copy them in: VST3 to ~/.vst3, CLAP to
#                     ~/.clap, the standalone app (if any) to ~/bin
#   make uninstall    remove what make install copied
#   make clean        delete the build folder
#
# The sibling clones (../JUCE, ../FxmeTools...) are used when present, as with
# a plain cmake configure. Only the plugins are built, not the tests.

TARGETS := TeAr_VST3 TeAr_CLAP

# ---- Build settings (override on the command line) -------------------------
#
#   make CONFIG=Debug BUILD=build-debug     a debug build, in its own folder
#   make JOBS=4                             more parallel jobs (Release links
#                                           with LTO: keep this low)

SHELL   := /bin/bash
CONFIG  ?= Release
BUILD   ?= build
JOBS    ?= 2
VST3DIR ?= $(HOME)/.vst3
CLAPDIR ?= $(HOME)/.clap
BINDIR  ?= $(HOME)/bin

.PHONY: all build configure install uninstall clean

all: build

# Configures when there is no build folder yet, and again when the folder was
# configured for another build type (a single-config generator builds the
# type it was configured with, whatever is asked at build time).
configure:
	@if ! grep -qx 'CMAKE_BUILD_TYPE:STRING=$(CONFIG)' "$(BUILD)/CMakeCache.txt" 2>/dev/null; then \
	    echo "cmake -S . -B $(BUILD) -DCMAKE_BUILD_TYPE=$(CONFIG)"; \
	    cmake -S . -B "$(BUILD)" -DCMAKE_BUILD_TYPE=$(CONFIG); \
	fi

build: configure
	cmake --build "$(BUILD)" -j$(JOBS) --target $(TARGETS)

# Every artefact of $(TARGETS), one "<format> <path>" line each. A target is
# <CMakeTarget>_<Format>, its artefacts in <CMakeTarget>_artefacts/$(CONFIG)/<Format>.
ARTEFACTS = for t in $(TARGETS); do \
	    p=$${t%_*}; f=$${t\#\#*_}; \
	    dir=$$(find "$(BUILD)" -maxdepth 4 -type d -name "$${p}_artefacts" | head -1)/$(CONFIG)/$$f; \
	    case $$f in \
	        VST3) for a in "$$dir"/*.vst3; do [ -e "$$a" ] && echo "VST3 $$a"; done ;; \
	        CLAP) for a in "$$dir"/*.clap; do [ -e "$$a" ] && echo "CLAP $$a"; done ;; \
	        Standalone) find "$$dir" -maxdepth 1 -type f -perm -u+x 2>/dev/null | sed 's/^/Standalone /' ;; \
	    esac; \
	done; true

# Where an artefact of format $$f goes.
DEST = case $$f in VST3) d="$(VST3DIR)" ;; CLAP) d="$(CLAPDIR)" ;; *) d="$(BINDIR)" ;; esac

install: build
	@found=0; \
	while read -r f a; do \
	    [ -n "$$a" ] || continue; found=1; \
	    $(DEST); n=$$(basename "$$a"); \
	    mkdir -p "$$d"; \
	    echo "  install  $$n  ->  $$d/"; \
	    if [ -n "$$n" ]; then rm -rf "$$d/$$n"; fi; \
	    cp -R "$$a" "$$d/"; \
	done <<< "$$($(ARTEFACTS))"; \
	[ $$found -eq 1 ] || { echo "Nothing to install under $(BUILD) ($(CONFIG))."; exit 1; }; \
	echo "Restart the DAW (or rescan): it caches the plugins it has loaded."

uninstall:
	@while read -r f a; do \
	    [ -n "$$a" ] || continue; \
	    $(DEST); n=$$(basename "$$a"); \
	    if [ -n "$$n" ] && [ -e "$$d/$$n" ]; then echo "  remove   $$d/$$n"; rm -rf "$$d/$$n"; fi; \
	done <<< "$$($(ARTEFACTS))"

clean:
	rm -rf "$(BUILD)"
