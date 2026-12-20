import KUOS.Architecture.QiC60OverlappingPeaksV7_49

/-! Native cancellation and incidence obstructions to genuine confluence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV750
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
set_option maxHeartbeats 64000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621
section Native
set_option backward.isDefEq.respectTransparency true
universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space



local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)





/-- A positive collision in the original replacement relation. -/
def selectedV750Kernel {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) : Prop :=
  ∃ (gamma : Four f g) (u v : Five beta gamma),
    0 < selectedV676Weight u ∧ selectedV676Weight u = selectedV676Weight v ∧
    Kuu.Replaceable (selectedV675Relations f g) (selectedV674Arrow (.trans w u)) (selectedV674Arrow (.trans w v)) ∧
    ¬ Kuu.Replaceable (selectedV675Relations f g) (selectedV674Arrow u) (selectedV674Arrow v)

theorem selectedV750Equal {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) {gamma : Four f g}
    (u v : Five beta gamma) (eq : selectedV675Step w ≫ selectedV675Step u = selectedV675Step w ≫ selectedV675Step v) :
    selectedV676Weight u = selectedV676Weight v := by
  have k := congrArg (fun t => selectedV677Weight f g t) eq
  have l := selectedV677WeightComp f g (selectedV675Step w) (selectedV675Step u)
  have r' := selectedV677WeightComp f g (selectedV675Step w) (selectedV675Step v)
  have e := Nat.add_left_cancel (l.symm.trans (k.trans r'))
  exact (selectedV677WeightStep u).symm.trans (e.trans (selectedV677WeightStep v))

theorem selectedV750Epi {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    Epi (selectedV675Step w) ↔ ¬ selectedV750Kernel w := by
  constructor
  · rintro he ⟨gamma,u,v,_,_,h,n⟩
    have e := (selectedV675Exact (.trans w u) (.trans w v)).mpr h
    rw [selectedV675Comp,selectedV675Comp] at e
    exact n ((selectedV675Exact u v).mp ((cancel_epi (selectedV675Step w)).mp e))
  · intro h
    constructor
    intro T a b eq
    obtain ⟨u,hu⟩ := selectedV748Realize f g a
    obtain ⟨v,hv⟩ := selectedV748Realize f g b
    subst a
    subst b
    have hw := selectedV750Equal w u v eq
    by_cases hz : selectedV676Weight u = 0
    · obtain ⟨_,h₁⟩ := selectedV678ZeroWeightStep u hz
      obtain ⟨_,h₂⟩ := selectedV678ZeroWeightStep v (hw.symm.trans hz)
      exact h₁.trans h₂.symm
    · by_contra ne
      apply h
      refine ⟨T.as.val,u,v,Nat.pos_of_ne_zero hz,hw,?_,fun k => ne ((selectedV675Exact u v).mpr k)⟩
      apply (selectedV675Exact (.trans w u) (.trans w v)).mp
      exact (selectedV675Comp w u).trans (eq.trans (selectedV675Comp w v).symm)

theorem selectedV750Classify {r s : Rte} (f g : Tri r s) {X Y : S f g} (a : X ⟶ Y) :
    Epi a ↔ ∀ w : Five X.as.val Y.as.val, selectedV675Step w = a → ¬ selectedV750Kernel w := by
  constructor
  · intro ha w hw
    apply (selectedV750Epi w).mp
    rw [hw]
    exact ha
  · intro h
    obtain ⟨w,hw⟩ := selectedV748Realize f g a
    have he := (selectedV750Epi w).mpr (h w hw)
    rw [hw] at he
    exact he

theorem selectedV750Division {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) {gamma : Four f g}
    (v : Five alpha gamma) :
    (∃ u, selectedV675Step w ≫ u = selectedV675Step v) ↔ ∃ t : Five beta gamma,
      Kuu.Replaceable (selectedV675Relations f g) (selectedV674Arrow (.trans w t)) (selectedV674Arrow v) := by
  constructor
  · rintro ⟨u,hu⟩
    obtain ⟨t,ht⟩ := selectedV748Realize f g u
    refine ⟨t,(selectedV675Exact (.trans w t) v).mp ?_⟩
    exact (selectedV675Comp w t).trans ((congrArg (fun l => selectedV675Step w ≫ l) ht).trans hu)
  · rintro ⟨t,ht⟩
    exact ⟨selectedV675Step t,(selectedV675Comp w t).symm.trans ((selectedV675Exact _ _).mpr ht)⟩
end Native


variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
local notation "R₂" => selectedV722Comparison A B

section Flags
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {X Y Z W : SelectedV685Local L M q}

theorem selectedV750Stable (f : X ⟶ Y) (e : Edge) :
    selectedV749Stable f e ↔
    (∀ w, selectedV675Step w = f.app e → ¬ selectedV750Kernel w) ∧
    ∀ k : SelectedV658Generator, k.2.1 = e →
      ∀ w, selectedV675Step w = (selectedV685Incoming L G k q).map (f.app k.2.1) →
        ¬ selectedV750Kernel w := by
  unfold selectedV749Stable
  exact and_congr (selectedV750Classify _ _ _) (forall_congr' fun _ =>
    forall_congr' fun _ => selectedV750Classify _ _ _)

theorem selectedV750Edge (f : X ⟶ Y) (g : X ⟶ Z) (i : Y ⟶ W) (j : Z ⟶ W)
    (sq : f ≫ i = g ≫ j) (e : Edge)
    (h : ¬ ∃ u, f.app e ≫ u = g.app e) : 0 < selectedV685ComponentWeight j e := by
  apply Nat.pos_of_ne_zero
  intro hz
  letI : IsIso (j.app e) := (selectedV679IsIso_iff_weight_zero _ _ (j.app e)).mpr hz
  have eq : f.app e ≫ i.app e = g.app e ≫ j.app e :=
    congrArg (fun k : X ⟶ W => k.app e) sq
  exact h ⟨i.app e ≫ inv (j.app e),by rw [← Category.assoc,eq,Category.assoc,
    IsIso.hom_inv_id,Category.comp_id]⟩
end Flags

section Sites
variable (s : Site)
local notation "Hₛ" => selectedV700Site s
local notation "Pₛ" => SelectedV688Space (selectedV700Site s) A B

/-- The occurrence index counts from the last factor. An absent index never blocks. -/
def selectedV750At {A : SelectedV688Vertex a b} :
    {B : SelectedV688Vertex a b} → (p : Quiver.Path A B) →
    {x y z : selectedV688Fibre Hₛ p} → (x ⟶ y) → (x ⟶ z) → Nat → SelectedV623Over s → Edge → Prop
  | _, .nil, _, _, _, _, _, _, _, _ => False
  | _, .cons _ _, _, _, _, f, g, 0, q, e => ¬ ∃ u, (f.2 q).app e ≫ u = (g.2 q).app e
  | _, .cons p _, _, _, _, f, g, n+1, q, e => selectedV750At p f.1 g.1 n q e

theorem selectedV750Path (p : Quiver.Path A B) (X Y Z W : selectedV688Fibre Hₛ p)
    (f : X ⟶ Y) (g : X ⟶ Z) (i : Y ⟶ W) (j : Z ⟶ W) (sq : f ≫ i = g ≫ j)
    (n : Nat) (q : SelectedV623Over s) (e : Edge) (h : selectedV750At s p f g n q e) :
    0 < selectedV741Part s p j q e n := by
  induction p generalizing n with
  | nil => exact False.elim h
  | cons p d ih =>
    cases n with
    | zero =>
      exact selectedV750Edge (f.2 q) (g.2 q) (i.2 q) (j.2 q)
        (congrFun (congrArg _root_.Prod.snd sq) q) e h
    | succ n => exact ih X.1 Y.1 Z.1 W.1 f.1 g.1 i.1 j.1 (congrArg _root_.Prod.fst sq) n h

def selectedV750Missing {X Y Z : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (n : Nat) (q : SelectedV623Over s) (e : Edge) : Prop := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨u,y⟩
  rcases Z with ⟨v,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨u,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre Hₛ t : Type)) ⟨p,x⟩ ⟨v,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g => exact selectedV750At s p f g n q e

theorem selectedV750Square {X Y Z W : Pₛ} (f : X ⟶ Y) (g : X ⟶ Z)
    (i : Y ⟶ W) (j : Z ⟶ W) (sq : f ≫ i = g ≫ j)
    (n : Nat) (q : SelectedV623Over s) (e : Edge) (h : selectedV750Missing s f g n q e) :
    0 < selectedV741Weight s j q e n := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨u,y⟩
  rcases Z with ⟨v,z⟩
  rcases W with ⟨w,t⟩
  change Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨p,x⟩ ⟨u,y⟩ at f
  change Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨p,x⟩ ⟨v,z⟩ at g
  change Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨u,y⟩ ⟨w,t⟩ at i
  change Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre Hₛ l : Type)) ⟨v,z⟩ ⟨w,t⟩ at j
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      cases i with
      | mk i =>
        cases j with
        | mk j =>
          let J := CategoryTheory.Sigma.incl (C := fun l : Quiver.Path A B =>
            (selectedV688Fibre Hₛ l : Type)) p
          have eq : f ≫ i = g ≫ j := by
            apply (Functor.FullyFaithful.ofFullyFaithful J).map_injective
            rw [J.map_comp,J.map_comp]
            exact sq
          exact selectedV750Path s p x _ _ _ f g i j eq n q e h

theorem selectedV750Noniso {X Y : Pₛ} (f : X ⟶ Y) (q : SelectedV623Over s)
    (e : Edge) (n : Nat) (h : 0 < selectedV741Weight s f q e n) : ¬ IsIso f := by
  intro hi
  obtain ⟨k,rfl⟩ := selectedV695Coverage e
  have u := (selectedV741Read s f q k).2 n
  have v := (selectedV741Read s (inv f) q k).2 n
  omega
end Sites

section Incidence
variable (D : SelectedV721Object A B)
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

def selectedV750Cone (Y : E₂) (P : Polygon) :=
  selectedV738Extract A B D Y.hom P (selectedV727Zero A B Y.left)

def selectedV750View {X Y : E₂} (f : X ⟶ Y) (P : Polygon) :=
  ((R₂).map f.left).val (Site.face P)

theorem selectedV750Prefix {Z W : E₂} (j : Z ⟶ W) (P : Polygon)
    (s : Site) (h : s ≤ Site.face P) :
    selectedV750View D j P ≫ (selectedV750Cone D W P).val s h =
      (selectedV750Cone D Z P).val s h := by
  have eq := selectedV738Comp A B D (selectedV727Zero A B Z.left)
    (selectedV727Zero A B W.left) ((R₂).map j.left) W.hom P s h
  rw [CostructuredArrow.w j] at eq
  exact eq.symm

theorem selectedV750Cost {X Y Z W : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (i : Y ⟶ W) (j : Z ⟶ W) (sq : f ≫ i = g ≫ j)
    (P : Polygon) (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e) :
    0 < selectedV741Weight (Site.face P) (selectedV750View D j P) q e n := by
  have eq : f.left ≫ i.left = g.left ≫ j.left := congrArg (fun u : X ⟶ W => u.left) sq
  have k : (R₂).map f.left ≫ (R₂).map i.left = (R₂).map g.left ≫ (R₂).map j.left := by
    rw [← Functor.map_comp,← Functor.map_comp,eq]
  exact selectedV750Square (Site.face P) _ _ (selectedV750View D i P) (selectedV750View D j P)
    (congrArg (fun u : (R₂).obj X.left ⟶ (R₂).obj W.left => u.val (Site.face P)) k) n q e h

theorem selectedV750Leg {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (P : Polygon) (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (lift : selectedV746Lift D f g) (s : Site) (hs : s ≤ Site.face P) :
    0 < selectedV741Weight (Site.face P) ((selectedV750Cone D Z P).val s hs) q e n := by
  obtain ⟨W,i,j,sq⟩ := (selectedV746Square D f g).mpr lift
  have pos := selectedV750Cost D f g i j sq P n q e h
  obtain ⟨k,rfl⟩ := selectedV695Coverage e
  have u := (selectedV741Read (Site.face P) (selectedV750View D j P) q k).2 n
  have v := (selectedV741Read (Site.face P) ((selectedV750Cone D W P).val s hs) q k).2 n
  have w := (selectedV741Read (Site.face P) ((selectedV750Cone D Z P).val s hs) q k).2 n
  have sum : selectedV741Weight (Site.face P) ((selectedV750Cone D Z P).val s hs) q k.1 n =
      selectedV741Weight (Site.face P) (selectedV750View D j P) q k.1 n +
      selectedV741Weight (Site.face P) ((selectedV750Cone D W P).val s hs) q k.1 n := by
    exact Nat.add_left_cancel (w.trans ((v.symm.trans
      (congrArg (fun x => x + selectedV741Weight (Site.face P)
        ((selectedV750Cone D W P).val s hs) q k.1 n) u.symm)).trans (Nat.add_assoc _ _ _)))
  rw [sum]
  exact Nat.add_pos_left pos _

theorem selectedV750AtomicLeg {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (P : Polygon) (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (lift : selectedV746Lift D f g) (s : Site) (hs : s ≤ Site.face P)
    (atom : selectedV745Atom ((selectedV750Cone D Z P).val s hs))
    (t : Site) (ht : t ≤ Site.face P) :
    ∃ u, (selectedV750Cone D Z P).val s hs ≫ u = (selectedV750Cone D Z P).val t ht := by
  obtain ⟨W,i,j,sq⟩ := (selectedV746Square D f g).mpr lift
  have pos := selectedV750Cost D f g i j sq P n q e h
  have ne := selectedV750Noniso _ _ q e n pos
  have eq := selectedV750Prefix D j P s hs
  letI : IsIso ((selectedV750Cone D W P).val s hs) :=
    (atom.2 _ _ _ eq).resolve_left ne
  refine ⟨inv ((selectedV750Cone D W P).val s hs) ≫ (selectedV750Cone D W P).val t ht,?_⟩
  rw [← eq,Category.assoc,IsIso.hom_inv_id_assoc,selectedV750Prefix]

theorem selectedV750Obstruction {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (P : Polygon) (n : Nat) (q : SelectedV623Over (Site.face P)) (e : Edge)
    (h : selectedV750Missing (Site.face P) (selectedV750View D f P) (selectedV750View D g P) n q e)
    (s : Site) (hs : s ≤ Site.face P) (t : Site) (ht : t ≤ Site.face P)
    (bad : selectedV741Weight (Site.face P) ((selectedV750Cone D Z P).val s hs) q e n = 0 ∨
      (selectedV745Atom ((selectedV750Cone D Z P).val s hs) ∧
        ¬ ∃ u, (selectedV750Cone D Z P).val s hs ≫ u = (selectedV750Cone D Z P).val t ht)) :
    ¬ selectedV746Lift D f g := by
  intro lift
  rcases bad with hz | ⟨ha,hb⟩
  · exact (Nat.ne_of_gt (selectedV750Leg D f g P n q e h lift s hs)) hz
  · exact hb (selectedV750AtomicLeg D f g P n q e h lift s hs ha t ht)

theorem selectedV750NoRight {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (hf : selectedV743Atom A B D f) (hg : selectedV743Atom A B D g)
    (block : ¬ selectedV746Lift D f g) :
    ¬ selectedV743Local A B D ∧ ¬ IsFiltered E₂ ∧ ¬ (∃ G, Nonempty ((R₂) ⊣ G)) := by
  have nl : ¬ selectedV743Local A B D :=
    fun h => block ((selectedV746Square D f g).mp (h X Y Z f g hf hg))
  exact ⟨nl,fun h => nl ((selectedV743Filtered A B D).mp h).2.2,
    fun h => nl ((selectedV743Adjunction A B).mp h D).2.2⟩
end Incidence
#print axioms selectedV750Kernel
#print axioms selectedV750Equal
#print axioms selectedV750Epi
#print axioms selectedV750Classify
#print axioms selectedV750Division
#print axioms selectedV750Stable
#print axioms selectedV750Edge
#print axioms selectedV750At
#print axioms selectedV750Path
#print axioms selectedV750Missing
#print axioms selectedV750Square
#print axioms selectedV750Noniso
#print axioms selectedV750Cone
#print axioms selectedV750View
#print axioms selectedV750Prefix
#print axioms selectedV750Cost
#print axioms selectedV750Leg
#print axioms selectedV750AtomicLeg
#print axioms selectedV750Obstruction
#print axioms selectedV750NoRight
end
end KUOS.Architecture.QiC60SharedEdgeV750
