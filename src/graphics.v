`timescale 1ns/1ps
// RGB444 renderer; pixel coordinates from VGA controller.
module graphics(input wire [9:0] x,y,px,py,c0,c1,c2,c3,
    input wire [3:0] ones,tens, input wire crashed, pattern,
    output reg [11:0] rgb);
    function [34:0] glyph;
        input [7:0] ch;
        begin case(ch)
            8'd48: glyph=35'b01110_10001_10011_10101_11001_10001_01110;
            8'd49: glyph=35'b00100_01100_00100_00100_00100_00100_01110;
            8'd50: glyph=35'b01110_10001_00001_00010_00100_01000_11111;
            8'd51: glyph=35'b11110_00001_00001_01110_00001_00001_11110;
            8'd52: glyph=35'b00010_00110_01010_10010_11111_00010_00010;
            8'd53: glyph=35'b11111_10000_10000_11110_00001_00001_11110;
            8'd54: glyph=35'b01110_10000_10000_11110_10001_10001_01110;
            8'd55: glyph=35'b11111_00001_00010_00100_01000_01000_01000;
            8'd56: glyph=35'b01110_10001_10001_01110_10001_10001_01110;
            8'd57: glyph=35'b01110_10001_10001_01111_00001_00001_01110;
            8'd65: glyph=35'b01110_10001_10001_11111_10001_10001_10001;
            8'd67: glyph=35'b01111_10000_10000_10000_10000_10000_01111;
            8'd68: glyph=35'b11110_10001_10001_10001_10001_10001_11110;
            8'd69: glyph=35'b11111_10000_10000_11110_10000_10000_11111;
            8'd70: glyph=35'b11111_10000_10000_11110_10000_10000_10000;
            8'd71: glyph=35'b01111_10000_10000_10111_10001_10001_01111;
            8'd72: glyph=35'b10001_10001_10001_11111_10001_10001_10001;
            8'd73: glyph=35'b11111_00100_00100_00100_00100_00100_11111;
            8'd78: glyph=35'b10001_11001_10101_10011_10001_10001_10001;
            8'd79: glyph=35'b01110_10001_10001_10001_10001_10001_01110;
            8'd82: glyph=35'b11110_10001_10001_11110_10100_10010_10001;
            8'd83: glyph=35'b01111_10000_10000_01110_00001_00001_11110;
            8'd84: glyph=35'b11111_00100_00100_00100_00100_00100_00100;
            8'd87: glyph=35'b10001_10001_10001_10101_10101_11011_10001;
            8'd33: glyph=35'b00100_00100_00100_00100_00100_00000_00100;
            default: glyph=0;
        endcase end
    endfunction
    // Each character cell is 32x32: 5x7 glyph at 4x scale.
    function label_px;
        input [127:0] msg; input [9:0] dx,dy;
        reg [7:0] ch; reg [34:0] g;
        integer col,row,idx;
        begin
            label_px=0;
            if(dx<512 && dy<28) begin
                idx=dx[8:5]; col=dx[4:2]; row=dy[4:2];
                ch=msg[127-idx*8 -: 8]; g=glyph(ch);
                if(col<5) label_px=g[34-row*5-col];
            end
        end
    endfunction
    function digit_px;
        input [3:0] n; input [9:0] dx,dy;
        reg [34:0] g; integer col,row;
        begin
            g=glyph(8'd48+n); col=dx[4:2]; row=dy[4:2];
            digit_px=0;
            if(dx<20 && dy<28) digit_px=g[34-row*5-col];
        end
    endfunction
    function [9:0] car_dx;
        input [9:0] screen_x, car_x;
        begin car_dx = screen_x>=car_x ? screen_x-car_x : screen_x+640-car_x; end
    endfunction
    function [11:0] car_rgb;
        input [9:0] dx,dy; input [11:0] body;
        begin
            car_rgb=body;
            if((dy<5 || dy>=35) && ((dx>=12 && dx<26)||(dx>=62 && dx<76))) car_rgb=12'h111;
            else if(dx>=27 && dx<59 && dy>=7 && dy<33) car_rgb=12'h247;
            else if((dx<5 || dx>=83) && (dy<13 || dy>=27)) car_rgb=12'hffe;
        end
    endfunction
    wire [9:0] d0=car_dx(x,c0), d1=car_dx(x,c1), d2=car_dx(x,c2), d3=car_dx(x,c3);
    always @* begin
        rgb=12'h173;
        if(y<30) rgb=12'h123;
        else if(y<72) rgb=12'h286;
        else if(y<408) rgb=12'h445;
        else rgb=12'h274;
        if(y>=72 && y<408 && (y==160 || y==240 || y==320) && x[5]) rgb=12'hddd;
        if(y>=72 && y<408 && (y<78 || y>=402)) rgb=12'hcc9;
        if(y>=38 && y<54 && x[4]^y[3]) rgb=12'hbdc;
        if(y>=104 && y<144 && d0<88) rgb=car_rgb(d0,y-104,12'hd43);
        if(y>=184 && y<224 && d1<88) rgb=car_rgb(d1,y-184,12'h2ae);
        if(y>=264 && y<304 && d2<88) rgb=car_rgb(d2,y-264,12'hfa2);
        if(y>=344 && y<384 && d3<88) rgb=car_rgb(d3,y-344,12'hb5e);
        if(x>=px && x<px+24 && y>=py && y<py+24) begin
            rgb=12'h3de;
            if(y<py+8) rgb=12'hfc9;
            else if(y>=py+20) rgb=12'h235;
        end
        if(x>=12 && y>=1 && label_px("ROAD CROSSING   ",x-12,y-1)) rgb=12'hfff;
        if(x>=420 && y>=1 && label_px("SCORE           ",x-420,y-1)) rgb=12'hfff;
        if(x>=585 && y>=1 && digit_px(tens,x-585,y-1)) rgb=12'hfd4;
        if(x>=609 && y>=1 && digit_px(ones,x-609,y-1)) rgb=12'hfd4;
        if(crashed && x>=128 && x<512 && y>=204 && y<272) begin
            rgb=12'h511;
            if(x>=224 && y>=210 && label_px("CRASH!          ",x-224,y-210)) rgb=12'hfff;
            if(x>=176 && y>=244 && label_px("RESET SW0       ",x-176,y-244)) rgb=12'hfd4;
        end
        if(pattern) begin
            if(x<80) rgb=12'hfff; else if(x<160) rgb=12'hff0;
            else if(x<240) rgb=12'h0ff; else if(x<320) rgb=12'h0f0;
            else if(x<400) rgb=12'hf0f; else if(x<480) rgb=12'hf00;
            else if(x<560) rgb=12'h00f; else rgb=12'h000;
        end
    end
endmodule

