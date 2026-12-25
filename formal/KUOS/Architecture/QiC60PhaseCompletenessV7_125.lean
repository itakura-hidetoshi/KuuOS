import KUOS.Architecture.QiC60PhaseChoiceV7_124

/-! Maximal conflicts and the one-step observation test. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section



local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6



section General
variable {n : ℕ} (a b : ZMod n)

abbrev SelectedV7125Seen (d : ZMod n) :=
  d = 0 ∨ d = a ∨ d = -a ∨ d = b ∨ d = -b

-- No extra observed displacement after appending either branch.
abbrev SelectedV7125Stable :=
  ∀ d : ZMod n, SelectedV7125Seen a b d →
    SelectedV7125Seen a b (d+a) ∧ SelectedV7125Seen a b (d+b)

def SelectedV7125Complete : Prop :=
  ∀ P : ZMod n → Prop, P 0 →
    (∀ d, P d → P (d+a) ∧ P (d+b)) → ∀ d, P d

theorem selectedV7125Reach (P : ZMod n → Prop) (h : P 0)
    (s : ∀ d, P d → P (d+a) ∧ P (d+b)) (k : ℕ) :
    P (k • a) ∧ P (k • b) := by
  induction k with
  | zero => simpa only [zero_smul] using And.intro h h
  | succ k ih =>
    rw [succ_nsmul,succ_nsmul]
    exact ⟨(s _ ih.1).1,(s _ ih.2).2⟩

theorem selectedV7125Test [NeZero n] :
    SelectedV7124Cover a b ↔ SelectedV7125Stable a b ∧ SelectedV7125Complete a b := by
  constructor
  · intro cover
    refine ⟨fun d _ => ⟨cover _,cover _⟩,?_⟩
    intro P h s d
    have reach (x : ZMod n) : P (x*a) ∧ P (x*b) := by
      have e := selectedV7125Reach a b P h s x.val
      simpa only [nsmul_eq_mul,ZMod.natCast_zmod_val] using e
    rcases cover d with rfl | rfl | rfl | rfl | rfl
    · exact h
    · simpa only [zero_add] using (s 0 h).1
    · simpa only [neg_one_mul] using (reach (-1)).1
    · simpa only [zero_add] using (s 0 h).2
    · simpa only [neg_one_mul] using (reach (-1)).2
  · exact fun ⟨s,c⟩ => c (SelectedV7125Seen a b) (Or.inl rfl) s

theorem selectedV7125Generator [NeZero n] (h : SelectedV7124Trans a) :
    SelectedV7125Complete a b := by
  intro P z s d
  obtain ⟨k,rfl⟩ := h d
  simpa only [nsmul_eq_mul,ZMod.natCast_zmod_val] using
    (selectedV7125Reach a b P z s k.val).1

theorem selectedV7125Blind (h : ¬ SelectedV7125Complete a b) :
    ∃ P : ZMod n → Prop, P 0 ∧ (∀ d, P d → P (d+a) ∧ P (d+b)) ∧ ∃ d, ¬ P d := by
  classical
  by_contra bad
  apply h
  intro P z s d
  by_contra e
  exact bad ⟨P,z,s,d,e⟩
end General

theorem selectedV7125Independent :
    (SelectedV7125Stable (0 : P₅) 0 ∧ ¬ SelectedV7125Complete (0 : P₅) 0) ∧
    (SelectedV7125Complete (1 : P₅) 1 ∧ ¬ SelectedV7125Stable (1 : P₅) 1) := by
  refine ⟨⟨by decide,?_⟩,⟨selectedV7125Generator _ _ (by decide),by decide⟩⟩
  intro h
  exact (show (1 : P₅) ≠ 0 by decide)
    (h (fun d => d = 0) rfl (fun d e => ⟨by rw [e,zero_add],by rw [e,zero_add]⟩) 1)

