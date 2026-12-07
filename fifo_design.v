// FIFO Design

module fifo_8_8 (
    input clk, rst, wr_enb, rd_enb,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output full, empty
);

    reg [2:0] wr_ptr = 0;
    reg [2:0] rd_ptr = 0;
    reg [7:0] mem [0:7];

    integer i;

    always @(posedge clk)
    begin
        if (rst)
        begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            data_out <= 0;

            for (i = 0; i < 8; i++)
                mem[i] <= 0;
        end

        else if (wr_enb && full == 0)
        begin
            mem[wr_ptr] <= data_in;
            wr_ptr <= wr_ptr + 1'b1;
        end

        else if (rd_enb && empty == 0)
        begin
            data_out <= mem[rd_ptr];
            rd_ptr <= rd_ptr + 1'b1;
        end
    end

    assign full = (wr_ptr + 1'b1) == rd_ptr
                  ? 1'b1 : 1'b0;

    assign empty = wr_ptr == rd_ptr;

endmodule


// Module A

module mod_a (
    input [7:0] data_in,
    input clk, rst,
    output reg [7:0] data_out
);

    always @(posedge clk)
    begin
        if (rst)
            data_out <= 0;
        else
            data_out <= data_in;
    end

endmodule


// Module B

module mod_b (
    input clk, rst,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output reg rd_enb
);

    parameter idle = 2'b00;
    parameter s1 = 2'b01;
    parameter data_state = 2'b10;

    reg [1:0] ps, ns;

    always @(posedge clk)
    begin
        if (rst)
            ps <= idle;
        else
            ps <= ns;
    end

    always @(*)
    begin
        ns = ps;
        rd_enb = 0;
        data_out = 0;

        case (ps)
            idle: begin
                ns = s1;
                rd_enb = 0;
            end

            s1: begin
                ns = data_state;
                rd_enb = 1;
            end

            data_state: begin
                ns = idle;
                rd_enb = 1;
                data_out = data_in;
            end

            default: begin
                ns = idle;
                rd_enb = 0;
                data_out = 0;
            end
        endcase
    end

endmodule


// Top Module

module top_fifo (
    input clk, rst,
    input [7:0] data_top,
    output [7:0] data_out_top
);

    wire [7:0] data_out_temp;
    wire [7:0] data_out_fifo;

    wire wr_enb;
    wire rd_enb;
    wire full, empty;

    assign wr_enb = 1'b1;

    mod_a mod1 (
        data_top,
        clk,
        rst,
        data_out_temp
    );

    fifo_8_8 fifo (
        clk,
        rst,
        wr_enb,
        rd_enb,
        data_out_temp,
        data_out_fifo,
        full,
        empty
    );

    mod_b mod2 (
        clk,
        rst,
        data_out_fifo,
        data_out_top,
        rd_enb
    );

endmodule
