// Stump ALU
// Implement your Stump ALU here
//
// Created by Paul W Nutter, Feb 2015
//
// ** Update this header **
//

`include "Stump_definitions.v"

// 'include' definitions of function codes etc.
// e.g. can use "`ADD" instead of "'h0" to aid readability
// Substitute your own definitions if you prefer by
// modifying Stump_definitions.v

/*----------------------------------------------------------------------------*/

/** 
	!!! DO NOT augment the interface for the Stump_ALU module        		  !!!
	!!! Altering the interface could cause compilation and synthesis errors.  !!!
*/
module Stump_ALU (input  wire [15:0] operand_A,		// First operand
                  input  wire [15:0] operand_B,		// Second operand
                  input  wire [ 2:0] func,		    // Function specifier
                  input  wire        c_in,		    // Carry input
                  input  wire        csh,  		    // Carry from shifter
                  output reg  [15:0] result,		// ALU output
                  output reg  [ 3:0] flags_out);	// Flags {N, Z, V, C}


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -*/
/* Declarations of any internal signals and buses used                        */
    //17-Bit Adder (to capture Cout in bit 16)
    reg [16:0] sum;
    reg [15:0] eff_B;
    reg eff_Cin;
    
    //Flags
    reg N,Z,V,C;

    //Operation Type
    reg is_arith;
    reg is_logic;
    
/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -*/

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -*/
/* Verilog code                                                               */
    always @(*)
        begin
            result = 16'h0000;
            flags_out = 4'b0000;
            
            sum = 17'd0;
            eff_B = 16'd0;
            eff_Cin = 1'b0;
            
            N = 1'b0;
            Z = 1'b0;
            V = 1'b0;
            C = 1'b0;
            
            is_arith = 1'b0;
            is_logic = 1'b0;
            
            //Functions
            case(func)
                `ADD:
                    begin
                        eff_B = operand_B;
                        eff_Cin = 1'b0;
                        is_arith = 1'b1;
                    end
    
                `ADC:
                    begin
                        eff_B = operand_B;
                        eff_Cin = c_in;
                        is_arith = 1'b1;
                    end
    
                `SUB:
                    begin
                        eff_B = ~operand_B;
                        eff_Cin = 1'b1;
                        is_arith = 1'b1;
                    end
    
                `SBC:
                    begin
                        eff_B = ~operand_B;
                        eff_Cin = c_in;
                        is_arith = 1'b1;
                    end
    
                `AND:
                    begin
                        result = operand_A & operand_B;
                        is_logic = 1'b1;
                    end
    
                `OR:
                    begin
                        result = operand_A | operand_B;
                        is_logic = 1'b1;
                    end
    
                `LDST:
                    begin
                        eff_B = operand_B;
                        eff_Cin = 1'b0;
                        is_arith = 1'b1;
                    end
    
                `BCC:
                    begin
                        eff_B = operand_B;
                        eff_Cin = 1'b0;
                        is_arith = 1'b1;
                    end
    
                default:
                    begin
                        //keeping default values
                    end
            endcase
            
            // Arithmetic Datapath
            if (is_arith)
                begin
                    sum = {1'b0, operand_A} + {1'b0, eff_B} + eff_Cin;
                    result = sum[15:0];
                end
                
            //Flags
            N = result[15];
            Z = (result == 16'h0000);
            
            if (is_arith)
                begin
                    //Substraction functions
                    if (func == `SUB || func == `SBC)
                        begin
                            V = (operand_A[15] ^ operand_B[15]) & (result[15] ^ operand_A[15]);
                        end
                    //Addition functions
                    else
                        begin
                            V = (~(operand_A[15] ^ operand_B[15])) & (result[15] ^ operand_A[15]);
                        end
                 end
             else
                begin
                    V = 1'b0;
                end
                
             //if logic carry->csh, if arithmetic carry->carry-out
             if (is_logic)
                begin
                    C = csh;
                end
             else if (is_arith)
                begin
                    C = (func == `SUB || func == `SBC) ? ~sum[16] : sum[16];
                end
             else
                begin
                    C = 1'b0;
                end
                
             if (func == `LDST || func == `BCC)
                begin
                    flags_out = 4'b0000;
                end
             else
                begin
                    flags_out = {N, Z, V, C};
                end
         end         
            
          


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -*/

/*----------------------------------------------------------------------------*/

endmodule

/*============================================================================*/

