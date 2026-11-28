// NeuroForge ReLU activation
module relu32(
    input wire signed [31:0] value_in,
    output wire signed [31:0] value_out
);
    assign value_out = value_in[31] ? 32'sd0 : value_in;
endmodule
