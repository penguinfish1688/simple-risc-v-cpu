`include "pc.v"
`timescale 1ns/100ps
module pc_tb;
    reg [31:0] next_address;
    reg rst;
    reg clk = 1;
    wire current_address;
    program_counter pc_tb(
        .next_addr(next_address),
        .clock(clk),
        .reset(rst),
        .current_addr(current_address)
    );

    always #0.5 begin
        clk = ~clk;
    end

    initial begin
        $dumpfile("pc_tb.vcd");
        $dumpvars(0, pc_tb);
        next_address = 32'h87654321;
        rst = 0;
        #0.8
        #1 next_address = 32'h00000001;
        #1 next_address = 32'h00000011;
        #1 rst = 1; next_address = 32'h00000111;
        #1 rst = 0; next_address = 32'h00001111;
        #1 $finish;
    end
endmodule
