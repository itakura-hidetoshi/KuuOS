import artifacts.«olean-r87».CheckpointComparisonR87

/- R88: relative finite support, not finite coverage of an infinite key type.
The reference is already proof-indexed. Restoration explicitly reconstructs
the candidate outside the observed support from the fixed initial registry.
It never certifies equality with the unmasked candidate. No authenticity or
registration authority is implied. -/
namespace KuuOSR88
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87
universe u v w

def OutsideBase {κ : Type v} {α : Type u}
    (keys : List κ) (base r : Registry κ α) : Prop :=
  ∀ k, k ∉ keys → r k = base k

def SupportedCheckpoint {ι : Type w} {κ : Type v} {α : Type u}
    (keys : List κ) (base : Registry κ α) (p : Checkpoint ι κ α) : Prop :=
  OutsideBase keys base p.1 ∧ ∀ r ∈ p.2.1.1, OutsideBase keys base r

def maskRegistry {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base r : Registry κ α) : Registry κ α :=
  fun k => if k ∈ keys then r k else base k

def maskCheckpoint {ι : Type w} {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (p : Checkpoint ι κ α) : Checkpoint ι κ α :=
  (maskRegistry keys base p.1,
    ((p.2.1.1.map (maskRegistry keys base),p.2.1.2),p.2.2))

theorem mask_registry_supported {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base r : Registry κ α) : OutsideBase keys base (maskRegistry keys base r) :=
  fun _k hk => if_neg hk

theorem mask_checkpoint_supported {ι : Type w} {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (p : Checkpoint ι κ α) :
    SupportedCheckpoint keys base (maskCheckpoint keys base p) := by
  refine ⟨mask_registry_supported keys base p.1, ?_⟩
  intro r hr
  change r ∈ p.2.1.1.map (maskRegistry keys base) at hr
  obtain ⟨s, _, he⟩ := List.mem_map.mp hr
  rw [← he]
  exact mask_registry_supported keys base s

theorem registry_eq_on_support {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base r s : Registry κ α)
    (hr : OutsideBase keys base r) (hs : OutsideBase keys base s)
    (h : registryView keys r = registryView keys s) : r = s := by
  funext k
  by_cases hk : k ∈ keys
  · exact registry_view_agrees keys r s h k hk
  · exact (hr k hk).trans (hs k hk).symm

theorem trace_eq_on_support {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (xs ys : List (Registry κ α))
    (hx : ∀ r ∈ xs, OutsideBase keys base r) (hy : ∀ r ∈ ys, OutsideBase keys base r)
    (h : traceView keys xs = traceView keys ys) : xs = ys := by
  induction xs generalizing ys with
  | nil =>
      cases ys with
      | nil => rfl
      | cons y ys => cases h
  | cons x xs ih =>
      cases ys with
      | nil => cases h
      | cons y ys =>
          have hc : registryView keys x :: traceView keys xs =
              registryView keys y :: traceView keys ys := h
          obtain ⟨hh,ht⟩ := List.cons.inj hc
          have he := registry_eq_on_support keys base x y
            (hx x List.mem_cons_self) (hy y List.mem_cons_self) hh
          exact congrArg₂ List.cons he (ih ys
            (fun r hr => hx r (List.mem_cons.mpr (Or.inr hr)))
            (fun r hr => hy r (List.mem_cons.mpr (Or.inr hr))) ht)

theorem checkpoint_check_supported_eq {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (base : Registry κ α) (p q : Checkpoint ι κ α)
    (hp : SupportedCheckpoint keys base p) (hq : SupportedCheckpoint keys base q) :
    checkpointCheck keys p q = true ↔ p = q := by
  constructor
  · intro h
    have ho := (checkpoint_check_iff_observed keys p q).mp h
    have he := registry_eq_on_support keys base p.1 q.1 hp.1 hq.1 ho.1
    have ht := trace_eq_on_support keys base p.2.1.1 q.2.1.1 hp.2 hq.2 ho.2.1
    have hc := cache_projections_injective p.2.2 q.2.2 ho.2.2.2.1 ho.2.2.2.2
    exact Prod.ext he (Prod.ext (Prod.ext ht ho.2.2.1) hc)
  · intro he
    subst q
    exact (checkpoint_check_iff_observed keys p p).mpr ⟨rfl,rfl,rfl,rfl,rfl⟩

theorem checkpoint_check_supported_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (keys : List κ) (base : Registry κ α) (p q : Checkpoint ι κ α)
    (hp : SupportedCheckpoint keys base p) (hq : SupportedCheckpoint keys base q)
    (hv : ValidCheckpoint reg routes xs q) :
    checkpointCheck keys p q = true ↔ ValidCheckpoint reg routes xs p := by
  constructor
  · intro h
    rw [(checkpoint_check_supported_eq keys base p q hp hq).mp h]
    exact hv
  · intro h
    exact (checkpoint_check_supported_eq keys base p q hp hq).mpr
      (valid_unique reg routes xs p q h hv)

def batchKeys {κ : Type v} {α : Type u} : List (Batch κ α) → List κ
  | [] => []
  | b :: bs => b.map Prod.fst ++ batchKeys bs

def BatchesWithin {κ : Type v} {α : Type u} (keys : List κ) (xs : List (Batch κ α)) : Prop :=
  ∀ b ∈ xs, ∀ a ∈ b, a.1 ∈ keys

theorem batch_keys_cover {κ : Type v} {α : Type u} (xs : List (Batch κ α)) :
    BatchesWithin (batchKeys xs) xs := by
  induction xs with
  | nil =>
      intro b hb
      cases hb
  | cons b bs ih =>
      intro c hc a ha
      change a.1 ∈ b.map Prod.fst ++ batchKeys bs
      rcases List.mem_cons.mp hc with he | ht
      · subst c
        exact List.mem_append.mpr (Or.inl (List.mem_map.mpr ⟨a,ha,rfl⟩))
      · exact List.mem_append.mpr (Or.inr (ih c ht a ha))

theorem batch_supported {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (base reg next : Registry κ α) (b : Batch κ α)
    (hr : OutsideBase keys base reg) (hw : ∀ a ∈ b, a.1 ∈ keys)
    (ok : checkedBatch reg b = some next) : OutsideBase keys base next := by
  intro k hk
  have hn : ∀ a ∈ b, k ≠ a.1 := by
    intro a ha he
    apply hk
    rw [he]
    exact hw a ha
  exact (checked_batch_frame reg next b k ok hn).trans (hr k hk)

theorem trace_supported {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (base : Registry κ α)
    {reg : Registry κ α} {xs pending : List (Batch κ α)}
    {updates : List (Registry κ α)} (h : CheckedTrace reg xs updates pending)
    (hr : OutsideBase keys base reg) (hw : BatchesWithin keys xs) :
    OutsideBase keys base (chainEnd reg updates) ∧
      ∀ r ∈ updates, OutsideBase keys base r := by
  revert hr hw
  induction h with
  | done reg =>
      intro hr _
      refine ⟨hr, ?_⟩
      intro r hm
      cases hm
  | hold reg b bs bad =>
      intro hr _
      refine ⟨hr, ?_⟩
      intro r hm
      cases hm
  | step reg next b bs updates pending ok tail ih =>
      intro hr hw
      have hn := batch_supported keys base reg next b hr (hw b List.mem_cons_self) ok
      have ht := ih hn (fun c hc => hw c (List.mem_cons.mpr (Or.inr hc)))
      refine ⟨ht.1, ?_⟩
      intro r hm
      rcases List.mem_cons.mp hm with he | hmem
      · subst r
        exact hn
      · exact ht.2 r hmem

theorem canonical_supported {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α)) :
    SupportedCheckpoint (batchKeys xs) reg (liftCheckpoint reg (canonicalStream reg routes xs)) :=
  trace_supported (batchKeys xs) reg (check_batches_trace reg xs)
    (fun _ _ => rfl) (batch_keys_cover xs)

theorem valid_supported {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Checkpoint ι κ α) (h : ValidCheckpoint reg routes xs p) :
    SupportedCheckpoint (batchKeys xs) reg p := by
  rw [(valid_iff_canonical reg routes xs p).mp h]
  exact canonical_supported reg routes xs

def restoreForInput {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (candidate : Checkpoint ι κ α) :
    Option (VerifiedCheckpoint reg routes xs) :=
  let keys := batchKeys xs
  let rebuilt := maskCheckpoint keys reg candidate
  if h : checkpointCheck keys rebuilt reference.val = true then
    some ⟨rebuilt, (checkpoint_check_supported_valid reg routes xs keys reg rebuilt reference.val
      (mask_checkpoint_supported keys reg candidate)
      (valid_supported reg routes xs reference.val reference.property) reference.property).mp h⟩
  else none

theorem restore_input_isSome_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (candidate : Checkpoint ι κ α) :
    (restoreForInput reg routes xs reference candidate).isSome = true ↔
      ValidCheckpoint reg routes xs (maskCheckpoint (batchKeys xs) reg candidate) := by
  have he := checkpoint_check_supported_valid reg routes xs (batchKeys xs) reg
    (maskCheckpoint (batchKeys xs) reg candidate) reference.val
    (mask_checkpoint_supported (batchKeys xs) reg candidate)
    (valid_supported reg routes xs reference.val reference.property) reference.property
  unfold restoreForInput
  by_cases hc : checkpointCheck (batchKeys xs) (maskCheckpoint (batchKeys xs) reg candidate) reference.val = true
  · rw [dif_pos hc]
    exact ⟨fun _ => he.mp hc, fun _ => rfl⟩
  · rw [dif_neg hc]
    constructor
    · intro hn
      change false = true at hn
      cases hn
    · intro hp
      exact False.elim (hc (he.mpr hp))

theorem restore_input_value {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (candidate : Checkpoint ι κ α)
    (out : VerifiedCheckpoint reg routes xs)
    (h : restoreForInput reg routes xs reference candidate = some out) :
    out.val = maskCheckpoint (batchKeys xs) reg candidate := by
  unfold restoreForInput at h
  by_cases hc : checkpointCheck (batchKeys xs) (maskCheckpoint (batchKeys xs) reg candidate) reference.val = true
  · rw [dif_pos hc] at h
    exact congrArg Subtype.val (Option.some.inj h).symm
  · rw [dif_neg hc] at h
    cases h

theorem actual_valid_supported
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p : Checkpoint Nat (String × String) Nat)
    (h : ValidCheckpoint reg KuuOSR77.actualRoutes xs p) :
    SupportedCheckpoint (batchKeys xs) reg p :=
  valid_supported reg KuuOSR77.actualRoutes xs p h

theorem actual_restore_input_iff
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (ref : VerifiedCheckpoint reg KuuOSR77.actualRoutes xs)
    (p : Checkpoint Nat (String × String) Nat) :
    (restoreForInput reg KuuOSR77.actualRoutes xs ref p).isSome = true ↔
      ValidCheckpoint reg KuuOSR77.actualRoutes xs (maskCheckpoint (batchKeys xs) reg p) :=
  restore_input_isSome_iff reg KuuOSR77.actualRoutes xs ref p

end KuuOSR88
