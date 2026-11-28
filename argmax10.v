// Argmax over ten signed 32-bit scores. Lowest index wins ties.
module argmax10(
    input wire [319:0] scores,
    output reg [3:0] index
);
    integer i;
    reg signed [31:0] best;
    reg signed [31:0] current;
    always @(*) begin
        index = 0;
        best = $signed(scores[31:0]);
        for (i = 1; i < 10; i = i + 1) begin
            current = $signed(scores[i*32 +: 32]);
            if (current > best) begin
                best = current;
                index = i[3:0];
            end
        end
    end
endmodule
