import R85CV
import WCore
-- TwoTruthsReobservationV3/V5, main d5f3247db033bf91ea99921e5fd6f8dbb1d97234
-- Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-- Pure fragments, scoped locally; no assumption of a global observer.
namespace Kansho
structure Subject where
  subjectId : String
  basis : String
  carrier : String
  worldId : String
  worldState : String
  signature : String

inductive RelationCode where
  | held | obstructed | distinct | unresolved | differentWorlds | sameOperation

def permits : RelationCode → Bool
  | .sameOperation => true
  | _ => false

def meaning : RelationCode → Option Bool
  | .held | .obstructed => none
  | .distinct => some false
  | _ => some true

def stable := "paramartha_equivalence_available"
def obstruction := "paramartha_equivalence_obstructed"

variable (x y : Subject)

def classify : RelationCode :=
  if x.basis = stable ∧ y.basis = stable then
    if x.carrier = y.carrier then
      if x.worldState = "observed" ∧ y.worldState = "observed" then
        if x.signature = y.signature then .sameOperation else .differentWorlds
      else .unresolved
    else .distinct
  else if x.basis = obstruction ∨ y.basis = obstruction then .obstructed
  else .held


def heldBasis := "paramartha_equivalence_held"

def unresolvedWorld : RelationCode → Bool
  | .unresolved => true
  | _ => false

def retryPair (validated spent : Bool) : Bool :=
  decide (validated = true ∧ spent = false ∧
    (x.basis = heldBasis ∨ y.basis = heldBasis ∨
      (unresolvedWorld (classify x y) = true ∧
       (x.worldState = "held" ∨ y.worldState = "held"))))

theorem retryIff (validated spent : Bool) :
    retryPair x y validated spent = true ↔
    validated = true ∧ spent = false ∧
    (x.basis = heldBasis ∨ y.basis = heldBasis ∨
      (unresolvedWorld (classify x y) = true ∧
       (x.worldState = "held" ∨ y.worldState = "held"))) := by
  simp only [retryPair, decide_eq_true_eq]

theorem retryOnce (validated : Bool) : retryPair x y validated true ≠ true :=
  fun h => Bool.noConfusion ((retryIff x y validated true).mp h).2.1


def pending : RelationCode → Bool
  | .held | .unresolved => true
  | _ => false

structure Note where
  left : Subject
  right : Subject
  relation : RelationCode
  proposed : Bool

def inspectPair (valid spent : Bool) : Note :=
  ⟨x,y,classify x y,pending (classify x y) && retryPair x y valid spent⟩

theorem proposalIff (v s : Bool) :
    (inspectPair x y v s).proposed = true ↔
    pending (classify x y) = true ∧ v = true ∧ s = false ∧
    (x.basis = heldBasis ∨ y.basis = heldBasis ∨
      (unresolvedWorld (classify x y) = true ∧
       (x.worldState = "held" ∨ y.worldState = "held"))) := by
  simp only [inspectPair, Bool.and_eq_true, retryIff]

theorem spentStops (v : Bool) : (inspectPair x y v true).proposed ≠ true :=
  fun h => Bool.noConfusion ((proposalIff x y v true).mp h).2.2.1

theorem blockedStops (v s : Bool)
    (h : classify x y = .obstructed ∨ meaning (classify x y) = some false) :
    (inspectPair x y v s).proposed = false := by
  have t : pending (classify x y) = false := by
    revert h
    cases classify x y <;> simp [meaning,pending]
  simp [inspectPair,t]

def sample (b : String) : Subject := ⟨"local",b,"a","w","held","s"⟩
theorem mixed :
    retryPair (sample heldBasis) (sample obstruction) true false = true ∧
    (inspectPair (sample heldBasis) (sample obstruction) true false).relation = .obstructed ∧
    (inspectPair (sample heldBasis) (sample obstruction) true false).proposed = false :=
  ⟨by decide,rfl,rfl⟩

variable {X Y Z A I : Type}
def watch (read : X → Note) (state : X × List Note) : X × List Note :=
  (state.1, read state.1 :: state.2)

theorem frame (reads : List (X → Note)) (state : X × List Note) :
    reads.foldl (fun q r => watch r q) state =
      (state.1, (reads.map (fun r => r state.1)).reverse ++ state.2) := by
  induction reads generalizing state with
  | nil => rfl
  | cons r rs ih =>
    rw [List.foldl_cons, ih]
    simp [watch]

