// calculator fsm

module calculator (
    input  wire       CLK,          // system clock
    input  wire       RSTb,         // asynchronous, active low
    input  wire [7:0] RX_DATA,      // received byte from uart_rx
    input  wire       RX_VALID,     // one-clock pulse when RX_DATA is valid
    output reg  [15:0] RESULT,      // parallel data to transmit to uart_tx, max value 9999 + 9999 = 19998 
    output reg        RESULT_READY, // one-clock pulse when RESULT is ready to be sent to uart_tx
    output reg        ERROR         // Error indication
);

    // register

    reg [14:0] op_a;                // operand a
    reg [14:0] op_b;                // operand b
    reg [2:0]  dig_cnt;             // counter digits

    reg operator;                   // 0 = add, 1 = sub

    reg [2:0] state;                 // state of the FSM


    // state

    localparam S_IDLE      = 3'd0;
    localparam S_DIGIT_A   = 3'd1;
    localparam S_DIGIT_B   = 3'd2;
    localparam S_SEND      = 3'd3;


    // ASCII table

    localparam ASCII_0      = 8'h30; 
    localparam ASCII_9      = 8'h39; 
    localparam ASCII_ADD    = 8'h2B; 
    localparam ASCII_SUB    = 8'h2D; 
    localparam ASCII_EQ     = 8'h3D; 
    localparam ASCII_CR     = 8'h0D; 
    localparam ASCII_LF     = 8'h0A; 
 

    // FSM

    always @(posedge CLK or negedge RSTb) begin

        if(!RSTb) begin
            op_a            <= 15'd0;
            op_b            <= 15'd0;
            dig_cnt         <= 3'd0;
            operator        <= 1'b0;
            RESULT          <= 16'd0;
            RESULT_READY    <= 1'b0;
            ERROR           <= 1'b0;
            state           <= S_IDLE;
        end

        else begin

            RESULT_READY <= 1'b0;

            case(state)

                S_IDLE: begin
                    if(RX_VALID) begin
                        if(RX_DATA >= ASCII_0 && RX_DATA <= ASCII_9) begin
                            //op_a    <= RX_DATA - ASCII_0;
                            op_a <= {11'd0, RX_DATA[3:0]};      // keep only the lower 4 bits for the digit
                            dig_cnt <= 3'd1;
                            op_b    <= 15'd0;
                            ERROR   <= 1'b0;
                            state   <= S_DIGIT_A;
                        end
                    end
                end

                S_DIGIT_A: begin
                    if(RX_VALID) begin
                        if((RX_DATA >= ASCII_0 && RX_DATA <= ASCII_9) && dig_cnt < 3'd4) begin
                            //op_a <= op_a * 10 + (RX_DATA - ASCII_0);
                            op_a <= op_a * 10 + {11'd0, RX_DATA[3:0]};
                            dig_cnt <= dig_cnt + 3'd1;
                        end
                        else if(RX_DATA == ASCII_ADD) begin
                            operator <= 1'b0; // add
                            dig_cnt <= 3'd0;
                            state <= S_DIGIT_B;
                        end
                        else if(RX_DATA == ASCII_SUB) begin
                            operator <= 1'b1; // sub
                            dig_cnt <= 3'd0;
                            state <= S_DIGIT_B;
                        end
                    end
                end

                S_DIGIT_B: begin
                    if(RX_VALID) begin
                        if((RX_DATA >= ASCII_0 && RX_DATA <= ASCII_9) && dig_cnt < 3'd4) begin
                            //op_b <= op_b * 10 + (RX_DATA - ASCII_0);
                            op_b <= op_b * 10 + {11'd0, RX_DATA[3:0]};
                            dig_cnt <= dig_cnt + 3'd1;
                        end
                        else if(RX_DATA == ASCII_EQ) begin
                            state <= S_SEND;
                        end
                    end
                end

                S_SEND: begin
                    if(operator == 1'b0) begin
                        RESULT <= op_a + op_b;
                    end
                    else begin
                        if(op_a >= op_b) begin
                            RESULT <= op_a - op_b;
                        end
                        else begin
                            RESULT <= 16'd0;
                            ERROR <= 1'b1; // error: negative result
                        end
                    end
                    RESULT_READY <= 1'b1;

                    // reset for next calculation
                    op_a    <= 15'd0;
                    op_b    <= 15'd0;
                    dig_cnt <= 3'd0;
                    operator <= 1'b0;
                    state <= S_IDLE;
                end

                default: begin

                    op_a    <= 15'd0;
                    op_b    <= 15'd0;
                    dig_cnt <= 3'd0;
                    operator <= 1'b0;   
                    state <= S_IDLE;

                end

            endcase
        
            end
    end

endmodule
