module Task5_Adder (
    input clk,
    input KEY0,             // Кнопка сброса
    input KEY1,             // Кнопка сложения
    input [16:0] SW,        // SW[7:0] - 1-е слагаемое, SW[16:9] - 2-е слагаемое
    output [6:0] HEX2, HEX3,// Сумма
    output [6:0] HEX4, HEX5,// 1-е слагаемое
    output [6:0] HEX6, HEX7,// 2-е слагаемое
    output reg LEDG8        // Бит переполнения
);

    wire add_sig;
    reg [7:0] sum_reg;

    // Выделение одиночного импульса по нажатию кнопки сложения
    Button_Debouncer deb_add (
        .clk(clk),
        .btn_in(KEY1),
        .btn_out(add_sig)
    );

    // Логика сумматора
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            sum_reg <= 8'd0;
            LEDG8 <= 1'b0;
        end else if (add_sig) begin
            // 9-битное сложение для захвата переполнения
            {LEDG8, sum_reg} <= SW[7:0] + SW[16:9];
        end
    end

    // Дешифраторы для отображения первого слагаемого (SW[7:0])
    HEX_Decoder hex_a_low  (.bin(SW[3:0]),   .hex(HEX4));
    HEX_Decoder hex_a_high (.bin(SW[7:4]),   .hex(HEX5));

    // Дешифраторы для отображения второго слагаемого (SW[16:9])
    HEX_Decoder hex_b_low  (.bin(SW[12:9]),  .hex(HEX6));
    HEX_Decoder hex_b_high (.bin(SW[16:13]), .hex(HEX7));

    // Дешифраторы для отображения суммы (защелкнутый результат)
    HEX_Decoder hex_sum_low  (.bin(sum_reg[3:0]), .hex(HEX2));
    HEX_Decoder hex_sum_high (.bin(sum_reg[7:4]), .hex(HEX3));

endmodule