module Task6_Blinker (
    input clk,              // Тактовый сигнал (50 MHz)
    input KEY0,             // Кнопка сброса
    input KEY1,             // Кнопка обновления периода
    input [13:0] SW,        // SW[13:0] - период мигания в миллисекундах (1 - 10000)
    output reg LEDG8        // Мигающий светодиод
);

    wire update_sig;
    reg [13:0] period_reg;
    reg [13:0] ms_counter;
    reg [15:0] tick_50k;    // Счетчик для получения 1 мс из 50 МГц

    // Выделение импульса по нажатию кнопки обновления
    Button_Debouncer deb_upd (
        .clk(clk),
        .btn_in(KEY1),
        .btn_out(update_sig)
    );

    // Захват значения периода по кнопке KEY1
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            period_reg <= 14'd1000; // По умолчанию период 1 сек (1000 мс)
        end else if (update_sig) begin
            period_reg <= SW[13:0]; // Обновление периода с переключателей
        end
    end

    // Генератор миллисекундных тиков и управление светодиодом
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            tick_50k <= 16'd0;
            ms_counter <= 14'd0;
            LEDG8 <= 1'b0;
        end else begin
            // 50,000 тактов при 50 МГц = 1 миллисекунда
            if (tick_50k == 16'd49999) begin 
                tick_50k <= 16'd0;
                
                // Увеличение счетчика миллисекунд
                if (ms_counter >= period_reg - 1'b1 || period_reg == 0) begin
                    ms_counter <= 14'd0;
                end else begin
                    ms_counter <= ms_counter + 1'b1;
                end
            end else begin
                tick_50k <= tick_50k + 1'b1;
            end

            // Светодиод горит первую половину периода
            if (ms_counter < (period_reg >> 1)) begin
                LEDG8 <= 1'b1;
            end else begin
                LEDG8 <= 1'b0;
            end
        end
    end

endmodule