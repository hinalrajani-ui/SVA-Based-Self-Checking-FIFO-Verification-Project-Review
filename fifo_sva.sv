module fifo_sva (
    input logic clk,
    input logic rst,
    input logic wr_enb,
    input logic rd_enb,
    input logic full,
    input logic empty,
    input logic [7:0] data_out,
    input logic [2:0] wr_ptr,
    input logic [2:0] rd_ptr
);

    // 1. No write operation when FIFO is FULL
    property no_write_when_full;
        @(posedge clk)
        disable iff (rst)
        (full && wr_enb) |=> $stable(wr_ptr);
    endproperty

    assert property(no_write_when_full)
        else $error("Write pointer changed when FIFO was FULL");


    // 2. No read operation when FIFO is EMPTY
    property no_read_when_empty;
        @(posedge clk)
        disable iff (rst)
        (empty && rd_enb) |=> $stable(rd_ptr);
    endproperty

    assert property(no_read_when_empty)
        else $error("Read pointer changed when FIFO was EMPTY");


    // 3. Output should remain stable when read is disabled
    property output_stable;
        @(posedge clk)
        disable iff (rst)
        !rd_enb |=> $stable(data_out);
    endproperty

    assert property(output_stable)
        else $error("FIFO output changed unexpectedly");


    // 4. FIFO should be EMPTY after reset
    property empty_during_reset;
        @(posedge clk)
        rst |=> empty;
    endproperty

    assert property(empty_during_reset)
        else $error("FIFO is not EMPTY after reset");


    // 5. Check whether FIFO reaches FULL
    cover property (
        @(posedge clk)
        full
    );


    // 6. Check whether FIFO reaches EMPTY
    cover property (
        @(posedge clk)
        empty
    );

endmodule
