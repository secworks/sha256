//======================================================================
//
// sha256_core_with_final_padding.v
// --------------------------------
// Connects the SHA-256 core to the message padding module.
// Padding follows FIPS 180-4, section 5.1.1, for byte-aligned messages.
//
//
// Author: Joachim Strömbergson
// Copyright (c) 2024,  Asssured AB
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

module sha256_core_with_final_padding(
    input wire            clk,
    input wire            reset_n,

    input wire            init,
    input wire            next,
    input wire            mode,
    input wire            final_block,
    input wire [5 : 0]    final_len,
    input wire [511 : 0]  block,

    output wire           ready,
    output wire [255 : 0] digest,
    output wire           digest_valid
  );

  wire           padding_to_core_init;
  wire           padding_to_core_next;
  wire [511 : 0] padding_to_core_block;
  wire           core_to_padding_ready;

  sha256_final_padding sha256_final_padding_inst(
    .clk(clk),
    .reset_n(reset_n),
    .init_in(init),
    .next_in(next),
    .final_in(final_block),
    .final_len(final_len),
    .block_in(block),
    .core_ready(core_to_padding_ready),
    .init_out(padding_to_core_init),
    .next_out(padding_to_core_next),
    .ready_out(ready),
    .block_out(padding_to_core_block)
  );

  sha256_core sha256_core_inst(
    .clk(clk),
    .reset_n(reset_n),
    .init(padding_to_core_init),
    .next(padding_to_core_next),
    .mode(mode),
    .block(padding_to_core_block),
    .ready(core_to_padding_ready),
    .digest(digest),
    .digest_valid(digest_valid)
  );

endmodule // sha256_core_with_final_padding
