# gimp-vera-tileset-plugin

A plugin for GIMP 3.x for creating bitmap and tileset graphics for the VERA
graphics chip.

**IMPORTANT** - This repository is only for GIMP version 3.x or greater.  For
GIMP 2.x versions, please see the
[gimp-vera-tilset-plugin](https://github.com/jestin/gimp-vera-tileset-plugin)
repository.

![gimp-vera-plugin](gimp-vera-plugin.png)

The [VERA graphics chip](https://github.com/fvdhoef/vera-module) that is being
used by the Commander X16 modern retro computer can render graphics based on the
contents of its onboard video RAM, but those contents need to be in a specific
format.  This plugin is able to produce binary files in that format, which can
then by loaded into the VERA's video RAM for display.  This includes the ability
to export palette binaries that can also be loaded into the VERA.  Additionally,
this plugin is able to produce simple tileset files that are compatible with the
[Tiled](https://github.com/mapeditor/tiled) tile mapping application.  This can
then be used in conjunction with [tmx2vera](https://github.com/jestin/tmx2vera),
a Tiled to VERA converter application, which allows for game engine style
development for Commander X16 games and applications.

## Compilation and Installation

### Linux

To install this plugin, you need to make sure your system has `gimptool-3.0`
installed.  This GIMP-provided command line tool is used by the plugin's
`Makefile` in order to specify includes and library dependencies, as well as
facilitate installation of the plugin.  If all the appropriate GIMP development
dependencies are installed, you should be able to compile and install with:

```
$ make
$ make install
```

It is strongly recommended that GIMP is first built from source using the
[official GIMP build
instructions](https://testing.developer.gimp.org/core/setup/build/).  This is
recommended _even if the plugin is intended to be used with a distributed build_
and not the self-built binaries.  This is because building the correct GIMP
version from source is the best way to ensure that all build dependnecies of
this plugin are available.

### Windows

Download and install MSYS2 from https://www.msys2.org/#installation.  
After installation, open MSYS2 MINGW64 from the Start menu.

Install dependencies. Accept the defaults.
```
pacman -S \
  mingw-w64-x86_64-toolchain mingw-w64-x86_64-libxml2 base-devel git \
  mingw-w64-x86_64-gtk3 mingw-w64-x86_64-json-glib mingw-w64-x86_64-lcms2 \
  mingw-w64-x86_64-gexiv2
```

Clone the repository and change to its directory.
```
git clone https://github.com/jestin/gimp3-vera-export-plugin
cd gimp3-vera-export-plugin/
```

Locate where GIMP is installed. An easy way to do so is to right-click its entry in the Start menu -> Open file location.  
Adjust the following instructions accordingly for your own installation path. Likely you will only have to change the username:
```
export PATH=$PATH:"/c/Users/admin/AppData/Local/Programs/GIMP 3/bin"
export PKG_CONFIG_PATH="/c/Users/admin/AppData/Local/Programs/GIMP 3/lib/pkgconfig"
```

Build and install:
```
make GIMPTOOL=gimptool.exe PLUGIN=vera_export.exe
make install GIMPTOOL=gimptool.exe PLUGIN=vera_export.exe
```

## Usage

The plugin defines both interactive and non-interactive run modes, so can be
used through a either the user interface from within GIMP, or from the command
line with scripts.  In either case, the plugin requires that you set your image
to _Indexed_ mode (using a palette to reference your colors).

### Interactive Mode

The plugin defines the `*.BIN` file export, so you first need to export your
image with the `.BIN` extension.  This will run the plugin to perform the
export.

![export](Export.png)

Hit "Export" to continue, and you will be shown the custom export dialog that
can be used to set the specifics the VERA compatible export.

![export dialog](Export_Dialog.png)

If a tileset is chosen, the options available for tilesets will remain active in
the dialog, This includes options regarding the tile size and whether to export
a separate tileset file that is compatible with the Tiled tileset and tilemap
editing program. If a bitmap export is chosen, the tileset options will be
disabled.

It can also be chosen whether or not to add a 2-byte header added to the file,
which is often a convention on Commodore and Commodore-like computers.  If
selected, this header will be added to all VERA-compatible file outputs,
including bitmaps, tile sets, and palette files.

Both of these types of exports will result in files that can be loaded directly
into the VERA's VRAM using the `SETLFS`, `SETNAM`, and `LOAD` routines of the
Commander X16 Kernal.

### Non-Interactive Mode

Alternatively, you may want to export your graphics resources by way of a build
system such as GNU `make`.  For those situations, it is best to script the
export of your resources from your build system.  For convenience, two scripts
have also been included with this plugin that allow for the plugin to be easily
called from Makefiles.  One is for converting a GIMP project file to a
VERA-compatible tileset (`export-vera`), and the other is for converting a GIMP
project file to a VERA-compatible bitmap (`make-vera-bitmap`).

With these scripts installed, GIMP can be called from a `Makefile` or build
script:

```
MYTILES.BIN: MyTiles.xcf
	gimp -i -d -f --batch-interpreter plug-in-script-fu-eval -b '(export-vera "MyTiles.xcf" "MYTILES.BIN" "tileset" 0 "8bpp" "16" "16" 0 1 0)' -b '(gimp-quit 0)' --quit
```

This exports the tiles in MyTiles.xcf as a VERA tile set, at 8 bits per pixel,
16 pixel width, 16 pixel height, without creating a Tiled tileset file, with
creating a corresponding BMP, and without writing out a VERA-compatible palette
file.  Whenever `make` detects a change in `MyTiles.xcf`, it will re-run this
command.  This makes it such that you only need to save your GIMP project, and
`make` will determine when your resources need to be exported and when they
don't.

**IMPORTANT** - The syntax for calling these scripts from non-interactive mode
has changed, so build scripts and makefiles written for the previous version of
this plugin will need to be updated.  The GIF below shows a recording of the old
plugin, so ignore the syntax, and instead use what is provided above.

![gimp compile](gimp_compile.gif)

The `make-vera-bitmap` script will likewise create a VERA-compatible bitmap
file, using many of the same options:

```
MYBITMAP.BIN: MyBitmap.xcf
	gimp -i -d -f --batch-interpreter plug-in-script-fu-eval -b '(make-vera-bitmap "MyBitmap.xcf" "MYBITMAP.BIN" 0 1920 1080 "4bpp" 1 1)' -b '(gimp-quit 0)' --quit
```

This script needs to be told the original size of the image in the GIMP project
file, and will automatically scale it down to a full-screen image and convert it
to a binary capable of being loaded directly into the VERA's video memory.

**IMPORTANT** - This script has also had its syntax changed, so existing scripts
and makefiles that use the previous plugin's version will need to be upgraded.
The recording below is from the previous plugin, so ignore the syntax displayed.

![make bitmap from script](make_bitmap_script.gif)

## Video Demonstrations

**IMPORTANT** - These are older videos recorded with the previous version of
this plugin.  While the functionality is still the same, the interface of the
plugin will be slightly different.  However, all the same principals apply, and
the videos should still serve as a good representation of what can be achieved
with this plugin.

Tools Overview:

[![Tools Demo](https://img.youtube.com/vi/ATiwyTGiSc4/0.jpg)](https://www.youtube.com/watch?v=ATiwyTGiSc4)

Collision Detection:

[![Collision Detection](https://img.youtube.com/vi/HCEfZ3UPACM/0.jpg)](https://www.youtube.com/watch?v=HCEfZ3UPACM)
