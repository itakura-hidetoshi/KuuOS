import KUOS.Architecture.QiC60FrameDescentV7_111
import Mathlib.AlgebraicTopology.SimplicialSet.NerveAdjunction
import Mathlib.CategoryTheory.SingleObj

/-! Groupoid path replacement, classifying diagrams and nontrivial loop coefficients.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7112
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




local notation "D₉" => selectedV7103Omega
local notation "Z₉" => SelectedV7103Cell
variable {a b : Fin 9}


local notation "W₁" => SelectedV7109Total
local notation "B₁" => selectedV7109Ops
local notation "J₁" => SelectedV7103Pair × List SelectedV7102Root



section Factor
variable {A B : Type} [Groupoid.{0} A] [Groupoid.{0} B] (F : A ⥤ B)

structure SelectedV7112Path where
  base : B
  point : A
  link : base ⟶ F.obj point

local notation "P₂" => SelectedV7112Path F

@[reducible]
def selectedV7112Group : Groupoid.{0} (P₂) where
  Hom u v := u.point ⟶ v.point
  id u := 𝟙 u.point
  comp f g := f ≫ g
  inv f := Groupoid.inv f
  id_comp f := Category.id_comp f
  comp_id f := Category.comp_id f
  assoc f g k := Category.assoc f g k
  inv_comp f := Groupoid.inv_comp f
  comp_inv f := Groupoid.comp_inv f

attribute [local instance] selectedV7112Group

def selectedV7112In : A ⥤ P₂ where
  obj x := ⟨F.obj x,x,𝟙 _⟩
  map f := f
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7112Out : P₂ ⥤ A where
  obj u := u.point
  map f := f
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7112Project : P₂ ⥤ B where
  obj u := u.base
  map {u v} f := u.link ≫ F.map (show u.point ⟶ v.point from f) ≫ inv v.link
  map_id u := by
    change u.link ≫ F.map (𝟙 u.point) ≫ inv u.link = _
    simp
  map_comp {u v w} f g := by
    let r : u.point ⟶ v.point := f
    let s : v.point ⟶ w.point := g
    change u.link ≫ F.map (r ≫ s) ≫ inv w.link =
      (u.link ≫ F.map r ≫ inv v.link) ≫ v.link ≫ F.map s ≫ inv w.link
    simp [Category.assoc]

def selectedV7112Retract : selectedV7112Out F ⋙ selectedV7112In F ≅ 𝟭 (P₂) :=
  NatIso.ofComponents (fun x =>
    { hom := 𝟙 x.point
      inv := 𝟙 x.point
      hom_inv_id := Category.id_comp (𝟙 x.point)
      inv_hom_id := Category.id_comp (𝟙 x.point) })
    (by
      intro x y f
      change (show x.point ⟶ y.point from f) ≫ 𝟙 y.point = 𝟙 x.point ≫ (show x.point ⟶ y.point from f)
      simp)

def selectedV7112Equivalence : A ≌ P₂ where
  functor := selectedV7112In F
  inverse := selectedV7112Out F
  unitIso := Iso.refl _
  counitIso := selectedV7112Retract F
  functor_unitIso_comp x := Category.id_comp (𝟙 x)

theorem selectedV7112Factor : selectedV7112In F ⋙ selectedV7112Project F = F := by
  refine CategoryTheory.Functor.ext (fun _ => rfl) ?_
  intro x y f
  change 𝟙 (F.obj x) ≫ F.map f ≫ inv (𝟙 (F.obj y)) = eqToHom rfl ≫ F.map f ≫ eqToHom rfl
  simp

theorem selectedV7112IsoLift (u : P₂) (b : B) (f : b ⟶ u.base) :
    ∃ v : P₂, ∃ p : v.base = b, ∃ g : v ⟶ u, (selectedV7112Project F).map g = eqToHom p ≫ f := by
  let v : P₂ := ⟨b,u.point,f ≫ u.link⟩
  refine ⟨v,rfl,𝟙 u.point,?_⟩
  change (f ≫ u.link) ≫ F.map (𝟙 u.point) ≫ inv u.link = 𝟙 b ≫ f
  simp

structure SelectedV7112Fibre (b : B) where
  point : A
  link : b ⟶ F.obj point

variable (b : B)
local notation "H₂" => SelectedV7112Fibre F b

