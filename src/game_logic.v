`timescale 1ns/1ps
// BTN0 right, BTN1 left, BTN2 up, BTN3 down. Coordinates are top-left.
// Each frame updates all sprites together; collision uses their next positions.
module game_logic(input wire clk, input wire rst, input wire tick,
    input wire [3:0] buttons,
    output reg [9:0] px=308, py=440,
    output reg [9:0] c0=20, c1=340, c2=100, c3=480,
    output reg [3:0] ones=0, tens=0,
    output reg crashed=0);
    // Cars are 88x40; player is 24x24. Cars wrap at the edges.
    function [9:0] right_car;
        input [9:0] p; input [9:0] s;
        begin right_car = (p+s >= 640) ? p+s-640 : p+s; end
    endfunction
    function [9:0] left_car;
        input [9:0] p; input [9:0] s;
        begin left_car = (p < s) ? p+640-s : p-s; end
    endfunction
    function hit;
        input [9:0] ax, ay, bx, by;
        reg overlap_x;
        begin
            overlap_x = ((ax < bx+88) && (ax+24 > bx)) ||
                        ((bx+88 > 640) && (ax < bx+88-640));
            hit = overlap_x && ay < by+40 && ay+24 > by;
        end
    endfunction
    reg [9:0] nx, ny;
    wire [9:0] n0=right_car(c0,3), n1=left_car(c1,4),
               n2=right_car(c2,5), n3=left_car(c3,3);
    reg [1:0] move_wait=0;
    always @* begin
        nx=px; ny=py;
        if (move_wait==0) begin
            if (buttons[2]) ny=(py>=12)?py-12:0;
            else if (buttons[3]) ny=(py<=444)?py+12:456;
            else if (buttons[0]) nx=(px<=604)?px+12:616;
            else if (buttons[1]) nx=(px>=12)?px-12:0;
        end
    end
    always @(posedge clk) begin
        if (rst) begin
            px<=308; py<=440; c0<=20; c1<=340; c2<=100; c3<=480;
            ones<=0; tens<=0; crashed<=0; move_wait<=0;
        end else if (tick && !crashed) begin
            c0<=n0; c1<=n1; c2<=n2; c3<=n3;
            if (move_wait==0) begin
                if (buttons != 0) move_wait<=2;
            end else move_wait<=move_wait-1'b1;
            if (hit(nx,ny,n0,104) || hit(nx,ny,n1,184) ||
                hit(nx,ny,n2,264) || hit(nx,ny,n3,344)) begin
                px<=nx; py<=ny; crashed<=1;
            end else if (ny<=44) begin
                px<=308; py<=440;
                if (ones==9) begin
                    ones<=0; if(tens==9) tens<=0; else tens<=tens+1'b1;
                end else ones<=ones+1'b1;
            end else begin px<=nx; py<=ny; end
        end
    end
endmodule
