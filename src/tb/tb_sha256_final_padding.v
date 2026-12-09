//======================================================================
//
// tb_sha256_final_padding.v
// -------------------------
// Testbench for the sha256 final padding. The testbench includes
// a sha256_core module instance to allow for testing with real
// testvectors.
//
//
// Author: Joachim Strömbergson
// Copyright (c) 2025, Assured AB
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or
// without modification, are permitted provided that the following
// conditions are met:
//
// 1. Redistributions of source code must retain the above copyright
//    notice, this list of conditions and the following disclaimer.
//
// 2. Redistributions in binary form must reproduce the above copyright
//    notice, this list of conditions and the following disclaimer in
//    the documentation and/or other materials provided with the
//    distribution.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
// "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
// LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
// FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
// COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
// INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING,
// BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
// LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
// CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT,
// STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
// ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF
// ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
//======================================================================

module tb_sha256_final_padding();

  //----------------------------------------------------------------
  // Internal constant and parameter definitions.
  //----------------------------------------------------------------
  parameter DISPLAY_STATE   = 0;

  parameter CLK_HALF_PERIOD = 1;
  parameter CLK_PERIOD      = 2 * CLK_HALF_PERIOD;


  //----------------------------------------------------------------
  // Register and Wire declarations.
  //----------------------------------------------------------------
  reg [63 : 0]   cycle_ctr;
  reg [31 : 0]   error_ctr;
  reg [31 : 0]   tc_ctr;

  reg            tb_display_state;

  reg            tb_clk;
  reg            tb_reset_n;
  reg            tb_init_in;
  reg            tb_next;
  reg            tb_final;
  reg [5 : 0]    tb_final_len;
  reg [511 : 0]  tb_block;

  wire           tb_core_ready;
  wire [255 : 0] tb_core_digest;
  wire           tb_core_valid;
  reg            tb_core_mode;

  wire           tb_padded_init;
  wire           tb_padded_next;
  wire [511 : 0] tb_padded_block;
  wire           tb_padded_ready;


  //----------------------------------------------------------------
  // sha256_final_padding devices under test.
  //----------------------------------------------------------------
  sha256_final_padding dut(
			   .clk(tb_clk),
			   .reset_n(tb_reset_n),

			   .init_in(tb_init_in),
			   .next_in(tb_next),
			   .final_in(tb_final),
			   .final_len(tb_final_len),
			   .block_in(tb_block),

			   .core_ready(tb_core_ready),

			   .init_out(tb_padded_init),
			   .next_out(tb_padded_next),
			   .ready_out(tb_padded_ready),
			   .block_out(tb_padded_block)
			  );

  sha256_core core(
		   .clk(tb_clk),
		   .reset_n(tb_reset_n),
		   .init(tb_padded_init),
		   .next(tb_padded_next),
		   .mode(tb_core_mode),
		   .block(tb_padded_block),
		   .ready(tb_core_ready),
		   .digest(tb_core_digest),
		   .digest_valid(tb_core_valid)
		   );


  //----------------------------------------------------------------
  // clk_gen
  //
  // Clock generator process.
  //----------------------------------------------------------------
  always
    begin : clk_gen
      #CLK_HALF_PERIOD tb_clk = !tb_clk;
    end // clk_gen


  //----------------------------------------------------------------
  // reset_dut
  //----------------------------------------------------------------
  task reset_dut;
    begin
      $display("Resetting DUT");
      tb_reset_n = 0;
      #(2 * CLK_PERIOD);
      tb_reset_n = 1;
      #(2 * CLK_PERIOD);
      $display("");
    end
  endtask // reset_dut


  //----------------------------------------------------------------
  // inc_tc_ctr()
  //----------------------------------------------------------------
  task inc_tc_ctr;
    begin
      tc_ctr = tc_ctr + 1;
    end
  endtask // inc_tc_ctr


  //----------------------------------------------------------------
  // inc_error_ctr()
  //----------------------------------------------------------------
  task inc_error_ctr;
    begin
      error_ctr = error_ctr + 1;
    end
  endtask // inc_error_ctr


  //----------------------------------------------------------------
  // enable_display_state()
  //----------------------------------------------------------------
  task enable_display_state;
    begin
      tb_display_state = 1;
    end
  endtask // enable_display_state


  //----------------------------------------------------------------
  // disable_display_state()
  //----------------------------------------------------------------
  task disable_display_state;
    begin
      tb_display_state = 0;
    end
  endtask // disable_display_state


  //----------------------------------------------------------------
  // wait_ready()
  //
  // Wait for the ready flag in the dut to be set.
  //
  // Note: It is the callers responsibility to call the function
  // when the dut is actively processing and will in fact at some
  // point set the flag.
  //----------------------------------------------------------------
  task wait_ready;
    begin
      #(CLK_PERIOD);
      while (!tb_padded_ready)
        begin
          #(CLK_PERIOD);
        end
    end
  endtask // wait_ready


  //----------------------------------------------------------------
  // sys_monitor()
  //
  // An always running process that creates a cycle counter and
  // conditionally displays information about the DUT.
  //----------------------------------------------------------------
  always
    begin : sys_monitor
      cycle_ctr = cycle_ctr + 1;
      #(CLK_PERIOD);
      if (tb_display_state)
        begin
