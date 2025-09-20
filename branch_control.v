module branch_control (
    input [31:0] pc,
    input [31:0] imm,
    input [31:0] rs1,
    input [31:0] alu_output,
    input [2:0] branch_ctrl_func,
    input is_branch,
    input is_jal,
    input is_jalr,
    output reg [31:0] next_addr, // current address + 4
    output reg [31:0] branch_addr,
    output reg branch_ctrl
);
    

    // Branch func3
    parameter BEQ =   3'h0;
    parameter BNE =   3'h1;
    parameter BLT =   3'h4;
    parameter BGE =   3'h5;
    parameter BLTU =  3'h6;
    parameter BGET =  3'h7;

    always @(*) begin
        branch_ctrl = 0;
        next_addr = pc + 4;
        if (is_branch == 1) begin
            case (branch_ctrl_func)
                BEQ:
                    branch_ctrl = (alu_output == 0)? 1: 0;
                BNE:
                    branch_ctrl = (alu_output != 0)? 1: 0;
                BLT:
                    branch_ctrl = (alu_output != 0)? 1: 0;
                BGE:
                    branch_ctrl = (alu_output == 0)? 1: 0;
                BLTU:
                    branch_ctrl = (alu_output != 0)? 1: 0;
                BGET:
                    branch_ctrl = (alu_output == 0)? 1: 0;
            endcase
            branch_addr = pc + imm;
        end else if (is_jal) begin
            branch_ctrl = 1;
            branch_addr = pc + imm;
        end else if (is_jalr) begin
            branch_ctrl = 1;
            branch_addr = rs1 + imm;
        end
    end

endmodule