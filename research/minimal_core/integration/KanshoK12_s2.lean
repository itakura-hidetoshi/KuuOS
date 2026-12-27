import K11Site
open CategoryTheory Opposite KanshoK4 K7Site K9Site
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV126 (observe stackification)
open Kuu.F112.Physical (Polygon)
namespace K12Site
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 96000000
set_option maxRecDepth 32768
set_option backward.isDefEq.respectTransparency false

-- A one-object category. Morphisms retain a separate transition at each key.
structure Point (K T : Type) : Type where
  star ::

instance {K T : Type} : Category.{0} (Point K T) where
  Hom _ _ := K → Option T → Option T
  id _ := fun _ x => x
  comp f g := fun k x => g k (f k x)
  id_comp _ := rfl
  comp_id _ := rfl
  assoc _ _ _ := rfl

variable {X : Type} (D : X → X → Prop) (T : Type)
abbrev Node (B : Set X) := Point (K10Site.Key D B) T

def trim {B C : Set X} (i : C ⟶ B) : Node D T B ⥤ Node D T C where
  obj _ := .star
  map f := fun k => f (K10Site.send D i k)
  map_id _ := rfl
  map_comp _ _ := rfl

def diagram : (Set X)ᵒᵖ ⥤ Cat.{0,0} where
  obj B := Cat.of (Node D T B.unop)
  map f := (trim D T f.unop).toCatHom
  map_id _ := rfl
  map_comp _ _ := rfl

def system := (diagram D T).toPseudofunctor'

variable (s : KanshoK3.Env) (r : Polygon)
abbrev space := system (demand s r) T
abbrev topPoint : (space T s r).obj ⟨op (Set.univ : Set (Paths s r))⟩ := Point.star

theorem charted : Charted s r (space T s r) := by
  intro B a b
  exact ⟨{ Value := fun _ => Option T → Option T
           read := fun _ => Equiv.refl _
           restrict := fun _ _ _ => rfl }⟩

theorem pre : (space T s r).IsPrestack (generatedJ s r) :=
  direct s r _ (charted T s r)

theorem complete : ((stackification (generatedJ s r)).obj (space T s r)).val.IsStack
    (generatedJ s r) := K8Site.repairedStack s r _

def write (i : T) : topPoint T s r ⟶ topPoint T s r :=
  fun _ _ => some i

def read (x : Paths s r) (f : topPoint T s r ⟶ topPoint T s r) : Option T :=
  f ⟨(x,x),Or.inl rfl,Set.mem_univ _,Set.mem_univ _⟩ none

theorem recover (x : Paths s r) (i : T) : read T s r x (write T s r i) = some i := rfl

theorem faithful (x : Paths s r) : Function.Injective (write T s r) := by
  intro i j h
  exact Option.some.inj (congrArg (read T s r x) h)

theorem retained (x : Paths s r) :
    Function.Injective (fun i => (observe (generatedJ s r) (space T s r)
      (Set.univ : Set (Paths s r))).map (write T s r i)) :=
  K11Site.retain s r _ _ (charted T s r) (faithful T s r x)

theorem noUndo (x : Paths s r) (i : T) :
    ¬ ∃ g : topPoint T s r ⟶ topPoint T s r, write T s r i ≫ g = 𝟙 _ := by
  rintro ⟨g,h⟩
  let k : K10Site.Key (demand s r) (Set.univ : Set (Paths s r)) :=
    ⟨(x,x),Or.inl rfl,Set.mem_univ _,Set.mem_univ _⟩
  have a := congrArg (fun f : topPoint T s r ⟶ topPoint T s r => f k none) h
  have b := congrArg (fun f : topPoint T s r ⟶ topPoint T s r => f k (some i)) h
  change g k (some i) = none at a
  change g k (some i) = some i at b
  have impossible : (none : Option T) = some i := a.symm.trans b
  cases impossible

theorem irreversible (x : Paths s r) (i : T) :
    ¬ IsIso ((observe (generatedJ s r) (space T s r)
      (Set.univ : Set (Paths s r))).map (write T s r i)) := by
  apply retainNonIso s r _ (charted T s r) _ _
  intro h
  letI := h
  exact noUndo T s r x i ⟨inv _,IsIso.hom_inv_id _⟩
end
end K12Site

#print axioms K12Site.charted
#print axioms K12Site.pre
#print axioms K12Site.complete
#print axioms K12Site.recover
#print axioms K12Site.faithful
#print axioms K12Site.retained
#print axioms K12Site.noUndo
#print axioms K12Site.irreversible
