
`timescale 1ns/1ps

module testbench;

    reg clk;
    reg rst;

    wire [2:0] state;
    wire [3:0] lights;

    integer pass_count;
    integer fail_count;

    integer state_coverage [0:3];
    integer transition_coverage [0:3];

    integer illegal_coverage;
    integer x_coverage;
    integer z_coverage;
    integer reset_coverage;
    integer i;

    // DUT
    traffic_light_controller dut (
        .clk    (clk),
        .rst    (rst),
        .state  (state),
        .lights (lights)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // State constants
    localparam NS_GREEN  = 3'b000;
    localparam NS_YELLOW = 3'b001;
    localparam EW_GREEN  = 3'b010;
    localparam EW_YELLOW = 3'b011;

    // --------------------------------------------------
    // CHECK TASK
    // --------------------------------------------------

    task check_state;
        input [2:0] expected_state;
        input [3:0] expected_lights;

        begin
            if (state === expected_state &&
                lights === expected_lights) begin

                $display("PASS: State=%b Lights=%b",
                         state, lights);

                pass_count = pass_count + 1;

            end
            else begin

                $display("FAIL: Expected State=%b Lights=%b",
                         expected_state, expected_lights);

                $display("FAIL: Actual   State=%b Lights=%b",
                         state, lights);

                fail_count = fail_count + 1;

            end
        end
    endtask

    // --------------------------------------------------
    // CLOCK STEP TASK
    // --------------------------------------------------

    task clock_step;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    // --------------------------------------------------
    // RESET TASK
    // --------------------------------------------------

    task apply_reset;
        begin
            rst = 1'b1;
            #1;

            check_state(NS_GREEN, 4'b1000);

            reset_coverage = reset_coverage + 1;

            @(posedge clk);
            #1;

            check_state(NS_GREEN, 4'b1000);

            @(negedge clk);
            rst = 1'b0;

            #1;

            $display("PASS: Reset released");
        end
    endtask

    // --------------------------------------------------
    // NORMAL FSM TRANSITION TASK
    // --------------------------------------------------

    task check_transition;
        input [2:0] expected_state;
        input [3:0] expected_lights;
        input integer transition_index;

        begin
            clock_step();

            check_state(expected_state,
                        expected_lights);

            // Update coverage only after a successful check
            if (state === expected_state &&
                lights === expected_lights) begin

                transition_coverage[transition_index] =
                    transition_coverage[transition_index] + 1;

                case (state)
                    NS_GREEN:
                        state_coverage[0] = state_coverage[0] + 1;

                    NS_YELLOW:
                        state_coverage[1] = state_coverage[1] + 1;

                    EW_GREEN:
                        state_coverage[2] = state_coverage[2] + 1;

                    EW_YELLOW:
                        state_coverage[3] = state_coverage[3] + 1;
                endcase

            end

        end
    endtask

    // --------------------------------------------------
    // INVALID STATE TEST TASK
    // --------------------------------------------------

    task test_illegal_state;
        input [2:0] illegal_state;

        begin

            $display("--------------------------------");
            $display("Testing illegal state=%b",
                     illegal_state);

            @(negedge clk);

            force dut.state = illegal_state;

            #1;

            if (dut.next_state === NS_GREEN) begin
                $display("PASS: Illegal-state recovery detected");
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: Illegal-state recovery");
                fail_count = fail_count + 1;
            end

            if (lights === 4'b0000) begin
                $display("PASS: Illegal-state outputs all LOW");
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: Unsafe illegal-state outputs");
                fail_count = fail_count + 1;
            end

            illegal_coverage = illegal_coverage + 1;

            // Keep forced state through a clock edge
            @(posedge clk);
            #1;

            release dut.state;

            // Next active clock should recover to NS_GREEN
            clock_step();

            check_state(NS_GREEN, 4'b1000);

        end
    endtask

    // --------------------------------------------------
    // X-STATE TEST TASK
    // --------------------------------------------------

    task test_x_state;
        input [2:0] unknown_state;

        begin

            $display("--------------------------------");
            $display("Testing X state=%b", unknown_state);

            @(negedge clk);

            force dut.state = unknown_state;

            #1;

            if (dut.next_state === NS_GREEN) begin
                $display("PASS: X-state recovery detected");
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: X-state recovery");
                fail_count = fail_count + 1;
            end

            if (lights === 4'b0000) begin
                $display("PASS: X-state outputs all LOW");
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: X-state output safety");
                fail_count = fail_count + 1;
            end

            x_coverage = x_coverage + 1;

            @(posedge clk);
            #1;

            release dut.state;

            clock_step();

            check_state(NS_GREEN, 4'b1000);

        end
    endtask

    // --------------------------------------------------
    // Z-STATE TEST TASK
    // --------------------------------------------------

    task test_z_state;
        input [2:0] high_impedance_state;

        begin

            $display("--------------------------------");
            $display("Testing Z state=%b",
                     high_impedance_state);

            @(negedge clk);

            force dut.state = high_impedance_state;

            #1;

            if (dut.next_state === NS_GREEN) begin
                $display("PASS: Z-state recovery detected");
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: Z-state recovery");
                fail_count = fail_count + 1;
            end

            if (lights === 4'b0000) begin
                $display("PASS: Z-state outputs all LOW");
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: Z-state output safety");
                fail_count = fail_count + 1;
            end

            z_coverage = z_coverage + 1;

            @(posedge clk);
            #1;

            release dut.state;

            clock_step();

            check_state(NS_GREEN, 4'b1000);

        end
    endtask

    // --------------------------------------------------
    // MAIN TEST SEQUENCE
    // --------------------------------------------------

    initial begin

        pass_count = 0;
        fail_count = 0;

        illegal_coverage = 0;
        x_coverage = 0;
        z_coverage = 0;
        reset_coverage = 0;

        for (i = 0; i < 4; i = i + 1) begin
            state_coverage[i] = 0;
            transition_coverage[i] = 0;
        end

        rst = 0;

        $display("");
        $display("--------------------------------");
        $display("DAY 30 FSM VERIFICATION STARTED");
        $display("--------------------------------");

        // ==============================================
        // TEST 1: INITIAL ASYNCHRONOUS RESET
        // ==============================================

        $display("--------------------------------");
        $display("TEST 1: INITIAL RESET");
        $display("--------------------------------");

        apply_reset();

        // ==============================================
        // TEST 2: NORMAL FSM SEQUENCE
        // ==============================================

        $display("--------------------------------");
        $display("TEST 2: NORMAL FSM SEQUENCE");
        $display("--------------------------------");

        check_transition(NS_YELLOW, 4'b0100, 0);
        check_transition(EW_GREEN,  4'b0010, 1);
        check_transition(EW_YELLOW, 4'b0001, 2);
        check_transition(NS_GREEN,  4'b1000, 3);

        // ==============================================
        // TEST 3: RESET DURING NS_YELLOW
        // ==============================================

        $display("--------------------------------");
        $display("TEST 3: RESET DURING NS_YELLOW");
        $display("--------------------------------");

        // Move into NS_YELLOW
        check_transition(NS_YELLOW, 4'b0100, 0);

        // Assert reset away from the clock edge
        #2;

        rst = 1'b1;

        #1;

        check_state(NS_GREEN, 4'b1000);

        $display("PASS: Asynchronous reset during NS_YELLOW");

        // Release reset
        @(negedge clk);

        rst = 1'b0;

        #1;

        // Verify normal operation after reset
        check_transition(NS_YELLOW, 4'b0100, 0);

        // ==============================================
        // TEST 4: RESET DURING EW_GREEN
        // ==============================================

        $display("--------------------------------");
        $display("TEST 4: RESET DURING EW_GREEN");
        $display("--------------------------------");

        check_transition(EW_GREEN, 4'b0010, 1);

        #2;

        rst = 1'b1;

        #1;

        check_state(NS_GREEN, 4'b1000);

        $display("PASS: Asynchronous reset during EW_GREEN");

        @(negedge clk);

        rst = 1'b0;

        #1;

        check_state(NS_GREEN, 4'b1000);

        // ==============================================
        // TEST 5: RESET BETWEEN CLOCK EDGES
        // ==============================================

        $display("--------------------------------");
        $display("TEST 5: RESET BETWEEN CLOCK EDGES");
        $display("--------------------------------");

        check_transition(NS_YELLOW, 4'b0100, 0);

        @(negedge clk);

        #2;

        rst = 1'b1;

        #1;

        check_state(NS_GREEN, 4'b1000);

        $display("PASS: Reset asserted between clock edges");

        @(negedge clk);

        rst = 1'b0;

        #1;

        check_state(NS_GREEN, 4'b1000);

        // ==============================================
        // TEST 6: ILLEGAL BINARY STATES
        // ==============================================

        $display("--------------------------------");
        $display("TEST 6: ILLEGAL BINARY STATES");
        $display("--------------------------------");

        test_illegal_state(3'b100);
        test_illegal_state(3'b101);
        test_illegal_state(3'b110);
        test_illegal_state(3'b111);

        // ==============================================
        // TEST 7: UNKNOWN X STATES
        // ==============================================

        $display("--------------------------------");
        $display("TEST 7: X-STATE TESTS");
        $display("--------------------------------");

        test_x_state(3'bx00);
        test_x_state(3'b0x0);
        test_x_state(3'b00x);
        test_x_state(3'bxxx);

        // ==============================================
        // TEST 8: HIGH IMPEDANCE Z STATES
        // ==============================================

        $display("--------------------------------");
        $display("TEST 8: Z-STATE TESTS");
        $display("--------------------------------");

        test_z_state(3'bz00);
        test_z_state(3'b0z0);
        test_z_state(3'b00z);
        test_z_state(3'bzzz);

        // ==============================================
        // TEST 9: FINAL NORMAL REGRESSION
        // ==============================================

        $display("--------------------------------");
        $display("TEST 9: FINAL REGRESSION");
        $display("--------------------------------");

        apply_reset();

        check_transition(NS_YELLOW, 4'b0100, 0);
        check_transition(EW_GREEN,  4'b0010, 1);
        check_transition(EW_YELLOW, 4'b0001, 2);
        check_transition(NS_GREEN,  4'b1000, 3);

        // ==============================================
        // COVERAGE REPORT
        // ==============================================

        $display("");
        $display("--------------------------------");
        $display("DAY 30 COVERAGE REPORT");
        $display("--------------------------------");

        $display("NS_GREEN visits  = %0d",
                 state_coverage[0]);

        $display("NS_YELLOW visits = %0d",
                 state_coverage[1]);

        $display("EW_GREEN visits  = %0d",
                 state_coverage[2]);

        $display("EW_YELLOW visits = %0d",
                 state_coverage[3]);

        $display("--------------------------------");

        $display("NS_GREEN -> NS_YELLOW = %0d",
                 transition_coverage[0]);

        $display("NS_YELLOW -> EW_GREEN = %0d",
                 transition_coverage[1]);

        $display("EW_GREEN -> EW_YELLOW = %0d",
                 transition_coverage[2]);

        $display("EW_YELLOW -> NS_GREEN = %0d",
                 transition_coverage[3]);

        $display("--------------------------------");

        $display("Illegal-state tests = %0d/4",
                 illegal_coverage);

        $display("X-state tests       = %0d/4",
                 x_coverage);

        $display("Z-state tests       = %0d/4",
                 z_coverage);

        $display("Reset tests         = %0d",
                 reset_coverage);

        // ==============================================
        // FINAL RESULT
        // ==============================================

        $display("");
        $display("--------------------------------");
        $display("DAY 30 FINAL VERIFICATION REPORT");
        $display("--------------------------------");

        $display("PASS count = %0d", pass_count);
        $display("FAIL count = %0d", fail_count);

        if (fail_count == 0 &&
            illegal_coverage == 4 &&
            x_coverage == 4 &&
            z_coverage == 4 &&
            reset_coverage == 2 &&
            state_coverage[0] == 2 &&
            state_coverage[1] == 5 &&
            state_coverage[2] == 3 &&
            state_coverage[3] == 2 &&
            transition_coverage[0] == 5 &&
            transition_coverage[1] == 3 &&
            transition_coverage[2] == 2 &&
            transition_coverage[3] == 2) begin

            $display("--------------------------------");
            $display("DAY 30 RESULT: ALL CHECKS PASSED");
            $display("--------------------------------");

        end
        else begin

            $display("--------------------------------");
            $display("DAY 30 RESULT: FAILURES DETECTED");
            $display("--------------------------------");

        end

        $display("");

        $finish;

    end

endmodule
