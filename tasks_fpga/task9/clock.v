module Task9_Clock (
    input clk,              // Базовый тактовый сигнал 50 МГц
    input KEY0,             // Сброс (установка времени в 00:00:00)
    input KEY1,             // MODE: переключение режима (ход / настройка)
    input KEY2,             // NEXT: выбор параметра для настройки
    input KEY3,             // INCR: инкремент выбранного значения
    output [6:0] HEX2, HEX3,// Индикаторы секунд
    output [6:0] HEX4, HEX5,// Индикаторы минут
    output [6:0] HEX6, HEX7 // Индикаторы часов
);

    wire mode_sig, next_sig, incr_sig;
    
    // Модули подавления дребезга для кнопок управления
    Button_Debouncer deb_mode (.clk(clk), .btn_in(KEY1), .btn_out(mode_sig));
    Button_Debouncer deb_next (.clk(clk), .btn_in(KEY2), .btn_out(next_sig));
    Button_Debouncer deb_incr (.clk(clk), .btn_in(KEY3), .btn_out(incr_sig));

    reg mode;            // 0 - Режим хода времени, 1 - Режим настройки
    reg [1:0] set_state; // 0 - Секунды, 1 - Минуты, 2 - Часы
    
    reg [5:0] sec, min;  // Регистры секунд и минут (0-59)
    reg [4:0] hour;      // Регистр часов (0-23)
    
    reg [25:0] tick_1hz; // Счетчик для получения частоты 1 Гц (1 секунда)

    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            // Асинхронный сброс всех регистров
            mode <= 0;
            set_state <= 0;
            sec <= 0;
            min <= 0;
            hour <= 0;
            tick_1hz <= 0;
        end else begin
            // Переключение режима по нажатию MODE
            if (mode_sig) mode <= ~mode;
            
            if (mode) begin
                // --- РЕЖИМ НАСТРОЙКИ ---
                // Переключение между секундами, минутами и часами
                if (next_sig) begin
                    if (set_state == 2) set_state <= 0;
                    else set_state <= set_state + 1;
                end
                
                // Увеличение выбранного параметра
                if (incr_sig) begin
                    case (set_state)
                        0: sec  <= (sec == 59)  ? 0 : sec + 1;
                        1: min  <= (min == 59)  ? 0 : min + 1;
                        2: hour <= (hour == 23) ? 0 : hour + 1;
                    endcase
                end
            end else begin
                // --- РЕЖИМ ХОДА ВРЕМЕНИ ---
                // 50 МГц / 1 Гц = 50 000 000 тактов
                if (tick_1hz == 49_999_999) begin
                    tick_1hz <= 0;
                    // Логика часов реального времени
                    if (sec == 59) begin
                        sec <= 0;
                        if (min == 59) begin
                            min <= 0;
                            if (hour == 23) hour <= 0;
                            else hour <= hour + 1;
                        end else min <= min + 1;
                    end else sec <= sec + 1;
                end else tick_1hz <= tick_1hz + 1;
            end
        end
    end

    // Преобразование двоичных значений в BCD (десятки и единицы) для дешифраторов
    HEX_Decoder h_sec0  (.bin(sec % 10),  .hex(HEX2)); // Единицы секунд
    HEX_Decoder h_sec1  (.bin(sec / 10),  .hex(HEX3)); // Десятки секунд
    HEX_Decoder h_min0  (.bin(min % 10),  .hex(HEX4)); // Единицы минут
    HEX_Decoder h_min1  (.bin(min / 10),  .hex(HEX5)); // Десятки минут
    HEX_Decoder h_hour0 (.bin(hour % 10), .hex(HEX6)); // Единицы часов
    HEX_Decoder h_hour1 (.bin(hour / 10), .hex(HEX7)); // Десятки часов

endmodule