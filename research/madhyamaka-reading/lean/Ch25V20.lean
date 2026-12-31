import Lean
namespace Madhyamaka.Ch25V20
#eval Lean.versionString

def Fill {A M B : Type} (R : A → M → Prop) (S : M → B → Prop)
    (a : A) (b : B) (m : M) : Prop := R a m ∧ S m b
def Composite {A M B : Type} (R : A → M → Prop) (S : M → B → Prop)
    (a : A) (b : B) : Prop := ∃ m, Fill R S a b m
def Local {A M B : Type} (R : A → M → Prop) (S : M → B → Prop)
    (a : A) (b : B) : Prop := (∃ m, R a m) ∧ (∃ n, S n b)

theorem global_implies_local {A M B : Type} {R : A → M → Prop} {S : M → B → Prop}
    {a : A} {b : B} (h : Composite R S a b) : Local R S a b := by
  obtain ⟨m,hm,hn⟩ := h
  exact ⟨⟨m,hm⟩,⟨m,hn⟩⟩
theorem common_witness {A M B : Type} {R : A → M → Prop} {S : M → B → Prop}
    {a : A} {b : B} (h : ∃ m n, R a m ∧ S n b ∧ m = n) : Composite R S a b := by
  obtain ⟨m,n,hm,hn,e⟩ := h
  exact ⟨m,hm,e.symm ▸ hn⟩
theorem common_witness_iff {A M B : Type} {R : A → M → Prop} {S : M → B → Prop}
    {a : A} {b : B} : Composite R S a b ↔ ∃ m n, R a m ∧ S n b ∧ m = n := by
  exact ⟨fun ⟨m,hm,hn⟩ => ⟨m,m,hm,hn,rfl⟩,common_witness⟩
theorem no_fill_iff {A M B : Type} {R : A → M → Prop} {S : M → B → Prop}
    {a : A} {b : B} : ¬ Composite R S a b ↔ ∀ m, R a m → ¬ S m b := by
  exact ⟨fun h m hm hn => h ⟨m,hm,hn⟩,fun h ⟨m,hm,hn⟩ => h m hm hn⟩
theorem fill_mono {A M B : Type} {R R' : A → M → Prop} {S S' : M → B → Prop}
    (h : ∀ a m, R a m → R' a m) (k : ∀ m b, S m b → S' m b)
    {a : A} {b : B} {m : M} : Fill R S a b m → Fill R' S' a b m :=
  fun ⟨hm,hn⟩ => ⟨h a m hm,k m b hn⟩
theorem comp_mono {A M B : Type} {R R' : A → M → Prop} {S S' : M → B → Prop}
    (h : ∀ a m, R a m → R' a m) (k : ∀ m b, S m b → S' m b)
    {a : A} {b : B} : Composite R S a b → Composite R' S' a b :=
  fun ⟨m,hm⟩ => ⟨m,fill_mono h k hm⟩
theorem comp_assoc {A M B C : Type} (R : A → M → Prop) (S : M → B → Prop)
    (T : B → C → Prop) (a : A) (c : C) :
    Composite (Composite R S) T a c ↔ Composite R (Composite S T) a c := by
  constructor
  · intro ⟨b,⟨m,r,s⟩,t⟩
    exact ⟨m,r,b,s,t⟩
  · intro ⟨m,r,b,s,t⟩
    exact ⟨b,⟨m,r,s⟩,t⟩
def AtMostOne {M : Type} (F : M → Prop) : Prop :=
  ∀ m n, F m → F n → m = n
def UniqueFill {M : Type} (F : M → Prop) : Prop :=
  ∃ m, F m ∧ ∀ n, F n → n = m
theorem unique_iff_exists_atMostOne {M : Type} (F : M → Prop) :
    UniqueFill F ↔ (∃ m, F m) ∧ AtMostOne F := by
  constructor
  · intro ⟨m,hm,h⟩
    exact ⟨⟨m,hm⟩,fun x y hx hy => (h x hx).trans (h y hy).symm⟩
  · intro ⟨⟨m,hm⟩,h⟩
    exact ⟨m,hm,fun n hn => h n m hn hm⟩
