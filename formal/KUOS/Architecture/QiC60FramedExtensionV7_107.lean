import KUOS.Architecture.QiC60RootedRecognitionV7_106
import Mathlib.AlgebraicTopology.SimplicialSet.PiZero

/-! The locally 3-truncated extension in the enriched presentation.
The upper directions are identities. The discrete nerve below uses the
original many-object omega model, separately from this extension.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7107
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
set_option maxHeartbeats 64000000
noncomputable section


variable {C E H : Cat.{0,0}}

def selectedV7107Lift (C : Cat.{0,0}) :=
  selectedV7102Pad (selectedV7101Norm (selectedV7101Base C))

theorem selectedV7107Strict (C : Cat.{0,0}) :
    SelectedV7102Strict (selectedV7107Lift C) :=
  selectedV7102PadStrict _ (selectedV7101Normalize _ (selectedV7101BaseLaws C))

theorem selectedV7107Map (F : C ⥤ E) :
    SelectedV7102Map (selectedV7107Lift C) (selectedV7107Lift E) (selectedV7101Map F) :=
  selectedV7103PadMap (selectedV7103NormMap (selectedV7101MapRespects F))

theorem selectedV7107Compose (F : C ⥤ E) (G : E ⥤ H) (x : SelectedV7101Arrow C) :
    selectedV7101Map (F ⋙ G) x = selectedV7101Map G (selectedV7101Map F x) := rfl

theorem selectedV7107Identity (x : SelectedV7101Arrow C) :
    selectedV7101Map (𝟭 C) x = x := rfl

def selectedV7107Pair (x : SelectedV7101Arrow C) (y : SelectedV7101Arrow E) :
    SelectedV7101Arrow (Cat.of (C × E)) :=
  ⟨(x.src,y.src),(x.tgt,y.tgt),(x.hom,y.hom)⟩

def selectedV7107Product (C E : Cat.{0,0}) :
    (SelectedV7101Arrow C × SelectedV7101Arrow E) ≃ SelectedV7101Arrow (Cat.of (C × E)) where
  toFun x := selectedV7107Pair x.1 x.2
  invFun x := (⟨x.src.1,x.tgt.1,x.hom.1⟩,⟨x.src.2,x.tgt.2,x.hom.2⟩)
  left_inv _ := rfl
  right_inv _ := rfl

theorem selectedV7107Tail (n : Nat) (b : Bool) (x y : SelectedV7101Arrow C) :
    (selectedV7107Lift C).face (n+1) b x = x ∧
    (selectedV7107Lift C).mul (n+1) x y = x := by
  simp [selectedV7107Lift,selectedV7102Pad]

def selectedV7107Cut (C : Cat.{0,0}) (n : Nat) :
    SelectedV7101Arrow C ≃ SelectedV7102Stage (selectedV7107Lift C) (n+1) where
  toFun x := ⟨x,(selectedV7107Tail n false x x).1⟩
  invFun x := x.val
  left_inv _ := rfl
  right_inv _ := rfl

def selectedV7107Objects (C : Cat.{0,0}) :
    C ≃ SelectedV7102Stage (selectedV7107Lift C) 0 where
  toFun x := ⟨selectedV7101Id C x,rfl⟩
  invFun x := x.val.src
  left_inv _ := rfl
  right_inv x := Subtype.ext x.property

theorem selectedV7107Faces (x : SelectedV7101Arrow C) :
    (selectedV7107Lift C).face 0 false x = (selectedV7107Objects C x.src).val ∧
    (selectedV7107Lift C).face 0 true x = (selectedV7107Objects C x.tgt).val := ⟨rfl,rfl⟩

theorem selectedV7107Mul {x y z : C} (f : x ⟶ y) (g : y ⟶ z) :
    (selectedV7107Lift C).mul 0 ⟨x,y,f⟩ ⟨y,z,g⟩ = ⟨x,z,f ≫ g⟩ :=
  (selectedV7101On (selectedV7101Base C) 0 ⟨x,y,f⟩ ⟨y,z,g⟩ rfl).trans
    (selectedV7101CompEq (C := C) f g)

