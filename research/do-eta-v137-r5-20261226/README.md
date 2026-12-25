# DO η v137 — Fair clocks, neutral transport and the history site

The only direct import is v136. The C60 incidence data, independent Kuu core, Five evidence and previous obstructions remain untouched. No phase origin is selected by the update. Phases here are the existing network coordinates. The rotating law adds a common increment, with no claim about differing natural frequencies.

## Certification history

[R4](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51834416721) produced the certified Lean source, Sandbox success and independent MCP results. The final reuse report failed after the receipt was saved. [R5](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51835762476) verified both archived digests and distinct runners, reproduced the receipt byte for byte and completed the reuse check. No source change or Lean rerun.

## Scope of the Lean results

- Fairness at recurrent states means every link is activated arbitrarily late at every recurring state. The finite state space and v136 attainability force eventual lock. Under the weaker hypothesis that each directed edge recurs, synchronization is equivalent to eventual stationarity in the co-rotating frame. Time to lock need not be bounded by 32. That bound concerns a chosen schedule.
- The neutral path is a finite sequence of actual transport steps preserving energy individually, followed by one strict decrease. Such an escape exists exactly outside the minimum-energy set at fixed stock. This concerns the quadratic energy, not an arbitrary interaction or an escape time distribution.
- For v136 pairReward, let D be four times the number of full cells minus four if the north/south reward is active, and B the number of singly occupied faces. Then D ≥ 0 and F = D + (1−T) B. Across all networks the minimizers have D=0, with B=0 at T=0, no extra restriction at T=1 and B=32 at integer T≥2. This ensemble permits stock to vary. Separately fixedClassification proves that at the flat profile's mass the exact minimum is the lesser of the two costs for flatState and polar, taken over every network of that mass.
- For each oriented edge the five sample times may differ. At most two values may disagree with the intended baseline. Version comparison accepts a repaired transport result on matching stamps and preserves current storage on conflict. A successful write must advance its stamp atomically. This result does not guarantee retry fairness or tolerance of stamp reuse.
- Objects of the site are networks, arrows are endpoint-checked link lists, and composition retains order. Each arrow projects to an actual local Five Phase word at every face. A nonempty list has no inverse even if it returns to the same network. We chose the least topology and the constant history category with identity reindexing. Recovery is the unit comparison for this system. The kernel is stated via local agreement. No general identification of higher evidence or claim of a unique topology is made.

## Separate mathematical observations without a Lean certificate

Weak edge fairness alone fails. Give two adjacent faces one phase and all others another. Cycle through the directed catalogue. Immediately after every cross-colour copy restore the recipient from another neighbour of its original colour. Each of the two faces has its partner, and every outside face has at least five distinct neighbours of which at most two lie inside. The configuration repeats at block boundaries. Neither colour disappears even during a correction. Each directed link recurs. This schedule need not satisfy fairness conditioned on the present state.

The following explicit profile description unpacks fixedClassification. At fixed stock 32, let d count full faces. There are equally many empty faces. Relative to flat stock the cost is 2(1+T)d plus the interaction. The only minimizers at T=0 have one full north, one empty south and all other faces single. At T=1 this profile ties with all singles. At higher integer T only all singles minimize. Phases are arbitrary in both profiles.

## Evidence

[Lean source](https://github.com/itakura-hidetoshi/KuuOS/blob/a503b1e1e731bd629e0ae0ee8b7b0c3acf35c602/formal/KUOS/Architecture/DependentOriginationEtaV137.lean) · [PR #4096](https://github.com/itakura-hidetoshi/KuuOS/pull/4096) · [Sandbox and independent certification](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51835762476) · [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51835835289)

Source SHA-256 `06c2c20185e128603b51864d5788b0eead83cbe3c77e2d151c328e6881a4b81d`

Receipt digest `c3d0678ba32fce2c5ec3edd4f6b7cd38e4b297db202e693bbf024662942ca26e`

The receipt records the pre-publication state. The merged source matches its candidate blob. See publication.json for integration, repairs and automatic checks.
