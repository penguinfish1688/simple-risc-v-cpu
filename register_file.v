module register_file (
    input clock,
    input [4:0] rd_idx,
    input [31:0] alu_write_val,
    input alu_write_ctrl,
    input [31:0] mem_write_val,
    input mem_write_ctrl,
    input [4:0] read_rs1_idx,
    input [4:0] read_rs2_idx,
    output [31:0] read_rs1_val,
    output [31:0] read_rs2_val
);
    reg [31:0] registers [31:0];
    assign read_rs1_val = (read_rs1_idx == 5'b00000) ? 32'b0 : registers[read_rs1_idx];
    assign read_rs2_val = (read_rs2_idx == 5'b00000) ? 32'b0 : registers[read_rs2_idx];

    always @(posedge clock) begin
        if (alu_write_ctrl == 1) begin
            registers[rd_idx] <= alu_write_val;
        end else if (mem_write_ctrl == 1) begin
            registers[rd_idx] <= mem_write_val;
        end
    end

endmodule