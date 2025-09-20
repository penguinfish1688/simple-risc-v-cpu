VC = iverilog
VC_OUT = ./a.out
VC_FLAGS = -o $(VC_OUT)
VSIM = vvp
VSIM_DUMP = ./dump.vcd
WF = gtkwave


.PHONY: all compile simulate show clean

all: compile simulate show

pc_tb.vcd: pc_tb.v
	$(VC) -o pc_tb.out $<
	$(VSIM) pc_tb.out
	$(WF) $@


processor_tb.vcd: processor_tb.v
	$(VC) -o processor_tb.out $<
	$(VSIM) processor_tb.out
	$(WF) $@


main_mem_tb.vcd: main_mem_tb.v
	$(VC) -o main_mem_tb.out $<
	$(VSIM) main_mem_tb.out
	$(WF) $@

compile:
	$(VC) $(VC_FLAGS) test_tb.v

simulate:
	$(VSIM) $(VC_OUT)

show:
	$(WF) $(VSIM_DUMP)

clean:
	rm -f *.out *.vcd

