module but_count (
    input clk,          
    input KEY0,           // reset
    input KEY1,           // inc
    input KEY2,           // dec
    output [6:0] HEX0     // 7-seg display
);

    wire reset_sig;
    wire inc_sig;
    wire dec_sig;
    reg [3:0] counter = 4'd0;
    reg key0_r = 1'b1, key0_2r = 1'b1;
    reg key1_r = 1'b1, key1_2r = 1'b1;
    reg key2_r = 1'b1, key2_2r = 1'b1;

    always @(posedge clk) begin
        key0_r  <= KEY0;
        key0_2r <= key0_r;

        key1_r  <= KEY1;
        key1_2r <= key1_r;

        key2_r  <= KEY2;
        key2_2r <= key2_r;
    end

    // assign reset_sig = key0_2r & ~key0_r;
    assign inc_sig   = key1_2r & ~key1_r;
    assign dec_sig   = key2_2r & ~key2_r;

    always @(posedge clk) begin
        if (!key0_2r) begin
            counter <= 4'd0;
        end else if (inc_sig) begin
            counter <= counter + 4'd1;
        end else if (dec_sig) begin
            counter <= counter - 4'd1;
        end
    end

    HEX_Decoder hex_inst (
        .bin(counter),
        .hex(HEX0)
    );

endmodule