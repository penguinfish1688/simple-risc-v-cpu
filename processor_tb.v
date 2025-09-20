`include "processor.v"
`timescale 1ns/100ps
module processor_tb;
    reg clock = 1;
    reg reset = 1;
    always #0.5 begin
        clock = ~clock;
    end
    processor cpu (
        .clock(clock),
        .reset(reset)
    );
    initial begin
        $dumpfile("processor_tb.vcd");
        $dumpvars(0, cpu);
        #0.8 reset = 0;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1;
        #1 $finish;
    end
endmodule