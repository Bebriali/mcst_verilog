module Button_Debouncer (
    input clk,          // default clock signal
    input btn_in,
    output reg btn_out  // Single pulse when button is pressed
);
    reg [15:0] count;
    reg btn_state;
    reg btn_prev;

    always @(posedge clk) begin
        if (btn_in == 1'b0 && count < 16'hFFFF) begin
            count <= count + 1'b1;
        end else if (btn_in == 1'b1) begin
            count <= 0;
        end
        
        if (count == 16'hFFFE) btn_state <= 1'b1;
        else if (count == 0)   btn_state <= 1'b0;

        btn_prev <= btn_state;
        // generating a single pulse when button is pressed
        btn_out <= btn_state & ~btn_prev; 
    end
endmodules