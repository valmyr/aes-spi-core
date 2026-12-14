module tb;


    logic       clock;
    logic       nreset;


  
    logic [7:0] uut_shiftrows_input_data[0:3][0:3];
    logic [7:0] uut_shiftrows_output_data[0:3][0:3];

    localparam MATRIX_LEN = 4;

    inv_shift_rows #(.MATRIX_LEN(MATRIX_LEN))uut_shiftrows(
        .ena(1'b1),
        .clock(clock),
        .nreset(nreset),
        .input_data(uut_shiftrows_input_data),
        .output_data(uut_shiftrows_output_data)
    );

    initial begin
        // Basic: dump all signals from tb_top downward, all hierarchy
        $fsdbDumpfile("waves.fsdb");
        $fsdbDumpvars(0, tb);         // 0 = all levels of hierarchy
        
        // Dump multi-dimensional arrays (memories, packed arrays)
        $fsdbDumpMDA();
        clock = 0;
        nreset = 1;
        #1
        nreset =0;
        #1 
        nreset =1;
        //Exemple
        //Direta
        //uut_shiftrows_input_data = '{
        //    '{8'h63,8'hca,8'hb7,8'h04},  // Linha 0[cite: 1]
        //    '{8'h09,8'h53,8'hd0,8'h51},  // Linha 1[cite: 1]
        //    '{8'hcd,8'h60,8'he0,8'he7},  // Linha 2[cite: 1]
        //    '{8'hba,8'h70,8'he1,8'h8c}   // Linha 3[cite: 1]
        //};
        //Inversa
        uut_shiftrows_input_data = '{
            '{8'hbd,8'hb5,8'h21,8'h89},  // Linha 0[cite: 1]
            '{8'hf2,8'h61,8'hb6,8'h3d},  // Linha 1[cite: 1]
            '{8'h0b,8'h10,8'h7c,8'h9e},  // Linha 2[cite: 1]
            '{8'h8b,8'h6e,8'h77,8'h6e}   // Linha 3[cite: 1]
        };

/*

        uut_shiftrows_input_data = '{
            '{8'h63, 8'h53, 8'he0, 8'h8c},  // Linha 0[cite: 1]
            '{8'h09,8'h60, 8'he1, 8'h04},  // Linha 1[cite: 1]
            '{8'hcd, 8'h70,8'hb7, 8'h51},  // Linha 2[cite: 1]
            '{8'hba, 8'hca, 8'hd0,8'he7}   // Linha 3[cite: 1]
        };
        */
        // Optional: stop dumping after N ns to limit file size
        #(40);
        $fsdbDumpoff;
        $finish;

    end

    always #1 clock = ~clock;
    


endmodule