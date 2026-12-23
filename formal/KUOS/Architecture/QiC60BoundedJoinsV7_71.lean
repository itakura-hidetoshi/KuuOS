import KUOS.Architecture.QiC60GenuineLeastV7_70

/-! Bounded Five joins, simultaneous incidence and global filling.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV770
open KUOS.Architecture.QiC60SharedEdgeV769
open KUOS.Architecture.QiC60SharedEdgeV768
open KUOS.Architecture.QiC60SharedEdgeV767
open KUOS.Architecture.QiC60SharedEdgeV766
open KUOS.Architecture.QiC60SharedEdgeV765
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV762
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV760
open KUOS.Architecture.QiC60SharedEdgeV759
open KUOS.Architecture.QiC60SharedEdgeV758
open KUOS.Architecture.QiC60SharedEdgeV757
open KUOS.Architecture.QiC60SharedEdgeV753
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV756
open KUOS.Architecture.QiC60SharedEdgeV718
open KUOS.Architecture.QiC60SharedEdgeV755
open KUOS.Architecture.QiC60SharedEdgeV752
open KUOS.Architecture.QiC60SharedEdgeV751
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV749
open KUOS.Architecture.QiC60SharedEdgeV748
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV747
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV745
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV719
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV744
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 96000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step

local notation "π₅" => selectedV675Project
theorem selectedV771Swap {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (h : selectedV768Least f g u v) : selectedV768Least f g v u := by
  obtain ⟨M,m,hm⟩ := h
  exact ⟨M,m,⟨hm.1.2,hm.1.1⟩,fun W w hw => hm.2 W w ⟨hw.2,hw.1⟩⟩

theorem selectedV771Iso {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    (h : IsIso u) : selectedV768Least f g u v :=
  ⟨Z,v,⟨selectedV761Iso u v h,⟨𝟙 _,Category.comp_id _⟩⟩,fun _ _ hw => hw.2⟩

def selectedV771Below {r s : Rte} (f g : Tri r s) (N : Nat) : Prop :=
  ∀ {X Y Z T : S f g} (u : X ⟶ Y) (v : X ⟶ Z) (z : X ⟶ T),
    selectedV677Weight f g z < N → selectedV763Upper f g u v z → selectedV768Least f g u v

/-- Extend one side of a known least pair. Every competing bound factors
through the same first arrow, so its residual can be compared by cancellation. -/
theorem selectedV771Extend {r s : Rte} (f g : Tri r s) {X A Y Z T : S f g}
    (a₀ : X ⟶ A) (i : A ⟶ Y) (v : X ⟶ Z) (z : X ⟶ T)
    (ha : selectedV677Weight f g a₀ = 1)
    (hz : selectedV763Upper f g (a₀ ≫ i) v z)
    (base : selectedV768Least f g a₀ v)
    (ih : selectedV771Below f g (selectedV677Weight f g z)) :
    selectedV768Least f g (a₀ ≫ i) v := by
  obtain ⟨M,m,hm⟩ := base
  obtain ⟨j,hj⟩ := hm.1.1
  subst m
  obtain ⟨t,ht⟩ := hz.1
  have dz : selectedV761Div (a₀ ≫ j) z :=
    hm.2 T z ⟨⟨i ≫ t,by rw [← Category.assoc,ht]⟩,hz.2⟩
  have small : selectedV677Weight f g (i ≫ t) < selectedV677Weight f g z := by
    rw [← ht,Category.assoc]
    simp only [selectedV677WeightComp,ha]
    omega
  rw [← ht,Category.assoc] at dz
  obtain ⟨W,w,hw⟩ := ih i j (i ≫ t) small
    ⟨⟨t,rfl⟩,(selectedV769PrefixDiv f g a₀ j _).mp dz⟩
  refine ⟨W,a₀ ≫ w,⟨(selectedV769PrefixDiv f g a₀ i w).mpr hw.1.1,
    selectedV766Trans hm.1.2 ((selectedV769PrefixDiv f g a₀ j w).mpr hw.1.2)⟩,?_⟩
  intro B b' hb
  obtain ⟨k,hk⟩ := hb.1
  rw [Category.assoc] at hk
  subst b'
  have d := hm.2 B (a₀ ≫ i ≫ k) ⟨⟨i ≫ k,rfl⟩,hb.2⟩
  exact (selectedV769PrefixDiv f g a₀ w _).mpr
    (hw.2 B (i ≫ k) ⟨⟨k,rfl⟩,(selectedV769PrefixDiv f g a₀ j _).mp d⟩)

theorem selectedV771Bound {r s : Rte} (f g : Tri r s) {X Y Z T : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) (z : X ⟶ T)
    (hz : selectedV763Upper f g u v z) : selectedV768Least f g u v := by
  suffices proof : ∀ N : Nat, selectedV771Below f g N from
    proof _ u v z (Nat.lt_succ_self _) hz
  intro N
  induction N with
  | zero =>
    intro X Y Z T u v z small _
    exact (Nat.not_lt_zero _ small).elim
  | succ N ih =>
    intro X Y Z T u v z small h
    have lower : selectedV771Below f g (selectedV677Weight f g z) := by
      intro X' Y' Z' T' u' v' z' lt hz'
      exact ih u' v' z' (lt.trans_le (Nat.le_of_lt_succ small)) hz'
    rcases selectedV753First f g u with iso | ⟨A,a₀,i,hi,ha⟩
    · exact selectedV771Iso f g u v iso
    rcases selectedV753First f g v with iso | ⟨B,b₀,j,hj,hb⟩
    · exact selectedV771Swap f g v u (selectedV771Iso f g v u iso)
    subst u
    subst v
    have da : selectedV761Div a₀ z := selectedV766Trans ⟨i,rfl⟩ h.1
    have db : selectedV761Div b₀ z := selectedV766Trans ⟨j,rfl⟩ h.2
    have pair := (selectedV770Least f g a₀ b₀ ha hb).mp
      ((selectedV765Native f g a₀ b₀).mpr ⟨T,z,da,db⟩)
    have mid := selectedV771Extend f g a₀ i b₀ z ha ⟨h.1,db⟩ pair lower
    exact selectedV771Swap f g _ _ (selectedV771Extend f g b₀ j (a₀ ≫ i) z hb
      ⟨h.2,h.1⟩ (selectedV771Swap f g _ _ mid) lower)

theorem selectedV771Least {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) :
    selectedV765Join u v ↔ selectedV768Least f g u v := by
  constructor
  · intro h
    obtain ⟨T,z,hz⟩ := (selectedV765Native f g u v).mp h
    exact selectedV771Bound f g u v z hz
  · exact fun h => ((selectedV767Least f g u v).mp h).1

theorem selectedV771Unique {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) :
    selectedV767Unique f g u v := by
  intro T W w z hw hz
  exact ((selectedV767Least f g u v).mp
    (selectedV771Bound f g u v w hw.1)).2 T W w z hw hz

theorem selectedV771NoFork {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z) :
    ¬ selectedV768Fork f g u v := by
  intro h
  obtain ⟨j,bad⟩ := (selectedV768Classify f g u v).mp h
  exact bad ((selectedV771Least f g u v).mp j)

theorem selectedV771Between {r s : Rte} (f g : Tri r s) {X Y Z : S f g}
    (u : X ⟶ Y) (v : X ⟶ Z)
    {I : Type} [Nonempty I] (R : I → S f g) (l : ∀ i, X ⟶ R i) :
    selectedV766Between u v R l ↔ ∀ i, selectedV763Upper f g u v (l i) := by
  constructor
  · rintro ⟨M,m,d,e,h⟩ i
    exact ⟨selectedV766Trans d (h i),selectedV766Trans e (h i)⟩
  · exact (selectedV767All f g u v).mp (selectedV771Unique f g u v) I inferInstance R l

end Native

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
variable {I : Type}

section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {X Y Z : SelectedV685Local L M q}

theorem selectedV771Flag [Nonempty I] (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → SelectedV685Local L M q) (l : ∀ i, X ⟶ R i)
    (h : ∀ i, selectedV761Div f (l i) ∧ selectedV761Div g (l i)) :
    selectedV766Between f g R l := by
  apply (selectedV766Flag f g R l).mpr
  intro e
  apply (selectedV771Between _ _ _ _ _ _).mpr
  intro i
  exact ⟨(selectedV761FlagDiv f (l i)).mp (h i).1 e,
    (selectedV761FlagDiv g (l i)).mp (h i).2 e⟩

end Flag

section Site
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

theorem selectedV771Path [Nonempty I] (p : Quiver.Path A B)
    (X Y Z : selectedV688Fibre Hₛ p) (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → selectedV688Fibre Hₛ p) (l : ∀ i, X ⟶ R i)
    (h : ∀ i, selectedV761Div f (l i) ∧ selectedV761Div g (l i)) :
    selectedV766Between f g R l := by
  induction p with
  | nil => exact (selectedV766Path s _ X Y Z f g R l).mpr (fun _ _ _ => trivial)
  | @cons U V p d ih =>
    apply (selectedV766Path s _ X Y Z f g R l).mpr
    intro n q e
    cases n with
    | zero =>
      refine (selectedV766Flag (L := U.steps) (M := V.steps) (f.2 q) (g.2 q)
        (fun i => (R i).2 q) (fun i => (l i).2 q)).mp ?_ e
      apply selectedV771Flag
      intro i
      obtain ⟨⟨j,hj⟩,⟨k,hk⟩⟩ := h i
      exact ⟨⟨j.2 q,congrArg (fun t : X ⟶ R i => t.2 q) hj⟩,
        ⟨k.2 q,congrArg (fun t : X ⟶ R i => t.2 q) hk⟩⟩
    | succ n =>
      refine (selectedV766Path s p X.1 Y.1 Z.1 f.1 g.1
        (fun i => (R i).1) (fun i => (l i).1)).mp ?_ n q e
      apply ih
      intro i
      obtain ⟨⟨j,hj⟩,⟨k,hk⟩⟩ := h i
      exact ⟨⟨j.1,congrArg (fun t : X ⟶ R i => t.1) hj⟩,
        ⟨k.1,congrArg (fun t : X ⟶ R i => t.1) hk⟩⟩

theorem selectedV771Site [Nonempty I] {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (R : I → Pₛ) (l : ∀ i, X ⟶ R i)
    (h : ∀ i, selectedV761Div f (l i) ∧ selectedV761Div g (l i)) :
    selectedV766Between f g R l := by
  apply (selectedV766Site s f g R l).mpr
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      let D := fun i => selectedV766Decode s p x (l i)
      apply (selectedV766Path s p x _ _ f g (fun i => (D i).1) (fun i => (D i).2)).mp
      apply selectedV771Path
      intro i
      exact ⟨(selectedV766Bridge s p x _ f (l i)).mp (h i).1,
        (selectedV766Bridge s p x _ g (l i)).mp (h i).2⟩

end Site

variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV771Check {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    ∀ n t e, selectedV766Check D f g P n t e := by
  letI : Nonempty {s : Site // s ≤ Site.face P} := ⟨⟨_,le_rfl⟩⟩
  unfold selectedV766Check
  apply (selectedV766Site _ _ _ _ _).mp
  apply selectedV771Site
  intro i
  exact ⟨selectedV757Branch D f P i.val i.property,selectedV757Branch D g P i.val i.property⟩

theorem selectedV771Face {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) (P : Polygon) :
    selectedV751Face D f g P :=
  (selectedV766Face D f g P).mpr (selectedV771Check D f g P)

theorem selectedV771Global {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z) :
    selectedV746Lift D f g :=
  (selectedV766Global D f g).mpr (selectedV771Check D f g)

theorem selectedV771Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T := by
  rw [selectedV766Adjunction]
  constructor
  · intro h T
    exact ⟨(h T).1,(h T).2.1⟩
  · intro h T
    exact ⟨(h T).1,(h T).2,fun _ _ _ f g _ _ => selectedV771Check T f g⟩

#print axioms selectedV771Swap
#print axioms selectedV771Iso
#print axioms selectedV771Below
#print axioms selectedV771Extend
#print axioms selectedV771Bound
#print axioms selectedV771Least
#print axioms selectedV771Unique
#print axioms selectedV771NoFork
#print axioms selectedV771Between
#print axioms selectedV771Flag
#print axioms selectedV771Path
#print axioms selectedV771Site
#print axioms selectedV771Check
#print axioms selectedV771Face
#print axioms selectedV771Global
#print axioms selectedV771Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV771
