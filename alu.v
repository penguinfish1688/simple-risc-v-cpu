module alu (
    input [3:0] aluop,
    input [1:0] alu_in1,
    input [1:0] alu_in2,
    input [31:0] rs1,
    input [31:0] rs2,
    input [31:0] imm,
    input [31:0] pc,
    output reg [31:0] alu_output
);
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

    reg [31:0] alu_oprand1;
    reg [31:0] alu_oprand2;
    always @(*) begin
        case (alu_in1)
            RS1:
                alu_oprand1 = rs1;
            RS2:
                alu_oprand1 = rs2;
            IMM:
                alu_oprand1 = imm;
            PC:
                alu_oprand1 = pc;
        endcase

        case (alu_in2)
            RS1:
                alu_oprand2 = rs1;
            RS2:
                alu_oprand2 = rs2;
            IMM:
                alu_oprand2 = imm;
            PC:
                alu_oprand2 = pc;
        endcase

        case (aluop)
            ADD:
                alu_output = alu_oprand1 + alu_oprand2;
            SUB:
                alu_output = alu_oprand1 - alu_oprand2;
            XOR:
                alu_output = alu_oprand1 ^ alu_oprand2;
            OR:
                alu_output = alu_oprand1 | alu_oprand2;
            AND:
                alu_output = alu_oprand1 & alu_oprand2;
            SLL:
                alu_output = alu_oprand1 << alu_oprand2;
            SRL:
                alu_output = alu_oprand1 >> alu_oprand2;
            SRA:
                alu_output = $signed(alu_oprand1) >>> alu_oprand2;
            SLT:
                alu_output = ($signed(alu_oprand1) < $signed(alu_oprand2))? 1: 0;
            SLTU:
                alu_output = (alu_oprand1 < alu_oprand2)? 1: 0;
            ADD4:
                alu_output = alu_oprand1 + 4;
            UIMM:
                alu_output = alu_oprand1 << 12;
            AUIMM:
                alu_output = alu_oprand1 + (alu_oprand2 << 12);
        endcase
    end

endmodule