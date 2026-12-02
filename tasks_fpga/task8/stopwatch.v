module Task8_Stopwatch (
    input clk,              // Тактовый сигнал 50 МГц
    input KEY0,             // Кнопка сброса (асинхронная)
    input KEY1,             // Кнопка START-STOP
    output [6:0] HEX1,      // Индикатор десятых долей секунды
    output [6:0] HEX2, HEX3 // Индикаторы секунд
);

    wire start_stop_sig;
    reg running_state;

    // Выделение одиночного импульса для кнопки START-STOP
    Button_Debouncer deb_ss (
        .clk(clk),
        .btn_in(KEY1),
        .btn_out(start_stop_sig)
    );

    // Триггер запуска/остановки секундомера
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            running_state <= 1'b0;
        end else if (start_stop_sig) begin
            running_state <= ~running_state; // Инверсия состояния (старт <-> стоп)
        end
    end

    // Счетчики времени
    reg [22:0] tick_counter; // Счетчик для делителя частоты
    reg [3:0] tenths;        // Десятые доли (0-9)
    reg [3:0] sec_ones;      // Единицы секунд (0-9)
    reg [3:0] sec_tens;      // Десятки секунд (0-5)

    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            tick_counter <= 23'd0;
            tenths       <= 4'd0;
            sec_ones     <= 4'd0;
            sec_tens     <= 4'd0;
        end else if (running_state) begin
            // 50 МГц / 10 Гц = 5 000 000 тактов (0.1 секунды)
            if (tick_counter == 23'd4_999_999) begin
                tick_counter <= 23'd0;
                
                if (tenths == 4'd9) begin
                    tenths <= 4'd0;
                    
                    if (sec_ones == 4'd9) begin
                        sec_ones <= 4'd0;
                        
                        if (sec_tens == 4'd5) begin
                            sec_tens <= 4'd0; // Сброс после 59.9 сек
                        end else begin
                            sec_tens <= sec_tens + 1'b1;
                        end
                    end else begin
                        sec_ones <= sec_ones + 1'b1;
                    end
                end else begin
                    tenths <= tenths + 1'b1;
                end
            end else begin
                tick_counter <= tick_counter + 1'b1;
            end
        end
    end

    // Подключение дешифраторов для вывода на 7-сегментные индикаторы
    HEX_Decoder hex_t  (.bin(tenths),   .hex(HEX1));
    HEX_Decoder hex_s0 (.bin(sec_ones), .hex(HEX2));
    HEX_Decoder hex_s1 (.bin(sec_tens), .hex(HEX3));

endmodule