`include "src/main_mem.v"
`timescale 1ns/100ps
module main_mem_tb;
    reg [31:0] read_addr1;
    reg [1:0]  read_size1;     // 10 = 4 bytes; 01 = 2 bytes; 00 = 1 bytes
    reg read_signed1;
    reg [31:0] read_addr2;
    reg [1:0]  read_size2;
    reg read_signed2;
    reg [31:0] write_addr;
    reg [31:0] write_data;
    reg [1:0]  write_size;    
    reg write_ctrl;           // Write when this bit is set.
    reg reset;
    reg clock = 1;
    wire reg [31:0] read_data1;
    wire reg [31:0] read_data2;
    memory4k main_mem_tb(
        .read_addr1(read_addr1),
        .read_size1(read_size1),
        .read_signed1(read_signed1),
        .read_addr2(read_addr2),
        .read_size2(read_size2),
        .read_signed2(read_signed2),
        .write_addr(write_addr),
        .write_data(write_data),
        .write_size(write_size),
        .write_ctrl(write_ctrl),
        .reset(reset),
        .clock(clock),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );
    always #0.5 begin
        clock = ~clock;
    end
    initial begin
        $dumpfile("main_mem_tb.vcd");
        $dumpvars(0, main_mem_tb);
        reset = 1;
        read_addr1 = 0;
        read_size1 = 2;            // it should read the reset valuea
        read_signed1 = 1;
        read_addr2 = 0;
        read_size2 = 2;
        read_signed2 = 1;
        write_addr = 0;
        write_data = 32'h87654321;
        write_size = 2;
        write_ctrl = 1;           // Nothing should be write and memory should be reset.
        
        #0.8
        #1 reset = 0; 
        #1 write_ctrl = 0;
        #1 write_ctrl = 1; write_data = 32'h12345678; // after this clock it will read it.
        #1 write_ctrl = 0; write_data = 32'h00000006; // after this clock nothing happen.
        #1 read_size1 = 1; read_size2 = 1;
        #1 read_size1 = 2; read_size2 = 2;
        #1 read_size1 = 3; read_size2 = 3;// this should show error
        #1 read_size1 = 0; read_size2 = 0;
        #1 read_addr1 = 0; read_addr2 = 3;
        #1 read_addr1 = 1; read_addr2 = 2;
        #1 read_addr1 = 2; read_addr2 = 1;
        #1 read_addr1 = 3; read_addr2 = 0;
        #1 write_ctrl = 1; write_data = 8'b11111111; write_addr = 0; write_size = 0; read_addr1 = 0; read_size1 = 0; read_signed1 = 0; // This should be 255
        #1 write_ctrl = 0; read_addr1 = 0; read_size1 = 0; read_signed1 = 1; // This should be -1
        #1 $finish;
    end
    
endmodule
