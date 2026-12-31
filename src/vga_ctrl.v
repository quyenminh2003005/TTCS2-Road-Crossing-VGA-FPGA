`timescale 1ns/1ps
// 100 MHz clock, one pixel every four cycles (25 MHz, ~59.52 Hz).
module vga_ctrl(input wire clk, input wire rst,
    output reg [9:0] x = 0, y = 0,
    output wire active, hs, vs, frame_tick, pixel_tick);
    reg [1:0] phase = 0;
    assign pixel_tick = (phase == 3);
    assign active = x < 640 && y < 480;
    assign hs = !(x >= 656 && x < 752);
    assign vs = !(y >= 490 && y < 492);
    assign frame_tick = pixel_tick && x == 799 && y == 524;
    always @(posedge clk) begin
        if (rst) begin phase <= 0; x <= 0; y <= 0; end
        else begin
            phase <= phase + 1'b1;
            if (pixel_tick) begin
                if (x == 799) begin
                    x <= 0;
                    if (y == 524) y <= 0; else y <= y + 1'b1;
                end else x <= x + 1'b1;
            end
        end
    end
endmodule