def SelectedV7112Hom (u v : H₂) := {f : u.point ⟶ v.point // u.link ≫ F.map f = v.link}

@[reducible]
def selectedV7112FibreGroup : Groupoid.{0} (H₂) where
  Hom := SelectedV7112Hom F b
  id u := ⟨𝟙 _,by simp⟩
  comp {u v w} f g := ⟨f.val ≫ g.val,by rw [F.map_comp,← Category.assoc,f.property,g.property]⟩
  inv {u v} f := ⟨inv f.val,by
    refine (congrArg (fun z => z ≫ F.map (inv f.val)) f.property.symm).trans ?_
    rw [Category.assoc,← F.map_comp,IsIso.hom_inv_id,F.map_id,Category.comp_id]⟩
  id_comp f := Subtype.ext (Category.id_comp f.val)
  comp_id f := Subtype.ext (Category.comp_id f.val)
  assoc f g k := Subtype.ext (Category.assoc f.val g.val k.val)
  inv_comp f := Subtype.ext (IsIso.inv_hom_id f.val)
  comp_inv f := Subtype.ext (IsIso.hom_inv_id f.val)

attribute [local instance] selectedV7112FibreGroup

def selectedV7112Include : H₂ ⥤ P₂ where
  obj x := ⟨b,x.point,x.link⟩
  map f := f.val
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV7112Vertical (u v : H₂) (f : u.point ⟶ v.point) :
    (selectedV7112Project F).map (show (selectedV7112Include F b).obj u ⟶
      (selectedV7112Include F b).obj v from f) = 𝟙 b ↔ u.link ≫ F.map f = v.link := by
  change u.link ≫ F.map f ≫ inv v.link = 𝟙 b ↔ _
  rw [← cancel_mono v.link]
  simp [Category.assoc]

def selectedV7112Strict (u : P₂) (p : u.base = b) : H₂ :=
  ⟨u.point,eqToHom p.symm ≫ u.link⟩

theorem selectedV7112StrictObj (u : P₂) (p : u.base = b) :
    (selectedV7112Include F b).obj (selectedV7112Strict F b u p) = u := by
  obtain ⟨a,x,l⟩ := u
  change a = b at p
  subst a
  change SelectedV7112Path.mk (F := F) b x (𝟙 b ≫ l) = _
  rw [Category.id_comp]

theorem selectedV7112StrictInj :
    Function.Injective (selectedV7112Include F b).obj := by
  rintro ⟨x,l⟩ ⟨y,k⟩ e
  obtain ⟨_,p,q⟩ := SelectedV7112Path.mk.inj e
  change x = y at p
  subst y
  change HEq l k at q
  rw [eq_of_heq q]

def selectedV7112Derived := CategoryTheory.nerve (H₂)

variable (J : Type) [Category.{0} J]

structure SelectedV7112Cone where
  object : J ⥤ A
  link : (CategoryTheory.Functor.const J).obj b ⟶ object ⋙ F

def selectedV7112Forget : H₂ ⥤ A where
  obj u := u.point
  map f := f.val
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7112Cone (T : J ⥤ H₂) : SelectedV7112Cone F b J where
  object := T ⋙ selectedV7112Forget F b
  link := { app := fun i => (T.obj i).link
            naturality := by
              intro i j f
              exact (Category.id_comp _).trans (T.map f).property.symm }

def selectedV7112Lift (z : SelectedV7112Cone F b J) : J ⥤ H₂ where
  obj i := ⟨z.object.obj i,z.link.app i⟩
  map f := ⟨z.object.map f,(z.link.naturality f).symm.trans (Category.id_comp _)⟩
  map_id i := Subtype.ext (z.object.map_id i)
  map_comp f g := Subtype.ext (z.object.map_comp f g)

def selectedV7112Represent : (J ⥤ H₂) ≃ SelectedV7112Cone F b J where
  toFun := selectedV7112Cone F b J
  invFun := selectedV7112Lift F b J
  left_inv _ := rfl
  right_inv _ := rfl

theorem selectedV7112Universal (z : SelectedV7112Cone F b J) :
    ∃! T : J ⥤ H₂, selectedV7112Cone F b J T = z :=
  ⟨selectedV7112Lift F b J z,rfl,fun _ t => (selectedV7112Represent F b J).injective t⟩
end Factor

section Endpoints
open ComposableArrows
attribute [local instance] selectedV7112FibreGroup selectedV7109Group
variable (C : Type) [Category.{0} C]

def selectedV7112Ends : ComposableArrows C 1 ⥤ C × C where
  obj u := (u.left,u.right)
  map f := (app' f 0,app' f 1)
  map_id _ := rfl
  map_comp _ _ := rfl

variable {C} (x y : C)
local notation "E₂" => CategoryTheory.Functor.core (selectedV7112Ends C)
local notation "b₂" => (Core.mk (x,y))
local notation "H₂" => SelectedV7112Fibre E₂ b₂
local notation "M₂" => SelectedV7109Fibre x y

def selectedV7112Decode (u : H₂) : M₂ :=
  ⟨u.point.of,(CategoryTheory.Prod.fst C C).mapIso u.link.iso,
    (CategoryTheory.Prod.snd C C).mapIso u.link.iso⟩

def selectedV7112Encode (u : M₂) : H₂ :=
  ⟨⟨u.arrow⟩,⟨u.source.prod u.target⟩⟩

theorem selectedV7112Square (u v : H₂) (f : u.point ⟶ v.point) :
    u.link ≫ (E₂).map f = v.link ↔
    SelectedV7109Over (selectedV7112Decode x y u) (selectedV7112Decode x y v) f.iso := by
  let a := selectedV7112Decode x y u
  let b := selectedV7112Decode x y v
  constructor
  · intro h
    have p := congrArg (fun z : b₂ ⟶ (E₂).obj v.point => z.iso.hom.1) h
    have q := congrArg (fun z : b₂ ⟶ (E₂).obj v.point => z.iso.hom.2) h
    change a.source.hom ≫ app' f.iso.hom 0 = b.source.hom at p
    change a.target.hom ≫ app' f.iso.hom 1 = b.target.hom at q
    exact ⟨(a.source.inv_hom_id_assoc _).symm.trans (congrArg (fun t => a.source.inv ≫ t) p),
      (a.target.inv_hom_id_assoc _).symm.trans (congrArg (fun t => a.target.inv ≫ t) q)⟩
  · rintro ⟨p,q⟩
    apply Core.hom_ext
    refine _root_.Prod.ext ?_ ?_
    · change a.source.hom ≫ app' f.iso.hom 0 = b.source.hom
      exact (congrArg (fun t => a.source.hom ≫ t) p).trans (a.source.hom_inv_id_assoc _)
    · change a.target.hom ≫ app' f.iso.hom 1 = b.target.hom
      exact (congrArg (fun t => a.target.hom ≫ t) q).trans (a.target.hom_inv_id_assoc _)

def selectedV7112Read : H₂ ⥤ M₂ where
  obj := selectedV7112Decode x y
  map {u v} f := ⟨f.val.iso,(selectedV7112Square x y u v f.val).mp f.property⟩
  map_id _ := selectedV7110Thin _ _
  map_comp _ _ := selectedV7110Thin _ _

theorem selectedV7112Unique {u v : H₂} (f g : u ⟶ v) : f = g := by
  have e := selectedV7110Thin ((selectedV7112Read x y).map f) ((selectedV7112Read x y).map g)
  apply Subtype.ext
  apply Core.hom_ext
  exact congrArg (fun r : selectedV7112Decode x y u ⟶ selectedV7112Decode x y v => r.val.hom) e

def selectedV7112Write : M₂ ⥤ H₂ where
  obj := selectedV7112Encode x y
  map {u v} f := ⟨⟨f.val⟩,(selectedV7112Square x y (selectedV7112Encode x y u)
    (selectedV7112Encode x y v) ⟨f.val⟩).mpr f.property⟩
  map_id _ := selectedV7112Unique x y _ _
  map_comp _ _ := selectedV7112Unique x y _ _

def selectedV7112Comparison :
    selectedV7112Derived E₂ b₂ ≅ selectedV7109Mapping x y where
  hom := CategoryTheory.nerveMap (selectedV7112Read x y)
  inv := CategoryTheory.nerveMap (selectedV7112Write x y)
  hom_inv_id := rfl
  inv_hom_id := rfl

def selectedV7112IsoComma :
    selectedV7112Derived E₂ b₂ ≅ selectedV7111IsoFibre x y :=
  selectedV7112Comparison x y ≪≫ selectedV7111Comparison x y

end Endpoints

section Loops
open Simplicial SSet ComposableArrows
attribute [local instance] selectedV7109Group
variable {C : Type} [Category.{0} C] {x y : C}
local notation "M₂" => SelectedV7109Fibre
local notation "R₂" => CategoryTheory.SingleObj (Equiv.Perm Bool)
local notation "s₂" => CategoryTheory.SingleObj.star (Equiv.Perm Bool)

def selectedV7112LoopSpace (x y : C) := CategoryTheory.nerve (M₂ x y × R₂)

def selectedV7112Label (x y : C) : SSet.π₀ (selectedV7112LoopSpace x y) → (x ⟶ y) :=
  SSet.π₀.lift (X := CategoryTheory.nerve (M₂ x y × R₂))
    (fun z => selectedV7109Value (nerveEquiv z).1)
    (fun _ _ e => selectedV7109Equal (CategoryTheory.nerve.homEquiv e).1)

def selectedV7112Components (x y : C) : (x ⟶ y) ≃ SSet.π₀ (selectedV7112LoopSpace x y) where
  toFun f := SSet.π₀.mk (X := CategoryTheory.nerve (M₂ x y × R₂))
    (mk₀ (selectedV7109Section f,s₂))
  invFun := selectedV7112Label x y
  left_inv f := selectedV7109ValueSection f
  right_inv z := by
    obtain ⟨u,rfl⟩ := SSet.π₀.mk_surjective z
    let v := nerveEquiv (C := M₂ x y × R₂) u
    apply SSet.π₀.sound
    refine (CategoryTheory.nerve.homEquiv (C := M₂ x y × R₂)
      (x := mk₀ (selectedV7109Section (selectedV7109Value v.1),s₂)) (y := u)).symm ?_
    exact ⟨selectedV7109Lift (u := selectedV7109Section (selectedV7109Value v.1))
      (v := v.1) (selectedV7109ValueSection _),eqToHom (Subsingleton.elim _ _)⟩

def selectedV7112Ho (A : Type) [Category.{0} A] :
    hoFunctor.obj (CategoryTheory.nerve A) ≌ A :=
  Cat.equivOfIso (nerveFunctorCompHoFunctorIso.app (Cat.of A))

theorem selectedV7112Loop (f : x ⟶ y) :
    ∃ z : hoFunctor.obj (selectedV7112LoopSpace x y), ∃ t : z ⟶ z,
      t ≠ 𝟙 z ∧ t ≫ t = 𝟙 z := by
  let e := selectedV7112Ho (M₂ x y × R₂)
  let u : M₂ x y × R₂ := (selectedV7109Section f,s₂)
  let w : Equiv.Perm Bool := Equiv.swap false true
  let t : u ⟶ u := ⟨𝟙 u.1,w⟩
  have h : t ≠ 𝟙 u := by
    intro p
    have q : w = (1 : Equiv.Perm Bool) := congrArg (fun a : u ⟶ u => a.2) p
    have r := congrArg (fun a : Equiv.Perm Bool => a false) q
    simp [w] at r
  have s : t ≫ t = 𝟙 u := by
    refine _root_.Prod.ext (Category.id_comp (𝟙 u.1)) ?_
    change w * w = (1 : Equiv.Perm Bool)
    ext b
    cases b <;> simp [w]
  refine ⟨e.inverse.obj u,e.inverse.map t,?_,?_⟩
  · intro p
    exact h (e.inverse.map_injective (p.trans (e.inverse.map_id u).symm))
  · rw [← e.inverse.map_comp,s,e.inverse.map_id]

theorem selectedV7112Thin (x y : C) (z : hoFunctor.obj (selectedV7109Mapping x y)) (t : z ⟶ z) :
    t = 𝟙 z := by
  let e := selectedV7112Ho (M₂ x y)
  exact e.functor.map_injective (selectedV7110Thin _ _)

theorem selectedV7112Empty (x y : C) (n : SimplexCategoryᵒᵖ) :
    IsEmpty ((selectedV7112LoopSpace x y).obj n) ↔ IsEmpty (x ⟶ y) := by
  refine ⟨fun p => ⟨fun f => p.false ((CategoryTheory.Functor.const (Fin (n.unop.len+1))).obj
    (selectedV7109Section f,s₂))⟩,?_⟩
  intro p
  exact ⟨fun z => p.false (selectedV7109Value (z.obj 0).1)⟩

theorem selectedV7112Five (A B : SelectedV688Vertex a b)
    (U V : SelectedV685Global A.steps B.steps) (d : Nat) :
    ∃ p q : SelectedV7103Object (d+1),
      Nonempty ((U ⟶ V) ≃ SSet.π₀ (selectedV7112LoopSpace p q)) ∧
      ((U ⟶ V) → ∃ z : hoFunctor.obj (selectedV7112LoopSpace p q), ∃ t : z ⟶ z,
        t ≠ 𝟙 z ∧ t ≫ t = 𝟙 z) := by
  obtain ⟨p,q,⟨e⟩⟩ := selectedV7109Five A B d U V
  let k : (U ⟶ V) ≃ (p ⟶ q) := e.trans (selectedV7105Decode _ p q)
  exact ⟨p,q,⟨k.trans (selectedV7112Components p q)⟩,fun f => selectedV7112Loop (k f)⟩

theorem selectedV7112Directed (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ p q : SelectedV7103Object (d+1), Nonempty (SSet.π₀ (selectedV7112LoopSpace p q)) ∧
      ∀ n, IsEmpty ((selectedV7112LoopSpace q p).obj n) := by
  obtain ⟨p,q,⟨f⟩,h⟩ := selectedV7103Directed A d
  exact ⟨p,q,⟨selectedV7112Components p q f⟩,
    fun n => (selectedV7112Empty q p n).mpr ⟨fun g => h ⟨g⟩⟩⟩

theorem selectedV7112NoFill (A : SelectedV688Vertex a b) :
    ∃ p q : SelectedV7103Object 2, ∀ n, IsEmpty ((selectedV7112LoopSpace p q).obj n) ∧
      IsEmpty ((selectedV7112LoopSpace q p).obj n) := by
  obtain ⟨p,q,h,k⟩ := selectedV7105NoFill A
  exact ⟨p,q,fun n => ⟨(selectedV7112Empty p q n).mpr
    ⟨fun f => h ⟨(selectedV7105Decode 2 p q).symm f⟩⟩,
    (selectedV7112Empty q p n).mpr ⟨fun f => k ⟨(selectedV7105Decode 2 q p).symm f⟩⟩⟩⟩
end Loops

section Classifying
open Simplicial
variable {C D E : Type} [Category.{0} C] [Category.{0} D] [Category.{0} E]
local notation "R₂" => selectedV7109Rezk
local notation "o₂" => Opposite.op ⦋0⦌

def selectedV7112Realise (f : CategoryTheory.nerve C ⟶ CategoryTheory.nerve D) : C ⥤ D :=
  (nerveFunctor.preimage (X := Cat.of C) (Y := Cat.of D) f).toFunctor

theorem selectedV7112Nerve (f : CategoryTheory.nerve C ⟶ CategoryTheory.nerve D) :
    CategoryTheory.nerveMap (selectedV7112Realise f) = f :=
  nerveFunctor.map_preimage (X := Cat.of C) (Y := Cat.of D) f

theorem selectedV7112NerveInj (F G : C ⥤ D)
    (p : CategoryTheory.nerveMap F = CategoryTheory.nerveMap G) : F = G := by
  have e : F.toCatHom = G.toCatHom := nerveFunctor.map_injective p
  exact congrArg Cat.Hom.toFunctor e

def selectedV7112Index (C : Type) [Category.{0} C] {a b : SimplexCategoryᵒᵖ} (f : a ⟶ b) :=
  (ComposableArrows.whiskerLeftFunctor (C := C)
    (SimplexCategory.toCat.map f.unop).toFunctor).core

def selectedV7112Level (F : R₂ C ⟶ R₂ D) (a : SimplexCategoryᵒᵖ) :
    Core (ComposableArrows C a.unop.len) ⥤ Core (ComposableArrows D a.unop.len) :=
  selectedV7112Realise (F.app a)

theorem selectedV7112Restriction (F : R₂ C ⟶ R₂ D) {a b : SimplexCategoryᵒᵖ} (f : a ⟶ b) :
    selectedV7112Level F a ⋙ selectedV7112Index D f =
      selectedV7112Index C f ⋙ selectedV7112Level F b := by
  apply selectedV7112NerveInj
  change CategoryTheory.nerveMap (selectedV7112Level F a) ≫ (R₂ D).map f =
    (R₂ C).map f ≫ CategoryTheory.nerveMap (selectedV7112Level F b)
  unfold selectedV7112Level
  rw [selectedV7112Nerve,selectedV7112Nerve,F.naturality]

def selectedV7112Row (F : R₂ C ⟶ R₂ D) : CategoryTheory.nerve C ⟶ CategoryTheory.nerve D where
  app a := TypeCat.ofHom (fun x => ((selectedV7112Level F a).obj ⟨x⟩).of)
  naturality a b f := by
    apply ConcreteCategory.hom_ext
    intro x
    exact congrArg Core.of (CategoryTheory.Functor.congr_obj (selectedV7112Restriction F f).symm ⟨x⟩)

theorem selectedV7112RowMap (F : C ⥤ D) :
    selectedV7112Row (selectedV7110RezkMap F) = CategoryTheory.nerveMap F := by
  apply SSet.hom_ext
  intro a
  apply ConcreteCategory.hom_ext
  intro x
  have p : selectedV7112Level (selectedV7110RezkMap F) a = (F.mapComposableArrows a.unop.len).core :=
    selectedV7112NerveInj _ _ (selectedV7112Nerve ((selectedV7110RezkMap F).app a))
  exact congrArg Core.of (CategoryTheory.Functor.congr_obj p ⟨x⟩)

theorem selectedV7112Cast {F G : C ⥤ D} (q : F = G) (e : ∀ x, F.obj x = G.obj x)
    {x y : C} (f : x ⟶ y) :
    F.map f = eqToHom (e x) ≫ G.map f ≫ eqToHom (e y).symm := by
  subst G
  simp

theorem selectedV7112Joint {a : SimplexCategoryᵒᵖ}
    (F G : E ⥤ Core (ComposableArrows D a.unop.len)) (e : ∀ x, F.obj x = G.obj x)
    (p : ∀ f : a ⟶ o₂, F ⋙ selectedV7112Index D f = G ⋙ selectedV7112Index D f) :
    F = G := by
  refine CategoryTheory.Functor.ext e ?_
  intro x y g
  apply Core.hom_ext
  apply NatTrans.ext
  funext i
  let f : a ⟶ o₂ := (SimplexCategory.const ⦋0⦌ a.unop i).op
  let W := selectedV7112Index D f
  have h := selectedV7112Cast (p f) (fun z => congrArg W.obj (e z)) g
  have t : W.map (F.map g) = W.map (eqToHom (e x) ≫ G.map g ≫ eqToHom (e y).symm) := by
    rw [W.map_comp,W.map_comp,eqToHom_map,eqToHom_map]
    exact h
  exact congrArg (fun r : W.obj (F.obj x) ⟶ W.obj (F.obj y) => r.iso.hom.app 0) t

theorem selectedV7112Ext (F G : R₂ C ⟶ R₂ D)
    (p : selectedV7112Row F = selectedV7112Row G) (q : F.app o₂ = G.app o₂) :
    F = G := by
  apply NatTrans.ext
  funext a
  have h : selectedV7112Level F a = selectedV7112Level G a := by
    apply selectedV7112Joint (a := a)
    · intro x
      have e := congrArg (fun k : CategoryTheory.nerve C ⟶ CategoryTheory.nerve D => k.app a x.of) p
      exact congrArg (fun y : ComposableArrows D a.unop.len => Core.mk y) e
    · intro f
      rw [selectedV7112Restriction,selectedV7112Restriction]
      unfold selectedV7112Level
      rw [q]
  exact (selectedV7112Nerve (F.app a)).symm.trans
    ((congrArg CategoryTheory.nerveMap h).trans (selectedV7112Nerve (G.app a)))

def SelectedV7112Compatible (F : R₂ C ⟶ R₂ D) :=
  F.app o₂ = (selectedV7110RezkMap (selectedV7112Realise (selectedV7112Row F))).app o₂

theorem selectedV7112RezkUniversal (F : R₂ C ⟶ R₂ D) :
    SelectedV7112Compatible F ↔ ∃! g : C ⥤ D, selectedV7110RezkMap g = F := by
  constructor
  · intro p
    refine ⟨selectedV7112Realise (selectedV7112Row F),?_,?_⟩
    · apply selectedV7112Ext
      · rw [selectedV7112RowMap,selectedV7112Nerve]
      · exact p.symm
    · intro g t
      apply selectedV7112NerveInj
      rw [selectedV7112Nerve,← selectedV7112RowMap,t]
  · rintro ⟨g,rfl,_⟩
    unfold SelectedV7112Compatible
    rw [selectedV7112RowMap,selectedV7112NerveInj _ g (selectedV7112Nerve (CategoryTheory.nerveMap g))]
end Classifying

section Rigidity
open Simplicial ComposableArrows
variable {C D : Type} [Category.{0} C] [Category.{0} D]
local notation "R₂" => selectedV7109Rezk
local notation "o₂" => Opposite.op ⦋0⦌
local notation "l₂" => Opposite.op ⦋1⦌
local notation "Z₂" => Core (ComposableArrows C 0)
local notation "I₂" => Core (ComposableArrows C 1)

def selectedV7112At (i : Fin 2) : l₂ ⟶ o₂ := (SimplexCategory.const ⦋0⦌ ⦋1⦌ i).op

theorem selectedV7112SquareCast {C D : Type} [Category.{0} C] [Category.{0} D]
    (F G P Q : C ⥤ D) (a : F = P) (b : G = Q)
    (e : ∀ x, F.obj x = G.obj x) (d : ∀ x, P.obj x = Q.obj x)
    {x y : C} (f : x ⟶ y) :
    F.map f = eqToHom (e x) ≫ G.map f ≫ eqToHom (e y).symm ↔
    P.map f = eqToHom (d x) ≫ Q.map f ≫ eqToHom (d y).symm := by
  subst P
  subst Q
  rfl

theorem selectedV7112Evaluate (F G : R₂ C ⟶ R₂ D)
    (e : ∀ n x, (selectedV7112Level F n).obj x = (selectedV7112Level G n).obj x)
    {X Y : I₂} (f : X ⟶ Y) (i : Fin 2) :
    let a := selectedV7112At i
    let P := selectedV7112Index C a
    let Q := selectedV7112Index D a
    Q.map ((selectedV7112Level F l₂).map f) =
      Q.map (eqToHom (e l₂ X) ≫ (selectedV7112Level G l₂).map f ≫ eqToHom (e l₂ Y).symm) ↔
    (selectedV7112Level F o₂).map (P.map f) = eqToHom (e o₂ (P.obj X)) ≫
      (selectedV7112Level G o₂).map (P.map f) ≫ eqToHom (e o₂ (P.obj Y)).symm := by
  intro a P Q
  rw [Q.map_comp,Q.map_comp,eqToHom_map,eqToHom_map]
  exact selectedV7112SquareCast _ _ _ _ (selectedV7112Restriction F a)
    (selectedV7112Restriction G a) (fun z => congrArg Q.obj (e l₂ z)) (fun z => e o₂ (P.obj z)) f

theorem selectedV7112Detect (X Y : Core (ComposableArrows D 1)) (f g : X ⟶ Y)
    (h : IsIso X.of.hom)
    (p : (selectedV7112Index D (selectedV7112At 0)).map f =
      (selectedV7112Index D (selectedV7112At 0)).map g) : f = g := by
  have q : f.iso.app 0 = g.iso.app 0 :=
    congrArg (fun z : (selectedV7112Index D (selectedV7112At 0)).obj X ⟶
      (selectedV7112Index D (selectedV7112At 0)).obj Y => z.iso.app 0) p
  have t : app' f.iso.hom 0 = app' g.iso.hom 0 := congrArg Iso.hom q
  apply Core.hom_ext
  refine hom_ext₁ t ?_
  apply (cancel_epi X.of.hom).mp
  exact (naturality' f.iso.hom 0 1).trans ((congrArg (fun u => u ≫ Y.of.hom) t).trans
    (naturality' g.iso.hom 0 1).symm)

theorem selectedV7112Rigid (F : R₂ C ⟶ R₂ D) (g : C ⥤ D)
    (p : selectedV7112Row F = CategoryTheory.nerveMap g) :
    F = selectedV7110RezkMap g := by
  let G := selectedV7110RezkMap g
  have q : selectedV7112Row F = selectedV7112Row G := p.trans (selectedV7112RowMap g).symm
  have e (n : SimplexCategoryᵒᵖ) (x : Core (ComposableArrows C n.unop.len)) :
      (selectedV7112Level F n).obj x = (selectedV7112Level G n).obj x := by
    have t := congrArg (fun k : CategoryTheory.nerve C ⟶ CategoryTheory.nerve D => k.app n x.of) q
    exact congrArg (fun y : ComposableArrows D n.unop.len => Core.mk y) t
  apply selectedV7112Ext F G q
  have r : selectedV7112Level F o₂ = selectedV7112Level G o₂ := by
    refine CategoryTheory.Functor.ext (e o₂) ?_
    intro X Y f
    obtain ⟨X⟩ := X
    obtain ⟨Y⟩ := Y
    obtain ⟨x,rfl⟩ := mk₀_surjective X
    obtain ⟨y,rfl⟩ := mk₀_surjective Y
    let j : x ≅ y := f.iso.app 0
    let U : I₂ := ⟨mk₁ (𝟙 x)⟩
    let V : I₂ := ⟨mk₁ j.hom⟩
    let t : U ⟶ V := ⟨isoMk₁ (Iso.refl x) j (by change 𝟙 x ≫ j.hom = 𝟙 x ≫ j.hom; rfl)⟩
    have s : (selectedV7112Index C (selectedV7112At 0)).map t =
        𝟙 (Core.mk (mk₀ x)) := Core.hom_ext (hom_ext₀ rfl)
    have d : (selectedV7112Index C (selectedV7112At 1)).map t = f :=
      Core.hom_ext (hom_ext₀ rfl)
    have iso : IsIso ((selectedV7112Level F l₂).obj U).of.hom := by
      have a : ((selectedV7112Level F l₂).obj U).of = mk₁ (𝟙 (g.obj x)) := by
        have b := congrArg (fun k : CategoryTheory.nerve C ⟶ CategoryTheory.nerve D => k.app l₂ U.of) p
        exact b.trans ((CategoryTheory.nerveMap_app_mk₁ g (𝟙 x)).trans (by rw [g.map_id]))
      rw [a]
      change IsIso (𝟙 (g.obj x))
      infer_instance
    have idlaw (z : Z₂) : (selectedV7112Level F o₂).map (𝟙 z) =
        eqToHom (e o₂ z) ≫ (selectedV7112Level G o₂).map (𝟙 z) ≫ eqToHom (e o₂ z).symm := by simp
    have c := (selectedV7112Evaluate F G e t 0).mpr (by rw [s]; exact idlaw (Core.mk (mk₀ x)))
    have step := selectedV7112Detect _ _ _ _ iso c
    have w := (selectedV7112Evaluate F G e t 1).mp
      (congrArg (fun m => (selectedV7112Index D (selectedV7112At 1)).map m) step)
    rw [d] at w
    exact w
  exact (selectedV7112Nerve (F.app o₂)).symm.trans
    ((congrArg CategoryTheory.nerveMap r).trans (selectedV7112Nerve (G.app o₂)))

theorem selectedV7112Full (F : R₂ C ⟶ R₂ D) :
    ∃! g : C ⥤ D, selectedV7110RezkMap g = F := by
  apply (selectedV7112RezkUniversal F).mp
  exact congrArg (fun t : R₂ C ⟶ R₂ D => t.app o₂)
    (selectedV7112Rigid F _ (selectedV7112Nerve (selectedV7112Row F)).symm)
end Rigidity

section Simultaneous
open Simplicial SSet
local notation "R₂" => selectedV7109Rezk
local notation "N₂" => CategoryTheory.nerve
local notation "M₂" => CategoryTheory.nerveMap
local notation "T₂" => selectedV7110RezkMap

variable {C D E : Type} [Category.{0} C] [Category.{0} D] [Category.{0} E]

def selectedV7112Extension : (N₂ C ⟶ N₂ D) ≃ (R₂ C ⟶ R₂ D) where
  toFun f := T₂ (selectedV7112Realise f)
  invFun := selectedV7112Row
  left_inv f := (selectedV7112RowMap _).trans (selectedV7112Nerve f)
  right_inv F := (selectedV7112Rigid F _ (selectedV7112Nerve (selectedV7112Row F)).symm).symm

theorem selectedV7112MapComp (f : C ⥤ D) (g : D ⥤ E) :
    T₂ (f ⋙ g) = T₂ f ≫ T₂ g := rfl

theorem selectedV7112Faithful (f g : C ⥤ D) (e : T₂ f = T₂ g) : f = g := by
  apply selectedV7112NerveInj
  rw [← selectedV7112RowMap,← selectedV7112RowMap,e]

theorem selectedV7112EquivComp (u : N₂ C ⟶ N₂ D) (v : N₂ D ⟶ N₂ E) :
    selectedV7112Extension (u ≫ v) = selectedV7112Extension u ≫ selectedV7112Extension v := by
  have p : selectedV7112Realise (u ≫ v) = selectedV7112Realise u ⋙ selectedV7112Realise v := by
    apply selectedV7112NerveInj
    rw [selectedV7112Nerve]
    change u ≫ v = M₂ (selectedV7112Realise u) ≫ M₂ (selectedV7112Realise v)
    rw [selectedV7112Nerve,selectedV7112Nerve]
  exact (congrArg selectedV7110RezkMap p).trans (selectedV7112MapComp _ _)

theorem selectedV7112ExtendAll {I : Type} (A B : I → Cat.{0,0})
    (P : I → I → Type) (a : ∀ i j, P i j → (A i ⥤ A j))
    (b : ∀ i j, P i j → (B i ⥤ B j))
    (f : ∀ i, N₂ (A i) ⟶ N₂ (B i))
    (h : ∀ i j t, M₂ (a i j t) ≫ f j = f i ≫ M₂ (b i j t)) :
    ∃! F : ∀ i, R₂ (A i) ⟶ R₂ (B i),
      (∀ i, selectedV7112Row (F i) = f i) ∧
      ∀ i j t, T₂ (a i j t) ≫ F j = F i ≫ T₂ (b i j t) := by
  have k {U V : Type} [Category.{0} U] [Category.{0} V] (g : U ⥤ V) :
      selectedV7112Extension (M₂ g) = T₂ g :=
    selectedV7112Extension.symm.injective
      ((selectedV7112Extension.symm_apply_apply _).trans (selectedV7112RowMap g).symm)
  refine ⟨fun i => selectedV7112Extension (f i),⟨fun i => selectedV7112Extension.symm_apply_apply _,?_⟩,?_⟩
  · intro i j t
    rw [← k,← k,← selectedV7112EquivComp,← selectedV7112EquivComp,h]
  · intro F p
    funext i
    exact selectedV7112Extension.symm.injective
      ((p.1 i).trans (selectedV7112Extension.symm_apply_apply _).symm)

theorem selectedV7112RestoreAll {I : Type} (A B : I → Cat.{0,0})
    (P : I → I → Type) (a : ∀ i j, P i j → (A i ⥤ A j))
    (b : ∀ i j, P i j → (B i ⥤ B j))
    (F : ∀ i, R₂ (A i) ⟶ R₂ (B i))
    (h : ∀ i j t, T₂ (a i j t) ≫ F j = F i ≫ T₂ (b i j t)) :
    ∃! f : ∀ i, A i ⥤ B i, (∀ i, T₂ (f i) = F i) ∧
      ∀ i j t, a i j t ⋙ f j = f i ⋙ b i j t := by
  choose f e using fun i => (selectedV7112Full (F i)).exists
  refine ⟨f,⟨e,?_⟩,?_⟩
  · intro i j t
    apply selectedV7112Faithful
    rw [selectedV7112MapComp,selectedV7112MapComp,e,e,h]
  · intro g p
    exact funext (fun i => selectedV7112Faithful _ _ ((p.1 i).trans (e i).symm))

def selectedV7112Axes (i : Nat) := Cat.of (SelectedV7103Object i)
def SelectedV7112Boundary (j i : Nat) := {_c : Bool // i < j}
def selectedV7112Boundary (j i : Nat) (t : SelectedV7112Boundary j i) :
    selectedV7112Axes j ⥤ selectedV7112Axes i := selectedV7110Drop t.property t.val

theorem selectedV7112Globular (F : ∀ i, selectedV7109Direction i ⟶ selectedV7109Direction i)
    (p : ∀ i j (h : i < j) c,
      T₂ (selectedV7110Drop h c) ≫ F i = F j ≫ T₂ (selectedV7110Drop h c)) :
    ∃! f : ∀ i, SelectedV7103Object i ⥤ SelectedV7103Object i,
      (∀ i, T₂ (f i) = F i) ∧ ∀ i j (h : i < j) c,
        selectedV7110Drop h c ⋙ f i = f j ⋙ selectedV7110Drop h c := by
  obtain ⟨f,⟨e,q⟩,s⟩ := selectedV7112RestoreAll selectedV7112Axes selectedV7112Axes
    SelectedV7112Boundary selectedV7112Boundary selectedV7112Boundary F
    (fun j i t => p i j t.property t.val)
  exact ⟨f,⟨e,fun i j h c => q j i ⟨c,h⟩⟩,fun g r =>
    s g ⟨r.1,fun j i t => r.2 i j t.property t.val⟩⟩

def selectedV7112Weak (K : SSet.{0}) (C : Type) [Category.{0} C] :
    (K ⟶ N₂ C) ≃ (hoFunctor.obj K ⥤ C) :=
  (nerveAdjunction.homEquiv K (Cat.of C)).symm.trans (Cat.Hom.equivFunctor _ _)

theorem selectedV7112WeakNatural {K L : SSet.{0}} (a : K ⟶ L) (f : L ⟶ N₂ C) :
    selectedV7112Weak K C (a ≫ f) = (hoFunctor.map a).toFunctor ⋙ selectedV7112Weak L C f :=
  congrArg Cat.Hom.toFunctor (nerveAdjunction.homEquiv_naturality_left_symm a
    (show L ⟶ nerveFunctor.obj (Cat.of C) from f))

theorem selectedV7112WeakPost (K : SSet.{0}) (f : K ⟶ N₂ C) (g : C ⥤ D) :
    selectedV7112Weak K D (f ≫ M₂ g) = selectedV7112Weak K C f ⋙ g :=
  congrArg Cat.Hom.toFunctor (nerveAdjunction.homEquiv_naturality_right_symm
    (show K ⟶ nerveFunctor.obj (Cat.of C) from f) g.toCatHom)
end Simultaneous

section Weak
open Simplicial SSet
local notation "N₂" => CategoryTheory.nerve
local notation "M₂" => CategoryTheory.nerveMap

variable {I : Type} (K : I → SSet.{0}) (A : I → Cat.{0,0}) (P : I → I → Type)
    (a : ∀ i j, P i j → (K i ⟶ K j)) (b : ∀ i j, P i j → (A i ⥤ A j))

def selectedV7112WeakAll :
    {f : ∀ i, K i ⟶ N₂ (A i) // ∀ i j t, a i j t ≫ f j = f i ≫ M₂ (b i j t)} ≃
    {g : ∀ i, hoFunctor.obj (K i) ⥤ A i // ∀ i j t,
      (hoFunctor.map (a i j t)).toFunctor ⋙ g j = g i ⋙ b i j t} where
  toFun f := ⟨fun i => selectedV7112Weak _ _ (f.val i),by
    intro i j t
    rw [← selectedV7112WeakNatural,← selectedV7112WeakPost,f.property]⟩
  invFun g := ⟨fun i => (selectedV7112Weak _ _).symm (g.val i),by
    intro i j t
    apply (selectedV7112Weak (K i) (A j)).injective
    rw [selectedV7112WeakNatural,selectedV7112WeakPost,Equiv.apply_symm_apply,
      Equiv.apply_symm_apply,g.property]⟩
  left_inv f := Subtype.ext (funext (fun i => (selectedV7112Weak _ _).symm_apply_apply (f.val i)))
  right_inv g := Subtype.ext (funext (fun i => (selectedV7112Weak _ _).apply_symm_apply (g.val i)))

variable {C D : Type} [Category.{0} C] [Category.{0} D]

def selectedV7112WeakRezk (X : SimplexCategoryᵒᵖ ⥤ SSet.{0}) (C : Type) [Category.{0} C] :
    (X ⟶ selectedV7109Rezk C) ≃
    {g : ∀ n, hoFunctor.obj (X.obj n) ⥤ Core (ComposableArrows C n.unop.len) //
      ∀ i j (t : i ⟶ j), (hoFunctor.map (X.map t)).toFunctor ⋙ g j =
        g i ⋙ selectedV7112Index C t} := by
  let e := selectedV7112WeakAll X.obj (fun n => Cat.of (Core (ComposableArrows C n.unop.len)))
    (fun i j => i ⟶ j) (fun _ _ t => X.map t) (fun _ _ t => selectedV7112Index C t)
  exact Equiv.trans {
    toFun := fun f => ⟨f.app,fun _ _ t => f.naturality t⟩
    invFun := fun g => { app := g.val, naturality := g.property }
    left_inv := fun _ => rfl
    right_inv := fun _ => rfl } e

theorem selectedV7112Reflect (F : C ⥤ D) (p : ∀ x y : C, Function.Bijective (fun f : x ⟶ y => F.map f))
    {x y : C} (f : x ⟶ y) : IsIso (F.map f) ↔ IsIso f := by
  constructor
  · intro t
    obtain ⟨g,e⟩ := (p y x).surjective (inv (F.map f))
    change F.map g = inv (F.map f) at e
    refine ⟨⟨g,?_,?_⟩⟩
    · apply (p x x).injective
      change F.map (f ≫ g) = F.map (𝟙 x)
      rw [F.map_comp,e,IsIso.hom_inv_id,F.map_id]
    · apply (p y y).injective
      change F.map (g ≫ f) = F.map (𝟙 y)
      rw [F.map_comp,e,IsIso.inv_hom_id,F.map_id]
  · intro t
    infer_instance

theorem selectedV7112Obstruction (F : C ⥤ D)
    (p : ∀ x y : C, Function.Surjective (fun f : x ⟶ y => F.map f)) (x y : C) :
    IsEmpty (F.obj x ⟶ F.obj y) ↔ IsEmpty (x ⟶ y) := by
  refine ⟨fun q => ⟨fun f => q.false (F.map f)⟩,?_⟩
  intro q
  exact ⟨fun f => q.false ((p x y f).choose)⟩
end Weak

section Collapse
open SSet
attribute [local instance] selectedV7109Group
variable {C : Type} [Category.{0} C] {x y : C}
local notation "R₂" => CategoryTheory.SingleObj (Equiv.Perm Bool)
local notation "s₂" => CategoryTheory.SingleObj.star (Equiv.Perm Bool)
local notation "L₂" => SelectedV7109Fibre x y × R₂

def selectedV7112Collapse (x y : C) :
    (SelectedV7109Fibre x y × R₂) ⥤ (SelectedV7109Fibre x y × R₂) where
  obj u := (u.1,s₂)
  map f := (f.1,𝟙 s₂)
  map_id _ := rfl
  map_comp _ _ := _root_.Prod.ext rfl (Category.id_comp (𝟙 s₂)).symm

theorem selectedV7112Invisible (x y : C) :
    SSet.mapπ₀ (CategoryTheory.nerveMap (selectedV7112Collapse x y)) = id := by
  funext u
  obtain ⟨f,rfl⟩ := (selectedV7112Components x y).surjective u
  apply (selectedV7112Components x y).symm.injective
  rfl

theorem selectedV7112Loss (f : x ⟶ y) :
    ¬ (selectedV7112Collapse x y).Faithful := by
  intro h
  let u : L₂ := (selectedV7109Section f,s₂)
  let t : u ⟶ u := ⟨𝟙 u.1,Equiv.swap false true⟩
  have p : t = 𝟙 u := (selectedV7112Collapse x y).map_injective rfl
  have q : Equiv.swap false true = (1 : Equiv.Perm Bool) := congrArg (fun a : u ⟶ u => a.2) p
  have r := congrArg (fun a : Equiv.Perm Bool => a false) q
  simp at r
end Collapse

#print axioms SelectedV7112Path
#print axioms selectedV7112Group
#print axioms selectedV7112In
#print axioms selectedV7112Out
#print axioms selectedV7112Project
#print axioms selectedV7112Retract
#print axioms selectedV7112Equivalence
#print axioms selectedV7112Factor
#print axioms selectedV7112IsoLift
#print axioms SelectedV7112Fibre
#print axioms SelectedV7112Hom
#print axioms selectedV7112FibreGroup
#print axioms selectedV7112Include
#print axioms selectedV7112Vertical
#print axioms selectedV7112Strict
#print axioms selectedV7112StrictObj
#print axioms selectedV7112StrictInj
#print axioms selectedV7112Derived
#print axioms SelectedV7112Cone
#print axioms selectedV7112Forget
#print axioms selectedV7112Cone
#print axioms selectedV7112Lift
#print axioms selectedV7112Represent
#print axioms selectedV7112Universal
#print axioms selectedV7112Ends
#print axioms selectedV7112Decode
#print axioms selectedV7112Encode
#print axioms selectedV7112Square
#print axioms selectedV7112Read
#print axioms selectedV7112Unique
#print axioms selectedV7112Write
#print axioms selectedV7112Comparison
#print axioms selectedV7112IsoComma
#print axioms selectedV7112LoopSpace
#print axioms selectedV7112Label
#print axioms selectedV7112Components
#print axioms selectedV7112Ho
#print axioms selectedV7112Loop
#print axioms selectedV7112Thin
#print axioms selectedV7112Empty
#print axioms selectedV7112Five
#print axioms selectedV7112Directed
#print axioms selectedV7112NoFill
#print axioms selectedV7112Realise
#print axioms selectedV7112Nerve
#print axioms selectedV7112NerveInj
#print axioms selectedV7112Index
#print axioms selectedV7112Level
#print axioms selectedV7112Restriction
#print axioms selectedV7112Row
#print axioms selectedV7112RowMap
#print axioms selectedV7112Cast
#print axioms selectedV7112Joint
#print axioms selectedV7112Ext
#print axioms SelectedV7112Compatible
#print axioms selectedV7112RezkUniversal
#print axioms selectedV7112At
#print axioms selectedV7112SquareCast
#print axioms selectedV7112Evaluate
#print axioms selectedV7112Detect
#print axioms selectedV7112Rigid
#print axioms selectedV7112Full
#print axioms selectedV7112Extension
#print axioms selectedV7112MapComp
#print axioms selectedV7112Faithful
#print axioms selectedV7112EquivComp
#print axioms selectedV7112ExtendAll
#print axioms selectedV7112RestoreAll
#print axioms selectedV7112Axes
#print axioms SelectedV7112Boundary
#print axioms selectedV7112Boundary
#print axioms selectedV7112Globular
#print axioms selectedV7112Weak
#print axioms selectedV7112WeakNatural
#print axioms selectedV7112WeakPost
#print axioms selectedV7112WeakAll
#print axioms selectedV7112WeakRezk
#print axioms selectedV7112Reflect
#print axioms selectedV7112Obstruction
#print axioms selectedV7112Collapse
#print axioms selectedV7112Invisible
#print axioms selectedV7112Loss
end
end KUOS.Architecture.QiC60SharedEdgeV7112
