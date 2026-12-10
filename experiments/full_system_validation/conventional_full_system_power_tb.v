`timescale 1ns/1ps

module conventional_power_tb;

    reg clk, reset, operation_valid;
    reg signed [15:0] operand_a, operand_b;
    reg [1:0] operation;

    wire signed [15:0] result;
    wire precision_8_candidate, precision_mode;
    wire [15:0] total_count, count_8bit, count_16bit, transition_count;

    integer operations_tested = 0;
    integer arithmetic_errors = 0;
    integer i;

    reg signed [16:0] calculation;
    reg signed [15:0] expected_result;

    conventional_alu_system_baseline dut (
        .clk(clk),
        .reset(reset),
        .operation_valid(operation_valid),
        .operand_a(operand_a),
        .operand_b(operand_b),
        .operation(operation),
        .result(result),
        .precision_8_candidate(precision_8_candidate),
        .precision_mode(precision_mode),
        .total_count(total_count),
        .count_8bit(count_8bit),
        .count_16bit(count_16bit),
        .transition_count(transition_count)
    );

    always #10 clk = ~clk;

    task run_operation;
        input signed [15:0] a, b;
        input [1:0] op;
        begin
            if (op == 2'b00)
                calculation = $signed(a) + $signed(b);
            else
                calculation = $signed(a) - $signed(b);

            expected_result = calculation[15:0];

            @(negedge clk);
            operand_a = a;
            operand_b = b;
            operation = op;
            operation_valid = 1'b1;

            @(posedge clk);
            #1;
            operations_tested = operations_tested + 1;

            if (result !== expected_result || precision_mode !== 1'b0) begin
                arithmetic_errors = arithmetic_errors + 1;
                if (arithmetic_errors <= 10)
                    $display("MISMATCH %0d: A=%0d B=%0d OP=%b EXPECTED=%0d ACTUAL=%0d MODE=%b",
                        operations_tested, a, b, op,
                        expected_result, result, precision_mode);
            end

            operation_valid = 1'b0;
        end
    endtask

    initial begin
        $dumpfile("experiments/full_system_validation/conventional_full_system_power.vcd");
        $dumpvars(0, conventional_power_tb);

        clk = 0;
        reset = 0;
        operation_valid = 0;
        operand_a = 0;
        operand_b = 0;
        operation = 0;

        #1 reset = 1;
        repeat (2) @(posedge clk);
        #1 reset = 0;

        run_operation(25, 50, 2'b00);
        run_operation(100, 50, 2'b00);
        run_operation(200, 100, 2'b00);
        run_operation(-100, 50, 2'b01);
        run_operation(127, 1, 2'b00);
        run_operation(-128, -1, 2'b00);
        run_operation(-128, 1, 2'b01);
        run_operation(127, -1, 2'b01);
        run_operation(300, 100, 2'b00);
        run_operation(-300, 100, 2'b01);
        run_operation(256, -128, 2'b00);

        for (i = 0; i < 2048; i = i + 1)
            run_operation(
                (i * 37) % 256 - 128,
                (i * 53) % 256 - 128,
                i[0] ? 2'b00 : 2'b01
            );

        for (i = 0; i < 2048; i = i + 1)
            run_operation(
                16'h0100 | ((i * 73) & 16'h7eff),
                16'h8000 | ((i * 29) & 16'h7fff),
                i[0] ? 2'b00 : 2'b01
            );

        #2;
        $display("Operations tested     : %0d", operations_tested);
        $display("Arithmetic mismatches : %0d", arithmetic_errors);
        $display("Total count           : %0d", total_count);
        $display("8-bit count           : %0d", count_8bit);
        $display("16-bit count          : %0d", count_16bit);
        $display("Transition count      : %0d", transition_count);

        if (operations_tested == 4107 &&
            arithmetic_errors == 0 &&
            total_count === 16'd4107 &&
            count_8bit === 16'd0 &&
            count_16bit === 16'd4107 &&
            transition_count === 16'd0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");

        $finish;
    end
endmodule