theorem two_witnesses_not_unique {M : Type} {F : M → Prop} {m n : M}
    (hm : F m) (hn : F n) (e : m ≠ n) : ¬ UniqueFill F := by
  intro h
  exact e ((unique_iff_exists_atMostOne F).mp h |>.2 m n hm hn)
theorem empty_atMostOne {M : Type} {F : M → Prop} (h : ¬ ∃ m, F m) : AtMostOne F :=
  fun m _ hm _ => False.elim (h ⟨m,hm⟩)
theorem empty_not_unique {M : Type} {F : M → Prop} (h : ¬ ∃ m, F m) : ¬ UniqueFill F :=
  fun ⟨m,hm,_⟩ => h ⟨m,hm⟩
theorem unique_refines_if_nonempty {M : Type} {F G : M → Prop}
    (h : UniqueFill F) (incl : ∀ m, G m → F m) (ex : ∃ m, G m) : UniqueFill G := by
  apply (unique_iff_exists_atMostOne G).mpr
  exact ⟨ex,fun m n hm hn => (unique_iff_exists_atMostOne F).mp h |>.2 m n (incl m hm) (incl n hn)⟩
theorem unique_implies_all_same {M : Type} {F : M → Prop} (h : UniqueFill F)
    {m n : M} (hm : F m) (hn : F n) : m = n :=
  (unique_iff_exists_atMostOne F).mp h |>.2 m n hm hn
def restrictFill {M O : Type} (F : M → Prop) (p : M → O) (o : O) : M → Prop :=
  fun m => F m ∧ p m = o
theorem restriction_subset {M O : Type} {F : M → Prop} {p : M → O} {o : O} {m : M}
    (h : restrictFill F p o m) : F m := h.1
theorem restriction_incompatible {M O : Type} {F : M → Prop} {p : M → O} {o q : O}
    (h : o ≠ q) : ¬ ∃ m, restrictFill F p o m ∧ restrictFill F p q m := by
  intro ⟨m,hm,hn⟩
  exact h (hm.2.symm.trans hn.2)
theorem restriction_atMostOne {M O : Type} {F : M → Prop} {p : M → O} {o : O}
    (sep : ∀ m n, F m → F n → p m = p n → m = n) :
    AtMostOne (restrictFill F p o) :=
  fun m n hm hn => sep m n hm.1 hn.1 (hm.2.trans hn.2.symm)
theorem restriction_unique {M O : Type} {F : M → Prop} {p : M → O} {o : O}
    (sep : ∀ m n, F m → F n → p m = p n → m = n)
    (ex : ∃ m, restrictFill F p o m) : UniqueFill (restrictFill F p o) :=
  (unique_iff_exists_atMostOne _).mpr ⟨ex,restriction_atMostOne sep⟩
theorem separation_iff_all_fibers {M O : Type} (F : M → Prop) (p : M → O) :
    (∀ m n, F m → F n → p m = p n → m = n) ↔
    ∀ o, AtMostOne (restrictFill F p o) := by
  constructor
  · intro h o
    exact restriction_atMostOne (o:=o) h
  · intro h m n hm hn e
    exact h (p m) m n ⟨hm,rfl⟩ ⟨hn,e.symm⟩
theorem refinement_pair {M O P : Type} (F : M → Prop) (p : M → O) (q : M → P)
    (o : O) (v : P) (m : M) :
    restrictFill F (fun x => (p x,q x)) (o,v) m ↔
    restrictFill (restrictFill F p o) q v m := by
  constructor
  · intro h
    exact ⟨⟨h.1,congrArg Prod.fst h.2⟩,congrArg Prod.snd h.2⟩
  · intro h
    exact ⟨h.1.1,Prod.ext h.1.2 h.2⟩

def leftFalse : Unit → Bool → Prop := fun _ m => m = false
def rightTrue : Bool → Unit → Prop := fun m _ => m = true
def rightFalse : Bool → Unit → Prop := fun m _ => m = false
def leftAll : Unit → Bool → Prop := fun _ _ => True
def rightAll : Bool → Unit → Prop := fun _ _ => True
theorem local_but_no_fill : Local leftFalse rightTrue () () ∧
    ¬ Composite leftFalse rightTrue () () := by
  refine ⟨⟨⟨false,rfl⟩,⟨true,rfl⟩⟩,?_⟩
  intro ⟨m,h,k⟩
  have bad : false = true := h.symm.trans k
  cases bad