theorem selectedV7107PairFace (i : Nat) (b : Bool)
    (x : SelectedV7101Arrow C) (y : SelectedV7101Arrow E) :
    (selectedV7107Lift (Cat.of (C × E))).face i b (selectedV7107Pair x y) =
      selectedV7107Pair ((selectedV7107Lift C).face i b x) ((selectedV7107Lift E).face i b y) := by
  cases i with
  | zero => cases b <;> rfl
  | succ n => rw [(selectedV7107Tail n b _ (selectedV7107Pair x y)).1,
      (selectedV7107Tail n b x x).1,(selectedV7107Tail n b y y).1]

theorem selectedV7107PairMul (i : Nat) (x y : SelectedV7101Arrow C) (u v : SelectedV7101Arrow E)
    (p : (selectedV7107Lift C).face i true x = (selectedV7107Lift C).face i false y)
    (q : (selectedV7107Lift E).face i true u = (selectedV7107Lift E).face i false v) :
    (selectedV7107Lift (Cat.of (C × E))).mul i (selectedV7107Pair x u) (selectedV7107Pair y v) =
      selectedV7107Pair ((selectedV7107Lift C).mul i x y) ((selectedV7107Lift E).mul i u v) := by
  cases i with
  | succ n => rw [(selectedV7107Tail n false _ _).2,(selectedV7107Tail n false x y).2,
      (selectedV7107Tail n false u v).2]
  | zero =>
    obtain ⟨a,b,f⟩ := x
    obtain ⟨c,d,g⟩ := y
    obtain ⟨r,s,h⟩ := u
    obtain ⟨t,w,k⟩ := v
    have e : b = c := congrArg SelectedV7101Arrow.src p
    have l : s = t := congrArg SelectedV7101Arrow.src q
    subst c
    subst t
    rw [selectedV7107Mul,selectedV7107Mul]
    exact selectedV7107Mul (C := Cat.of (C × E)) (x := (a,r)) (y := (b,s)) (z := (d,w)) (f,h) (g,k)

section Framed
variable {P Q R : SelectedV7106Point}
abbrev selectedV7107Block (f g : P ⟶ Q) := (selectedV7106Each P Q).hom f g

def selectedV7107Omega (f g : P ⟶ Q) := selectedV7107Lift (selectedV7107Block f g)

theorem selectedV7107Enriched :
    selectedV794Laws selectedV7106Each (@selectedV7106Outer) selectedV794Exact ∧
    ∀ (A B : SelectedV7106Point) (f g : A ⟶ B), SelectedV7102Strict (selectedV7107Omega f g) :=
  ⟨selectedV7106Strict,fun _ _ _ _ => selectedV7107Strict _⟩

theorem selectedV7107Inner (f g h : P ⟶ Q) :
    SelectedV7102Map (selectedV7107Lift (Cat.of (selectedV7107Block f g × selectedV7107Block g h)))
      (selectedV7107Omega f h)
      (selectedV7101Map (C := Cat.of (selectedV7107Block f g × selectedV7107Block g h))
        (E := selectedV7107Block f h) ((selectedV7106Each P Q).comp f g h)) :=
  selectedV7107Map _

theorem selectedV7107Outer (f g : P ⟶ Q) (u v : Q ⟶ R) :
    SelectedV7102Map (selectedV7107Lift (Cat.of (selectedV7107Block f g × selectedV7107Block u v)))
      (selectedV7107Omega (f ≫ u) (g ≫ v))
      (selectedV7101Map (C := Cat.of (selectedV7107Block f g × selectedV7107Block u v))
        (E := selectedV7107Block (f ≫ u) (g ≫ v)) (selectedV7106Outer f g u v)) :=
  selectedV7107Map _

theorem selectedV7107Roots (f g : P ⟶ Q) (x : SelectedV7101Arrow (selectedV7107Block f g)) :
    selectedV7106Roots f = selectedV7106Roots g := selectedV7106Same f g x.src

theorem selectedV7107Recover (f g : P ⟶ Q) :
    Nonempty (selectedV7107Block f g ≃ SelectedV7102Stage (selectedV7107Omega f g) 0) ∧
    Nonempty (SelectedV7101Arrow (selectedV7107Block f g) ≃ SelectedV7102Stage (selectedV7107Omega f g) 1) :=
  ⟨⟨selectedV7107Objects _⟩,⟨selectedV7107Cut _ 0⟩⟩

theorem selectedV7107Empty (f : P ⟶ Q) [IsIso f] : f.moving.val = [] := by
  have h := congrArg (fun u : P ⟶ P => u.moving.val) (IsIso.hom_inv_id f)
  exact (List.append_eq_nil_iff.mp (show f.moving.val ++ (inv f).moving.val = [] from h)).1

