module conventional_alu_system_baseline (
    input wire clk,
    input wire reset,
    input wire operation_valid,

    input signed [15:0] operand_a,
    input signed [15:0] operand_b,
    input wire [1:0] operation,

    output wire signed [15:0] result,

    output wire precision_8_candidate,
    output wire precision_mode,

    output wire [15:0] total_count,
    output wire [15:0] count_8bit,
    output wire [15:0] count_16bit,
    output wire [15:0] transition_count
);

    assign precision_mode = 1'b0;

    precision_detector detector (
        .operand_a(operand_a),
        .operand_b(operand_b),
        .precision_8_candidate(precision_8_candidate)
    );

    conventional_16bit_alu alu (
        .operand_a(operand_a),
        .operand_b(operand_b),
        .operation(operation),
        .result(result)
    );

    precision_transition_profiler_opt profiler (
        .clk(clk),
        .reset(reset),
        .operation_valid(operation_valid),
        .precision_mode(precision_mode),
        .total_count(total_count),
        .count_8bit(count_8bit),
        .count_16bit(count_16bit),
        .transition_count(transition_count)
    );

endmodule
