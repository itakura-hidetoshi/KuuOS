import KUOS.Architecture.QiC60DerivedTransferV7_112
import KUOS.Architecture.QiC60GenuineFiveObstructionsV7_64

/-! Five monodromy, one-type detection and relative reflection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV7111
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV7108
open KUOS.Architecture.QiC60SharedEdgeV7107
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV7106
open KUOS.Architecture.QiC60SharedEdgeV7105

open KUOS.Architecture.QiC60SharedEdgeV794
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV7104
open KUOS.Architecture.QiC60SharedEdgeV7103
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV7102
open KUOS.Architecture.QiC60SharedEdgeV7101
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV795
open KUOS.Architecture.QiC60SharedEdgeV796
open KUOS.Architecture.QiC60SharedEdgeV7100
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 5000000
noncomputable section





variable {a b : Fin 9}
open Simplicial SSet ComposableArrows

section Transport
variable {C : Type} [Category.{0} C] (G : Type) [Groupoid.{0} G]

def selectedV7113Eval (x : C) : (C ⥤ G) ⥤ G where
  obj H := H.obj x
  map α := α.app x
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7113Trace {x y : C} (u : x ⟶ y) :
    selectedV7113Eval G x ≅ selectedV7113Eval G y :=
  NatIso.ofComponents (fun H => asIso (H.map u)) (fun {_ _} α => (α.naturality u).symm)

def selectedV7113Word {x : C} (u : x ⟶ x) : Nat → (x ⟶ x)
  := Nat.rec (motive := fun _ => x ⟶ x) (𝟙 x) (fun _ f => f ≫ u)

theorem selectedV7113Read {x : C} (u : x ⟶ x) (H : C ⥤ G)
    (p : Function.Injective (fun n => H.map (selectedV7113Word u n))) :
    Function.Injective (fun n => (selectedV7113Trace G (selectedV7113Word u n)).hom) :=
  fun _ _ e => p (congrArg (fun t => t.app H) e)

theorem selectedV7113Factor {x : C} (u : x ⟶ x) {D : Type} [Category.{0} D]
    (L : C ⥤ D) (K : D ⥤ G) (H : C ⥤ G) (e : L ⋙ K ≅ H)
    (p : Function.Injective (fun n => H.map (selectedV7113Word u n))) :
    Function.Injective (fun n => L.map (selectedV7113Word u n)) := by
  intro m n h
  apply p
  change H.map (selectedV7113Word u m) = H.map (selectedV7113Word u n)
  apply (cancel_epi (e.hom.app x)).mp
  rw [← e.hom.naturality,← e.hom.naturality]
  exact congrArg (fun t => K.map t ≫ e.hom.app x) h

theorem selectedV7113Rigid (U V : SelectedV688Vertex a b)
    (x : SelectedV685Global U.steps V.steps) (f : x ⟶ x) :
    IsIso f ↔ f = 𝟙 x := by
  constructor
  · intro h
    exact selectedV7108Global U V x f (inv f) (IsIso.hom_inv_id f) (IsIso.inv_hom_id f)
  · rintro rfl
    infer_instance

end Transport

section Five
variable (F : SelectedV665Receiver a b) (q : SelectedV623Flag) (e : Edge)
local notation "C₃" => SelectedV685At F F q e
local notation "G₃" => CategoryTheory.SingleObj (Multiplicative ℤ)
local notation "T₃" => selectedV7113Trace G₃

