# DO η v140 — Local scheduling, conservative transport and descent

The sole direct import is v139. The independent Kuu basis, the physical C60 incidence data, histories and genuine witnesses remain unchanged.

- Each face compares its own measurements at two times. Neighbour rounds propagate only conjunctions of those bits. A finite topology-dependent number of rounds suffices, uniformly over measurements. The resulting local counts give v139's fair schedule. This synchronous construction uses common time indices, reliable rounds, unbounded local histories and the same public order. No numerical optimization of the round bound is claimed.
- Reservations cycle through every direction and fresh samples are taken at the reserved version. Atomic reservation and eventual majority accuracy are required. With these hypotheses ongoing competing writes do not starve an edge. For variable rates the clock proof tolerates two bad readings per five. Three must still represent the current rate despite delay. The correction uses the v139 consensus process on initial estimates and tracks effective frequency, not phase error.
- A unit of stock can move between arbitrary faces with room at the destination. Induction on total surplus realizes every fixed-mass stock profile. Phases are retained along the constructed script. The all-empty state gives a counterexample to reachability including arbitrary target phases.
- A finite Metropolis kernel proposes uniformly, accepts with the weight ratio capped at one and returns rejection mass to the diagonal. For any strictly positive weights its normalized law is stationary by detailed balance. A uniform proposal on a nonempty fixed-mass profile fibre can be implemented by an entire conservative script. The proposal is not a single adjacent move. For nonnegative integer gaps d with an attained zero, weights at step n are r^(n d). The equilibrium mass of each positive gap tends to zero. For the evolving chain the proof uses normalized marginals obeying the transition law and 1−1/card < r < 1. It proves convergence of the mass outside the zero set to zero.
- Window objects with isomorphisms satisfying the cocycle are effective for set covers. Compatible arrows glue uniquely. Every patch is covered by intersections with the v138 stars. This is an explicit object and arrow argument, not a packaged Mathlib IsStack instance.
- For a genuine conflict over a face, orientation selects its two branches at every incident port without the v139 fixed link labels. A supplied ordered conflict still determines which branch is outgoing. Under fullness of the stackification observation, existence of a post-observation common extension into an image object is equivalent to local agreement of some pair of composites. Negation detects preservation of a pre-existing obstruction. This criterion concerns common extensions, not all higher horns.

## Evidence

[Lean source](https://github.com/itakura-hidetoshi/KuuOS/blob/3146caebb3436d98b91a20e9454fd372aacb0f6f/formal/KUOS/Architecture/DependentOriginationEtaV140.lean) · [PR #4103](https://github.com/itakura-hidetoshi/KuuOS/pull/4103) · [Sandbox and independent certification](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51854332568) · [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51855406918)

Source SHA-256 `8e7a2636e9254c72d9c82810d9c58e15f92ff62290e9d2fdc07eef8a66c2b864`

Receipt digest `fd6c914bec52b3ede18943cd78dc9da9f77deac66cc213d0b9e932c5f42c83e8`

The receipt records the pre-publication state. The merged source matches its candidate blob. See publication.json for integration, repairs and automatic checks.