theorem compatible_unique : UniqueFill (Fill leftFalse rightFalse () ()) :=
  ⟨false,⟨rfl,rfl⟩,fun _ h => h.1⟩
theorem same_boundary_two_fillings : Fill leftAll rightAll () () false ∧
    Fill leftAll rightAll () () true := ⟨⟨True.intro,True.intro⟩,⟨True.intro,True.intro⟩⟩
theorem same_boundary_not_unique : ¬ UniqueFill (Fill leftAll rightAll () ()) :=
  two_witnesses_not_unique same_boundary_two_fillings.1 same_boundary_two_fillings.2 (by decide)
theorem probe_false_unique : UniqueFill (restrictFill (Fill leftAll rightAll () ()) id false) :=
  restriction_unique (fun _ _ _ _ e => e) ⟨false,same_boundary_two_fillings.1,rfl⟩
theorem probe_true_unique : UniqueFill (restrictFill (Fill leftAll rightAll () ()) id true) :=
  restriction_unique (fun _ _ _ _ e => e) ⟨true,same_boundary_two_fillings.2,rfl⟩
theorem inconsistent_probe : ¬ ∃ m, restrictFill (Fill leftFalse rightFalse () ()) id true m := by
  intro ⟨m,hm,h⟩
  have bad : false = true := hm.1.symm.trans h
  cases bad

def Boundary {A M B : Type} (h : A × M × B) : A × B := (h.1,h.2.2)
theorem boundary_same_middle_diff :
    Boundary ((),false,()) = Boundary ((),true,()) ∧
    ((),false,()) ≠ ((),true,()) := by
  refine ⟨rfl,?_⟩
  intro h
  have bad := congrArg (fun p : Unit × Bool × Unit => p.2.1) h
  cases bad
theorem boundary_middle_complete {A M B : Type} {x y : A × M × B}
    (h : Boundary x = Boundary y) (k : x.2.1 = y.2.1) : x = y := by
  have e : x.1 = y.1 := congrArg (fun z : A × B => z.1) h
  have f : x.2.2 = y.2.2 := congrArg (fun z : A × B => z.2) h
  exact Prod.ext e (Prod.ext k f)
theorem boundary_not_injective : ¬ Function.Injective (Boundary : Unit × Bool × Unit → Unit × Unit) :=
  fun h => boundary_same_middle_diff.2 (h boundary_same_middle_diff.1)

def Joinable {L R O : Type} (l : L → O) (r : R → O) (P : L → Prop) (Q : R → Prop) : Prop :=
  ∃ x y, P x ∧ Q y ∧ l x = r y
theorem joined_implies_local {L R O : Type} {l : L → O} {r : R → O} {P : L → Prop} {Q : R → Prop}
    (h : Joinable l r P Q) : (∃ x, P x) ∧ (∃ y, Q y) := by
  obtain ⟨x,y,hx,hy,_⟩ := h
  exact ⟨⟨x,hx⟩,⟨y,hy⟩⟩
theorem join_iff_overlap {L R O : Type} (l : L → O) (r : R → O) (P : L → Prop) (Q : R → Prop) :
    Joinable l r P Q ↔ ∃ o, (∃ x, P x ∧ l x = o) ∧ (∃ y, Q y ∧ r y = o) := by
  constructor
  · intro ⟨x,y,hx,hy,e⟩
    exact ⟨l x,⟨x,hx,rfl⟩,⟨y,hy,e.symm⟩⟩
  · intro ⟨o,⟨x,hx,e⟩,⟨y,hy,f⟩⟩
    exact ⟨x,y,hx,hy,e.trans f.symm⟩
theorem join_weak_probe_not_actual :
    Joinable (fun _ : Unit => false) (fun _ : Unit => false) (fun _ => True) (fun _ => True) ∧
    ¬ Joinable (fun _ : Unit => false) (fun _ : Unit => true) (fun _ => True) (fun _ => True) := by
  refine ⟨⟨(),(),True.intro,True.intro,rfl⟩,?_⟩
  intro ⟨_,_,_,_,e⟩
  cases e
