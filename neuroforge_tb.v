`timescale 1ns/1ps
module neuroforge_tb;
    reg clk=0;
    reg reset=1;
    reg start=0;
    reg [511:0] pixels=0;
    wire p_valid, s_valid;
    wire [3:0] p_digit, s_digit;
    wire [319:0] p_scores, s_scores;
    wire [15:0] seq_cycles;
    integer i;
    integer timeout_count;
    integer passed=0;
    integer failed=0;
    integer expected_label;
    integer expected_prediction;
    reg [511:0] image_vec;

    always #5 clk=~clk;

    neuroforge_parallel DUT_PAR (
        .clk(clk), .reset(reset), .start(start), .pixels(pixels),
        .valid(p_valid), .predicted_digit(p_digit), .scores(p_scores)
    );

    neuroforge_sequential DUT_SEQ (
        .clk(clk), .reset(reset), .start(start), .pixels(pixels),
        .valid(s_valid), .predicted_digit(s_digit), .scores(s_scores),
        .cycles_used(seq_cycles)
    );

    task run_one;
        input [511:0] image_data;
        input integer label_value;
        input integer expected_value;
        begin
            @(negedge clk);
            pixels = image_data;
            expected_label = label_value;
            expected_prediction = expected_value;
            start = 1;
            @(posedge clk); #1;
            start = 0;
            if (p_valid !== 1'b1) begin
                $display("FAIL: parallel valid not asserted");
                failed = failed + 1;
            end else if (p_digit !== expected_value[3:0]) begin
                $display("FAIL: Parallel prediction=%0d expected model=%0d true_label=%0d",
                         p_digit, expected_value, label_value);
                failed = failed + 1;
            end else begin
                $display("PASS: parallel prediction=%0d | label=%0d", p_digit, label_value);
                passed = passed + 1;
            end

            timeout_count = 0;
            while (s_valid !== 1'b1 && timeout_count < 1300) begin
                @(posedge clk); #1;
                timeout_count = timeout_count + 1;
            end
            if (s_valid !== 1'b1) begin
                $display("FAIL: sequential baseline timeout");
                failed = failed + 1;
            end else begin
                if (s_digit !== p_digit) begin
                    $display("FAIL: baseline class %0d differs from parallel class %0d", s_digit, p_digit);
                    failed = failed + 1;
                end else if (s_scores !== p_scores) begin
                    $display("FAIL: baseline scores differ from parallel scores");
                    failed = failed + 1;
                end else begin
                    $display("PASS: sequential matches parallel; cycles=%0d", seq_cycles);
                end
            end
        end
    endtask

    initial begin
        $display("=== NeuroForge parallel/sequential inference verification ===");
        repeat (3) @(posedge clk);
        #1 reset=0;

        run_one(512'h0000000b0e000000000000091008030000060e100f100a0000060710040c0a000000080f020f060000000a040a0c00000000000510020000000000080b000000, 4, 4);
        run_one(512'h00010f100800000000020f01090a000000000d07000e02000000030b0e10060000000000000a08000000000002100300000000050e0b0000000006100a000000, 6, 6);
        run_one(512'h00031008000000000003100c0000000000000f0a000000000000100b000000000000100a000801000000100e0f100500000110100a01000000000f0900000000, 1, 1);
        run_one(512'h00050f100b000000000c0f040e0a0000000a0c01070f000000020f100f100100000002090f0e0000000000010f0a00000000000c100500000000010e0c000000, 6, 6);
        run_one(512'h0000040e000000000000090a0000000000000d050000000000040d03070701000008100d090e0800000c0b00030f0100000c07080f070000000a100902000000, 9, 9);
        run_one(512'h000009100100000000000b0e020400000000101010100c0000091008040e0c00000d0c000810050000060305100900000000030f0a0000000000090f01000000, 4, 4);
        run_one(512'h000000040c000000000000080b0000000000010f040000000000070d0101000000000f100c0e040000030f02010e050000070c040d0a00000009100f09000000, 9, 7);
        run_one(512'h0000010a100f000000000b0d0507000000001003000000000000100a070702000000050b0f10050000000000000b060000000307080e040000030e100e0d0100, 5, 5);
        run_one(512'h000104060d0f0200000b1010100c000000020808100400000000000b0c000000000001100701010000000410050b0b000000000f0d100700000000020d0f0200, 2, 2);
        run_one(512'h0000030f000000000000080c0000000000000e100e07020000000c0c0b10060000000e06030e0200000110040e0600000000040d0b0000000000030d00000000, 4, 4);
        run_one(512'h0000030d1009000000010e05040b0500000707000000000000050a000000000000000b0f0b0b0200000000040a0f040000020405050f000000070d0c0c090000, 5, 5);
        run_one(512'h000210100b04000000050c000910010000060d0000000000000410080f0f02000004100a010b0400000110040007080000031007080f04000000060d0b050000, 9, 9);
        $display("=== TEST SUMMARY: parallel passes=%0d, failures=%0d ===", passed, failed);
        if (failed == 0) $display("ALL RTL TESTS PASSED");
        else $display("RTL TESTS NEED DEBUGGING");
        $finish;
    end
endmodule
