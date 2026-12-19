`timescale 1ns/1ps

module fifo (
    input  wire       clk,
    input  wire       reset,
    input  wire       write_en,
    input  wire [7:0] data_in,
    input  wire       read_en,
    output reg  [7:0] data_out,
    output wire       empty,
    output wire       full
);

    reg [7:0] memory [0:3];
    reg [1:0] write_ptr;
    reg [1:0] read_ptr;
    reg [2:0] count;
    wire write_accepted;
    wire read_accepted;

    assign empty = (count == 3'd0);
    assign full  = (count == 3'd4);
    assign write_accepted = write_en && !full;
    assign read_accepted  = read_en && !empty;

    always @(posedge clk) begin
        if (reset) begin
            write_ptr <= 2'd0;
            read_ptr  <= 2'd0;
            count     <= 3'd0;
            data_out  <= 8'd0;
        end else begin
            // Two-bit pointers advance from slot 3 back to slot 0.
            if (write_accepted) begin
                memory[write_ptr] <= data_in;
                write_ptr         <= write_ptr + 2'd1;
            end
            if (read_accepted) begin
                data_out <= memory[read_ptr];
                read_ptr <= read_ptr + 2'd1;
            end

            case ({write_accepted, read_accepted})
                2'b10: count <= count + 3'd1;
                2'b01: count <= count - 3'd1;
                default: ; // Both operations or neither operation leave occupancy unchanged.
            endcase
        end
    end

endmodule