-- Irredundancy: deleting either branch loses an unsigned displacement.
abbrev SelectedV7125Essential {n : ℕ} (a b : ZMod n) :=
  (∃ d, SelectedV7125Seen a b d ∧ ¬ SelectedV7125Seen 0 b d) ∧
  (∃ d, SelectedV7125Seen a b d ∧ ¬ SelectedV7125Seen a 0 d)

theorem selectedV7125Minimal : ∀ a b : P₅,
    SelectedV7125Essential a b ↔ SelectedV7124Cover a b := by decide

theorem selectedV7125Six :
    SelectedV7125Essential (1 : H₆) 2 ∧ SelectedV7125Complete (1 : H₆) 2 ∧
    ¬ SelectedV7125Stable (1 : H₆) 2 ∧
    ¬ SelectedV7125Seen (1 : H₆) 2 3 := by
  exact ⟨by decide,selectedV7125Generator _ _ (by decide),by decide,by decide⟩

theorem selectedV7125Reconstruct (a b : P₅) :
    (SelectedV7125Stable a b ∧ SelectedV7125Complete a b) ↔
    SelectedV7124Trans a ∧ SelectedV7124Trans b ∧ a ≠ b ∧ a ≠ -b :=
  (selectedV7125Test a b).symm.trans (selectedV7124Force a b)

theorem selectedV7125Unique (a b : P₅) (s : SelectedV7125Stable a b)
    (c : SelectedV7125Complete a b) :
    ∃! d : P₅, (d = b ∨ d = -b) ∧ d-a = a :=
  selectedV7124Align a b ((selectedV7125Test a b).mpr ⟨s,c⟩)

theorem selectedV7125Obstacles (p : Polygon) (a b d : P₅) :
    ¬ (SelectedV7124Local p ∧ SelectedV7125Stable a b ∧ SelectedV7125Complete a b ∧
      b-a = a ∧ ∃ o : P₅, o+d=o) ↔
      (∃ t, p = .hexagon t) ∨ a = 0 ∨ b ≠ 2*a ∨ d ≠ 0 := by
  rw [← selectedV7124Failure,selectedV7125Test]
  tauto

section Observations
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)

-- Inclusion-maximal signed support among readings of the very same two branches.
def SelectedV7125Best {n : ℕ} (a b : ZMod n) : Prop :=
  ∀ i j : ZMod n, SelectedV7124Pair u v n i j →
    (∀ d, SelectedV7125Seen a b d → SelectedV7125Seen i j d) →
    ∀ d, SelectedV7125Seen i j d → SelectedV7125Seen a b d

theorem selectedV7125BestIff (h : SelectedV7124Pair u v 5 1 2) (a b : P₅) :
    SelectedV7125Best u v a b ↔ SelectedV7125Essential a b := by
  rw [selectedV7125Minimal]
  have e : SelectedV7124Cover (1 : P₅) 2 := by decide
  exact ⟨fun m d => m 1 2 h (fun i _ => e i) d (e d),
    fun k _ _ _ _ d _ => k d⟩

theorem selectedV7125HexMax : SelectedV7125Best u v (1 : H₆) 2 ∧
    ¬ SelectedV7124Cover (1 : H₆) 2 := by
  refine ⟨?_,selectedV7124Hex 1 2⟩
  intro i j _
  exact (show ∀ x y : H₆,
    (∀ d, SelectedV7125Seen (1 : H₆) 2 d → SelectedV7125Seen x y d) →
    ∀ d, SelectedV7125Seen x y d → SelectedV7125Seen (1 : H₆) 2 d by decide) i j

theorem selectedV7125Choice (h : ∀ a b : P₅, SelectedV7124Pair u v 5 a b)
    (a b : P₅) (m : SelectedV7125Best u v a b) :
    SelectedV7124Pair u v 5 (-a) (-b) ∧ SelectedV7125Best u v (-a) (-b) ∧
    (-a,-b) ≠ (a,b) := by
  have e (i j : P₅) := (selectedV7125BestIff u v (h 1 2) i j).trans (selectedV7125Minimal i j)
  obtain ⟨c,ne⟩ := selectedV7124NoChoice a b ((e a b).mp m)
  exact ⟨h _ _,(e _ _).mpr c,ne⟩

