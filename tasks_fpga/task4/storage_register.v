module Task4_StorageRegister (
    input clk,            // Тактовый сигнал (50 MHz)
    input KEY0,           // Кнопка сброса
    input KEY1,           // Кнопка записи
    input [7:0] SW,       // 8 переключателей (SW0-SW7)
    output reg [7:0] LEDR // Линейка светодиодов (LEDR0 - LEDR7)
);

    wire write_sig;

    // Выделение одиночного импульса по нажатию кнопки записи
    Button_Debouncer deb_write (
        .clk(clk),
        .btn_in(KEY1),
        .btn_out(write_sig)
    );

    // Логика 8-битного регистра хранения
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            LEDR <= 8'b00000000; // Сброс светодиодов
        end else if (write_sig) begin
            LEDR <= SW;          // Запись состояния переключателей по нажатию
        end
    end

endmodule