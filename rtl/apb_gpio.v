`timescale 1ns/1ps

module apb_gpio #(
    parameter ADDR_WIDTH = 4
)(
    input  wire                 pclk,
    input  wire                 presetn,

    input  wire                 psel,
    input  wire                 penable,
    input  wire                 pwrite,
    input  wire [ADDR_WIDTH-1:0] paddr,
    input  wire [31:0]           pwdata,

    output reg  [31:0]           prdata,
    output wire                 pready,
    output wire                 pslverr,

    input  wire [7:0]            gpio_in,
    output reg  [7:0]            gpio_out
);

    // =========================================================
    // APB RESPONSE
    // =========================================================

    assign pready  = 1'b1;
    assign pslverr = 1'b0;


    // =========================================================
    // REGISTER MAP
    // =========================================================
    //
    // 0x0 : GPIO_OUT
    //       Write 8-bit GPIO output value
    //
    // 0x4 : GPIO_IN
    //       Read 8-bit GPIO input value
    //
    // 0x8 : GPIO_STATUS
    //       Read GPIO input status
    //
    // =========================================================

    localparam [ADDR_WIDTH-1:0] ADDR_GPIO_OUT    = 4'h0;
    localparam [ADDR_WIDTH-1:0] ADDR_GPIO_IN     = 4'h4;
    localparam [ADDR_WIDTH-1:0] ADDR_GPIO_STATUS = 4'h8;


    // =========================================================
    // WRITE LOGIC
    // =========================================================

    always @(posedge pclk or negedge presetn) begin

        if (!presetn) begin

            gpio_out <= 8'h00;

        end

        else begin

            if (psel && penable && pwrite) begin

                case (paddr)

                    ADDR_GPIO_OUT: begin

                        gpio_out <= pwdata[7:0];

                    end

                    default: begin

                        gpio_out <= gpio_out;

                    end

                endcase

            end

        end

    end


    // =========================================================
    // READ LOGIC
    // =========================================================

    always @(*) begin

        prdata = 32'h00000000;

        if (psel && !pwrite) begin

            case (paddr)

                ADDR_GPIO_OUT: begin

                    prdata = {
                        24'h000000,
                        gpio_out
                    };

                end

                ADDR_GPIO_IN: begin

                    prdata = {
                        24'h000000,
                        gpio_in
                    };

                end

                ADDR_GPIO_STATUS: begin

                    prdata = {
                        24'h000000,
                        gpio_in
                    };

                end

                default: begin

                    prdata = 32'h00000000;

                end

            endcase

        end

    end

endmodule
