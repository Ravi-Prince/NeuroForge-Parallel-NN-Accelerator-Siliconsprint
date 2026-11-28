// Sequential reference classifier: one multiply-accumulate operation per clock.
module neuroforge_sequential(
    input wire clk,
    input wire reset,
    input wire start,
    input wire [511:0] pixels,
    output reg valid,
    output reg [3:0] predicted_digit,
    output reg [319:0] scores,
    output reg [15:0] cycles_used
);
    localparam IDLE=3'd0, HIDDEN=3'd1, OUTPUTS=3'd2, DECIDE=3'd3;
    reg [2:0] state;
    reg [6:0] pixel_idx;
    reg [4:0] neuron_idx;
    reg [3:0] output_idx;
    reg signed [63:0] accumulator;
    reg signed [63:0] hidden_values [0:15];
    reg signed [63:0] score_values [0:9];
    reg signed [7:0] w1 [0:1023];
    reg signed [31:0] b1 [0:15];
    reg signed [7:0] w2 [0:159];
    reg signed [31:0] b2 [0:9];
    reg signed [63:0] step_sum;
    reg signed [31:0] product;
    reg signed [63:0] best_score;
    reg [3:0] best_index;
    integer i;
    reg [15:0] cycle_counter;

    initial begin
        $readmemh("weights/weights_hidden.mem", w1);
        $readmemh("weights/bias_hidden.mem", b1);
        $readmemh("weights/weights_output.mem", w2);
        $readmemh("weights/bias_output.mem", b2);
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            valid <= 0;
            predicted_digit <= 0;
            scores <= 0;
            cycles_used <= 0;
            pixel_idx <= 0;
            neuron_idx <= 0;
            output_idx <= 0;
            accumulator <= 0;
            cycle_counter <= 0;
        end else begin
            valid <= 0;
            case (state)
                IDLE: begin
                    if (start) begin
                        pixel_idx <= 0;
                        neuron_idx <= 0;
                        output_idx <= 0;
                        accumulator <= b1[0];
                        cycle_counter <= 0;
                        state <= HIDDEN;
                    end
                end
                HIDDEN: begin
                    step_sum = accumulator +
                        ($signed({1'b0, pixels[pixel_idx*8 +: 8]}) *
                         $signed(w1[neuron_idx*64 + pixel_idx]));
                    cycle_counter <= cycle_counter + 1;
                    if (pixel_idx == 63) begin
                        hidden_values[neuron_idx] <= step_sum[63] ? 64'sd0 : step_sum;
                        pixel_idx <= 0;
                        if (neuron_idx == 15) begin
                            neuron_idx <= 0;
                            output_idx <= 0;
                            accumulator <= b2[0];
                            state <= OUTPUTS;
                        end else begin
                            neuron_idx <= neuron_idx + 1;
                            accumulator <= b1[neuron_idx + 1];
                        end
                    end else begin
                        pixel_idx <= pixel_idx + 1;
                        accumulator <= step_sum;
                    end
                end
                OUTPUTS: begin
                    step_sum = accumulator +
                        (hidden_values[neuron_idx] *
                         $signed(w2[output_idx*16 + neuron_idx]));
                    cycle_counter <= cycle_counter + 1;
                    if (neuron_idx == 15) begin
                        score_values[output_idx] <= step_sum;
                        neuron_idx <= 0;
                        if (output_idx == 9) begin
                            state <= DECIDE;
                        end else begin
                            output_idx <= output_idx + 1;
                            accumulator <= b2[output_idx + 1];
                        end
                    end else begin
                        neuron_idx <= neuron_idx + 1;
                        accumulator <= step_sum;
                    end
                end
                DECIDE: begin
                    best_score = score_values[0];
                    best_index = 0;
                    for (i = 1; i < 10; i = i + 1) begin
                        if (score_values[i] > best_score) begin
                            best_score = score_values[i];
                            best_index = i[3:0];
                        end
                    end
                    predicted_digit <= best_index;
                    for (i = 0; i < 10; i = i + 1)
                        scores[i*32 +: 32] <= score_values[i][31:0];
                    cycles_used <= cycle_counter + 1;
                    valid <= 1;
                    state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
