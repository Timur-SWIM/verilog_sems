PROJECT = sem4

TOP = tb_sem4
SYNTH_TOP = sem4

RTL = $(wildcard rtl/*.v)
TB  = $(wildcard tb/*.v)

BUILD_DIR = build
SIM = $(BUILD_DIR)/sim
VCD = wave.vcd

SCHEM_DIR = $(BUILD_DIR)/schematic

NETLIST_RAW  = $(SCHEM_DIR)/$(PROJECT)_raw.json
NETLIST_JSON = $(SCHEM_DIR)/$(PROJECT).json
NETLIST_SVG  = $(SCHEM_DIR)/$(PROJECT).svg

FLAT_RAW  = $(SCHEM_DIR)/$(PROJECT)_flat_raw.json
FLAT_JSON = $(SCHEM_DIR)/$(PROJECT)_flat.json
FLAT_SVG  = $(SCHEM_DIR)/$(PROJECT)_flat.svg

NETLIST_SKIN = tools/netlistsvg_skin.svg

RTL_SCHEM   = $(SCHEM_DIR)/$(PROJECT)_rtl.svg
SYNTH_SCHEM = $(SCHEM_DIR)/$(PROJECT)_synth.svg
SYNTH_NETLIST = $(BUILD_DIR)/$(PROJECT)_synth.v

.PHONY: all check-tools lint sim wave verilator schematic schematic-flat \
        rtl-schematic datapath-schematic \
        synth clean

all: lint sim


# --------------------------------------------------
# External tool checks
# --------------------------------------------------

TOOLS = iverilog vvp verilator yosys node npm netlistsvg python3

check-tools:
	@status=0; \
	for tool in $(TOOLS); do \
		if command -v $$tool >/dev/null 2>&1; then \
			echo "[ok] $$tool: $$(command -v $$tool)"; \
		else \
			echo "[missing] $$tool (install it and ensure it is on PATH)"; \
			status=1; \
		fi; \
	done; \
	exit $$status


# --------------------------------------------------
# Verilator lint
# --------------------------------------------------

lint:
	verilator --lint-only \
		-Wall \
		-Wno-EOFNEWLINE \
		-Wno-DECLFILENAME \
		--language 1364-2005 \
		$(RTL)


# --------------------------------------------------
# Icarus simulation
# --------------------------------------------------

sim:
	mkdir -p $(BUILD_DIR)

	iverilog \
		-g2005 \
		-o $(SIM) \
		$(RTL) $(TB)

	vvp $(SIM)


# --------------------------------------------------
# GTKWave
# --------------------------------------------------

wave: sim
	gtkwave $(VCD)


# --------------------------------------------------
# Verilator simulation
# --------------------------------------------------

verilator:
	verilator \
		--binary \
		--trace \
		--timing \
		--language 1364-2005 \
		$(RTL) $(TB) \
		--top-module $(TOP)

	./obj_dir/V$(TOP)


# --------------------------------------------------
# netlistsvg: readable RTL JSON/SVG schematics
# --------------------------------------------------

schematic: $(NETLIST_SVG)

$(NETLIST_SVG): $(NETLIST_JSON) $(NETLIST_SKIN)
	netlistsvg $(NETLIST_JSON) --skin $(NETLIST_SKIN) -o $@
	python3 tools/svg_background.py $@
	@if command -v open >/dev/null 2>&1; then open $@ || true; fi

$(NETLIST_JSON): $(NETLIST_RAW) tools/clean_netlist.py
	python3 tools/clean_netlist.py $(NETLIST_RAW) $@

$(NETLIST_RAW): $(RTL)
	mkdir -p $(SCHEM_DIR)
	yosys -p "read_verilog $(RTL); prep -top $(SYNTH_TOP); write_json $@"

schematic-flat: $(FLAT_SVG)

$(FLAT_SVG): $(FLAT_JSON) $(NETLIST_SKIN)
	netlistsvg $(FLAT_JSON) --skin $(NETLIST_SKIN) -o $@
	python3 tools/svg_background.py $@
	@if command -v open >/dev/null 2>&1; then open $@ || true; fi

$(FLAT_JSON): $(FLAT_RAW) tools/clean_netlist.py
	python3 tools/clean_netlist.py $(FLAT_RAW) $@

$(FLAT_RAW): $(RTL)
	mkdir -p $(SCHEM_DIR)
	yosys -p "read_verilog $(RTL); prep -top $(SYNTH_TOP) -flatten; write_json $@"


# --------------------------------------------------
# Yosys: RTL schematic
# --------------------------------------------------
DOT_FLAGS = \
	-Gsplines=ortho \
	-Grankdir=LR \
	-Granksep=1.0 \
	-Gnodesep=0.4 \
	-Gpad=0.2

rtl-schematic:
	mkdir -p $(SCHEM_DIR)

	yosys -p " \
		read_verilog $(RTL); \
		hierarchy -check -top $(SYNTH_TOP); \
		proc; \
		opt; \
		show \
			-format dot \
			-prefix $(SCHEM_DIR)/$(PROJECT)_rtl \
			$(SYNTH_TOP); \
	"

	dot \
		$(DOT_FLAGS) \
		-Tsvg \
		$(SCHEM_DIR)/$(PROJECT)_rtl.dot \
		-o $(RTL_SCHEM)

	open $(RTL_SCHEM)

DATAPATH_SCHEM = $(SCHEM_DIR)/$(PROJECT)_datapath.svg

datapath-schematic:
	mkdir -p $(SCHEM_DIR)

	yosys -p " \
		read_verilog $(RTL); \
		hierarchy -check -top $(SYNTH_TOP); \
		proc; \
		flatten; \
		opt; \
		show \
			-format dot \
			-prefix $(SCHEM_DIR)/$(PROJECT)_datapath \
			$(SYNTH_TOP); \
	"

	dot \
		$(DOT_FLAGS) \
		-Tsvg \
		$(SCHEM_DIR)/$(PROJECT)_datapath.dot \
		-o $(DATAPATH_SCHEM)

	open $(DATAPATH_SCHEM)

# --------------------------------------------------
# Yosys: generic synthesis
# --------------------------------------------------

synth:
	mkdir -p $(BUILD_DIR)

	yosys -p " \
		read_verilog $(RTL); \
		hierarchy -check -top $(SYNTH_TOP); \
		synth -top $(SYNTH_TOP) -flatten; \
		stat; \
		write_verilog -noattr $(SYNTH_NETLIST); \
	"

# --------------------------------------------------
# Yosys: synthesized schematic
#
# Полный generic synthesis + flatten
# --------------------------------------------------

synth-schematic:
	mkdir -p $(SCHEM_DIR)

	yosys -p " \
		read_verilog $(RTL); \
		hierarchy -check -top $(SYNTH_TOP); \
		synth -top $(SYNTH_TOP) -flatten; \
		stat; \
		show \
			-viewer none \
			-format svg \
			-prefix $(SCHEM_DIR)/$(PROJECT)_synth \
			$(SYNTH_TOP); \
	"

	open $(SYNTH_SCHEM)


# --------------------------------------------------
# Clean
# --------------------------------------------------

clean:
	rm -rf $(BUILD_DIR)
	rm -rf obj_dir
	rm -f $(VCD)
