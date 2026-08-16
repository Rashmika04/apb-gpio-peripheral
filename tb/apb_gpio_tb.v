`timescale 1ns/1ps

module apb_gpio_tb;

    // =========================================================
    // CLOCK / RESET
    // =========================================================

    reg pclk;
    reg presetn;

    // =========================================================
    // APB SIGNALS
    // =========================================================

    reg        psel;
    reg        penable;
    reg        pwrite;
    reg [3:0]  paddr;
    reg [31:0] pwdata;

    wire [31:0] prdata;
    wire        pready;
    wire        pslverr;

    // =========================================================
    // GPIO SIGNALS
    // =========================================================

    reg  [7:0] gpio_in;
    wire [7:0] gpio_out;

    integer pass_count;
    integer fail_count;

    reg [31:0] read_data;


    // =========================================================
    // DUT
    // =========================================================

    apb_gpio dut (
        .pclk(pclk),
        .presetn(presetn),

        .psel(psel),
        .penable(penable),
        .pwrite(pwrite),
        .paddr(paddr),
        .pwdata(pwdata),

        .prdata(prdata),
        .pready(pready),
        .pslverr(pslverr),

        .gpio_in(gpio_in),
        .gpio_out(gpio_out)
    );


    // =========================================================
    // CLOCK
    // =========================================================

    always #5 pclk = ~pclk;


    // =========================================================
    // APB WRITE TASK
    // =========================================================

    task apb_write;

        input [3:0]  addr;
        input [31:0] data;

        begin

            // SETUP PHASE
            @(posedge pclk);

            psel    <= 1'b1;
            penable <= 1'b0;
            pwrite  <= 1'b1;
            paddr   <= addr;
            pwdata  <= data;

            // ACCESS PHASE
            @(posedge pclk);

            penable <= 1'b1;

            // Allow the DUT write to occur
            @(posedge pclk);

            // Small delta-cycle delay so the nonblocking
            // assignment inside the DUT is visible
            #1;

            psel    <= 1'b0;
            penable <= 1'b0;
            pwrite  <= 1'b0;
            paddr   <= 4'h0;
            pwdata  <= 32'h0;

        end

    endtask


    // =========================================================
    // APB READ TASK
    // =========================================================

    task apb_read;

        input  [3:0]  addr;
        output [31:0] data;

        begin

            // SETUP PHASE
            @(posedge pclk);

            psel    <= 1'b1;
            penable <= 1'b0;
            pwrite  <= 1'b0;
            paddr   <= addr;
            pwdata  <= 32'h0;

            // ACCESS PHASE
            @(posedge pclk);

            penable <= 1'b1;

            // Allow combinational read data to settle
            #1;

            data = prdata;

            // Complete transfer
            @(posedge pclk);

            psel    <= 1'b0;
            penable <= 1'b0;
            pwrite  <= 1'b0;
            paddr   <= 4'h0;

        end

    endtask


    // =========================================================
    // CHECK GPIO OUTPUT
    // =========================================================

    task check_gpio_out;

        input [7:0] expected;
        input integer number;

        begin

            if (gpio_out == expected) begin

                $display(
                    "PASS: GPIO OUT test %0d = 0x%02h",
                    number,
                    gpio_out
                );

                pass_count = pass_count + 1;

            end

            else begin

                $display(
                    "FAIL: GPIO OUT test %0d expected 0x%02h, got 0x%02h",
                    number,
                    expected,
                    gpio_out
                );

                fail_count = fail_count + 1;

            end

        end

    endtask


    // =========================================================
    // CHECK READ DATA
    // =========================================================

    task check_read;

        input [31:0] actual;
        input [31:0] expected;
        input integer number;

        begin

            if (actual == expected) begin

                $display(
                    "PASS: APB READ test %0d = 0x%08h",
                    number,
                    actual
                );

                pass_count = pass_count + 1;

            end

            else begin

                $display(
                    "FAIL: APB READ test %0d expected 0x%08h, got 0x%08h",
                    number,
                    expected,
                    actual
                );

                fail_count = fail_count + 1;

            end

        end

    endtask


    // =========================================================
    // TEST
    // =========================================================

    initial begin

        $dumpfile("apb_gpio.vcd");
        $dumpvars(0, apb_gpio_tb);

        pclk = 1'b0;
        presetn = 1'b0;

        psel    = 1'b0;
        penable = 1'b0;
        pwrite  = 1'b0;
        paddr   = 4'h0;
        pwdata  = 32'h0;

        gpio_in = 8'h00;

        pass_count = 0;
        fail_count = 0;


        $display("========================================");
        $display("APB GPIO PERIPHERAL TEST");
        $display("========================================");


        // =====================================================
        // RESET
        // =====================================================

        #20;

        presetn = 1'b1;


        // =====================================================
        // TEST 1: RESET VALUE
        // =====================================================

        $display("");
        $display("TEST 1: RESET VALUE");

        check_gpio_out(8'h00, 1);


        // =====================================================
        // TEST 2: APB WRITE GPIO OUT
        // =====================================================

        $display("");
        $display("TEST 2: APB WRITE GPIO OUT");

        apb_write(
            4'h0,
            32'h000000A5
        );

        check_gpio_out(8'hA5, 2);


        // =====================================================
        // TEST 3: APB READ GPIO OUT
        // =====================================================

        $display("");
        $display("TEST 3: APB READ GPIO OUT");

        apb_read(
            4'h0,
            read_data
        );

        check_read(
            read_data,
            32'h000000A5,
            3
        );


        // =====================================================
        // TEST 4: GPIO INPUT READ
        // =====================================================

        $display("");
        $display("TEST 4: GPIO INPUT READ");

        gpio_in = 8'h3C;

        apb_read(
            4'h4,
            read_data
        );

        check_read(
            read_data,
            32'h0000003C,
            4
        );


        // =====================================================
        // TEST 5: GPIO STATUS READ
        // =====================================================

        $display("");
        $display("TEST 5: GPIO STATUS READ");

        gpio_in = 8'hF0;

        apb_read(
            4'h8,
            read_data
        );

        check_read(
            read_data,
            32'h000000F0,
            5
        );


        // =====================================================
        // TEST 6: SECOND GPIO OUTPUT WRITE
        // =====================================================

        $display("");
        $display("TEST 6: SECOND GPIO OUTPUT WRITE");

        apb_write(
            4'h0,
            32'h00000055
        );

        check_gpio_out(8'h55, 6);


        // =====================================================
        // TEST 7: SECOND GPIO INPUT READ
        // =====================================================

        $display("");
        $display("TEST 7: SECOND GPIO INPUT READ");

        gpio_in = 8'hAA;

        apb_read(
            4'h4,
            read_data
        );

        check_read(
            read_data,
            32'h000000AA,
            7
        );


        // =====================================================
        // TEST 8: APB RESPONSE
        // =====================================================

        $display("");
        $display("TEST 8: APB RESPONSE");

        if (pready && !pslverr) begin

            $display(
                "PASS: APB ready asserted and no slave error"
            );

            pass_count = pass_count + 1;

        end

        else begin

            $display(
                "FAIL: APB response signals incorrect"
            );

            fail_count = fail_count + 1;

        end


        // =====================================================
        // FINAL RESULTS
        // =====================================================

        $display("");
        $display("========================================");
        $display("REGRESSION SUMMARY");
        $display("========================================");

        $display(
            "PASS COUNT = %0d",
            pass_count
        );

        $display(
            "FAIL COUNT = %0d",
            fail_count
        );

        if (fail_count == 0)
            $display("ALL APB GPIO TESTS PASSED");
        else
            $display("APB GPIO TEST FAILED");

        $display("========================================");
        $display("APB GPIO TEST COMPLETE");
        $display("========================================");


        #20;

        $finish;

    end

endmodule