theorem selectedV7125Histories {n : ℕ} (a b : ZMod n)
    (F : C ⥤ SingleObj (Multiplicative (ZMod n)))
    (hu : F.map u = Multiplicative.ofAdd a) (hv : F.map v = Multiplicative.ofAdd b) :
    SelectedV7125Complete a b ↔ ∀ d : ZMod n, ∃ w : List Bool,
      F.map (selectedV7114History u v w) = Multiplicative.ofAdd d := by
  let R := fun w => (show Multiplicative (ZMod n) from
    F.map (selectedV7114History u v w)).toAdd
  have z : R [] = 0 := by
    unfold R
    rw [selectedV7114History,F.map_id]
    rfl
  have l (w : List Bool) : R (false :: w) = R w + a := by
    unfold R
    rw [selectedV7114History,F.map_comp]
    change ((show Multiplicative (ZMod n) from F.map (selectedV7114History u v w)) *
      (show Multiplicative (ZMod n) from F.map u)).toAdd = _
    rw [hu]
    rfl
  have r (w : List Bool) : R (true :: w) = R w + b := by
    unfold R
    rw [selectedV7114History,F.map_comp]
    change ((show Multiplicative (ZMod n) from F.map (selectedV7114History u v w)) *
      (show Multiplicative (ZMod n) from F.map v)).toAdd = _
    rw [hv]
    rfl
  change SelectedV7125Complete a b ↔ ∀ d, ∃ w, R w = d
  constructor
  · intro h
    apply h (fun d => ∃ w, R w = d) ⟨[],z⟩
    rintro _ ⟨w,rfl⟩
    exact ⟨⟨false :: w,l w⟩,⟨true :: w,r w⟩⟩
  · intro h P e step d
    have aux (w : List Bool) : P (R w) := by
      induction w with
      | nil => rw [z]; exact e
      | cons i w ih =>
        cases i
        · rw [l]; exact (step _ ih).1
        · rw [r]; exact (step _ ih).2
    obtain ⟨w,hw⟩ := h d
    rw [← hw]
    exact aux w

end Observations

section Families
variable {C : Type} [Category.{0} C] {X : C}

def SelectedV7125Apart (u v : X ⟶ X) : Prop :=
  ¬ ∃ (Y : C) (w : X ⟶ Y), selectedV761Div u w ∧ selectedV761Div v w

theorem selectedV7125Singleton (u : X ⟶ X) : ¬ SelectedV7125Apart u u := by
  intro h
  exact h ⟨X,u,⟨𝟙 X,Category.comp_id u⟩,⟨𝟙 X,Category.comp_id u⟩⟩

