module hex_num (
    input  wire       clk,
    input  wire       button,
    output wire [6:0] seven_seg,
    output wire       digit1,
    output wire       digit2,
    output wire       digit3,
    output wire       digit4
);

    reg [3:0] num = 4'd0;
    reg butt_r = 1'b1;
    reg butt_2r = 1'b1;
    wire push;
	 
	     reg [17:0] boot_cnt = 18'd0;
	wire       armed = (boot_cnt == 18'd250_000); // ~5 мс при 48 МГц
	
	reg [19:0] cooldown = 20'd0;
    wire       can_step = armed && (cooldown == 20'd0);
	 

    always @(posedge clk) begin
        butt_r  <= button;
        butt_2r <= butt_r;
    end

    assign push = butt_2r & ~butt_r;



	always @(posedge clk) begin
		 if (!armed)
			  boot_cnt <= boot_cnt + 18'd1;
		 else if (push)
			  num <= num + 4'd1;
	end

    // На этой плате сегменты активны высоким уровнем (active HIGH)
    assign seven_seg =  (num == 4'h0) ? 7'b0111111 :
                        (num == 4'h1) ? 7'b0000110 :
                        (num == 4'h2) ? 7'b1011011 :
                        (num == 4'h3) ? 7'b1001111 :
                        (num == 4'h4) ? 7'b1100110 :
                        (num == 4'h5) ? 7'b1101101 :
                        (num == 4'h6) ? 7'b1111101 :
                        (num == 4'h7) ? 7'b0000111 :
                        (num == 4'h8) ? 7'b1111111 :
                        (num == 4'h9) ? 7'b1101111 :
                        (num == 4'hA) ? 7'b1110111 :
                        (num == 4'hB) ? 7'b1111100 :
                        (num == 4'hC) ? 7'b0111001 :
                        (num == 4'hD) ? 7'b1011110 :
                        (num == 4'hE) ? 7'b1111001 :
                                        7'b1110001; // для 4'hF

    // Разряды индикатора активны низким уровнем (active LOW): включаем digit1
    assign digit1 = 1'b0;
    assign digit2 = 1'b1;
    assign digit3 = 1'b1;
    assign digit4 = 1'b1;

endmodule