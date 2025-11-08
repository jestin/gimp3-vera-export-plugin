GIMPTOOL = gimptool-3.1
GIMP = gimp-3.1
PLUGIN = vera_export
GCC = gcc
GIMPCFLAGS = $(shell ${GIMPTOOL} --cflags)
GIMPLIBS = $(shell ${GIMPTOOL} --libs)
WARNING_POLICY = -Wno-deprecated-declarations -w
XML2CFLAGS = $(shell xml2-config --cflags)
XML2LIBS = $(shell xml2-config --libs)

all: $(PLUGIN)

$(PLUGIN): vera_tileset_3.o vera-lib.o
	$(GCC) vera_tileset_3.o vera-lib.o $(WARNING_POLICY) -o $(PLUGIN) $(GIMPLIBS) $(XML2LIBS)

vera_tileset_3.o: vera_tileset_3.c vera-lib.o
	$(GCC) -c $(GIMPCFLAGS) $(XML2CFLAGS) $(WARNING_POLICY) vera_tileset_3.c

vera-lib.o: vera-lib.c
	$(GCC) -c $(GIMPCFLAGS) $(XML2CFLAGS) $(WARNING_POLICY) vera-lib.c 

install: $(PLUGIN) install-scripts
	$(GIMPTOOL) --install-bin $(PLUGIN)

uninstall: $(PLUGIN) uninstall-scripts
	$(GIMPTOOL) --uninstall-bin $(PLUGIN)

install-scripts:
	$(GIMPTOOL) --install-script vera_export.scm
	$(GIMPTOOL) --install-script make_vera_bitmap.scm

uninstall-scripts:
	$(GIMPTOOL) --uninstall-script vera_export.scm
	$(GIMPTOOL) --uninstall-script make_vera_bitmap.scm

run: install
	$(GIMP)

tags:
	ctags * --recurse

clean:
	rm -f *.o $(PLUGIN)