-- Truth at a supported observation, with neither vacuous truth nor arbitrary default.
def Settled (f : X → Y) (a : X → A) (u : Y) (v : A) :=
  (∃ t, f t = u) ∧ R85CT.Actions.Common f (fun t b => a t = b) u v

theorem unique {f : X → Y} {a : X → A} {u : Y} {v w : A}
    (h : Settled f a u v) (k : Settled f a u w) : v = w := by
  obtain ⟨t,e⟩ := h.1
  exact (h.2 t e).symm.trans (k.2 t e)

theorem refineAt (f : X → Y) (g : X → Z) (a : X → A)
    (refines : ∀ i j, g i = g j → f i = f j) (t : X) (v : A)
    (h : Settled f a (f t) v) : Settled g a (g t) v :=
  ⟨⟨t,rfl⟩,fun i e => h.2 i (refines i t e)⟩

theorem obstructionIff (f : X → Y) (a : X → A) (t : X) :
    (¬ ∃ v, Settled f a (f t) v) ↔ ∃ i, f i = f t ∧ a i ≠ a t := by
  classical
  constructor
  · intro h
    apply Classical.byContradiction
    intro k
    exact h ⟨a t,⟨t,rfl⟩,fun i e => Classical.byContradiction (fun n => k ⟨i,e,n⟩)⟩
  · rintro ⟨i,e,n⟩ ⟨v,h⟩
    exact n ((h.2 i e).trans (h.2 t rfl).symm)

theorem forcedSilence (f : X → Y) (a : X → A) (t : X)
    (h : ¬ ∃ v, Settled f a (f t) v) (post : Y → Z) (p : Z → Option A)
    (safe : ∀ i v, p (post (f i)) = some v → a i = v) :
    p (post (f t)) = none :=
  R85CT.Actions.mustHold f (fun i v => a i = v) (f t)
    (fun ⟨v,hv⟩ => h ⟨v,⟨t,rfl⟩,hv⟩) post p safe

theorem settledIff (f : X → Y) (a : X → A) (z : A) :
    (∀ t, ∃ v, Settled f a (f t) v) ↔ ∃ d : Y → A, ∀ t, d (f t) = a t := by
  rw [R85CT.descends f a z]
  constructor
  · intro h i j e
    obtain ⟨v,hv⟩ := h j
    exact (hv.2 i e).trans (hv.2 j rfl).symm
  · exact fun h t => ⟨a t,⟨t,rfl⟩,fun i e => h i t e⟩

theorem descent (S : Setoid X) (f : X → Y) (a : X → A) (z : A)
    (same : ∀ i j, S.r i j ↔ f i = f j) :
    (∀ t, ∃ v, Settled f a (f t) v) ↔ WCore.HasPresentationQuotientFactorization S a := by
  rw [settledIff f a z,R85CT.descends f a z,WCore.presentationQuotientFactorization_iff_invariant]
  exact ⟨fun h i j e => h i j ((same i j).mp e),fun h i j e => h i j ((same i j).mpr e)⟩

theorem sensors (f : X → Y) (a : X → A) (z : A) (s : I → X → Bool) (B : I → Prop) :
    (∀ t, ∃ v, Settled (fun i => (f i,R85CU.extra s B i)) a (f t,R85CU.extra s B t) v) ↔
    ∀ i j, f i = f j → a i ≠ a j → ∃ k, B k ∧ s k i ≠ s k j :=
  (settledIff (fun i => (f i,R85CU.extra s B i)) a z).trans (R85CU.hitIff f a s B z)

theorem stale (s i l benefit cost : Nat) (n : i ≠ l) (note : Note) :
    (note.proposed && R85CV.gate s i l benefit cost) = false := by
  simp [R85CV.revoked s i l benefit cost n]

theorem selfLimit (p : Unit → Option Bool)
    (sound : ∀ v, p () = some v → (R85CV.blocked v ↔ v = true)) (b : Bool) :
    p () = none ∧ R85CV.intervention false b ≠ b :=
  ⟨R85CV.abstain p sound,fun e => (R85CV.secondOrder false).mpr rfl ⟨b,e⟩⟩

