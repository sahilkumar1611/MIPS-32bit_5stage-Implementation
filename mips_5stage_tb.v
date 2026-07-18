`timescale 1ns / 1ps

module test_mips();
reg clk1, clk2;
    integer k;
    pipe_MIPS32 mips(clk1, clk2);

    initial begin 
        clk1=0; 
        clk2=0;
        repeat(20) begin 
            #5 clk1=1; #5 clk1=0;  // generating two phase clocks
            #5 clk2=1; #5 clk2=0;
        end
    end

    initial begin 
        for(k=0; k<31; k=k+1) begin 
            mips.REGISTER[k]=k; // initiasiling the genral purpose register
            // here we are reffering to pipe_MIPS32 registers which are GPR 
            // we do refernce using as here we want to refer REGISTER of mips ie pipe_MIPS
            // so we used the mips. REGISTER[k]
        end
        mips.MEM[0]= 32'h2801000a;  //ADDI R1, R0,10   here we are feeding instructions in memory
        mips.MEM[1]= 32'h28020012 ; //ADDI R2, R0, 20
        mips.MEM[2]= 32'h28030019  ; // ADDI R3, R0, 25
        // HERE We have inserted dummy instruction because we have to deal with data hazard
        mips.MEM[3]= 32'h0ce77800;/// *DUMMY INSTRUCTION* OR R7, R7, R7  
        mips.MEM[4]= 32'h0ce77800; // dummy instruction
        mips.MEM[5]= 32'h00222000;  // ADD R4, R1, R2
        mips.MEM[6]= 32'h0ce77800; 
        mips.MEM[7]= 32'h00832800;   // ADD R5, R4, R3
        mips.MEM[8]= 32'hfc000000;    // HLT

        // HERE We have setting HALTED, PC and BRANCH is 0
        
        mips.HALTED=0;
        mips.PC=0;
        mips.BRANCH_TAKEN=0;
        // Clear the pipeline registers to prevent accidental HALTs at startup
        mips.IF_ID_IR = 0;
        mips.ID_EX_IR = 0;
        mips.EX_MEM_IR = 0;
        mips.MEM_WB_IR = 0;
        
        mips.ID_EX_TYPE = 0;
        mips.EX_MEM_TYPE = 0;
        mips.MEM_WB_TYPE = 0;
        #280               // Sufficient delay amount inserted
        for(k=0; k<8; k=k+1) begin 
             $display("R%1d - %2d", k, mips. REGISTER[k]);
        end
        end
        initial begin 
            $dumpfile("mips.vcd");
            $dumpvars(0,test_mips);
            #300 $finish;
            end
endmodule

