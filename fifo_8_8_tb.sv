module fifo_8_8_tb;

    reg clk, rst, wr_enb, rd_enb;
    reg [7:0] data_in;

    wire [7:0] data_out;
    wire full, empty;

    fifo_8_8 dut (
        clk,
        rst,
        wr_enb,
        rd_enb,
        data_in,
        data_out,
        full,
        empty
    );

    // SVA instantiation
    fifo_sva sva1 (
        clk,
        rst,
        wr_enb,
        rd_enb,
        full,
        empty,
        data_out,
        dut.wr_ptr,
        dut.rd_ptr
    );

    initial begin
        clk = 0;
    end

    always #5 clk = ~clk;

    // Display signals after each clock edge
    always @(posedge clk) begin
        #1;
        $display("Time=%0t | rst=%b | wr_enb=%b | rd_enb=%b | data_in=%0d | data_out=%0d | full=%b | empty=%b",
                 $time, rst, wr_enb, rd_enb,
                 data_in, data_out, full, empty);
    end

    initial begin
        rst = 1;
        wr_enb = 0;
        rd_enb = 0;
        data_in = 0;

        // Reset
        repeat (2) @(negedge clk);
        rst = 0;

        // Write operation
        @(negedge clk);
        wr_enb = 1;
        data_in = 5;

        @(negedge clk);
        data_in = 10;

        @(negedge clk);
        data_in = 50;

        // Stop writing
        @(negedge clk);
        wr_enb = 0;

        // Read operation
        rd_enb = 1;

        repeat (3) @(negedge clk);

        // Stop reading
        rd_enb = 0;

        #10;
        $finish;
    end

endmodule
