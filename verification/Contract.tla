---- MODULE Contract ----
\* sync: 4d37efead9fa7c99a69fe99d07925bc2e680a3bc
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@4d37efe
\* anchor accepted: verification/model.k:5@4d37efe
\* anchor post: verification/model.k:5@4d37efe
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,7}
Observed == {1,7}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@4d37efe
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
