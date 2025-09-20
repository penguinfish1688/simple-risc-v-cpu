module immediate_generator (
    input [31:0] instruction,
    input [2:0] fmt,
    output reg [31:0] immediate
);
    // Format Type
    parameter Rtype = 3'd0;
    parameter Itype = 3'd1;
    parameter Stype = 3'd2;
    parameter Btype = 3'd3;
    parameter Utype = 3'd4;
    parameter Jtype = 3'd5;

    always @(*) begin
        case (fmt)
            Itype:
                immediate = {{20{instruction[31]}}, instruction[31:20]};
            Stype:
                immediate = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            Btype:
                immediate = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0}; 
            Utype:
                immediate = {{12{instruction[31]}}, instruction[31:12]};
            Jtype:
                immediate = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0};
        endcase
    end
endmodule