theorem join_refinement {L R O P : Type} {l : L → O} {r : R → O} (p : O → P)
    {F : L → Prop} {G : R → Prop} (h : Joinable l r F G) :
    Joinable (p ∘ l) (p ∘ r) F G := by
  obtain ⟨x,y,hx,hy,e⟩ := h
  exact ⟨x,y,hx,hy,congrArg p e⟩
theorem join_refinement_reflects {L R O P : Type} {l : L → O} {r : R → O} {p : O → P}
    {F : L → Prop} {G : R → Prop} (inj : Function.Injective p)
    (h : Joinable (p ∘ l) (p ∘ r) F G) : Joinable l r F G := by
  obtain ⟨x,y,hx,hy,e⟩ := h
  exact ⟨x,y,hx,hy,inj e⟩
def EvidencePath {A M B : Type} (R : A → M → Type) (S : M → B → Type)
    (a : A) (b : B) := Σ m : M, R a m × S m b
def evidenceR : Unit → Unit → Type := fun _ _ => Bool
def evidenceS : Unit → Unit → Type := fun _ _ => Unit
def path0 : EvidencePath evidenceR evidenceS () () := ⟨(),false,()⟩
def path1 : EvidencePath evidenceR evidenceS () () := ⟨(),true,()⟩
theorem witness_unique_unit : UniqueFill (fun _ : Unit => True) :=
  ⟨(),True.intro,fun _ _ => Subsingleton.elim _ _⟩
theorem evidence_middle_equal : path0.1 = path1.1 := rfl
theorem evidence_paths_distinct : path0 ≠ path1 := by
  intro h
  have bad : false = true := congrArg (fun p : EvidencePath evidenceR evidenceS () () => p.2.1) h
  cases bad
theorem projection_loses_evidence :
    ¬ Function.Injective (fun p : EvidencePath evidenceR evidenceS () () => p.1) :=
  fun h => evidence_paths_distinct (h evidence_middle_equal)
theorem reconstruct_if_each_proof_unique {A M B : Type}
    {R : A → M → Type} {S : M → B → Type} {a : A} {b : B}
    (hr : ∀ m (x y : R a m), x = y) (hs : ∀ m (x y : S m b), x = y)
    (p q : EvidencePath R S a b) (h : p.1 = q.1) : p = q := by
  cases p with
  | mk m p =>
    cases q with
    | mk n q =>
      change m = n at h
      subst n
      have e : p = q := Prod.ext (hr m p.1 q.1) (hs m p.2 q.2)
      cases e
      rfl
theorem evidence_implies_prop_composite {A M B : Type}
    {R : A → M → Type} {S : M → B → Type} {a : A} {b : B}
    (p : EvidencePath R S a b) :
    Composite (fun x m => Nonempty (R x m)) (fun m y => Nonempty (S m y)) a b :=
  ⟨p.1,⟨p.2.1⟩,⟨p.2.2⟩⟩
theorem prop_composite_iff_nonempty_path {A M B : Type}
    (R : A → M → Type) (S : M → B → Type) (a : A) (b : B) :
    Composite (fun x m => Nonempty (R x m)) (fun m y => Nonempty (S m y)) a b ↔
    Nonempty (EvidencePath R S a b) := by
  constructor
  · intro ⟨m,⟨r⟩,⟨s⟩⟩
    exact ⟨⟨m,r,s⟩⟩
  · intro ⟨p⟩
    exact evidence_implies_prop_composite p

def hole0 (m : Fin 3) : Prop := m ≠ 0
def hole1 (m : Fin 3) : Prop := m ≠ 1
def hole2 (m : Fin 3) : Prop := m ≠ 2
theorem pairwise_nonempty :
    (∃ m, hole0 m ∧ hole1 m) ∧ (∃ m, hole1 m ∧ hole2 m) ∧
      (∃ m, hole0 m ∧ hole2 m) := by
  exact ⟨⟨2,by unfold hole0; decide,by unfold hole1; decide⟩,⟨0,by unfold hole1; decide,by unfold hole2; decide⟩,⟨1,by unfold hole0; decide,by unfold hole2; decide⟩⟩