//          dump_dut_state();
        end
    end


  //----------------------------------------------------------------
  // display_test_result()
  //
  // Display the accumulated test results.
  //----------------------------------------------------------------
  task display_test_result;
    begin
      if (error_ctr == 0)
        begin
          $display("-- All %02d test cases completed successfully", tc_ctr);
        end
      else
        begin
          $display("-- %2d test cases cases completed. %2d test cases did not complete successfully.", tc_ctr, error_ctr);
        end
    end
  endtask // display_test_result


  //----------------------------------------------------------------
  // dump_dut_state()
  //----------------------------------------------------------------
//  task dump_dut_state;
//    begin
//      $display("");
//      $display("DUT state at cycle: %08d", cycle_ctr);
//
//      $display("Inputs:");
//      $display("init_in: %1d, next_in: %1d, final_in: %1d, core_ready: %1d",
//	       dut.init_in, dut.next_in, dut.final_in, dut.core_ready);
//      $display("final_len: 0x%03x", dut.final_len);
//      $display("block_in: 0x%064x", dut.block_in);
//      $display("");
//
//      $display("Outputs:");
//      $display("init_out: %1d, next_out: %1d, ready_out: %1d",
//	       dut.init_out, dut.next_out, dut.ready_out);
//      $display("block_out: 0x%064x", dut.block_out);
//      $display("");
//
//      $display("Internal state:");
//      $display("padding_ctrl_reg: 0x%02x, padding_ctrl_new: 0x%02x, padding_ctrl_we: %1d",
//               dut.sha256_final_padding_ctrl_reg, dut.sha256_final_padding_ctrl_new,
//	       dut.sha256_final_padding_ctrl_we);
//
//      $display("bit_ctr_reg: 0x%016x, bit_ctr_new: 0x%016x, bit_ctr_rst: %1d, bit_ctr_inc: 0x%01x, bit_ctr_we: %1d",
//               dut.bit_ctr_reg, dut.bit_ctr_new, dut.bit_ctr_rst, dut.bit_ctr_inc, dut.bit_ctr_we);
//      $display("");
//      $display("");
//    end
//  endtask // dump_state


  //----------------------------------------------------------------
  // init_sim()
  //
  // Set the input to the DUT to defined values.
  //----------------------------------------------------------------
  task init_sim;
    begin
      cycle_ctr        = 0;
      error_ctr        = 0;
      tc_ctr           = 0;
      tb_display_state = 0;

      tb_clk           = 1'h0;
      tb_reset_n       = 1'h1;
      tb_init_in       = 1'h0;
      tb_next          = 1'h0;
      tb_final         = 1'h0;
      tb_final_len     = 6'h0;
      tb_block         = 512'h0;
      tb_core_mode     = 1'h1;
    end
  endtask // init


  //----------------------------------------------------------------
  // tc1
  // Test that padding for a zero length message is correct.
  //----------------------------------------------------------------
  task tc1;
    begin : tc1
      tb_display_state = 1;
      tc_ctr = tc_ctr + 1;
      $display("TC1 started: Padding of a zero length message.");

      $display("Init the core.");
      #(CLK_PERIOD);
      tb_init_in = 1'h1;
      #(CLK_PERIOD);
      tb_init_in = 1'h0;

      $display("Starting processing final block.");
      #(CLK_PERIOD);
      tb_block[511 : 0] = {512'h0};
      tb_final_len      = 6'd0;
      tb_final          = 1'h1;
      #(CLK_PERIOD);
      tb_final          = 1'h0;

      #(CLK_PERIOD);
      if (tb_padded_block == {8'h80, 504'h0}) begin
	    $display("Correct final block: 0x%064x", tb_padded_block);
      end
      else begin
	    $display("Incorrect final block: 0x%064x", tb_padded_block);
	    $display("Expected final block:  0x%064x", {8'h80, 440'h0,64'h00000000});
	    error_ctr = error_ctr + 1;
      end

      wait_ready();
      $display("Core done.");

      if (tb_core_digest == 256'he3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855) begin
	    $display("Correct digest: 0x%032x", tb_core_digest);
      end
      else begin
	    $display("Incorrect digest: 0x%032x", tb_core_digest);
	    $display("Expected digest:  0xe3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855");
	    error_ctr = error_ctr + 1;
      end

      $display("TC%2d completed", tc_ctr);
      $display();
      tb_display_state = 1;
    end
  endtask // tc1


  //----------------------------------------------------------------
  // tc2
  // Test that the FIPS 180-4 padding example in chapter
  // 5.1.1 works as intended. I.e. "the abc" message.
  //----------------------------------------------------------------
  task tc2;
    begin : tc2
      tb_display_state = 1;
      tc_ctr = tc_ctr + 1;
      $display("TC2 started: NIST FIPS 180-4 'abc' message padding example.");

      // Init the DUT.
      $display("Init the core.");
      tb_init_in = 1'h1;
      #(CLK_PERIOD);
      tb_init_in = 1'h0;
      #(CLK_PERIOD);

      $display("Starting processing final block.");
      tb_block[511 : 0] = {24'h616263, 488'h0};
      tb_final_len      = 6'd3;
      tb_final          = 1'h1;
      #(CLK_PERIOD);
      tb_final          = 1'h0;

      #(CLK_PERIOD);
      if (tb_padded_block == {24'h616263, 8'h80, 416'h0, 64'h00000018}) begin
	    $display("Correct final block: 0x%064x", tb_padded_block);
      end
      else begin
	    $display("Incorrect final block: 0x%064x", tb_padded_block);
	    $display("Expected final block:  0x%064x", {24'h616263, 8'h80, 416'h0, 64'h00000018});
	    error_ctr = error_ctr + 1;
      end

      wait_ready();
      $display("Core done.");

      if (tb_core_digest == 256'hba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad) begin
	    $display("Correct digest: 0x%032x", tb_core_digest);
      end
      else begin
	    $display("Incorrect digest: 0x%032x", tb_core_digest);
	    $display("Expected digest:  0xba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
	    error_ctr = error_ctr + 1;
      end

      $display("TC%2d completed", tc_ctr);
      $display();
      tb_display_state = 1;
    end
  endtask // tc2

  //----------------------------------------------------------------
  // tc3
  // Test that generates a whole block of "a" and then an empty
  // final block. In total 64 letters.
  //----------------------------------------------------------------
  task tc3;
    begin : tc3
      tb_display_state = 1;
      tc_ctr = tc_ctr + 1;
      $display("TC%2d started: 64 letters of 'a'.", tc_ctr);

      $display("Init the core.");
      tb_init_in = 1'h1;
      #(CLK_PERIOD);
      tb_init_in = 1'h0;
      #(CLK_PERIOD);
	  $display("");

      $display("Starting processing the first block.");
      tb_block[511 : 0] = {64{8'h61}};
      tb_next           = 1'h1;
      #(CLK_PERIOD);
      tb_next           = 1'h0;
      #(CLK_PERIOD);

      wait_ready();
      $display("Core processing of first block done.");
	  $display("Generated digest: 0x%032x", tb_core_digest);
	  $display("");

      #(CLK_PERIOD);
      $display("Starting processing final block.");
      tb_block[511 : 0] = {512'h0};
      tb_final_len      = 6'd0;
      tb_final          = 1'h1;
      #(CLK_PERIOD);
      tb_final          = 1'h0;
      #(CLK_PERIOD);

      if (tb_padded_block == {8'h80, 440'h0, 64'h00000200}) begin
	    $display("Correct final block: 0x%064x", tb_padded_block);
      end
      else begin
	    $display("Incorrect final block: 0x%064x", tb_padded_block);
	    $display("Expected final block:  0x%064x", {8'h80, 440'h0, 64'h00000200});
	    error_ctr = error_ctr + 1;
      end

      wait_ready();
      $display("Core processing of final block done.");

      if (tb_core_digest == 256'hffe054fe7ae0cb6dc65c3af9b61d5209f439851db43d0ba5997337df154668eb) begin
	    $display("Correct digest: 0x%032x", tb_core_digest);
      end
      else begin
	    $display("Incorrect digest: 0x%032x", tb_core_digest);
	    $display("Expected digest:  0xffe054fe7ae0cb6dc65c3af9b61d5209f439851db43d0ba5997337df154668eb");
	    error_ctr = error_ctr + 1;
      end

      $display("TC%2d completed", tc_ctr);
      $display();
      tb_display_state = 0;
    end
  endtask // tc3


  //----------------------------------------------------------------
  // tc4
  // Test that generates a whole block of "a" and then a final block
  // with a single "a". In total 65 letters.
  //----------------------------------------------------------------
  task tc4;
    begin : tc4
      tb_display_state = 1;
      tc_ctr = tc_ctr + 1;
      $display("TC%2d started: 65 letters of 'a'", tc_ctr);

      $display("Init the core.");
      tb_init_in = 1'h1;
      #(CLK_PERIOD);
      tb_init_in = 1'h0;
      #(CLK_PERIOD);
	  $display("");

      $display("Starting processing the first block");
      tb_block[511 : 0] = {64{8'h61}};
      tb_next           = 1'h1;
      #(CLK_PERIOD);
      tb_next           = 1'h0;
      #(CLK_PERIOD);

      wait_ready();
      $display("Core processing of first block done.");
	  $display("Generated digest: 0x%032x", tb_core_digest);
	  $display("");

      #(CLK_PERIOD);
      $display("Starting processing final block.");
      tb_block[511 : 0] = {8'h61, 504'h0};
      tb_final_len      = 6'd1;
      tb_final          = 1'h1;
      #(CLK_PERIOD);
      tb_final          = 1'h0;
      #(CLK_PERIOD);

      if (tb_padded_block == {8'h61, 8'h80, 432'h0, 64'h00000208}) begin
	    $display("Correct final block: 0x%064x", tb_padded_block);
      end
      else begin
	    $display("Incorrect final block: 0x%064x", tb_padded_block);
	    $display("Expected final block:  0x%064x", {8'h61, 8'h80, 432'h0, 64'h00000208});
	    error_ctr = error_ctr + 1;
      end

      wait_ready();
      $display("Core processing of final block done.");

      if (tb_core_digest == 256'h635361c48bb9eab14198e76ea8ab7f1a41685d6ad62aa9146d301d4f17eb0ae0) begin
	    $display("Correct digest: 0x%032x", tb_core_digest);
      end
      else begin
	    $display("Incorrect digest: 0x%032x", tb_core_digest);
	    $display("Expected digest:  0x635361c48bb9eab14198e76ea8ab7f1a41685d6ad62aa9146d301d4f17eb0ae0");
	    error_ctr = error_ctr + 1;
      end

      $display("TC%2d completed", tc_ctr);
      $display();
      tb_display_state = 0;
    end
  endtask // tc4


  //----------------------------------------------------------------
  // tc5 Test with a single block message containing 63 'a'. This
  // should trigger an extra block since the padding does not fit in
  // the same block.
  // ----------------------------------------------------------------
  task tc5;
    begin : tc5
      tb_display_state = 1;
      tc_ctr = tc_ctr + 1;
      $display("TC5 started: Single block with 63 letters of 'a'.");

      // Init the DUT.
      $display("Init the core.");
      tb_init_in = 1'h1;
      #(CLK_PERIOD);
      tb_init_in = 1'h0;
      #(CLK_PERIOD);

      $display("Starting processing final block.");
      tb_block[511 : 0] = {{63{8'h61}}, 8'h0};
      tb_final_len      = 6'd63;
      tb_final          = 1'h1;
      #(CLK_PERIOD);
      tb_final          = 1'h0;

      wait_ready();
      $display("Core done.");

      if (tb_core_digest == 256'h7d3e74a05d7db15bce4ad9ec0658ea98e3f06eeecf16b4c6fff2da457ddc2f34) begin
	    $display("Correct digest: 0x%032x", tb_core_digest);
      end
      else begin
	    $display("Incorrect digest: 0x%032x", tb_core_digest);
	    $display("Expected digest:  0x7d3e74a05d7db15bce4ad9ec0658ea98e3f06eeecf16b4c6fff2da457ddc2f34");
	    error_ctr = error_ctr + 1;
      end

      $display("TC%2d completed", tc_ctr);
      $display();
      tb_display_state = 1;
    end
  endtask // tc5


  //----------------------------------------------------------------
  // tc6
  // Test with 55 letters of 'a'. The length field fits in the
  // final block.
  //----------------------------------------------------------------
  task tc6;
    begin : tc6
      tb_display_state = 1;
      tc_ctr = tc_ctr + 1;
      $display("TC6 started: 55 letters of 'a'.");

      $display("Init the core.");
      tb_init_in = 1'h1;
      #(CLK_PERIOD);
      tb_init_in = 1'h0;
      #(CLK_PERIOD);

      $display("Starting processing final block.");
      tb_block[511 : 0] = {{55{8'h61}}, 72'h0};
      tb_final_len      = 6'd55;
      tb_final          = 1'h1;
      #(CLK_PERIOD);
      tb_final          = 1'h0;

      #(CLK_PERIOD);
      if (tb_padded_block == {{55{8'h61}}, 8'h80, 64'd440}) begin
        $display("Correct final block: 0x%064x", tb_padded_block);
      end
      else begin
        $display("Incorrect final block: 0x%064x", tb_padded_block);
        $display("Expected final block:  0x%064x", {{55{8'h61}}, 8'h80, 64'd440});
        error_ctr = error_ctr + 1;
      end

      wait_ready();
      $display("Core done.");

      if (tb_core_digest == 256'h9f4390f8d30c2dd92ec9f095b65e2b9ae9b0a925a5258e241c9f1e910f734318) begin
        $display("Correct digest: 0x%064x", tb_core_digest);
      end
      else begin
        $display("Incorrect digest: 0x%064x", tb_core_digest);
        $display("Expected digest:  0x9f4390f8d30c2dd92ec9f095b65e2b9ae9b0a925a5258e241c9f1e910f734318");
        error_ctr = error_ctr + 1;
      end

      $display("TC%2d completed", tc_ctr);
      $display();
      tb_display_state = 0;
    end
  endtask // tc6


  //----------------------------------------------------------------
  // two_padding_block_test
  // Test 56 or 120 letters of 'a'. The length field goes in an extra block.
  //----------------------------------------------------------------
  task two_padding_block_test(input           has_full_block,
                              input [63 : 0]  bit_length,
                              input [255 : 0] expected_digest);
    begin : two_padding_block_test
      tb_display_state = 1;
      tc_ctr = tc_ctr + 1;
      $display("TC%2d started: %0d letters of 'a'.", tc_ctr, bit_length >> 3);

      $display("Init the core.");
      tb_init_in = 1'h1;
      #(CLK_PERIOD);
      tb_init_in = 1'h0;
      #(CLK_PERIOD);

      if (has_full_block) begin
        $display("Starting processing the first block.");
        tb_block = {64{8'h61}};
        tb_next = 1'h1;
        #(CLK_PERIOD);
        tb_next = 1'h0;
        #(CLK_PERIOD);
        wait_ready();
        #(CLK_PERIOD);
      end

      $display("Starting processing final block.");
      tb_block[511 : 0] = {{56{8'h61}}, 64'h0};
      tb_final_len      = 6'd56;
      tb_final          = 1'h1;
      #(CLK_PERIOD);
      tb_final          = 1'h0;

      #(CLK_PERIOD);
      if (tb_padded_block == {{56{8'h61}}, 8'h80, 56'h0}) begin
        $display("Correct final block: 0x%064x", tb_padded_block);
      end
      else begin
        $display("Incorrect final block: 0x%064x", tb_padded_block);
        $display("Expected final block:  0x%064x", {{56{8'h61}}, 8'h80, 56'h0});
        error_ctr = error_ctr + 1;
      end

      // Wait for the core to start the final block, then for the extra block.
      wait (!tb_core_ready);
      wait (tb_core_ready && tb_padded_next);
      @(negedge tb_clk);
      if (tb_padded_block == {448'h0, bit_length}) begin
        $display("Correct extra block: 0x%064x", tb_padded_block);
      end
      else begin
        $display("Incorrect extra block: 0x%064x", tb_padded_block);
        $display("Expected extra block:  0x%064x", {448'h0, bit_length});
        error_ctr = error_ctr + 1;
      end

      wait_ready();
      $display("Core done.");

      if (tb_core_digest == expected_digest) begin
        $display("Correct digest: 0x%064x", tb_core_digest);
      end
      else begin
        $display("Incorrect digest: 0x%064x", tb_core_digest);
        $display("Expected digest:  0x%064x", expected_digest);
        error_ctr = error_ctr + 1;
      end

      $display("TC%2d completed", tc_ctr);
      $display();
      tb_display_state = 0;
    end
  endtask // two_padding_block_test


  //----------------------------------------------------------------
  // sha256_final_padding_test
  //----------------------------------------------------------------
  initial
    begin : sha256_final_padding_test
      $display("- Testbench for sha256_final_padding started -");
      $display("----------------------------------------------");
      $display("");

      $display("Dumping top vcd-file.");
      $dumpfile("final_padding_wave.vcd");
      $dumpvars(0, tb_sha256_final_padding);

      init_sim();
      reset_dut();
      tc1();
      tc2();
      tc3();
      tc4();
      tc5();
      tc6();
      two_padding_block_test(1'b0, 64'd448,
                             256'hb35439a4ac6f0948b6d6f9e3c6af0f5f590ce20f1bde7090ef7970686ec6738a);
      two_padding_block_test(1'b1, 64'd960,
                             256'h2f3d335432c70b580af0e8e1b3674a7c020d683aa5f73aaaedfdc55af904c21c);

      display_test_result();

      $display("");
      $display("- Testbench for sha256_final_padding completed -");
      $display("------------------------------------------------");

      $finish_and_return(error_ctr);
    end // sha256_final_padding_test
endmodule // tb_sha256_final_padding

//======================================================================
// EOF tb_sha256_final_padding.v
//======================================================================
