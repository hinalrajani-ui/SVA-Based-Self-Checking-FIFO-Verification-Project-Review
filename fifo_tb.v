// Testbench for fifo_8_8

module fifo_8_8_tb;

    reg        clk;
    reg        rst;
    reg        wr_enb;
    reg        rd_enb;
    reg  [7:0] data_in;

    wire [7:0] data_out;
    wire       full;
    wire       empty;

    // Device Under Test
    fifo_8_8 dut (
        .clk      (clk),
        .rst      (rst),
        .wr_enb   (wr_enb),
        .rd_enb   (rd_enb),
        .data_in  (data_in),
        .data_out (data_out),
        .full     (full),
        .empty    (empty)
    );

    // Clock generation
    initial begin
        clk = 1'b0;
    end

    always #5 clk = ~clk;

    // Display signal values after each rising clock edge
    always @(posedge clk) begin
        #1;
        $display("Time=%0t | rst=%b | wr_enb=%b | rd_enb=%b | data_in=%0d | data_out=%0d | full=%b | empty=%b",
                 $time, rst, wr_enb, rd_enb,
                 data_in, data_out, full, empty);
    end

    initial begin
        rst     = 1'b1;
        wr_enb  = 1'b0;
        rd_enb  = 1'b0;
        data_in = 8'd0;

        // Apply reset for two clock cycles
        repeat (2) @(negedge clk);
        rst = 1'b0;

        // Write operation
        @(negedge clk);
        wr_enb  = 1'b1;
        data_in = 8'd5;

        @(negedge clk);
        data_in = 8'd10;

        @(negedge clk);
        data_in = 8'd50;

        // Stop writing
        @(negedge clk);
        wr_enb = 1'b0;

        // Read operation
        rd_enb = 1'b1;
        repeat (3) @(negedge clk);

        // Stop reading
        rd_enb = 1'b0;

        #10;
        $finish;
    end

endmodule
