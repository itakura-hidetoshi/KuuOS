import R85CM
import R85CLSite
open R85CI R85CL R85BE
namespace R85CM
variable {X A Y I Z : Type} {R S T : X → A → Y}
variable (p : Stage R I) (q : Stage S I) (r : Stage T I)

def Fill (face : Z → Data R p.obs) (v : Sections p) :=
  {z : Z // writeIn p (face z) = v}

def pushFace (h : Link p q) (face : Z → Data R p.obs) : Z → Data S q.obs :=
  convertData p q h ∘ face

theorem naturalFace (h : Link p q) (face : Z → Data R p.obs) (z : Z) :
    writeIn q (pushFace p q h face z) = ship p q h (writeIn p (face z)) := by
  unfold ship
  rw [readWrite]
  rfl

def generated (h : Link p q) (face : Z → Data R p.obs) (v : Sections p)
    (a : Fill p face v) : Fill q (pushFace p q h face) (ship p q h v) :=
  ⟨a.val,(naturalFace p q h face a.val).trans (congrArg (ship p q h) a.property)⟩

theorem evidenceFaithful (h : Link p q) (face : Z → Data R p.obs) (v : Sections p) :
    Function.Injective (generated p q h face v) := by
  intro a b e
  apply Subtype.ext
  exact congrArg (fun c : Fill q (pushFace p q h face) (ship p q h v) => c.val) e

theorem obstructionBack (h : Link p q) (face : Z → Data R p.obs) (v : Sections p)
    (e : IsEmpty (Fill q (pushFace p q h face) (ship p q h v))) :
    IsEmpty (Fill p face v) :=
  R85CL.obstruction (H := Fill p face) (K := Fill q (pushFace p q h face))
    (ship p q h) v e (generated p q h face)

theorem obstructionIff (h : Link p q) (inj : Function.Injective (ship p q h))
    (face : Z → Data R p.obs) (v : Sections p) :
    IsEmpty (Fill p face v) ↔ IsEmpty (Fill q (pushFace p q h face) (ship p q h v)) := by
  refine ⟨fun e => ⟨fun a => e.false ⟨a.val,?_⟩⟩,obstructionBack p q h face v⟩
  exact inj ((naturalFace p q h face a.val).symm.trans a.property)

theorem allObstructions (h : Link p q) :
    (∀ face : Unit → Data R p.obs, ∀ v : Sections p, IsEmpty (Fill p face v) →
      IsEmpty (Fill q (pushFace p q h face) (ship p q h v))) ↔
    Function.Injective (ship p q h) := by
  constructor
  · intro keep u v eq
    apply Classical.byContradiction
    intro ne
    let face : Unit → Data R p.obs := fun _ => readOut p u
    have empty : IsEmpty (Fill p face v) :=
      ⟨fun a => ne ((writeRead p u).symm.trans a.property)⟩
    apply (keep face v empty).false
    exact ⟨(),(naturalFace p q h face ()).trans
      ((congrArg (ship p q h) (writeRead p u)).trans eq)⟩
  · exact fun inj face v => (obstructionIff p q h inj face v).mp

theorem faceComp (h : Link p q) (k : Link q r) (face : Z → Data R p.obs) :
    pushFace q r k (pushFace p q h face) =
    pushFace p r (fun x y e => k x y (h x y e)) face := by
  funext z
  have e := congrFun (dynamicComp p q r h k) (writeIn p (face z))
  simp only [Function.comp_apply,ship,readWrite] at e
  have d := congrArg (readOut r) e
  simp only [readWrite] at d
  exact d

theorem routeWitness {f g : Sections p → Sections q} (u : Route p q f) (v : Route p q g)
    (a : Sections p) (face : Z → Data R p.obs) (z : Fill p face a) :
    HEq (⟨z.val,congrArg f z.property⟩ : {w : Z // f (writeIn p (face w)) = f a})
    (⟨z.val,congrArg g z.property⟩ : {w : Z // g (writeIn p (face w)) = g a}) := by
  have e := independent p q u v
  subst g
  rfl

section Memory
variable {M : Type} (step : X → A → X) (out : X → Y)

abbrev States := Quotient (W (R85CL.trace step out) (fun _ => True))

def state (x : X) : States step out := Quotient.mk _ x

theorem stateIff (x y : X) : state step out x = state step out y ↔
    ∀ w, R85CL.trace step out x w = R85CL.trace step out y w := by
  constructor
  · exact fun e w => Quotient.exact e w trivial
  · exact fun e => Quotient.sound (fun w _ => e w)

theorem shift (x y : X) (e : state step out x = state step out y) (a : A) :
    state step out (step x a) = state step out (step y a) :=
  (stateIff step out _ _).mpr (fun w => (stateIff step out x y).mp e (a::w))

theorem capacity (fallback : Y) :
    (∃ save : X → M, ∃ decode : M → List A → Y,
      ∀ x w, decode (save x) w = R85CL.trace step out x w) ↔
    ∃ enc : States step out → M, Function.Injective enc := by
  constructor
  · rintro ⟨save,d⟩
    have k := (controllerIff step out save fallback).mp d
    obtain ⟨code,inj⟩ := codeBound (R85CL.trace step out) (fun _ => True) save
      (fun x y e w _ => k x y e w)
    refine ⟨fun z => (code z).val,?_⟩
    intro x y e
    exact inj x y (Subtype.ext e)
  · rintro ⟨enc,inj⟩
    refine ⟨fun x => enc (state step out x),?_⟩
    apply (controllerIff step out _ fallback).mpr
    exact fun x y e => (stateIff step out x y).mp (inj e)

theorem bitBudget (fallback : Y) (b : Nat) :
    (∃ save : X → Fin (2^b), ∃ decode : Fin (2^b) → List A → Y,
      ∀ x w, decode (save x) w = R85CL.trace step out x w) ↔
    ∃ enc : States step out → Fin (2^b), Function.Injective enc :=
  capacity step out fallback
end Memory
#print axioms naturalFace
#print axioms evidenceFaithful
#print axioms obstructionBack
#print axioms obstructionIff
#print axioms allObstructions
#print axioms faceComp
#print axioms routeWitness
#print axioms stateIff
#print axioms shift
#print axioms capacity
#print axioms bitBudget
end R85CM
