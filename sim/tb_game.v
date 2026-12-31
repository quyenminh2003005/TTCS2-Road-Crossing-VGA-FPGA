`timescale 1ns/1ps
module tb_game;
    reg clk=0, rst=1, tick=0;
    reg [3:0] btn=0;
    wire [9:0] px,py,c0,c1,c2,c3;
    wire [3:0] ones,tens;
    wire crashed;
    always #5 clk=~clk;
    game_logic dut(clk,rst,tick,btn,px,py,c0,c1,c2,c3,ones,tens,crashed);
    task frame;
        begin @(negedge clk); tick=1; @(negedge clk); tick=0; end
    endtask
    initial begin
        repeat(3) @(negedge clk); rst=0;
        frame;
        if(c0!==23 || c1!==336 || px!==308 || py!==440) $fatal(1,"car movement/reset");
        btn=4'b0100; frame;
        if(py!==428) $fatal(1,"move up");
        btn=0;
        // Directed test of collision and freeze.
        @(negedge clk); dut.px=100; dut.py=104; dut.c0=100;
        frame;
        if(crashed!==1) $fatal(1,"collision");
        frame; if(c0!==103) $fatal(1,"freeze");
        @(negedge clk); rst=1; @(negedge clk); rst=0;
        if(crashed!==0 || ones!==0) $fatal(1,"reset");
        // Directed test of crossing and score increment.
        @(negedge clk); dut.py=44;
        frame;
        if(ones!==1 || py!==440) $fatal(1,"score or respawn");
        $display("PASS tb_game"); $finish;
    end
endmodule
