`timescale 1ns/1ps
module top(input wire clk, input wire [3:0] btn, input wire [1:0] sw,
    output reg [3:0] vga_r=0,vga_g=0,vga_b=0,
    output reg vga_hs=1,vga_vs=1, output wire [3:0] led);
    wire [3:0] buttons;
    button_sync u_btn(clk,btn,buttons);
    (* ASYNC_REG="TRUE" *) reg [1:0] sw_meta=0,sw_sync=0;
    always @(posedge clk) begin sw_meta<=sw; sw_sync<=sw_meta; end
    wire [9:0] x,y,px,py,c0,c1,c2,c3;
    wire active,hs,vs,tick,pixel_tick,crashed;
    wire [3:0] ones,tens;
    wire [11:0] rgb;
    vga_ctrl u_vga(clk,1'b0,x,y,active,hs,vs,tick,pixel_tick);
    game_logic u_game(clk,sw_sync[0],tick,buttons,px,py,c0,c1,c2,c3,ones,tens,crashed);
    graphics u_graph(x,y,px,py,c0,c1,c2,c3,ones,tens,crashed,sw_sync[1],rgb);
    always @(posedge clk) if(pixel_tick) begin
        {vga_r,vga_g,vga_b} <= active ? rgb : 12'h000;
        vga_hs <= hs; vga_vs <= vs;
    end
    assign led={crashed,ones[2:0]};
endmodule