theorem selectedV7107Rigid (f : P ⟶ Q) :
    IsIso f ↔ ∃ e : P = Q, f = eqToHom e := by
  constructor
  · intro h
    have z := selectedV7107Empty f
    have b := f.moving.property
    change selectedV795Chain P.base.idx Q.base.idx f.moving.val at b
    rw [z] at b
    have e : P = Q := by
      obtain ⟨ρ,⟨i⟩⟩ := P
      obtain ⟨σ,⟨j⟩⟩ := Q
      have t : ρ = σ := f.same
      have u : i = j := b
      subst σ
      subst j
      rfl
    subst Q
    exact ⟨rfl,selectedV7106PathExt (Subtype.ext z)⟩
  · rintro ⟨e,rfl⟩
    infer_instance
end Framed

theorem selectedV7107Iso (x : SelectedV7101Arrow C) :
    SelectedV7105Iso (selectedV7107Lift C) 0 x ↔ IsIso x.hom :=
  (selectedV7106Normalize ((selectedV7101Base C).face 0)
    ((selectedV7101Norm (selectedV7101Base C)).mul 0) selectedV7101Comp
    (selectedV7101On (selectedV7101Base C) 0) x).trans (selectedV7106Arrow C x)


section DiscreteSpaces
variable {X : Type} (D : SelectedV7102Ops X)

def selectedV7107Space (Y : Type) : SimplexCategoryᵒᵖ ⥤ Type :=
  (Functor.const _).obj Y

def selectedV7107Nerve := selectedV7107Space (SelectedV7105Tower D)

def selectedV7107Pull (f : SelectedV7105Order) :
    selectedV7107Nerve D ⟶ selectedV7107Nerve D where
  app _ := TypeCat.ofHom (selectedV7105Pull D f)
  naturality _ _ _ := rfl

theorem selectedV7107Functorial (f g : SelectedV7105Order) :
    selectedV7107Pull D f ≫ selectedV7107Pull D g =
      selectedV7107Pull D (selectedV7105Compose f g) := by
  ext i x
  exact selectedV7105Functorial D f g x

theorem selectedV7107Unit :
    selectedV7107Pull D ⟨fun _ => id,fun _ => monotone_id,0,fun _ _ _ => rfl⟩ =
      𝟙 (selectedV7107Nerve D) := by
  ext i x
  exact selectedV7105Identity D x

def selectedV7107Tile (i : Nat) (x y : SelectedV7103Object i) :=
  selectedV7107Space (SelectedV7105Tile i x y)

variable {a b : Fin 9}
theorem selectedV7107Five (A B : SelectedV688Vertex a b)
    (U V : SelectedV685Global A.steps B.steps) :
    ∃ x y, ∀ j, Nonempty ((U ⟶ V) ≃ (selectedV7107Tile 2 x y).obj j) := by
  obtain ⟨x,y,p⟩ := selectedV7105Five A B U V
  exact ⟨x,y,fun _ => p⟩

theorem selectedV7107NoFill (A : SelectedV688Vertex a b) :
    ∃ x y, ∀ j, (¬ Nonempty ((selectedV7107Tile 2 x y).obj j)) ∧
      ¬ Nonempty ((selectedV7107Tile 2 y x).obj j) := by
  obtain ⟨x,y,p,q⟩ := selectedV7105NoFill A
  exact ⟨x,y,fun _ => ⟨p,q⟩⟩

