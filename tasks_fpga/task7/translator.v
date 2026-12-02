module Task7_BaseConverter (
    input clk,              // Тактовый сигнал 50 МГц
    input KEY0,             // Кнопка сброса
    input KEY1,             // Кнопка выполнения операции перевода
    input [7:0] SW,         // 8 переключателей для исходного числа
    output [7:0] LEDR,      // Линейка красных светодиодов
    output [6:0] HEX4, HEX5,// Индикаторы 16-ричного представления
    output [6:0] HEX6, HEX7,// Индикаторы 10-тичного представления
    output reg LEDG8        // Бит переполнения (> 99)
);

    wire conv_sig;
    reg [7:0] reg_data;
    
    // Прямой вывод состояния переключателей на красные светодиоды
    assign LEDR = SW;

    // Выделение одиночного импульса по нажатию кнопки перевода
    Button_Debouncer deb_conv (
        .clk(clk),
        .btn_in(KEY1),
        .btn_out(conv_sig)
    );

    // Регистр для хранения числа после нажатия кнопки
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            reg_data <= 8'd0;
            LEDG8 <= 1'b0;
        end else if (conv_sig) begin
            reg_data <= SW;
            // Если число больше 99, зажигаем бит переполнения
            LEDG8 <= (SW > 8'd99) ? 1'b1 : 1'b0; 
        end
    end

    // --- Шестнадцатеричное представление ---
    // Младшая тетрада числа
    HEX_Decoder hex_hex0 (.bin(reg_data[3:0]), .hex(HEX4));
    // Старшая тетрада числа
    HEX_Decoder hex_hex1 (.bin(reg_data[7:4]), .hex(HEX5));

    // --- Десятичное представление (Binary to BCD) ---
    reg [3:0] bcd_tens, bcd_ones;
    
    always @(*) begin
        // Встроенные операции деления и остатка для 8-битных чисел 
        // эффективно синтезируются САПР (Quartus) в комбинационную логику.
        bcd_tens = (reg_data % 100) / 10;
        bcd_ones = reg_data % 10;
    end

    // Десятки десятичного представления
    HEX_Decoder hex_dec1 (.bin(bcd_tens), .hex(HEX7));
    // Единицы десятичного представления
    HEX_Decoder hex_dec0 (.bin(bcd_ones), .hex(HEX6));

endmodule