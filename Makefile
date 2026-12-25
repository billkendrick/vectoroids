# makefile for Vectoroids

# (Based on Agendaroids)

# by Bill Kendrick
# bill@newbreedsoftware.com
# https://www.newbreedsoftware.com/vectoroids/

# November 30, 2001 - December 25, 2026

VER_VERSION=1.2.0
VER_DATE=$(shell date +"%Y.%m.%d")

PREFIX=/usr/local
MAN_PREFIX=$(PREFIX)
BIN_PREFIX=$(PREFIX)/bin
DATA_PREFIX=$(PREFIX)/share/vectoroids/
JOY=YES
TARGET_DEF=LINUX
SDL_LIB=$(shell pkg-config sdl3 --libs) $(MIXER) -lSDL3_image

NOSOUNDFLAG=__SOUND
MIXER=-lSDL3_mixer

CFLAGS=-Wall -Wno-long-long -pedantic -std=c99 -O2 \
	$(shell pkg-config sdl --cflags) -D$(NOSOUNDFLAG) \
	-DDATA_PREFIX=\"$(DATA_PREFIX)\" -DJOY_$(JOY) -D$(TARGET_DEF) \
	-DVER_VERSION=\"$(VER_VERSION)\" \
	-DVER_DATE=\"$(VER_DATE)\"

.PHONY: all
all:	vectoroids

.PHONY: nosound
nosound:
	make vectoroids MIXER= NOSOUNDFLAG=NOSOUND

.PHONY: install
install:
	install -d $(DATA_PREFIX)
	cp -R data/* $(DATA_PREFIX)
	chmod -R a+rX,g-w,o-w $(DATA_PREFIX)
	cp vectoroids $(BIN_PREFIX)
	chmod a+rx,g-w,o-w $(BIN_PREFIX)/vectoroids
	install -d $(MAN_PREFIX)/man/man6/
	cp vectoroids.6 $(MAN_PREFIX)/man/man6/
	chmod a+rx,g-w,o-w $(MAN_PREFIX)/man/man6/vectoroids.6

.PHONY: clean
clean:
	-rm vectoroids
	-rm *.o

.PHONE: releaseclean
releaseclean:
	rm -r build/vectoroids-$(VER_VERSION)

.PHONY: releasedir
releasedir: build/vectoroids-$(VER_VERSION)

build/vectoroids-$(VER_VERSION):
	mkdir -p build/vectoroids-$(VER_VERSION)
	@find . -follow \
             \( -wholename '*/.git' -o -name .gitignore -o -name 'vectoroids.o' -o -name 'build' -o -name '*~' \) \
             -prune -o -type f -exec cp --parents -vdp \{\} build/vectoroids-$(VER_VERSION)/ \;

.PHONY: release
release:	releasedir
	cd build ; tar -czf vectoroids-$(VER_VERSION).tar.gz vectoroids-$(VER_VERSION)

vectoroids:	vectoroids.o
	$(CC) $(CFLAGS) vectoroids.o -o vectoroids $(SDL_LIB)


vectoroids.o:	vectoroids.c