theorem patch (U : I → X → Prop) (cover : ∀ t, ∃ i, U i t)
    (f : X → Y) (d : I → Y → A) (z : A) (a : X → A)
    (localOk : ∀ i t, U i t → d i (f t) = a t) :
    (∀ t, ∃ v, Settled f a (f t) v) ↔
    ∀ i j t u, U i t → U j u → f t = f u → d i (f t) = d j (f u) := by
  rw [settledIff f a z, ← R85CV.patchIff U cover f d z]
  constructor
  · rintro ⟨g,h⟩
    exact ⟨g,fun i t ht => (h t).trans (localOk i t ht).symm⟩
  · rintro ⟨g,h⟩
    refine ⟨g,?_⟩
    intro t
    obtain ⟨i,hi⟩ := cover t
    exact (h i t hi).trans (localOk i t hi)

-- A finite view is complete only relative to its declared enumeration.
inductive Report (T : Type) where
  | missing
  | conflict (first other : T)
  | known (value : Bool)

def report (a : X → Bool) : List X → Report X
  | [] => .missing
  | i :: rest =>
    match rest.find? (fun j => a j != a i) with
    | some j => .conflict i j
    | none => .known (a i)

def Exact (f : X → Y) (u : Y) (xs : List X) := ∀ t, t ∈ xs ↔ f t = u

theorem missingIff (a : X → Bool) (f : X → Y) (u : Y) (xs : List X)
    (e : Exact f u xs) : report a xs = .missing ↔ ¬ ∃ t, f t = u := by
  cases xs with
  | nil =>
    constructor
    · rintro _ ⟨t,ht⟩
      have hm := (e t).mpr ht
      simp at hm
    · intro _
      rfl
  | cons i rest =>
    have hit : ∃ t, f t = u := ⟨i,(e i).mp (by simp)⟩
    rw [report]
    split <;> simp [hit]

theorem knownIff (a : X → Bool) (f : X → Y) (u : Y) (xs : List X)
    (e : Exact f u xs) (v : Bool) :
    report a xs = .known v ↔ Settled f a u v := by
  cases xs with
  | nil =>
    constructor
    · intro h
      cases h
    · rintro ⟨⟨t,ht⟩,_⟩
      have h := (e t).mpr ht
      simp at h
  | cons i rest =>
    have hi := (e i).mp (by simp)
    rw [report]
    cases k : rest.find? (fun j => a j != a i) with
    | some j =>
      have mem := List.mem_of_find?_eq_some k
      have diff : a j ≠ a i := by simpa using List.find?_some k
      constructor
      · intro h
        cases h
      · intro h
        exact False.elim (diff ((h.2 j ((e j).mp (List.mem_cons_of_mem i mem))).trans (h.2 i hi).symm))
    | none =>
      have same : ∀ j ∈ rest, a j = a i := by simpa using (List.find?_eq_none.mp k)
      constructor
      · intro h
        have hv : a i = v := by simpa using h
        refine ⟨⟨i,hi⟩,?_⟩
        intro j hj
        rcases List.mem_cons.mp ((e j).mpr hj) with rfl | m
        · exact hv
        · exact (same j m).trans hv
      · intro h
        exact congrArg Report.known (h.2 i hi)

theorem conflictWitness (a : X → Bool) (xs : List X) (i j : X)
    (h : report a xs = .conflict i j) :
    i ∈ xs ∧ j ∈ xs ∧ a j ≠ a i := by
  cases xs with
  | nil => cases h
  | cons t rest =>
    rw [report] at h
    cases k : rest.find? (fun b => a b != a t) with
    | none => rw [k] at h; cases h
    | some b =>
      rw [k] at h
      cases h
      exact ⟨by simp,List.mem_cons_of_mem _ (List.mem_of_find?_eq_some k),
        by simpa using List.find?_some k⟩

def review (read : X → Note) (xs : List X) : Report X :=
  report (fun i => (read i).proposed) xs

theorem reviewSafe (read : X → Note) (f : X → Y) (u : Y) (xs : List X)
    (e : Exact f u xs) (h : review read xs = .known true) :
    ∀ i, f i = u → (read i).proposed = true :=
  ((knownIff (fun i => (read i).proposed) f u xs e true).mp h).2
#print axioms retryIff
#print axioms retryOnce
#print axioms proposalIff
#print axioms spentStops
#print axioms blockedStops
#print axioms mixed
#print axioms frame
#print axioms unique
#print axioms refineAt
#print axioms obstructionIff
#print axioms forcedSilence
#print axioms settledIff
#print axioms descent
#print axioms sensors
#print axioms stale
#print axioms selfLimit
#print axioms patch
#print axioms missingIff
#print axioms knownIff
#print axioms conflictWitness
#print axioms reviewSafe
end Kansho
