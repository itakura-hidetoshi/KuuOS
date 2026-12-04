import artifacts.«olean-r86».ValidCheckpointR86

/- R87: comparison of a saved candidate against an already valid reference.
Finite key observations become exact registry equality only with a proof of
coverage of the entire key type. Incomplete observations remain local.
No authenticity, arbitrary external reference admission, or action authority. -/
namespace KuuOSR87
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86
universe u v w

def KeyCover {κ : Type v} (keys : List κ) : Prop :=
  ∀ k : κ, k ∈ keys

def registryView {κ : Type v} {α : Type u}
    (keys : List κ) (reg : Registry κ α) : List (Option (Basis α)) :=
  keys.map reg

def traceView {κ : Type v} {α : Type u}
    (keys : List κ) (rs : List (Registry κ α)) : List (List (Option (Basis α))) :=
  rs.map (registryView keys)

def ObservedEqual {ι : Type w} {κ : Type v} {α : Type u}
    (keys : List κ) (p q : Checkpoint ι κ α) : Prop :=
  registryView keys p.1 = registryView keys q.1 ∧
  traceView keys p.2.1.1 = traceView keys q.2.1.1 ∧
  p.2.1.2 = q.2.1.2 ∧
  p.2.2.map Prod.fst = q.2.2.map Prod.fst ∧
  p.2.2.map Prod.snd = q.2.2.map Prod.snd

