`timescale 1ns/1ps

module tb_ram;

    parameter DATA_WIDTH = 8;
    parameter DEPTH      = 16;
    parameter ADDR_WIDTH = $clog2(DEPTH);

    reg clk;
    reg we;
    reg [ADDR_WIDTH-1:0] waddr;
    reg [DATA_WIDTH-1:0] din;
    reg re;
    reg [ADDR_WIDTH-1:0] raddr;
    wire [DATA_WIDTH-1:0] dout;

    ram_memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) uut (
        .clk(clk),
        .we(we),
        .waddr(waddr),
        .din(din),
        .re(re),
        .raddr(raddr),
        .dout(dout)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_ram);
        
        we = 0;
        waddr = 0;
        din = 0;
        re = 0;
        raddr = 0;
        
        #12;
        
        // Запись данных в ячейки 0, 1, 2
        @(posedge clk);
        we = 1; waddr = 0; din = 8'h11;
        @(posedge clk);
        waddr = 1; din = 8'h22;
        @(posedge clk);
        waddr = 2; din = 8'h33;
        @(posedge clk);
        we = 0;

        // Чтение данных
        @(posedge clk);
        re = 1; raddr = 0;
        @(posedge clk);
        raddr = 1;
        @(posedge clk);
        raddr = 2;
        
        // Проверка удержания (re = 0)
        @(posedge clk);
        re = 0;

        // Запись и чтение по одному адресу одновременно
        @(posedge clk);
        we = 1; waddr = 5; din = 8'h55;
        re = 0;
        
        @(posedge clk);
        we = 1; waddr = 5; din = 8'hFF;
        re = 1; raddr = 5;

        @(posedge clk);
        we = 0;
        re = 0;

        #30;
        $finish;
    end

endmodule