theorem selectedV7125Max (G : (X ⟶ X) → Prop) (u v : X ⟶ X)
    (hu : G u) (hv : G v) (bad : SelectedV7125Apart u v) :
    ∃ A : Set (X ⟶ X), u ∈ A ∧ v ∈ A ∧
      Maximal (fun B : Set (X ⟶ X) => (∀ w ∈ B, G w) ∧ B.Pairwise SelectedV7125Apart) A := by
  classical
  let Q := fun B : Set (X ⟶ X) => (∀ w ∈ B, G w) ∧ B.Pairwise SelectedV7125Apart
  let S : Set (Set (X ⟶ X)) := {B | u ∈ B ∧ v ∈ B ∧ Q B}
  have seed : ({u,v} : Set (X ⟶ X)) ∈ S := by
    refine ⟨by simp,by simp,?_,?_⟩
    · intro w hw
      simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at hw
      rcases hw with rfl | rfl
      · exact hu
      · exact hv
    · intro i hi j hj ne
      simp only [Set.mem_insert_iff,Set.mem_singleton_iff] at hi hj
      rcases hi with rfl | rfl <;> rcases hj with rfl | rfl
      · exact False.elim (ne rfl)
      · exact bad
      · rintro ⟨Y,w,h₁,h₂⟩
        exact bad ⟨Y,w,h₂,h₁⟩
      · exact False.elim (ne rfl)
  have bound : ∀ c ⊆ S, IsChain (· ⊆ ·) c → ∃ B ∈ S, ∀ A ∈ c, A ⊆ B := by
    intro c cs chain
    by_cases h : c.Nonempty
    · obtain ⟨B,hB⟩ := h
      refine ⟨⋃₀ c,⟨Set.mem_sUnion.mpr ⟨B,hB,(cs hB).1⟩,
        Set.mem_sUnion.mpr ⟨B,hB,(cs hB).2.1⟩,?_,?_⟩,fun A hA i hi =>
          Set.mem_sUnion.mpr ⟨A,hA,hi⟩⟩
      · intro w hw
        obtain ⟨A,hA,e⟩ := Set.mem_sUnion.mp hw
        exact (cs hA).2.2.1 w e
      · intro i hi j hj ne
        obtain ⟨A,hA,ei⟩ := Set.mem_sUnion.mp hi
        obtain ⟨D,hD,ej⟩ := Set.mem_sUnion.mp hj
        by_cases eq : A = D
        · subst D
          exact (cs hA).2.2.2 ei ej ne
        rcases chain hA hD eq with l | l
        · exact (cs hD).2.2.2 (l ei) ej ne
        · exact (cs hA).2.2.2 ei (l ej) ne
    · exact ⟨_,seed,fun A hA => False.elim (h ⟨A,hA⟩)⟩
  obtain ⟨A,hA⟩ := zorn_subset S bound
  have m : A ∈ S := hA.1
  exact ⟨A,m.1,m.2.1,m.2.2,fun B hB le => hA.2 ⟨le m.1,le m.2.1,hB⟩ le⟩
end Families

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space

open scoped Classical




theorem selectedV7125Native {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X) (A : Set (X ⟶ X)),
      u ∈ A ∧ v ∈ A ∧ SelectedV7125Apart u v ∧ u ≫ v ≠ v ≫ u ∧
      Maximal (fun B : Set (X ⟶ X) =>
        (∀ w ∈ B, selectedV763Genuine f f w) ∧ B.Pairwise SelectedV7125Apart) A ∧
      SelectedV7123Boundary u v p ∧
      (∀ n (i j : ZMod n), SelectedV7124Pair u v n i j) ∧
      (SelectedV7124Full u v p ↔ SelectedV7123Both p) := by
  obtain ⟨X,u,v,hu,hv,bad,ne,boundary,pair,_,crit⟩ := selectedV7124Native f
  obtain ⟨A,i,j,mx⟩ := selectedV7125Max (fun w : X ⟶ X => selectedV763Genuine f f w)
    u v hu hv bad
  exact ⟨X,u,v,A,i,j,bad,ne,mx,boundary,pair,crit⟩
end Native

#print axioms SelectedV7125Seen
#print axioms SelectedV7125Stable
#print axioms SelectedV7125Complete
#print axioms selectedV7125Reach
#print axioms selectedV7125Test
#print axioms selectedV7125Generator
#print axioms selectedV7125Blind
#print axioms selectedV7125Independent
#print axioms SelectedV7125Essential
#print axioms selectedV7125Minimal
#print axioms selectedV7125Six
#print axioms selectedV7125Reconstruct
#print axioms selectedV7125Unique
#print axioms selectedV7125Obstacles
#print axioms SelectedV7125Best
#print axioms selectedV7125BestIff
#print axioms selectedV7125HexMax
#print axioms selectedV7125Choice
#print axioms selectedV7125Histories
#print axioms SelectedV7125Apart
#print axioms selectedV7125Singleton
#print axioms selectedV7125Max
#print axioms selectedV7125Native

end
end KUOS.Architecture.QiC60SharedEdgeV7125