theorem selectedV7107Directed (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ x y, ∀ j, Nonempty ((selectedV7107Tile (d+1) x y).obj j) ∧
      ¬ Nonempty ((selectedV7107Tile (d+1) y x).obj j) := by
  obtain ⟨x,y,p,q⟩ := selectedV7105Directed A d
  exact ⟨x,y,fun _ => ⟨p,q⟩⟩
end DiscreteSpaces

section Components
open Simplicial
variable {a b : Fin 9}

-- Only the target's existing connected components are observed.
-- A component does not specify a vertex of a general target.
def selectedV7107Components (X : Type) : X ≃ SSet.π₀ (selectedV7107Space X) where
  toFun x := SSet.π₀.mk (X := selectedV7107Space X) x
  invFun := SSet.π₀.lift (X := selectedV7107Space X) (fun x => x)
    (by
      intro x y e
      have p : (show X from e.edge) = x := e.src_eq
      have q : (show X from e.edge) = y := e.tgt_eq
      exact p.symm.trans q)
  left_inv _ := rfl
  right_inv c := by
    obtain ⟨x,rfl⟩ := SSet.π₀.mk_surjective c
    rfl

variable (T : ∀ i, SelectedV7103Object i → SelectedV7103Object i → SSet.{0})
variable (F : ∀ i x y, selectedV7107Tile i x y ⟶ T i x y)

def selectedV7107Decode (i : Nat) (x y : SelectedV7103Object i)
    (p : Function.Bijective (SSet.mapπ₀ (F i x y))) :
    SelectedV7105Tile i x y ≃ SSet.π₀ (T i x y) :=
  (selectedV7107Components _).trans (Equiv.ofBijective _ p)

theorem selectedV7107ComponentsFive
    (p : ∀ i x y, Function.Bijective (SSet.mapπ₀ (F i x y)))
    (A B : SelectedV688Vertex a b) (U V : SelectedV685Global A.steps B.steps) :
    ∃ x y, Nonempty ((U ⟶ V) ≃ SSet.π₀ (T 2 x y)) := by
  obtain ⟨x,y,⟨e⟩⟩ := selectedV7105Five A B U V
  exact ⟨x,y,⟨e.trans (selectedV7107Decode T F 2 x y (p 2 x y))⟩⟩

theorem selectedV7107Support (i : Nat) (x y : SelectedV7103Object i)
    (p : Function.Surjective (SSet.mapπ₀ (F i x y))) :
    Nonempty ((T i x y) _⦋0⦌) ↔ Nonempty (SelectedV7105Tile i x y) := by
  constructor
  · rintro ⟨u⟩
    obtain ⟨c,_⟩ := p (SSet.π₀.mk (X := T i x y) u)
    exact ⟨(selectedV7107Components (SelectedV7105Tile i x y)).symm c⟩
  · rintro ⟨u⟩
    exact ⟨(F i x y).app _ u⟩

theorem selectedV7107Reflect
    (p : ∀ i x y, Function.Surjective (SSet.mapπ₀ (F i x y)))
    (A : SelectedV688Vertex a b) (d : Nat) :
    (∃ x y, (¬ Nonempty ((T 2 x y) _⦋0⦌)) ∧ ¬ Nonempty ((T 2 y x) _⦋0⦌)) ∧
    ∃ x y, Nonempty ((T (d+1) x y) _⦋0⦌) ∧ ¬ Nonempty ((T (d+1) y x) _⦋0⦌) := by
  obtain ⟨x,y,u,v⟩ := selectedV7105NoFill A
  obtain ⟨z,w,h,k⟩ := selectedV7105Directed A d
  have e := fun i a b => selectedV7107Support T F i a b (p i a b)
  exact ⟨⟨x,y,mt (e _ _ _).mp u,mt (e _ _ _).mp v⟩,
    ⟨z,w,(e _ _ _).mpr h,mt (e _ _ _).mp k⟩⟩
end Components

section Reversibility
variable {X : Type} (D : SelectedV7102Ops X)

-- An inverse up to two directed higher witnesses, with a strict base case.
def SelectedV7107Step (P : Nat → X → Prop) (i : Nat) (x : X) :=
  SelectedV7105Iso D i x ∨ ∃ y r s,
    SelectedV7104Match D i x y ∧ SelectedV7104Match D i y x ∧
    D.face (i+1) false r = D.mul i x y ∧ D.face (i+1) true r = D.face i false x ∧
    D.face (i+1) false s = D.mul i y x ∧ D.face (i+1) true s = D.face i true x ∧
    P (i+1) r ∧ P (i+1) s

def SelectedV7107Least (i : Nat) (x : X) :=
  ∀ P : Nat → X → Prop, (∀ j y, SelectedV7107Step D P j y → P j y) → P i x

def SelectedV7107Greatest (i : Nat) (x : X) :=
  ∃ P : Nat → X → Prop, (∀ j y, P j y → SelectedV7107Step D P j y) ∧ P i x

theorem selectedV7107Mono {P Q : Nat → X → Prop} (h : ∀ i x, P i x → Q i x)
    (i : Nat) (x : X) : SelectedV7107Step D P i x → SelectedV7107Step D Q i x := by
  rintro (p|⟨y,r,s,a,b,c,d,e,f,u,v⟩)
  · exact Or.inl p
  · exact Or.inr ⟨y,r,s,a,b,c,d,e,f,h _ _ u,h _ _ v⟩

theorem selectedV7107LeastStep (i : Nat) (x : X) :
    SelectedV7107Step D (SelectedV7107Least D) i x → SelectedV7107Least D i x :=
  fun h P p => p i x (selectedV7107Mono D (P := SelectedV7107Least D) (Q := P) (fun _ _ v => v P p) i x h)

theorem selectedV7107Bounds (i : Nat) (x : X) :
    (SelectedV7105Iso D i x → SelectedV7107Least D i x) ∧
    (SelectedV7107Least D i x → SelectedV7107Greatest D i x) := by
  refine ⟨fun v => selectedV7107LeastStep D i x (Or.inl v),fun v => ⟨SelectedV7107Least D,?_,v⟩⟩
  intro j y h
  exact h (SelectedV7107Step D (SelectedV7107Least D))
    (selectedV7107Mono D (selectedV7107LeastStep D))

theorem selectedV7107Collapse (i : Nat) (x : X)
    (h : ∀ y, D.face (i+1) false y = D.face (i+1) true y) :
    SelectedV7107Greatest D i x → SelectedV7105Iso D i x := by
  rintro ⟨P,p,v⟩
  rcases p i x v with u|⟨y,r,s,a,b,c,d,e,f,_,_⟩
  · exact u
  · exact ⟨y,a,b,c.symm.trans ((h r).trans d),e.symm.trans ((h s).trans f)⟩

theorem selectedV7107Coincide (i : Nat) (x : SelectedV7101Arrow C) :
    (SelectedV7107Least (selectedV7107Lift C) i x ↔ SelectedV7105Iso (selectedV7107Lift C) i x) ∧
    (SelectedV7107Greatest (selectedV7107Lift C) i x ↔ SelectedV7105Iso (selectedV7107Lift C) i x) := by
  obtain ⟨a,b⟩ := selectedV7107Bounds (selectedV7107Lift C) i x
  have c := selectedV7107Collapse (selectedV7107Lift C) i x
    (fun y => (selectedV7107Tail i false y y).1.trans (selectedV7107Tail i true y y).1.symm)
  exact ⟨⟨fun h => c (b h),a⟩,⟨c,fun h => b (a h)⟩⟩
end Reversibility

#print axioms selectedV7107Lift
#print axioms selectedV7107Strict
#print axioms selectedV7107Map
#print axioms selectedV7107Compose
#print axioms selectedV7107Identity
#print axioms selectedV7107Pair
#print axioms selectedV7107Product
#print axioms selectedV7107Tail
#print axioms selectedV7107Cut
#print axioms selectedV7107Objects
#print axioms selectedV7107Faces
#print axioms selectedV7107Mul
#print axioms selectedV7107PairFace
#print axioms selectedV7107PairMul
#print axioms selectedV7107Block
#print axioms selectedV7107Omega
#print axioms selectedV7107Enriched
#print axioms selectedV7107Inner
#print axioms selectedV7107Outer
#print axioms selectedV7107Roots
#print axioms selectedV7107Recover
#print axioms selectedV7107Empty
#print axioms selectedV7107Rigid
#print axioms selectedV7107Iso
#print axioms selectedV7107Space
#print axioms selectedV7107Nerve
#print axioms selectedV7107Pull
#print axioms selectedV7107Functorial
#print axioms selectedV7107Unit
#print axioms selectedV7107Tile
#print axioms selectedV7107Five
#print axioms selectedV7107NoFill
#print axioms selectedV7107Directed
#print axioms selectedV7107Components
#print axioms selectedV7107Decode
#print axioms selectedV7107ComponentsFive
#print axioms selectedV7107Support
#print axioms selectedV7107Reflect
#print axioms SelectedV7107Step
#print axioms SelectedV7107Least
#print axioms SelectedV7107Greatest
#print axioms selectedV7107Mono
#print axioms selectedV7107LeastStep
#print axioms selectedV7107Bounds
#print axioms selectedV7107Collapse
#print axioms selectedV7107Coincide
end
end KUOS.Architecture.QiC60SharedEdgeV7107
