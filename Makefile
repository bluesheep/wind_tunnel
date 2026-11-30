# make                               build every part + calibration piece -> out/*.stl
# make out/<name>.stl                build one
# make out/<name>.png                preview image
# make info                          size / volume / mass of everything in out/
# make variant PART=<name> SET=<set> build a parameter set from <name>.json
# make clean

OPENSCAD ?= openscad
PYTHON   ?= python3

vpath %.scad parts calibration

SRC   := $(filter-out parts/_template.scad,$(wildcard parts/*.scad calibration/*.scad))
NAMES := $(basename $(notdir $(SRC)))
LIB   := $(wildcard lib/*.scad)

SCAD_FLAGS := -q --hardwarnings --backend=Manifold
STL_FLAGS  := $(SCAD_FLAGS) --export-format binstl
PNG_FLAGS  := $(SCAD_FLAGS) --camera=0,0,0,60,0,30,0 --viewall --autocenter \
              --imgsize=1200,900 --colorscheme=Tomorrow

.PHONY: all png info variant clean

all: $(NAMES:%=out/%.stl)

png: $(NAMES:%=out/%.png)

out:
	mkdir -p out

out/%.stl: %.scad $(LIB) | out
	$(OPENSCAD) $(STL_FLAGS) -o $@ $<

out/%.png: %.scad $(LIB) | out
	$(OPENSCAD) $(PNG_FLAGS) -o $@ $<

info:
	@$(PYTHON) scripts/stlinfo.py out/*.stl

VSRC = $(firstword $(wildcard parts/$(PART).scad calibration/$(PART).scad))
variant: | out
	@test -n "$(PART)" -a -n "$(SET)" || { echo "usage: make variant PART=<name> SET=<set>"; exit 1; }
	@test -n "$(VSRC)" || { echo "no parts/$(PART).scad or calibration/$(PART).scad"; exit 1; }
	$(OPENSCAD) $(STL_FLAGS) -p $(VSRC:.scad=.json) -P $(SET) -o out/$(PART)-$(SET).stl $(VSRC)

clean:
	rm -rf out
