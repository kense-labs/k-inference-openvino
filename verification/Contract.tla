---- MODULE Contract ----
\* sync: 1b286c1d23c9b5c8812ed9b618c2a7d3ba76ba48
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:6@1b286c1
\* anchor accepted: verification/model.k:6@1b286c1
\* anchor post: verification/model.k:6@1b286c1
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,4,5,6,7,8}
Observed == {3,4,5,6,7,8}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:6@1b286c1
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
