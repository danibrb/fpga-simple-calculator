`timescale 1ns/1ns

module tb_bin2bcd;

parameter step = 20;            // time between input changes (ns)

    reg  [15:0] bin_sig;
    wire [19:0] bcd_sig;

bin2bcd DUT(
    .bin(bin_sig),
    .bcd(bcd_sig)
    );

// Time 0 values
    initial
    begin
        bin_sig = 16'd0;
    end

// Main test vectors
// execute a: "run -all" command in QuestaSim

    initial
    begin
        Sleep(2);

        
        apply_value(16'd0);
        apply_value(16'd1);
        apply_value(16'd9);         
        apply_value(16'd10);        
        apply_value(16'd99);
        apply_value(16'd100);
        apply_value(16'd999);
        apply_value(16'd1000);
        apply_value(16'd9999);
        apply_value(16'd10000);

        apply_value(16'd19998);     // largest calculator result: 9999 + 9999
        apply_value(16'd65535);     // largest 16-bit value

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

// Apply one binary value, wait, print the BCD result
task apply_value;
input [15:0] value;
begin
    bin_sig = value;
    #step;
    $display("# bin=%5d -> bcd=%h @%0t ns", bin_sig, bcd_sig, $stime);
end
endtask // apply_value

endmodule