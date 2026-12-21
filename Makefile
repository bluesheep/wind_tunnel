# make                               build every part + calibration piece -> out/*.stl
# make out/<name>.stl                build one
# make out/<name>.png                preview image
# make info                          size / volume / mass of everything in out/
# make clash                         check every assembly for printed-vs-bought overlaps
# make variant PART=<name> SET=<set> build a parameter set from <name>.json
# make site                          build the web guide -> out/site (see site/README.md)
# make clean

OPENSCAD ?= openscad
PYTHON   ?= python3

vpath %.scad parts calibration assemblies

SRC   := $(filter-out parts/_template.scad,$(wildcard parts/*.scad calibration/*.scad))
NAMES := $(basename $(notdir $(SRC)))
ASSY  := $(basename $(notdir $(wildcard assemblies/*.scad)))
LIB   := $(wildcard lib/*.scad lib/vitamins/*.scad parts/*/*.scad)

SCAD_FLAGS := -q --hardwarnings --backend=Manifold
STL_FLAGS  := $(SCAD_FLAGS) --export-format binstl
PNG_FLAGS  := $(SCAD_FLAGS) --camera=0,0,0,60,0,30,0 --viewall --autocenter \
              --imgsize=1200,900 --colorscheme=Tomorrow

.PHONY: all png info variant clash site clean

all: $(NAMES:%=out/%.stl)

png: $(NAMES:%=out/%.png) $(ASSY:%=out/%.png)

# Every assembly in clash mode (printed parts intersected with bought parts) must have
# zero volume. Faces that only touch (a board on its rails) give < 0.01 mm3.
clash: | out
	@fail=0; for a in $(ASSY); do \
	  rm -f out/clash_$$a.stl; \
	  $(OPENSCAD) $(STL_FLAGS) -D 'MODE="clash"' -o out/clash_$$a.stl assemblies/$$a.scad 2>/dev/null; \
	  v=$$($(PYTHON) scripts/stlinfo.py --mm3 out/clash_$$a.stl); \
	  if awk "BEGIN{exit !($$v > 0.01)}"; then echo "CLASH  $$a: $$v mm3, see out/clash_$$a.stl"; fail=1; \
	  else echo "ok     $$a ($$v mm3)"; rm -f out/clash_$$a.stl; fi; \
	done; exit $$fail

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

site:
	$(PYTHON) site/build.py

clean:
	rm -rf out
