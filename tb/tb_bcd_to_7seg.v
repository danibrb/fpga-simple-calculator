`timescale 1ns/1ns

module tb_bcd_to_7seg;

parameter step = 20;            // time between input changes (ns)

    reg  [3:0] bcd_sig;
    wire [6:0] seg_sig;         // {g,f,e,d,c,b,a}, active low
    integer    k;

bcd_to_7seg DUT(
    .bcd(bcd_sig),
    .seg(seg_sig)
    );

// Time 0 values
    initial
    begin
        bcd_sig = 4'd0;
    end

// Main test vectors
// execute a: "run -all" command in QuestaSim

    initial
    begin
        Sleep(2);

        // valid BCD digits
        for (k = 0; k <= 9; k = k + 1)
            apply_digit(k);

        // non-BCD codes
        for (k = 10; k <= 15; k = k + 1)
            apply_digit(k);

        Sleep(2);
        $display("# End Simulation @%0t ns",$stime);
        $stop();
    end

// Utility tasks
task Sleep;
input [31:0] waittime;
begin
    repeat(waittime)
        #step;
end
endtask // Sleep

// Apply one digit, wait, print the segment pattern
task apply_digit;
input [3:0] digit;
begin
    bcd_sig = digit;
    #step;
    $display("# bcd=%2d -> seg(gfedcba)=%b @%0t ns", bcd_sig, seg_sig, $stime);
end
endtask // apply_digit

endmodule