def selectedV7113Degree : C₃ ⥤ G₃ where
  obj _ := CategoryTheory.SingleObj.star (Multiplicative ℤ)
  map u := Multiplicative.ofAdd (↑(selectedV677Weight (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term u) : ℤ)
  map_id x := by
    rw [selectedV677WeightId]
    rfl
  map_comp u v := by
    rw [selectedV677WeightComp,Int.natCast_add,add_comm]
    rfl

theorem selectedV7113Count {x : C₃} (u : x ⟶ x) (p : selectedV763Genuine (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term u)
    (n : Nat) : selectedV677Weight (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term (selectedV7113Word u n) = n := by
  induction n with
  | zero => exact selectedV677WeightId _ _ x
  | succ n ih =>
    change selectedV677Weight (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term (selectedV7113Word u n ≫ u) = _
    rw [selectedV677WeightComp,ih,(selectedV763One _ _ u).mp p]

theorem selectedV7113Detect {x : C₃} (u : x ⟶ x) (p : selectedV763Genuine (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term u) :
    Function.Injective (fun n => (selectedV7113Degree F q e).map (selectedV7113Word u n)) := by
  intro m n h
  change Multiplicative.ofAdd (↑(selectedV677Weight (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term (selectedV7113Word u m)) : ℤ) =
    Multiplicative.ofAdd (↑(selectedV677Weight (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term (selectedV7113Word u n)) : ℤ) at h
  rw [selectedV7113Count F q e u p,selectedV7113Count F q e u p] at h
  exact Int.ofNat_inj.mp (Multiplicative.ofAdd.injective h)

theorem selectedV7113Loop {x : C₃} (u : x ⟶ x) (p : selectedV763Genuine (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term u) :
    ¬ IsIso u ∧ Function.Injective (fun n => (T₃ (selectedV7113Word u n)).hom) ∧
    (T₃ u).hom ≠ 𝟙 (selectedV7113Eval G₃ x) := by
  have h := selectedV7113Read G₃ u _ (selectedV7113Detect F q e u p)
  refine ⟨fun t => ?_,h,fun k => ?_⟩
  · have a₀ := (selectedV679IsIso_iff_weight_zero _ _ u).mp t
    exact Nat.one_ne_zero (((selectedV763One _ _ u).mp p).symm.trans a₀)
  · have t := congrArg (fun z => z.app (selectedV7113Degree F q e)) k
    have j := selectedV7113Detect F q e u p
    apply Nat.one_ne_zero
    apply j
    change (selectedV7113Degree F q e).map (𝟙 x ≫ u) = (selectedV7113Degree F q e).map (𝟙 x)
    rw [Category.id_comp,CategoryTheory.Functor.map_id]
    exact t

theorem selectedV7113Conflict :
    ∃ (x : C₃) (u v : x ⟶ x), selectedV763Genuine (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term u ∧ selectedV763Genuine (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term v ∧
      u ≠ v ∧ (selectedV7113Degree F q e).map u = (selectedV7113Degree F q e).map v ∧
      (T₃ u).hom ≠ 𝟙 (selectedV7113Eval G₃ x) ∧ (T₃ v).hom ≠ 𝟙 (selectedV7113Eval G₃ x) ∧
      ¬ ∃ (t : C₃) (w : x ⟶ t), selectedV763Upper (F.obj (selectedV664Project.obj e) q).term (F.obj (selectedV664Project.obj e) q).term u v w := by
  obtain ⟨x,u,v,p,r,h⟩ := selectedV764Counter (F.obj (selectedV664Project.obj e) q).term
  refine ⟨x,u,v,p,r,?_,?_,(selectedV7113Loop F q e u p).2.2,
    (selectedV7113Loop F q e v r).2.2,h⟩
  · rintro rfl
    exact h ⟨x,u,⟨𝟙 x,Category.comp_id _⟩,⟨𝟙 x,Category.comp_id _⟩⟩
  · exact congrArg (fun n : Nat => Multiplicative.ofAdd (n : ℤ))
      (((selectedV763One _ _ u).mp p).trans ((selectedV763One _ _ v).mp r).symm)

end Five

section Groupoids
variable {A B : Type} [Groupoid.{0} A] [Groupoid.{0} B]
local notation "N₃" => CategoryTheory.nerve
local notation "M₃" => CategoryTheory.nerveMap

def selectedV7113Point (x : A) := SSet.π₀.mk (X := N₃ A) (nerveEquiv.symm x)

theorem selectedV7113Onto : Function.Surjective (selectedV7113Point (A := A)) := by
  intro t
  obtain ⟨z,rfl⟩ := SSet.π₀.mk_surjective t
  obtain ⟨x,rfl⟩ := (nerveEquiv (C := A)).symm.surjective z
  exact ⟨x,rfl⟩

theorem selectedV7113Path (x y : A) :
    selectedV7113Point x = selectedV7113Point y ↔ Nonempty (x ⟶ y) := by
  let d := SSet.π₀.lift (X := N₃ A) (fun z => Nonempty (x ⟶ nerveEquiv z))
    (fun _ _ t => propext (Iff.intro
      (fun ⟨f⟩ => ⟨f ≫ CategoryTheory.nerve.homEquiv t⟩)
      (fun ⟨f⟩ => ⟨f ≫ inv (CategoryTheory.nerve.homEquiv t)⟩)))
  constructor
  · intro h
    have a : d (selectedV7113Point x) := ⟨𝟙 x⟩
    rw [h] at a
    exact a
  · rintro ⟨f⟩
    exact SSet.π₀.sound (CategoryTheory.nerve.edgeMk f)

variable (F : A ⥤ B)
local notation "p₃" => selectedV7113Point
local notation "m₃" => SSet.mapπ₀ (M₃ F)

theorem selectedV7113Natural (x : A) : m₃ (p₃ x) = p₃ (F.obj x) :=
  congrArg (SSet.π₀.mk (X := N₃ B)) (show (M₃ F).app (Opposite.op ⦋0⦌) (nerveEquiv.symm x) =
    nerveEquiv.symm (F.obj x) from ComposableArrows.ext₀ rfl)

theorem selectedV7113Components :
    Function.Surjective m₃ ↔ ∀ y : B, ∃ x : A, Nonempty (F.obj x ⟶ y) := by
  constructor
  · intro h y
    obtain ⟨t,r⟩ := h (p₃ y)
    obtain ⟨x,rfl⟩ := selectedV7113Onto t
    rw [selectedV7113Natural] at r
    exact ⟨x,(selectedV7113Path _ _).mp r⟩
  · intro h t
    obtain ⟨y,rfl⟩ := selectedV7113Onto t
    obtain ⟨x,u⟩ := h y
    exact ⟨p₃ x,(selectedV7113Natural F x).trans ((selectedV7113Path _ _).mpr u)⟩

theorem selectedV7113Criterion :
    (Function.Bijective m₃ ∧ ∀ x : A, Function.Bijective (fun u : x ⟶ x => F.map u)) ↔
    ((∀ y : B, ∃ x : A, Nonempty (F.obj x ⟶ y)) ∧
     ∀ x y : A, Function.Bijective (fun u : x ⟶ y => F.map u)) := by
  constructor
  · rintro ⟨⟨hin,hs⟩,loops⟩
    refine ⟨(selectedV7113Components F).mp hs,fun x y => ⟨?_,?_⟩⟩
    · intro u v h
      apply (cancel_mono (inv u)).mp
      apply (loops x).1
      change F.map u = F.map v at h
      dsimp only
      rw [CategoryTheory.Functor.map_comp,CategoryTheory.Functor.map_comp,h]
    · intro u
      have p : m₃ (p₃ x) = m₃ (p₃ y) := by
        rw [selectedV7113Natural,selectedV7113Natural]
        exact (selectedV7113Path (F.obj x) (F.obj y)).mpr ⟨u⟩
      obtain ⟨f⟩ := (selectedV7113Path x y).mp (hin p)
      obtain ⟨v,hv⟩ := (loops x).2 (u ≫ inv (F.map f))
      change F.map v = _ at hv
      refine ⟨v ≫ f,?_⟩
      dsimp only
      rw [CategoryTheory.Functor.map_comp,hv,Category.assoc,IsIso.inv_hom_id,Category.comp_id]
  · rintro ⟨hs,h⟩
    refine ⟨⟨?_,(selectedV7113Components F).mpr hs⟩,fun x => h x x⟩
    intro s t
    obtain ⟨x,rfl⟩ := selectedV7113Onto s
    obtain ⟨y,rfl⟩ := selectedV7113Onto t
    intro p
    rw [selectedV7113Natural,selectedV7113Natural] at p
    obtain ⟨u⟩ := (selectedV7113Path (F.obj x) (F.obj y)).mp p
    obtain ⟨v,_⟩ := (h x y).2 u
    exact (selectedV7113Path _ _).mpr ⟨v⟩

attribute [local instance] selectedV7112FibreGroup
def selectedV7113Cones (b : B) (K : SSet.{0}) :
    (K ⟶ selectedV7112Derived F b) ≃ SelectedV7112Cone F b (hoFunctor.obj K) :=
  (selectedV7112Weak K (SelectedV7112Fibre F b)).trans
    (selectedV7112Represent F b (hoFunctor.obj K))

theorem selectedV7113BaseChange (b : B) {K L : SSet.{0}} (i : K ⟶ L)
    (u : L ⟶ selectedV7112Derived F b) :
    (selectedV7113Cones F b K (i ≫ u)).object =
    (hoFunctor.map i).toFunctor ⋙ (selectedV7113Cones F b L u).object := by
  exact congrArg (fun t => t ⋙ selectedV7112Forget F b) (selectedV7112WeakNatural i
    (show L ⟶ N₃ (SelectedV7112Fibre F b) from u))

end Groupoids

section Fixed
variable {C : Type} [Category.{0} C] (x y : C)
local notation "E₃" => CategoryTheory.Functor.core (selectedV7112Ends C)
local notation "b₃" => (Core.mk (x,y))

def selectedV7113Fixed (K : SSet.{0}) :
    (K ⟶ selectedV7111IsoFibre x y) ≃ SelectedV7112Cone E₃ b₃ (hoFunctor.obj K) :=
  ((Iso.refl K).homCongr (selectedV7112IsoComma x y).symm).trans
    (selectedV7113Cones E₃ b₃ K)

end Fixed

section Reflection
open Opposite
local notation "R₃" => selectedV7109Rezk
local notation "N₃" => CategoryTheory.nerve
local notation "T₃" => selectedV7110RezkMap
local notation "o₃" => op ⦋0⦌
variable {C D : Type} [Category.{0} C] [Category.{0} D]

def selectedV7113Bare (C : Type) [Category.{0} C] : SimplexCategoryᵒᵖ ⥤ SSet.{0} where
  obj a := selectedV7107Space (ComposableArrows C a.unop.len)
  map f := selectedV7110Discrete ((N₃ C).map f)
  map_id _ := rfl
  map_comp _ _ := rfl

local notation "B₃" => selectedV7113Bare
def selectedV7113Forget (a : SimplexCategoryᵒᵖ) : o₃ ⟶ a :=
  (SimplexCategory.const a.unop ⦋0⦌ 0).op

def selectedV7113Unit (C : Type) [Category.{0} C] : B₃ C ⟶ R₃ C where
  app a := {
    app n := TypeCat.ofHom (fun x => ((R₃ C).obj a).map (selectedV7113Forget n)
      (mk₀ (Core.mk (show ComposableArrows C a.unop.len from x))))
    naturality i j t := by
      apply ConcreteCategory.hom_ext
      intro x
      exact (ConcreteCategory.congr_hom
        (((R₃ C).obj a).map_comp (selectedV7113Forget i) t) (mk₀ (Core.mk (show ComposableArrows C a.unop.len from x)))) }
  naturality a b t := by
    apply SSet.hom_ext
    intro n
    apply ConcreteCategory.hom_ext
    intro x
    have h := ((R₃ C).map t).naturality (selectedV7113Forget n)
    have l : ((R₃ C).map t).app o₃ (mk₀ (Core.mk (show ComposableArrows C a.unop.len from x))) =
        mk₀ (Core.mk ((N₃ C).map t x)) := ComposableArrows.ext₀ rfl
    exact (congrArg (fun z => ((R₃ C).obj b).map (selectedV7113Forget n) z) l.symm).trans
      (ConcreteCategory.congr_hom h (mk₀ (Core.mk (show ComposableArrows C a.unop.len from x)))).symm

local notation "U₃" => selectedV7113Unit

def selectedV7113Row (f : B₃ C ⟶ R₃ D) : N₃ C ⟶ N₃ D where
  app a := TypeCat.ofHom (fun x => (nerveEquiv (C := Core (ComposableArrows D a.unop.len))
    ((f.app a).app o₃ x)).of)
  naturality a b t := by
    apply ConcreteCategory.hom_ext
    intro x
    exact congrArg (fun z => (nerveEquiv (C := Core (ComposableArrows D b.unop.len)) z).of)
      (ConcreteCategory.congr_hom (NatTrans.congr_app (f.naturality t) o₃) x)

theorem selectedV7113Ext (f g : B₃ C ⟶ R₃ D)
    (p : selectedV7113Row f = selectedV7113Row g) : f = g := by
  apply NatTrans.ext
  funext a
  apply SSet.hom_ext
  intro n
  apply ConcreteCategory.hom_ext
  intro x
  have h : (f.app a).app o₃ x = (g.app a).app o₃ x := by
    apply (nerveEquiv (C := Core (ComposableArrows D a.unop.len))).injective
    have k := ConcreteCategory.congr_hom (NatTrans.congr_app p a) (show ComposableArrows C a.unop.len from x)
    exact congrArg (fun v : ComposableArrows D a.unop.len => Core.mk v) k
  exact (ConcreteCategory.congr_hom ((f.app a).naturality (selectedV7113Forget n)) x).trans
    ((congrArg (fun z => ((R₃ D).obj a).map (selectedV7113Forget n) z) h).trans
    (ConcreteCategory.congr_hom ((g.app a).naturality (selectedV7113Forget n)) x).symm)

theorem selectedV7113Restrict (g : R₃ C ⟶ R₃ D) :
    selectedV7113Row (U₃ C ≫ g) = selectedV7112Row g := by
  obtain ⟨k,rfl,_⟩ := selectedV7112Full g
  rw [selectedV7112RowMap]
  rfl

theorem selectedV7113Local :
    Function.Bijective (fun g : R₃ C ⟶ R₃ D => U₃ C ≫ g) := by
  constructor
  · intro f g h
    apply selectedV7112Extension.symm.injective
    exact (selectedV7113Restrict f).symm.trans
      ((congrArg selectedV7113Row h).trans (selectedV7113Restrict g))
  · intro f
    refine ⟨selectedV7112Extension (selectedV7113Row f),selectedV7113Ext _ _ ?_⟩
    rw [selectedV7113Restrict]
    exact selectedV7112Extension.symm_apply_apply _

theorem selectedV7113Simultaneous {I : Type} (A B : I → Cat.{0,0})
    (P : I → I → Type) (a : ∀ i j, P i j → (A i ⥤ A j))
    (b : ∀ i j, P i j → (B i ⥤ B j))
    (f : ∀ i, B₃ (A i) ⟶ R₃ (B i))
    (h : ∀ i j t, CategoryTheory.nerveMap (a i j t) ≫ selectedV7113Row (f j) =
      selectedV7113Row (f i) ≫ CategoryTheory.nerveMap (b i j t)) :
    ∃! F : ∀ i, R₃ (A i) ⟶ R₃ (B i),
      (∀ i, U₃ (A i) ≫ F i = f i) ∧
      ∀ i j t, T₃ (a i j t) ≫ F j = F i ≫ T₃ (b i j t) := by
  obtain ⟨F,⟨p,r⟩,_⟩ := selectedV7112ExtendAll A B P a b (fun i => selectedV7113Row (f i)) h
  have e : ∀ i, U₃ (A i) ≫ F i = f i :=
    fun i => selectedV7113Ext _ _ ((selectedV7113Restrict _).trans (p i))
  exact ⟨F,⟨e,r⟩,fun G k => funext fun i => selectedV7113Local.1 ((k.1 i).trans (e i).symm)⟩

end Reflection

section Higher
variable {A : Type} [Category.{0} A] {n : Nat}

theorem selectedV7113Boundary (X Y : ComposableArrows A (n+2))
    (p : ∀ i, X.obj i = Y.obj i)
    (q : ∀ (i : Nat) (_h : i < n+2), mk₁ (X.map' i (i+1)) = mk₁ (Y.map' i (i+1))) :
    X = Y := by
  refine ComposableArrows.ext p ?_
  intro i hi
  exact selectedV7112Cast (q i hi)
    (fun z => CategoryTheory.Functor.congr_obj (q i hi) z) (homOfLE (show (0 : Fin 2) ≤ 1 by decide))

theorem selectedV7113Sphere (x : A) (X : ComposableArrows A (n+2))
    (p : ∀ i, X.obj i = x)
    (q : ∀ (i : Nat) (_h : i < n+2), mk₁ (X.map' i (i+1)) = mk₁ (𝟙 x)) :
    X = (CategoryTheory.Functor.const (Fin (n+2+1))).obj x :=
  selectedV7113Boundary X _ p q

end Higher

#print axioms selectedV7113Eval
#print axioms selectedV7113Trace
#print axioms selectedV7113Word
#print axioms selectedV7113Read
#print axioms selectedV7113Factor
#print axioms selectedV7113Rigid
#print axioms selectedV7113Degree
#print axioms selectedV7113Count
#print axioms selectedV7113Detect
#print axioms selectedV7113Loop
#print axioms selectedV7113Conflict
#print axioms selectedV7113Point
#print axioms selectedV7113Onto
#print axioms selectedV7113Path
#print axioms selectedV7113Natural
#print axioms selectedV7113Components
#print axioms selectedV7113Criterion
#print axioms selectedV7113Cones
#print axioms selectedV7113BaseChange
#print axioms selectedV7113Fixed
#print axioms selectedV7113Bare
#print axioms selectedV7113Forget
#print axioms selectedV7113Unit
#print axioms selectedV7113Row
#print axioms selectedV7113Ext
#print axioms selectedV7113Restrict
#print axioms selectedV7113Local
#print axioms selectedV7113Simultaneous
#print axioms selectedV7113Boundary
#print axioms selectedV7113Sphere
end
end KUOS.Architecture.QiC60SharedEdgeV7113
