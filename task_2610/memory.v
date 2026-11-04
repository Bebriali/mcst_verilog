module ram_memory #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 256,
    parameter ADDR_WIDTH = $clog2(DEPTH)
)(
    input wire clk,
    input wire we,
    input wire [ADDR_WIDTH-1:0] waddr,
    input wire [DATA_WIDTH-1:0] din,
    input wire re,
    input wire [ADDR_WIDTH-1:0] raddr,
    output reg [DATA_WIDTH-1:0] dout
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    always @(posedge clk) begin
        if (re) begin
            dout <= mem[raddr];
        end
        if (we) begin
            mem[waddr] <= din;
        end
    end

endmodule