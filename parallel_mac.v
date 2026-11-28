// NeuroForge: reusable signed multi-lane multiply-accumulate block
module parallel_mac #(
    parameter LANES = 4
)(
    input wire [LANES*8-1:0] inputs,
    input wire [LANES*8-1:0] weights,
    output reg signed [31:0] mac_result
);
    integer i;
    reg signed [15:0] product;
    reg signed [31:0] accumulator;
    always @(*) begin
        accumulator = 0;
        product = 0;
        for (i = 0; i < LANES; i = i + 1) begin
            product = $signed(inputs[i*8 +: 8]) *
                      $signed(weights[i*8 +: 8]);
            accumulator = accumulator + product;
        end
        mac_result = accumulator;
    end
endmodule
