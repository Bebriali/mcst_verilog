module Task1_Counter (
    input clk,          
    input KEY0,           // reset
    input KEY1,           // inc
    input KEY2,           // dec
    output [6:0] HEX0     // 7-seg display
);

    wire inc_sig;
    wire dec_sig;
    reg [3:0] counter;

    Button_Debouncer deb_inc (
        .clk(clk),
        .btn_in(KEY1),
        .btn_out(inc_sig)
    );

    Button_Debouncer deb_dec (
        .clk(clk),
        .btn_in(KEY2),
        .btn_out(dec_sig)
    );

    // counter logic
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            counter <= 4'd0;       // Сброс в 0
        end else begin
            if (inc_sig) 
                counter <= counter + 1'b1;
            else if (dec_sig) 
                counter <= counter - 1'b1;
        end
    end

    HEX_Decoder hex_inst (
        .bin(counter),
        .hex(HEX0)
    );

endmodule