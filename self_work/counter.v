module counter (
    input clk,
    input reset,
    output reg [2:0] count
);

always @(posedge clk) begin
    if (reset) begin
        count <= 3'd0;
    end else begin
        if (count == 3'd6) begin
            count <= 3'd0;
        end else begin
            count <= count + 1'b1;
        end
    end
end

endmodule