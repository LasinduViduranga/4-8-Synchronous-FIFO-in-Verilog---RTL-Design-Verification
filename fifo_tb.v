`timescale 1ns/1ps

module fifo_tb;
    reg clk = 1'b0;
    reg reset = 1'b1;
    reg write_en = 1'b0;
    reg read_en = 1'b0;
    reg [7:0] data_in = 8'd0;
    wire [7:0] data_out;
    wire empty;
    wire full;

    fifo dut (
        .clk(clk),
        .reset(reset),
        .write_en(write_en),
        .data_in(data_in),
        .read_en(read_en),
        .data_out(data_out),
        .empty(empty),
        .full(full)
    );

    always #4 clk = ~clk;

    task automatic check_outputs;
        input integer expected_count;
        input [7:0] expected_data;
        begin
            if (empty !== (expected_count == 0) ||
                full !== (expected_count == 4) ||
                data_out !== expected_data)
                $fatal(1, "At %0d ns, expected occupancy %0d and data_out %0d, got empty=%b full=%b data_out=%0d",
                       $time, expected_count, expected_data, empty, full, data_out);
        end
    endtask

    task automatic cycle;
        input write_request;
        input read_request;
        input [7:0] value_to_write;
        input integer expected_count;
        input [7:0] expected_data;
        begin
            @(negedge clk);
            reset    = 1'b0;
            write_en = write_request;
            read_en  = read_request;
            data_in  = value_to_write;
            @(posedge clk);
            #1;
            check_outputs(expected_count, expected_data);
        end
    endtask

    initial begin
        if ($test$plusargs("waves")) begin
            $dumpfile("fifo.vcd");
            $dumpvars(0, fifo_tb);
        end

        @(posedge clk);
        #1;
        check_outputs(0, 8'd0);
        $display("PASS: reset sets empty and clears data_out");

        cycle(1, 0, 8'd10, 1, 8'd0);
        cycle(1, 0, 8'd20, 2, 8'd0);
        cycle(0, 1, 8'd0,  1, 8'd10);
        cycle(0, 1, 8'd0,  0, 8'd20);
        $display("PASS: wrote 10 and 20, then read 10 and 20");

        cycle(0, 1, 8'd0, 0, 8'd20);
        $display("PASS: empty read keeps the last output");

        cycle(1, 0, 8'd30, 1, 8'd20);
        cycle(1, 0, 8'd40, 2, 8'd20);
        cycle(1, 0, 8'd50, 3, 8'd20);
        cycle(1, 0, 8'd60, 4, 8'd20);
        cycle(1, 0, 8'd99, 4, 8'd20);

        // At full, the read succeeds and the concurrent write is rejected.
        cycle(1, 1, 8'd99, 3, 8'd30);
        cycle(0, 1, 8'd0,  2, 8'd40);
        cycle(1, 0, 8'd70, 3, 8'd40);
        cycle(1, 0, 8'd80, 4, 8'd40);
        cycle(0, 1, 8'd0,  3, 8'd50);
        cycle(0, 1, 8'd0,  2, 8'd60);
        cycle(0, 1, 8'd0,  1, 8'd70);
        cycle(0, 1, 8'd0,  0, 8'd80);
        $display("PASS: full writes are rejected and wraparound preserves order");

        // At empty, only the write succeeds. The next cycle accepts both.
        cycle(1, 1, 8'd90,  1, 8'd80);
        cycle(1, 1, 8'd100, 1, 8'd90);
        cycle(0, 1, 8'd0,   0, 8'd100);
        $display("PASS: simultaneous requests at empty and with queued data");

        cycle(1, 0, 8'd110, 1, 8'd100);
        @(negedge clk);
        reset    = 1'b1;
        write_en = 1'b1;
        read_en  = 1'b1;
        @(posedge clk);
        #1;
        check_outputs(0, 8'd0);
        cycle(1, 0, 8'd120, 1, 8'd0);
        cycle(0, 1, 8'd0,   0, 8'd120);
        $display("PASS: reset clears queued data and takes priority over requests");

        $display("PASS: all FIFO tests");
        $finish;
    end
endmodule
