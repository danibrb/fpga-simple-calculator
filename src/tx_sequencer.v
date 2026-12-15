// transmitter sequencer, send a BCD number (5 digits, MSB first) followed by CR LF
// also echo character received from terminal

module tx_sequencer (
    input  wire       CLK,        // system clock
    input  wire       RSTb,       // active-low reset
    input  wire [7:0] RX_DATA,    // data from terminal to echo back
    input  wire       RX_VALID,   // valid signal from uart_rx
    input  wire [19:0] BCD,       // 5 BCD digits to send
    input  wire       START,      // start sending the BCD number (wire to RESULT_READY)
    output reg        TX_START,   // start signal for uart_tx
    output reg [7:0]  TX_DATA,    // data to send to uart_tx
    input  wire       TX_BUSY      // busy signal from uart_tx
);

    reg [2:0]   state;               // current state
    reg [2:0]   char_index;          // 0..4 = BCD digits (MSB first), 5 = CR, 6 = LF
    reg [7:0]   echo_data;           // data to echo back to terminal
    reg [19:0]  bcd_reg;             // register to hold BCD number for sending

    localparam  S_IDLE = 3'd0,
                S_ECHO = 3'd1,
                S_SEND = 3'd2,  
                S_WAIT = 3'd3;

    always @(posedge CLK or negedge RSTb) begin
        if (!RSTb) begin
            state       <= S_IDLE;
            char_index <= 3'd0;
            TX_START    <= 1'b0;
            TX_DATA     <= 8'd0;
            echo_data   <= 8'd0;
            bcd_reg     <= 20'd0;
        end
        else begin
            case (state)
                S_IDLE: begin
                    TX_START <= 1'b0; // TX_START is low in IDLE
                    if (START) begin
                        char_index <= 3'd0; // reset character index
                        bcd_reg <= BCD; // store BCD number
                        state <= S_SEND;       // move to SEND state
                    end
                    else if (RX_VALID) begin
                        echo_data <= RX_DATA; // capture received data for echo
                        state <= S_ECHO;       // move to ECHO state
                    end
                end

                S_ECHO: begin
                    if (!TX_BUSY) begin
                        TX_DATA <= echo_data;   // send echoed data
                        TX_START <= 1'b1;       // signal uart_tx to start sending
                        state <= S_IDLE;        // move to IDLE state
                    end
                end

                S_SEND: begin
                    if (!TX_BUSY) begin // wait for uart_tx to finish sending
                        if (char_index < 3'd5) begin
                            TX_DATA <= {4'd3, bcd_reg[(3'd4 - char_index)*4 +: 4]}; // send current BCD digit as ASCII, MSB first
                        end else if (char_index == 3'd5) begin
                            TX_DATA <= 8'd13; // send carriage return (CR)
                        end else if (char_index == 3'd6) begin
                            TX_DATA <= 8'd10; // send line feed (LF)
                        end
                        TX_START <= 1'b1; // signal uart_tx to start sending
                        state <= S_WAIT; // move to WAIT state to wait for uart_tx to finish
                    end
                end

                S_WAIT: begin
                    TX_START <= 1'b0; // clear TX_START after one clock cycle
                    if (char_index < 3'd6) begin // more characters to send (digits, CR, LF)
                        char_index <= char_index + 3'd1; // move to next digit
                        state <= S_SEND; // go back to SEND state for next digit
                    end else begin
                        state <= S_IDLE; // all digits sent, go back to IDLE
                    end
                end

                default: state <= S_IDLE; // default case to handle unexpected states

            endcase
        end
    end

endmodule