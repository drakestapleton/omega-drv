// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Independent properties inserted inside om_bank for Yosys SAT only.
// No reset assumption. Each predecessor and all peripheral responses
// are unconstrained except for the one-bit sampling guard.
    reg sampled=0;
    always @(posedge clk) begin
        sampled<=1;
        assert (ready==(!reset && (state==SELECT ||
                (state==BODY && hash_ready) || (state==PROOF && core_ready))));
        if (state==PREFIX) assert (drive && byte_in==statement[7:0]);
        if (state==PROOF)
            assert (drive==(valid && (last==(remaining==1))) && byte_in==data);
        if (state!=PREFIX && state!=PROOF) assert (!drive);
        if (sampled) begin
            if ($past(reset)) begin
                assert (state==SELECT && !accepted && !done && result==255 && slot==0);
            end else begin
                if (accepted && !$past(accepted))
                    assert (state==HALT && done && result==0 &&
                        $past(state==DRAIN && core_done && core_ok && core_rc==0 && remaining==0));
                if (!$past(accepted) && state!=HALT) assert (!accepted);
                if (!$past(state==SELECT && valid && !last && data<8))
                    assert (slot==$past(slot));
                case ($past(state))
                    SELECT: if ($past(valid)) begin
                        if ($past(last || data>=8)) assert (state==HALT && done && !accepted && result==94);
                        else assert (state==LOOKUP && slot==$past(data[2:0]));
                    end else assert (state==SELECT);
                    LOOKUP: assert (state==BODY && remaining>=128 && remaining<524288);
                    BODY: if (!$past(ready && valid))
                        assert (state==BODY && remaining==$past(remaining));
                    else if ($past(last)) assert (state==HALT && done && !accepted && result==71);
                    else begin
                        assert (remaining==($past(remaining)-19'd1));
                        assert (state==($past(remaining)==1 ? FINISH : BODY));
                    end
                    FINISH: if ($past(hash_done)) begin
                        assert (state==CHECK);
                        assert ((&equal_parts)==$past(digest==expected));
                    end else assert (state==FINISH);
                    CHECK: if ($past(&equal_parts)) assert (state==PREFIX && index==0);
                        else assert (state==HALT && done && !accepted && result==93);
                    PREFIX: if ($past(core_done)) assert (state==HALT && !accepted);
                        else if ($past(core_ready)) assert (state==ADVANCE);
                        else assert (state==PREFIX && statement==$past(statement));
                    ADVANCE: begin
                        assert (statement==($past(statement)>>8) && index==($past(index)+6'd1));
                        if ($past(index)==47) assert (state==PROOF && remaining==191416);
                        else assert (state==PREFIX);
                    end
                    PROOF: if ($past(core_done)) assert (state==HALT && done && !accepted);
                        else if (!$past(ready && valid))
                            assert (state==PROOF && remaining==$past(remaining));
                        else if ($past(last!=(remaining==1)))
                            assert (state==HALT && done && !accepted && result==71);
                        else assert (state==NEXT && remaining==$past(remaining));
                    NEXT: begin
                        assert (remaining==($past(remaining)-19'd1));
                        assert (state==($past(remaining)==1 ? DRAIN : PROOF));
                    end
                    DRAIN: if ($past(core_done)) begin
                        assert (state==HALT && done);
                        assert (accepted==$past(core_ok && core_rc==0 && remaining==0));
                        assert (accepted==(result==0));
                    end else assert (state==DRAIN && accepted==$past(accepted));
                    HALT: assert (state==HALT && result==$past(result) &&
                            accepted==$past(accepted) && done==$past(done));
                    default: assert (state==HALT && done && !accepted && result==82);
                endcase
            end
        end
    end