theorem no_triple_fill : ¬ ∃ m, hole0 m ∧ hole1 m ∧ hole2 m := by
  intro ⟨m,h0,h1,h2⟩
  have h : m.val < 3 := m.isLt
  have c : m.val = 0 ∨ m.val = 1 ∨ m.val = 2 := by omega
  rcases c with c|c|c
  · exact h0 (Fin.ext c)
  · exact h1 (Fin.ext c)
  · exact h2 (Fin.ext c)
theorem actual_pairwise_not_global :
    (∃ m, hole0 m ∧ hole1 m) ∧ (∃ m, hole1 m ∧ hole2 m) ∧
    (∃ m, hole0 m ∧ hole2 m) ∧ ¬ (∃ m, hole0 m ∧ hole1 m ∧ hole2 m) :=
  ⟨pairwise_nonempty.1,pairwise_nonempty.2.1,pairwise_nonempty.2.2,no_triple_fill⟩
end Madhyamaka.Ch25V20
#print axioms Madhyamaka.Ch25V20.global_implies_local
#print axioms Madhyamaka.Ch25V20.common_witness
#print axioms Madhyamaka.Ch25V20.common_witness_iff
#print axioms Madhyamaka.Ch25V20.no_fill_iff
#print axioms Madhyamaka.Ch25V20.fill_mono
#print axioms Madhyamaka.Ch25V20.comp_mono
#print axioms Madhyamaka.Ch25V20.comp_assoc
#print axioms Madhyamaka.Ch25V20.unique_iff_exists_atMostOne
#print axioms Madhyamaka.Ch25V20.two_witnesses_not_unique
#print axioms Madhyamaka.Ch25V20.empty_atMostOne
#print axioms Madhyamaka.Ch25V20.empty_not_unique
#print axioms Madhyamaka.Ch25V20.unique_refines_if_nonempty
#print axioms Madhyamaka.Ch25V20.unique_implies_all_same
#print axioms Madhyamaka.Ch25V20.restriction_subset
#print axioms Madhyamaka.Ch25V20.restriction_incompatible
#print axioms Madhyamaka.Ch25V20.restriction_atMostOne
#print axioms Madhyamaka.Ch25V20.restriction_unique
#print axioms Madhyamaka.Ch25V20.separation_iff_all_fibers
#print axioms Madhyamaka.Ch25V20.refinement_pair
#print axioms Madhyamaka.Ch25V20.local_but_no_fill
#print axioms Madhyamaka.Ch25V20.compatible_unique
#print axioms Madhyamaka.Ch25V20.same_boundary_two_fillings
#print axioms Madhyamaka.Ch25V20.same_boundary_not_unique
#print axioms Madhyamaka.Ch25V20.probe_false_unique
#print axioms Madhyamaka.Ch25V20.probe_true_unique
#print axioms Madhyamaka.Ch25V20.inconsistent_probe
#print axioms Madhyamaka.Ch25V20.boundary_same_middle_diff
#print axioms Madhyamaka.Ch25V20.boundary_middle_complete
#print axioms Madhyamaka.Ch25V20.boundary_not_injective
#print axioms Madhyamaka.Ch25V20.joined_implies_local
#print axioms Madhyamaka.Ch25V20.join_iff_overlap
#print axioms Madhyamaka.Ch25V20.join_weak_probe_not_actual
#print axioms Madhyamaka.Ch25V20.join_refinement
#print axioms Madhyamaka.Ch25V20.join_refinement_reflects
#print axioms Madhyamaka.Ch25V20.witness_unique_unit
#print axioms Madhyamaka.Ch25V20.evidence_middle_equal
#print axioms Madhyamaka.Ch25V20.evidence_paths_distinct
#print axioms Madhyamaka.Ch25V20.projection_loses_evidence
#print axioms Madhyamaka.Ch25V20.reconstruct_if_each_proof_unique
#print axioms Madhyamaka.Ch25V20.evidence_implies_prop_composite
#print axioms Madhyamaka.Ch25V20.prop_composite_iff_nonempty_path
#print axioms Madhyamaka.Ch25V20.pairwise_nonempty
#print axioms Madhyamaka.Ch25V20.no_triple_fill
#print axioms Madhyamaka.Ch25V20.actual_pairwise_not_global
