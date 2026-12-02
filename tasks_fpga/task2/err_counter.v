module err_counter (
    input clk,            // Тактовый сигнал (50 MHz)
    input KEY0,           // Кнопка сброса
    input KEY1,           // Кнопка инкремента
    input KEY2,           // Кнопка декремента
    output reg [8:0] LEDR // Линейка светодиодов (LEDR0 - LEDR8)
);

    wire inc_sig;
    wire dec_sig;
    reg [2:0] counter;    // 3-разрядный циклический счетчик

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

    // Логика 3-разрядного реверсивного счетчика
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            counter <= 3'd0;
        end else begin
            if (inc_sig) 
                counter <= counter + 1'b1;
            else if (dec_sig) 
                counter <= counter - 1'b1;
        end
    end

    // Преобразование значения счетчика в позиционный код (счетчик-столбик)
    always @(*) begin
        // Сдвиг единицы на значение счетчика минус 1 формирует "столбик"
        // Пример: counter = 3 -> (1 << 3) - 1 = 8 - 1 = 7 (двоичное 000000111)
        LEDR = (9'b1 << counter) - 1'b1; 
    end

endmodule