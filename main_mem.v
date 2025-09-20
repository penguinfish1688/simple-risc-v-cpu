module memory4k(
    input [31:0] read_addr1,
    input [1:0]  read_size1,     // 10 = 4 bytes, 01 = 2 bytes, 00 = 1 bytes
    input read_signed1,
    input [31:0] read_addr2,
    input [1:0]  read_size2,
    input read_signed2,
    input [31:0] write_addr,
    input [31:0] write_data,
    input [1:0]  write_size,    
    input write_ctrl,           // Write when this bit is set.
    input reset,
    input clock,
    output reg [31:0] read_data1,
    output reg [31:0] read_data2
);
    reg [7:0] memory [4095:0];
    always @(posedge clock) begin
        if (reset == 1) begin

            // addi x2, x0, 7 (00700113)
            memory[0] = 8'h13;
            memory[1] = 8'h01;
            memory[2] = 8'h70;
            memory[3] = 8'h00;

            // addi x3, x0, 5 (00500193)
            memory[4] = 8'h93;
            memory[5] = 8'h01;
            memory[6] = 8'h50;
            memory[7] = 8'h00;

            // sub  x1, x2, x3 (403100b3)
            memory[8]  = 8'hB3;
            memory[9]  = 8'h00;
            memory[10] = 8'h31;
            memory[11] = 8'h40;

            // add  x3, x2, x1 (001101b3)
            memory[12]  = 8'hB3;
            memory[13]  = 8'h01;
            memory[14] = 8'h11;
            memory[15] = 8'h00;
            
            // sw   x3, 1024(x1) (4030a023) (r3 is at rs2, r1 is at rs1) save 9 at 1026
            memory[16] = 8'h23;
            memory[17] = 8'hA0;
            memory[18] = 8'h30;
            memory[19] = 8'h40;
            
            // lw   x2, 1026(x0) (40202103); read 9 from 1026 to r2
            memory[20] = 8'h03;
            memory[21] = 8'h21;
            memory[22] = 8'h20;
            memory[23] = 8'h40;

            // jalr x4, 512(x0) (20000267); r4 should be 28, pc = 512
            memory[24] = 8'h67;
            memory[25] = 8'h02;
            memory[26] = 8'h00;
            memory[27] = 8'h20;
            
            // jal  x4, 8       (0080026f)   r4 = 32, pc jump to 36
            memory[28] = 8'h6f;
            memory[29] = 8'h02;
            memory[30] = 8'h80;
            memory[31] = 8'h00;
            
            // bge  x4, x0, -8  (FE025CE3) pc jump to 28
            memory[36] = 8'he3;
            memory[37] = 8'h5c;
            memory[38] = 8'h02;
            memory[39] = 8'hfe;

            // addi x3, x0, 28 (01c00193) -> r3 = 28
            memory[512] = 8'h93;
            memory[513] = 8'h01;
            memory[514] = 8'hc0;
            memory[515] = 8'h01;

            // jalr x4, 0(x3) (00018267)-> r4 = 520, pc jump to 28
            memory[516] = 8'h67;
            memory[517] = 8'h82;
            memory[518] = 8'h01;
            memory[519] = 8'h00;

            /*
            memory[3:0] = {12'b000000000111, 5'b00000, 3'b000, 5'b00010, 7'b0010011}; //     ADDI r2 r0 7
            memory[7:4] = {12'b00000000 0101, 5'b0000 0, 3'b000, 5'b0001 1, 7'b001 0011}; //     ADDI r3 r0 5
            memory[11:8] = {7'b0100 000, 5'b0 0011, 5'b0001 0, 3'b000, 5'b0000 1, 7'b011 0011}; // SUB r1 r2 r3  ;r1 should be 2
            memory[15:12] = {7'b0000 000, 5'b0 0001, 5'b0001 0, 3'b000, 5'b0001 1, 7'b011 0011}; // ADD r3 r2 r1  ; r3 should be 9
            memory[19:16] = {7'b0100 000, 5'b0 0011, 5'b0000 1, 3'b010, 5'b0000 0, 7'b010 0011}; // SH r3 1024(r1)  ; 1026 should be 9
            memory[23:20] = {12'b01000000 0010, 5'b0000 0, 3'b010, 5'b0001 0, 7'b000 0011}; // LW r2 1026(r0)  ; r2 should be 9
            addi x2, x0, 7
            addi x3, x0, 5
            sub  x1, x2, x3
            add  x3, x2, x1
            sw   x3, 1024(x1)
            lw   x2, 1026(x0)
            jalr x4, 512(x0)
            jal  x4, 8 
            bge  x4, x0, -8 {7'b1111 111, 5'b0 0000, 5'b0010 0, 3'b101, 5'b1100 1, 7'b110 0011}
            addi x3, x0, 28 
            jalr x4, 0(x3)
            -8 = 0xFF8
            00700113
            00500193
            403100b3
            001101b3
            4030a023
            40202103
            20000267
            fedff26f
            00024463
            fd5ff06f
            01c00193
            00018267
            */
        end else if (write_ctrl == 1) begin
            if (write_size == 2) begin // 4 bytes
                memory[write_addr] <= write_data[7:0];
                memory[write_addr+1] <= write_data[15:8];
                memory[write_addr+2] <= write_data[23:16];
                memory[write_addr+3] <= write_data[31:24];
            end 
            else if (write_size == 1) begin // 2 bytes
                memory[write_addr] <= write_data[7:0];
                memory[write_addr+1] <= write_data[15:8];
            end 
            else if (write_size == 0) begin // 1 byte
                memory[write_addr] <= write_data[7:0];
            end 
            else begin
                memory[write_addr] = 8'bxxxxxxxx;
                read_data1 = 32'hxxxxxxxx;
                read_data2 = 32'hxxxxxxxx;
            end
        end
    end

    always @(*) begin
        if (read_size1 == 2) begin
            read_data1 = {memory[read_addr1+3], memory[read_addr1+2], memory[read_addr1+1], memory[read_addr1]};
        end 
        else if (read_size1 == 1) begin
            if (read_signed1)
                read_data1 = {{16{memory[read_addr1+1][7]}}, memory[read_addr1+1], memory[read_addr1]};
            else
                read_data1 = {16'b0, memory[read_addr1+1], memory[read_addr1]};
        end 
        else if (read_size1 == 0) begin
            if (read_signed1)
                read_data1 = {{24{memory[read_addr1][7]}}, memory[read_addr1]};
            else
                read_data1 = {24'b0, memory[read_addr1]};
        end
        else begin
            read_data1 = {32{1'bx}};
        end
    end

    always @(*) begin
        if (read_size2 == 2) begin
            read_data2 = {memory[read_addr2+3], memory[read_addr2+2], memory[read_addr2+1], memory[read_addr2]};
        end 
        else if (read_size2 == 1) begin
            if (read_signed2)
                read_data2 = {{16{memory[read_addr2+1][7]}}, memory[read_addr2+1], memory[read_addr2]};
            else
                read_data2 = {16'b0, memory[read_addr2+1], memory[read_addr2]};
        end 
        else if (read_size2 == 0) begin
            if (read_signed2)
                read_data2 = {{24{memory[read_addr2][7]}}, memory[read_addr2]};
            else
                read_data2 = {24'b0, memory[read_addr2]};
        end
        else begin
            read_data2 = {32{1'bx}};
        end
    end
    
endmodule