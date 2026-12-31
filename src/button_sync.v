`timescale 1ns/1ps
// Two-stage synchronizer and 5 ms stable-sample debounce per button.
module button_sync #(parameter STABLE_CYCLES=500000)(
    input wire clk, input wire [3:0] raw, output reg [3:0] clean=0);
    (* ASYNC_REG="TRUE" *) reg [3:0] meta=0, sync=0;
    reg [19:0] counter[0:3];
    integer i;
    initial for(i=0;i<4;i=i+1) counter[i]=0;
    always @(posedge clk) begin
        meta<=raw; sync<=meta;
        for(i=0;i<4;i=i+1) begin
            if(sync[i]==clean[i]) counter[i]<=0;
            else if(counter[i]==STABLE_CYCLES-1) begin
                clean[i]<=sync[i]; counter[i]<=0;
            end else counter[i]<=counter[i]+1'b1;
        end
    end
endmodule
