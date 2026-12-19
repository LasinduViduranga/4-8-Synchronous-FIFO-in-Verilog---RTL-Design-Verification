`timescale 1ns/1ps

module clock_demo;
    reg clk = 1'b0;

    always #4 clk = ~clk;

    always @(posedge clk) begin
        $display("Rising edge at %0d ns", $time);
    end

    initial begin
        #30;
        $finish;
    end
endmodule
