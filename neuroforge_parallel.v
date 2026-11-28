// NeuroForge parallel 8x8 digit-classifier accelerator.
// Inputs are 8-bit grayscale pixels with values 0..16, matching sklearn digits data.
// Inference is fully combinational then captured on start (registered output).
module neuroforge_parallel(
    input wire clk,
    input wire reset,
    input wire start,
    input wire [511:0] pixels,
    output reg valid,
    output reg [3:0] predicted_digit,
    output reg [319:0] scores
);
    reg signed [7:0] w1 [0:1023];
    reg signed [31:0] b1 [0:15];
    reg signed [7:0] w2 [0:159];
    reg signed [31:0] b2 [0:9];

    reg signed [63:0] hidden_calc [0:15];
    reg signed [63:0] score_calc [0:9];
    reg signed [63:0] sum;
    reg signed [31:0] product;
    integer h, p, o, pack_idx;
    reg [3:0] best_index;
    reg signed [63:0] best_score;

    initial begin
        $readmemh("weights/weights_hidden.mem", w1);
        $readmemh("weights/bias_hidden.mem", b1);
        $readmemh("weights/weights_output.mem", w2);
        $readmemh("weights/bias_output.mem", b2);
    end

    always @(*) begin
        sum = 0;
        product = 0;
        for (h = 0; h < 16; h = h + 1) begin
            sum = $signed(b1[h]);
            for (p = 0; p < 64; p = p + 1) begin
                product = $signed({1'b0, pixels[p*8 +: 8]}) *
                                $signed(w1[h*64+p]);
                sum = sum + product;
            end
            hidden_calc[h] = sum[63] ? 64'sd0 : sum;
        end

        for (o = 0; o < 10; o = o + 1) begin
            sum = $signed(b2[o]);
            for (h = 0; h < 16; h = h + 1) begin
                product = hidden_calc[h] * $signed(w2[o*16+h]);
                sum = sum + product;
            end
            score_calc[o] = sum;
        end

        best_index = 0;
        best_score = score_calc[0];
        for (o = 1; o < 10; o = o + 1) begin
            if (score_calc[o] > best_score) begin
                best_score = score_calc[o];
                best_index = o[3:0];
            end
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            valid <= 0;
            predicted_digit <= 0;
            scores <= 0;
        end else begin
            valid <= start;
            if (start) begin
                predicted_digit <= best_index;
                for (pack_idx = 0; pack_idx < 10; pack_idx = pack_idx + 1)
                    scores[pack_idx*32 +: 32] <= score_calc[pack_idx][31:0];
            end
        end
    end
endmodule
