module decoder(
    input [31:0] instruction,
    output reg [2:0] fmt,   // instuction format
    output reg [3:0] aluop,        // ADD SUB...
    output reg [1:0] alu_in1,
    output reg [1:0] alu_in2,
    output reg mem_write_ctrl,
    output reg [1:0] mem_write_size,
    output reg alu_write_reg,      // ALU write result to reg
    output reg mem_write_reg,      // Memory write result to reg
    output reg mem_read_signed,    // Read value from memory sign extended?
    output reg [1:0] mem_read_size, // 8, 16, 32 bit
    output reg branch,             // A branch instruction
    output reg jal,                // A jal instruction
    output reg jalr               // A jalr instruction
);
    // Format Type
    parameter Rtype = 3'd0;
    parameter Itype = 3'd1;
    parameter Stype = 3'd2;
    parameter Btype = 3'd3;
    parameter Utype = 3'd4;
    parameter Jtype = 3'd5;
    // Opcode type
    parameter INTOP =     7'b0110011;
    parameter IMMOP =     7'b0010011;
    parameter LOADOP =    7'b0000011;
    parameter STOREOP =   7'b0100011;
    parameter BRANCHOP =  7'b1100011;
    parameter JALOP =     7'b1101111;
    parameter JALROP =    7'b1100111;
    parameter LUIOP =     7'b0110111;
    parameter AUIPCOP =   7'b0010111;
    parameter ENVOP =     7'b1110011;  // Environment Call and Break 
    // Alu input source
    parameter RS1 = 2'b00;
    parameter RS2 = 2'b01;
    parameter IMM = 2'b10;
    parameter PC =  2'b11;
    // Alu operation
    parameter ADD =   4'b0000;
    parameter SUB =   4'b0001;
    parameter XOR =   4'b0010;
    parameter OR =    4'b0011;
    parameter AND =   4'b0100;
    parameter SLL =   4'b0101;
    parameter SRL =   4'b0110;
    parameter SRA =   4'b0111;
    parameter SLT =   4'b1000;
    parameter SLTU =  4'b1001;
    parameter ADD4 =  4'b1010; // alu_in1 + 4
    parameter UIMM =  4'b1011; // alu_in1 << 12
    parameter AUIMM = 4'b1100; // alu_in1 + (alu_in2) << 12
    // Memory read size
    parameter BYTE =  2'b00;
    parameter WORD =  2'b01;
    parameter DWORD = 2'b10;
    // Branch func3
    parameter BEQ =   3'h0;
    parameter BNE =   3'h1;
    parameter BLT =   3'h4;
    parameter BGE =   3'h5;
    parameter BLTU =  3'h6;
    parameter BGEU =  3'h7;

    // 1. ALU type, operand 2. write_reg, reg, mem_write_ctrl, type
    wire [6:0] opcode = instruction[6:0];
    wire [2:0] func3  = instruction[14:12];
    wire [6:0] func7  = instruction[31:25];
    wire [4:0] rd     = instruction[11:7];
    wire [4:0] rs1    = instruction[19:15];
    wire [4:0] rs2    = instruction[24:20];
    always @(*) begin
        mem_write_ctrl = 0;
        alu_write_reg = 0;
        mem_write_reg = 0;
        branch = 0;
        jal = 0;
        jalr = 0;
        case (opcode)
            INTOP: begin
                alu_in1 = RS1;
                alu_in2 = RS2;
                fmt = Rtype;
                alu_write_reg = 1;
                case (func3)
                    3'h0: begin
                        if (func7 == 7'h00)
                            aluop = ADD;
                        else if (func7 == 7'h20)
                            aluop = SUB;
                    end
                    3'h1:
                        if (func7 == 7'h00)
                            aluop = SLL;
                    3'h2:
                        if (func7 == 7'h00)
                            aluop = SLT;
                    3'h3:
                        if (func7 == 7'h00)
                            aluop = SLTU;
                    3'h4:
                        if (func7 == 7'h00)
                            aluop = XOR;
                    3'h5: begin
                        if (func7 == 7'h00)
                            aluop = SRL;
                        else if (func7 == 7'h20);
                            aluop = SRA;
                    end
                    3'h6:
                        if (func7 == 7'h00)
                            aluop = OR;
                    3'h7:
                        if (func7 == 7'h00)
                            aluop = AND;
                endcase
            end
            IMMOP: begin
                alu_in1 = RS1;
                alu_in2 = IMM;
                alu_write_reg = 1;
                fmt = Itype;
                case (func3)
                    3'h0:
                        aluop = ADD;
                    3'h1:
                        if (func7 == 7'h00)
                            aluop = SLL;
                    3'h2:
                        aluop = SLT;
                    3'h3:
                        aluop = SLTU;
                    3'h4:
                        aluop = XOR;
                    3'h5: begin
                        if (func7 == 7'h00)
                            aluop = SRL;
                        else if (func7 == 7'h20)
                            aluop = SRA;
                    end
                    3'h6:
                        aluop = OR;
                    3'h7:
                        aluop = AND;
                endcase
            end
            LOADOP: begin
                alu_in1 = RS1;
                alu_in2 = IMM;
                aluop = ADD;
                fmt = Itype;
                mem_write_reg = 1;
                case (func3)
                    3'h0: begin
                        mem_read_signed = 1;
                        mem_read_size = BYTE;
                    end
                        
                    3'h1: begin
                        mem_read_signed = 1;
                        mem_read_size = WORD;
                    end
                    3'h2: begin
                        mem_read_signed = 1;
                        mem_read_size = DWORD;
                    end
                    3'h4: begin
                        mem_read_signed = 0;
                        mem_read_size = BYTE;
                    end
                    3'h5: begin
                        mem_read_signed = 0;
                        mem_read_size = WORD;
                    end
                endcase
            end
            STOREOP: begin
                alu_in1 = RS1;
                alu_in2 = IMM;
                aluop = ADD;
                fmt = Stype;
                mem_write_ctrl = 1;
                case (func3)
                    3'h0:
                        mem_write_size = BYTE;
                    3'h1:
                        mem_write_size = WORD;
                    3'h2:
                        mem_write_size = DWORD;
                endcase
            end
            BRANCHOP: begin
                fmt = Btype;
                branch = 1;
                case (func3)
                    BEQ: begin // Branch if 0
                        alu_in1 = RS1;
                        alu_in2 = RS2;
                        aluop = SUB;
                    end
                    BNE: begin // Branch if not 0
                        alu_in1 = RS1;
                        alu_in2 = RS2;
                        aluop = SUB;
                    end
                    BLT: begin // Branch if not 0 (1)
                        alu_in1 = RS1;
                        alu_in2 = RS2;
                        aluop = SLT;
                    end
                    BGE: begin // Branch if 0
                        alu_in1 = RS1;
                        alu_in2 = RS2;
                        aluop = SLT;
                    end
                    BLTU: begin // Branch if not 0 (1)
                        alu_in1 = RS1;
                        alu_in2 = RS2;
                        aluop = SLTU;
                    end
                    BGEU: begin // Branch if 0
                        alu_in1 = RS1;
                        alu_in2 = RS2;
                        aluop = SLTU;
                    end
                endcase
            end
            JALOP: begin
                alu_in1 = PC;
                alu_in2 = PC;
                aluop = ADD4;
                alu_write_reg = 1;
                fmt = Jtype;
                jal = 1;  
            end
            JALROP: begin
                alu_in1 = PC;
                alu_in2 = PC;
                aluop = ADD4;
                alu_write_reg = 1;
                fmt = Itype;
                jalr = 1;
            end
            LUIOP: begin
                alu_in1 = IMM;
                alu_in2 = IMM;
                aluop = UIMM;
                alu_write_reg = 1;
                fmt = Utype;
            end
            AUIPCOP: begin
                alu_in1 = PC;
                alu_in2 = IMM;
                aluop = AUIMM;
                alu_write_reg = 1;
                fmt = Utype;
            end
            ENVOP: begin
                // OS related stuff
            end
        endcase
    end
    
endmodule