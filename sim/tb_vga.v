`timescale 1ns/1ps
module tb_vga;
    reg clk=0,rst=1;
    wire [9:0] x,y;
    wire active,hs,vs,frame_tick,pixel_tick;
    integer pixels=0, visible_pixels=0, hs_low=0, vs_low=0;
    always #5 clk=~clk;
    vga_ctrl dut(clk,rst,x,y,active,hs,vs,frame_tick,pixel_tick);
    initial begin repeat(3) @(negedge clk); rst=0; end
    always @(posedge clk) if(!rst && pixel_tick) begin
        pixels=pixels+1;
        if(active) visible_pixels=visible_pixels+1;
        if(!hs) hs_low=hs_low+1;
        if(!vs) vs_low=vs_low+1;
        if(frame_tick) begin
            if(pixels!=420000 || visible_pixels!=307200 || hs_low!=50400 || vs_low!=1600)
                $fatal(1,"VGA timing counters incorrect");
            $display("PASS tb_vga: %0d pixels, %0d active",pixels,visible_pixels); $finish;
        end
    end
    initial begin #18000000; $fatal(1,"timeout"); end
endmodule