def checkpointCheck {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (p q : Checkpoint ι κ α) : Bool :=
  decide (registryView keys p.1 = registryView keys q.1 ∧
  traceView keys p.2.1.1 = traceView keys q.2.1.1 ∧
  p.2.1.2 = q.2.1.2 ∧
  p.2.2.map Prod.fst = q.2.2.map Prod.fst ∧
  p.2.2.map Prod.snd = q.2.2.map Prod.snd)

theorem registry_view_agrees {κ : Type v} {α : Type u}
    (keys : List κ) (r s : Registry κ α)
    (h : registryView keys r = registryView keys s)
    (k : κ) (hk : k ∈ keys) : r k = s k := by
  induction keys with
  | nil => cases hk
  | cons a tail ih =>
      have hc : r a :: registryView tail r = s a :: registryView tail s := h
      obtain ⟨ha, ht⟩ := List.cons.inj hc
      rcases List.mem_cons.mp hk with he | hm
      · subst k
        exact ha
      · exact ih ht hm

theorem registry_view_injective {κ : Type v} {α : Type u}
    (keys : List κ) (cover : KeyCover keys) :
    Function.Injective (registryView (α := α) keys) := by
  intro r s h
  funext k
  exact registry_view_agrees keys r s h k (cover k)

theorem map_eq_injective {A : Type u} {B : Type v}
    (f : A → B) (hf : Function.Injective f) (xs ys : List A)
    (h : xs.map f = ys.map f) : xs = ys := by
  induction xs generalizing ys with
  | nil =>
      cases ys with
      | nil => rfl
      | cons y ys => cases h
  | cons x xs ih =>
      cases ys with
      | nil => cases h
      | cons y ys =>
          have hc : f x :: xs.map f = f y :: ys.map f := h
          obtain ⟨hh, ht⟩ := List.cons.inj hc
          exact congrArg₂ List.cons (hf hh) (ih ys ht)

theorem cache_projections_injective {A : Type u} {B : Type v}
    (xs ys : List (A × B))
    (h1 : xs.map Prod.fst = ys.map Prod.fst)
    (h2 : xs.map Prod.snd = ys.map Prod.snd) : xs = ys := by
  induction xs generalizing ys with
  | nil =>
      cases ys with
      | nil => rfl
      | cons y ys => cases h1
  | cons x xs ih =>
      cases ys with
      | nil => cases h1
      | cons y ys =>
          have hc1 : x.1 :: xs.map Prod.fst = y.1 :: ys.map Prod.fst := h1
          have hc2 : x.2 :: xs.map Prod.snd = y.2 :: ys.map Prod.snd := h2
          obtain ⟨ha, ht⟩ := List.cons.inj hc1
          obtain ⟨hb, hu⟩ := List.cons.inj hc2
          exact congrArg₂ List.cons (Prod.ext ha hb) (ih ys ht hu)

theorem checkpoint_check_iff_observed {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (p q : Checkpoint ι κ α) :
    checkpointCheck keys p q = true ↔ ObservedEqual keys p q := by
  simp only [checkpointCheck, ObservedEqual, decide_eq_true_eq]

theorem observed_eq_iff {ι : Type w} {κ : Type v} {α : Type u}
    (keys : List κ) (cover : KeyCover keys) (p q : Checkpoint ι κ α) :
    ObservedEqual keys p q ↔ p = q := by
  constructor
  · intro h
    have he := registry_view_injective keys cover h.1
    have ht := map_eq_injective (registryView keys)
      (registry_view_injective keys cover) p.2.1.1 q.2.1.1 h.2.1
    have hc := cache_projections_injective p.2.2 q.2.2 h.2.2.2.1 h.2.2.2.2
    exact Prod.ext he (Prod.ext (Prod.ext ht h.2.2.1) hc)
  · intro h
    subst q
    exact ⟨rfl,rfl,rfl,rfl,rfl⟩

theorem checkpoint_check_iff_eq {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (cover : KeyCover keys) (p q : Checkpoint ι κ α) :
    checkpointCheck keys p q = true ↔ p = q :=
  (checkpoint_check_iff_observed keys p q).trans (observed_eq_iff keys cover p q)

theorem checkpoint_check_cache_eq {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (p q : Checkpoint ι κ α) (h : checkpointCheck keys p q = true) :
    p.2.2 = q.2.2 := by
  have ho := (checkpoint_check_iff_observed keys p q).mp h
  exact cache_projections_injective p.2.2 q.2.2 ho.2.2.2.1 ho.2.2.2.2

theorem checkpoint_check_endpoint_eq {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (p q : Checkpoint ι κ α) (h : checkpointCheck keys p q = true)
    (k : κ) (hk : k ∈ keys) : p.1 k = q.1 k :=
  registry_view_agrees keys p.1 q.1 ((checkpoint_check_iff_observed keys p q).mp h).1 k hk

theorem checkpoint_check_iff_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (keys : List κ) (cover : KeyCover keys) (p q : Checkpoint ι κ α)
    (hq : ValidCheckpoint reg routes xs q) :
    checkpointCheck keys p q = true ↔ ValidCheckpoint reg routes xs p := by
  constructor
  · intro h
    have he := (checkpoint_check_iff_eq keys cover p q).mp h
    rw [he]
    exact hq
  · intro hp
    exact (checkpoint_check_iff_eq keys cover p q).mpr (valid_unique reg routes xs p q hp hq)

def restoreVerified {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (keys : List κ) (cover : KeyCover keys)
    (reference : VerifiedCheckpoint reg routes xs) (candidate : Checkpoint ι κ α) :
    Option (VerifiedCheckpoint reg routes xs) :=
  if h : checkpointCheck keys candidate reference.val = true then
    some ⟨candidate, (checkpoint_check_iff_valid reg routes xs keys cover candidate
      reference.val reference.property).mp h⟩
  else none

theorem restore_isSome_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (keys : List κ) (cover : KeyCover keys)
    (reference : VerifiedCheckpoint reg routes xs) (candidate : Checkpoint ι κ α) :
    (restoreVerified reg routes xs keys cover reference candidate).isSome = true ↔
      ValidCheckpoint reg routes xs candidate := by
  have he := checkpoint_check_iff_valid reg routes xs keys cover candidate reference.val reference.property
  unfold restoreVerified
  by_cases hc : checkpointCheck keys candidate reference.val = true
  · rw [dif_pos hc]
    exact ⟨fun _ => he.mp hc, fun _ => rfl⟩
  · rw [dif_neg hc]
    constructor
    · intro hn
      change false = true at hn
      cases hn
    · intro hp
      exact False.elim (hc (he.mpr hp))

theorem partial_check_not_sufficient :
    ∃ p q : Checkpoint Nat Nat Nat,
      checkpointCheck [0] p q = true ∧ p ≠ q := by
  let r : Registry Nat Nat := fun _ => none
  let s : Registry Nat Nat := setBinding r 1 ∅
  let p : Checkpoint Nat Nat Nat := (r, (([], []), []))
  let q : Checkpoint Nat Nat Nat := (s, (([], []), []))
  refine ⟨p,q,?_,?_⟩
  · decide
  · intro h
    have he := congrArg (fun t : Checkpoint Nat Nat Nat => t.1 1) h
    change (none : Option (Basis Nat)) = some ∅ at he
    cases he

theorem actual_local_cache_eq
    (keys : List (String × String)) (p q : Checkpoint Nat (String × String) Nat)
    (h : checkpointCheck keys p q = true) : p.2.2 = q.2.2 :=
  checkpoint_check_cache_eq keys p q h

theorem actual_local_endpoint_eq
    (keys : List (String × String)) (p q : Checkpoint Nat (String × String) Nat)
    (h : checkpointCheck keys p q = true)
    (k : String × String) (hk : k ∈ keys) : p.1 k = q.1 k :=
  checkpoint_check_endpoint_eq keys p q h k hk

theorem bool_key_cover : KeyCover [false,true] := by
  intro k
  cases k <;> simp

end KuuOSR87
