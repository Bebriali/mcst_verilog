module Task3_ShiftRegister (
    input clk,
    input KEY0,           // Кнопка сброса
    input KEY1,           // Кнопка сдвига вправо
    input KEY2,           // Кнопка сдвига влево
    input SW0,            // Бит для вдвигания влево (младший)
    input SW1,            // Бит для вдвигания вправо (старший)
    output reg [7:0] LEDR // Линейка красных светодиодов
);

    wire shift_right_sig;
    wire shift_left_sig;

    // Детекторы нажатий для кнопок сдвига
    Button_Debouncer deb_right (
        .clk(clk),
        .btn_in(KEY1),
        .btn_out(shift_right_sig)
    );

    Button_Debouncer deb_left (
        .clk(clk),
        .btn_in(KEY2),
        .btn_out(shift_left_sig)
    );

    // Логика регистра сдвига
    always @(posedge clk or negedge KEY0) begin
        if (!KEY0) begin
            LEDR <= 8'b00000000;   // После сброса светодиоды погашены
        end else begin
            if (shift_left_sig) begin
                // Сдвиг влево: старший бит теряется, в младший пишется SW0
                LEDR <= {LEDR[6:0], SW0}; 
            end else if (shift_right_sig) begin
                // Сдвиг вправо: младший бит теряется, в старший пишется SW1
                LEDR <= {SW1, LEDR[7:1]};
            end
        end
    end

endmodule