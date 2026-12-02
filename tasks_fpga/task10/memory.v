module Task10_Memory (
    input clk,
    input KEY0,             // Сброс (обнуление всех ячеек памяти)
    input KEY1,             // WRITE: кнопка записи в память
    input [7:0] SW,         // VALUE (SW0-SW7) - значение для записи
    input [17:15] ADDR_SW,  // ADDR (SW15-SW17) - адрес ячейки (от 0 до 7)
    output [7:0] LEDR       // INDIC - отображение содержимого выбранной ячейки
);

    wire write_sig;
    
    // Выделение одиночного импульса по нажатию кнопки записи
    Button_Debouncer deb_write (
        .clk(clk),
        .btn_in(KEY1),
        .btn_out(write_sig)
    );

    // Объявление массива памяти: 8 ячеек шириной 8 бит (Distributed RAM)
    reg [7:0] memory_array [0:7];
    integer i;

    // Синхронный процесс записи в память и асинхронный сброс
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            // При сбросе очищаем все ячейки (записываем нули)
            for (i = 0; i < 8; i = i + 1) begin
                memory_array[i] <= 8'd0;
            end
        end else if (write_sig) begin
            // По нажатию WRITE записываем данные с SW в ячейку по адресу ADDR_SW
            memory_array[ADDR_SW] <= SW;
        end
    end

    // Асинхронное чтение: светодиоды всегда отображают данные из ячейки, 
    // адрес которой сейчас выставлен на переключателях ADDR_SW.
    assign LEDR = memory_array[ADDR_SW];

endmodule