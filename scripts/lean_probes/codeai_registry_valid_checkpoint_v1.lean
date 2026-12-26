import artifacts.«olean-r85».EndpointCheckpointR85

/- R86: exact checkpoint validity relative to fixed input and route inventory.
This is not a decision procedure for arbitrary functions, authentication, or
registration authority. The typed interface requires a proof of validity. -/
namespace KuuOSR86
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85
universe u v w

def ValidCheckpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) (p : Checkpoint ι κ α) : Prop :=
  CheckedTrace reg xs p.2.1.1 p.2.1.2 ∧
    EndpointConsistent reg p ∧ p.2.2 = setRoutePlans p.1 routes

theorem valid_iff_canonical {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) (p : Checkpoint ι κ α) :
    ValidCheckpoint reg routes xs p ↔ p = liftCheckpoint reg (canonicalStream reg routes xs) := by
  constructor
  · intro h
    have ht : checkBatches reg xs = p.2.1 := trace_deterministic h.1
    have hep : p.1 = chainEnd reg p.2.1.1 := h.2.1
    have he : p.1 = chainEnd reg (checkBatches reg xs).1 :=
      hep.trans (congrArg (fun t => chainEnd reg t.1) ht.symm)
    have hc : p.2.2 = refreshChain (setRoutePlans reg routes) (checkBatches reg xs).1 :=
      h.2.2.trans ((congrArg (fun r => setRoutePlans r routes) he).trans
        (checked_chain_cache_exact reg routes xs).symm)
    exact Prod.ext he (Prod.ext ht.symm hc)
  · intro h
    rw [h]
    exact ⟨check_batches_trace reg xs, rfl, checked_chain_cache_exact reg routes xs⟩

theorem canonical_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) :
    ValidCheckpoint reg routes xs (liftCheckpoint reg (canonicalStream reg routes xs)) :=
  (valid_iff_canonical reg routes xs _).mpr rfl

theorem valid_unique {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) (p q : Checkpoint ι κ α)
    (hp : ValidCheckpoint reg routes xs p) (hq : ValidCheckpoint reg routes xs q) :
    p = q :=
  ((valid_iff_canonical reg routes xs p).mp hp).trans
    ((valid_iff_canonical reg routes xs q).mp hq).symm

theorem valid_advance_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs ys : List (Batch κ α)) (p : Checkpoint ι κ α)
    (h : ValidCheckpoint reg routes xs p) :
    advanceCheckpoint p ys = liftCheckpoint reg (canonicalStream reg routes (xs ++ ys)) :=
  (congrArg (fun q => advanceCheckpoint q ys) ((valid_iff_canonical reg routes xs p).mp h)).trans
    ((advance_checkpoint_lift reg (canonicalStream reg routes xs) ys).trans
      (congrArg (liftCheckpoint reg) (advance_stream_exact reg routes xs ys)))

theorem valid_advance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs ys : List (Batch κ α)) (p : Checkpoint ι κ α)
    (h : ValidCheckpoint reg routes xs p) :
    ValidCheckpoint reg routes (xs ++ ys) (advanceCheckpoint p ys) :=
  (valid_iff_canonical reg routes (xs ++ ys) _).mpr (valid_advance_exact reg routes xs ys p h)

theorem valid_chunks_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) (p : Checkpoint ι κ α)
    (chunks : List (List (Batch κ α))) (h : ValidCheckpoint reg routes xs p) :
    checkpointChunks p chunks = liftCheckpoint reg (canonicalStream reg routes (xs ++ chunks.flatten)) :=
  (congrArg (fun q => checkpointChunks q chunks) ((valid_iff_canonical reg routes xs p).mp h)).trans
    ((checkpoint_chunks_lift reg (canonicalStream reg routes xs) chunks).trans
      (congrArg (liftCheckpoint reg) (stream_chunks_from reg routes xs chunks)))

theorem valid_chunks {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) (p : Checkpoint ι κ α)
    (chunks : List (List (Batch κ α))) (h : ValidCheckpoint reg routes xs p) :
    ValidCheckpoint reg routes (xs ++ chunks.flatten) (checkpointChunks p chunks) :=
  (valid_iff_canonical reg routes (xs ++ chunks.flatten) _).mpr
    (valid_chunks_exact reg routes xs p chunks h)

theorem valid_cache {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) (p : Checkpoint ι κ α)
    (h : ValidCheckpoint reg routes xs p) :
    p.2.2 = setRoutePlans p.1 routes :=
  h.2.2

theorem valid_frontier {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) (p : Checkpoint ι κ α)
    (h : ValidCheckpoint reg routes xs p) :
    setFrontier (presentPlans p.2.2) = freshSetFrontier p.1 routes :=
  congrArg (fun c => setFrontier (presentPlans c)) (valid_cache reg routes xs p h)

theorem wrong_cache_not_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) (p : Checkpoint ι κ α)
    (h : p.2.2 ≠ setRoutePlans p.1 routes) : ¬ ValidCheckpoint reg routes xs p :=
  fun hv => h hv.2.2

theorem wrong_trace_not_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) (p : Checkpoint ι κ α)
    (h : p.2.1 ≠ checkBatches reg xs) : ¬ ValidCheckpoint reg routes xs p :=
  fun hv => h (trace_deterministic hv.1).symm

theorem endpoint_only_not_sufficient :
    ∃ p : Checkpoint Nat Nat Nat,
      EndpointConsistent (fun _ : Nat => (none : Option (Basis Nat))) p ∧
      CheckedTrace (fun _ : Nat => (none : Option (Basis Nat))) [] p.2.1.1 p.2.1.2 ∧
      ¬ ValidCheckpoint (fun _ : Nat => (none : Option (Basis Nat))) [(0,[])] [] p := by
  let reg : Registry Nat Nat := fun _ => none
  let p : Checkpoint Nat Nat Nat := (reg, (([], []), []))
  refine ⟨p, rfl, CheckedTrace.done reg, ?_⟩
  apply wrong_cache_not_valid reg [(0,[])] [] p
  intro he
  have hl := congrArg List.length he
  change 0 = 1 at hl
  cases hl

-- Proof-indexed state. No proof is generated from untrusted bytes.
def VerifiedCheckpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) :=
  { p : Checkpoint ι κ α // ValidCheckpoint reg routes xs p }

def constructVerified {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs : List (Batch κ α)) : VerifiedCheckpoint reg routes xs :=
  ⟨liftCheckpoint reg (canonicalStream reg routes xs), canonical_valid reg routes xs⟩

def advanceVerified {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α))
    (xs ys : List (Batch κ α)) (p : VerifiedCheckpoint reg routes xs) :
    VerifiedCheckpoint reg routes (xs ++ ys) :=
  ⟨advanceCheckpoint p.val ys, valid_advance reg routes xs ys p.val p.property⟩

theorem actual_valid_chunks
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p : Checkpoint Nat (String × String) Nat)
    (chunks : List (List (Batch (String × String) Nat)))
    (h : ValidCheckpoint reg KuuOSR77.actualRoutes xs p) :
    ValidCheckpoint reg KuuOSR77.actualRoutes (xs ++ chunks.flatten) (checkpointChunks p chunks) :=
  valid_chunks reg KuuOSR77.actualRoutes xs p chunks h

theorem actual_valid_frontier
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p : Checkpoint Nat (String × String) Nat)
    (h : ValidCheckpoint reg KuuOSR77.actualRoutes xs p) :
    setFrontier (presentPlans p.2.2) = freshSetFrontier p.1 KuuOSR77.actualRoutes :=
  valid_frontier reg KuuOSR77.actualRoutes xs p h

end KuuOSR86
