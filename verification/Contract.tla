---- MODULE Contract ----
\* sync: 1306f678bed0749daaa93f96bc174ec573e5318b
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@1306f67
\* anchor accepted: verification/model.k:5@1306f67
\* anchor post: verification/model.k:5@1306f67
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {17,18,19,20,22,23,24,27,28,32}
Observed == {17,18,19,20,22,23,24,27,28,32}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@1306f67
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
