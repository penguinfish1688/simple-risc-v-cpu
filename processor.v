`include "pc.v"
`include "immediate_generator.v"
`include "main_mem.v"
`include "decoder.v"
`include "alu.v"
`include "branch_control.v"
`include "register_file.v"
module processor(
    input clock, 
    input reset
);

    // pc output
    wire [31:0] current_addr;

    // Decoder output
    wire [2:0] fmt;   // instuction format
    wire [3:0] aluop;        // ADD SUB...
    wire [1:0] alu_in1;
    wire [1:0] alu_in2;
    wire mem_write_ctrl;
    wire [1:0] mem_write_size;

    wire alu_write_reg;      // ALU write result to reg
    wire mem_write_reg;      // Memory write result to reg
    wire mem_read_signed1;    // Read value from memory sign extended?
    wire [1:0] mem_read_size1; // 8; 16; 32 bit
    wire is_branch;             // A branch instruction
    wire is_jal;                // A jal instruction
    wire is_jalr;               // A jalr instruction

    // ALU output
    wire [31:0] alu_output;
    // Wire from alu_output
    wire [31:0] mem_read_addr1;
    wire [31:0] mem_write_addr;
    assign mem_read_addr1 = alu_output;
    assign mem_write_addr = alu_output;

    // memory output
    wire [31:0] mem_read_data1;
    wire [31:0] instruction;

    // Wires from instruction
    wire [4:0] rs1_idx;
    wire [4:0] rs2_idx;
    wire [4:0] rd_idx;
    wire [2:0] func3;
    assign rs1_idx = instruction[19:15];
    assign rs2_idx = instruction[24:20];
    assign rd_idx = instruction[11:7];
    assign func3 = instruction[14:12];

    // Immediate generator output 
    wire [31:0] imm_val; // Immediate generator output
    // branch_control output
    wire [31:0] next_addr;
    wire [31:0] branch_addr;
    wire branch_ctrl;
    // register file output
    wire [31:0] rs1_val; // output of register file
    wire [31:0] rs2_val;
    wire [31:0] mem_write_data; // Store instructions write RS2 to memory
    assign mem_write_data = rs2_val;

    program_counter pc (
        .next_addr(next_addr), // current addr + 4
        .branch_addr(branch_addr), // when need_branch is set to 1 this addr is used
        .branch_ctrl(branch_ctrl),
        .clock(clock), 
        .reset(reset), 
        .current_addr(current_addr)
    );

    memory4k ram (
        .read_addr1(mem_read_addr1),
        .read_size1(mem_read_size1),
        .read_signed1(mem_read_signed1),
        .read_addr2(current_addr),
        .read_size2(2'b10),  // Always read 32 bit instruction
        .read_signed2(1'b0), // Instruction is unsigned
        .write_addr(mem_write_addr),
        .write_data(mem_write_data),
        .write_size(mem_write_size),
        .write_ctrl(mem_write_ctrl),
        .reset(reset),
        .clock(clock),
        .read_data1(mem_read_data1),
        .read_data2(instruction)
    );
    
    decoder decoder (
        .instruction(instruction),
        .fmt(fmt),                // instuction format
        .aluop(aluop),              // ADD SUB...
        .alu_in1(alu_in1),
        .alu_in2(alu_in2),
        .mem_write_ctrl(mem_write_ctrl),
        .mem_write_size(mem_write_size),
        .alu_write_reg(alu_write_reg),      // ALU write result to reg
        .mem_write_reg(mem_write_reg),      // Memory write result to reg
        .mem_read_signed(mem_read_signed1),    // Read value from memory sign extended?
        .mem_read_size(mem_read_size1),      // 8, 16, 32 bit
        .branch(is_branch),             // A branch instruction
        .jal(is_jal),                // A jal instruction
        .jalr(is_jalr)               // A jalr instruction
    );

    immediate_generator imm_gen (
        .instruction(instruction),
        .fmt(fmt),
        .immediate(imm_val)
    );

    alu alu (
        .aluop(aluop),
        .alu_in1(alu_in1),
        .alu_in2(alu_in2),
        .rs1(rs1_val),
        .rs2(rs2_val),
        .imm(imm_val),
        .pc(current_addr),
        .alu_output(alu_output)
    );

    branch_control branch_control (
        .pc(current_addr),
        .imm(imm_val),
        .rs1(rs1_val),
        .alu_output(alu_output),
        .branch_ctrl_func(func3),
        .is_branch(is_branch),  // Jump depends on branch_ctrl_func
        .is_jal(is_jal),        // always jump
        .is_jalr(is_jalr),      // always jump
        .next_addr(next_addr),
        .branch_addr(branch_addr), // The address of the branch destination
        .branch_ctrl(branch_ctrl)
    );
    
    register_file register_file (
        .clock(clock),
        .rd_idx(rd_idx),
        .alu_write_val(alu_output),
        .alu_write_ctrl(alu_write_reg),
        .mem_write_val(mem_read_data1),
        .mem_write_ctrl(mem_write_reg),
        .read_rs1_idx(rs1_idx),
        .read_rs1_val(rs1_val),
        .read_rs2_idx(rs2_idx),
        .read_rs2_val(rs2_val)
    );


    

endmodule