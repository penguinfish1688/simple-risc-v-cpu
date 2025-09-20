// suppose we have 4kb of RAM
module program_counter(
    input [31:0] next_addr,
    input [31:0] branch_addr,
    input branch_ctrl,
    input clock,
    input reset,
    output reg [31:0] current_addr
);
    always @(posedge clock) begin
        if (reset)
            current_addr <= 0;
        else begin
            if (branch_ctrl == 0)
                current_addr <= next_addr;
            else
                current_addr <= branch_addr;
        end
    end

endmodule