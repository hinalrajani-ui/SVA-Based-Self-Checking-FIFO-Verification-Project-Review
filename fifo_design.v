// 8-bit FIFO Design

module fifo_8_8 (
    input         clk,
    input         rst,
    input         wr_enb,
    input         rd_enb,
    input  [7:0]  data_in,
    output reg [7:0] data_out,
    output        full,
    output        empty
);

    reg [2:0] wr_ptr = 3'd0;
    reg [2:0] rd_ptr = 3'd0;
    reg [7:0] mem [0:7];

    integer i;

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr   <= 3'd0;
            rd_ptr   <= 3'd0;
            data_out <= 8'd0;

            for (i = 0; i < 8; i = i + 1)
                mem[i] <= 8'd0;
        end
        else if (wr_enb && (full == 1'b0)) begin
            mem[wr_ptr] <= data_in;
            wr_ptr      <= wr_ptr + 1'b1;
        end
        else if (rd_enb && (empty == 1'b0)) begin
            data_out <= mem[rd_ptr];
            rd_ptr   <= rd_ptr + 1'b1;
        end
    end

    assign full  = ((wr_ptr + 1'b1) == rd_ptr) ? 1'b1 : 1'b0;
    assign empty = (wr_ptr == rd_ptr);

endmodule


// Module A: Input data register

module mod_a (
    input      [7:0] data_in,
    input            clk,
    input            rst,
    output reg [7:0] data_out
);

    always @(posedge clk) begin
        if (rst)
            data_out <= 8'd0;
        else
            data_out <= data_in;
    end

endmodule


// Module B: FSM-based read controller

module mod_b (
    input            clk,
    input            rst,
    input      [7:0] data_in,
    output reg [7:0] data_out,
    output reg       rd_enb
);

    parameter idle       = 2'b00;
    parameter s1         = 2'b01;
    parameter data_state = 2'b10;

    reg [1:0] ps, ns;

    always @(posedge clk) begin
        if (rst)
            ps <= idle;
        else
            ps <= ns;
    end

    always @(*) begin
        ns       = ps;
        rd_enb   = 1'b0;
        data_out = 8'd0;

        case (ps)
            idle: begin
                ns      = s1;
                rd_enb  = 1'b0;
            end

            s1: begin
                ns      = data_state;
                rd_enb  = 1'b1;
            end

            data_state: begin
                ns       = idle;
                rd_enb   = 1'b1;
                data_out = data_in;
            end

            default: begin
                ns       = idle;
                rd_enb   = 1'b0;
                data_out = 8'd0;
            end
        endcase
    end

endmodule


// Top module: Integrates Module A, FIFO, and Module B

module top_fifo (
    input       clk,
    input       rst,
    input [7:0] data_top,
    output [7:0] data_out_top
);

    wire [7:0] data_out_temp;
    wire [7:0] data_out_fifo;
    wire       wr_enb;
    wire       rd_enb;
    wire       full;
    wire       empty;

    assign wr_enb = 1'b1;

    mod_a mod1 (
        .data_in  (data_top),
        .clk      (clk),
        .rst      (rst),
        .data_out (data_out_temp)
    );

    fifo_8_8 fifo (
        .clk      (clk),
        .rst      (rst),
        .wr_enb   (wr_enb),
        .rd_enb   (rd_enb),
        .data_in  (data_out_temp),
        .data_out (data_out_fifo),
        .full     (full),
        .empty    (empty)
    );

    mod_b mod2 (
        .clk      (clk),
        .rst      (rst),
        .data_in  (data_out_fifo),
        .data_out (data_out_top),
        .rd_enb   (rd_enb)
    );

endmodule
