import K9Site
import Mathlib.CategoryTheory.Bicategory.Functor.LocallyDiscrete
open CategoryTheory Opposite R85CFSite KanshoK4 K7Site K9Site
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical (Polygon)
namespace K10Site
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 32000000
set_option maxRecDepth 16384
set_option backward.isDefEq.respectTransparency false
variable {X : Type} (D : X → X → Prop)
abbrev Key (B : Set X) := {q : X × X // D q.1 q.2 ∧ q.1 ∈ B ∧ q.2 ∈ B}
def send {B C : Set X} (i : C ⟶ B) (q : Key D C) : Key D B :=
  ⟨q.val,q.property.1,leOfHom i q.property.2.1,leOfHom i q.property.2.2⟩

def trim {B C : Set X} (i : C ⟶ B) : Set (Key D B) ⥤ Set (Key D C) where
  obj a := {q | send D i q ∈ a}
  map {a b} f := homOfLE (show {q | send D i q ∈ a} ≤ {q | send D i q ∈ b} from by
    intro q h
    have sub : a ⊆ b := leOfHom f
    exact @sub (send D i q) h)
  map_id _ := Subsingleton.elim _ _
  map_comp _ _ := Subsingleton.elim _ _

def diagram : (Set X)ᵒᵖ ⥤ Cat.{0,0} where
  obj B := Cat.of (Set (Key D B.unop))
  map f := (trim D f.unop).toCatHom
  map_id _ := rfl
  map_comp _ _ := rfl

def system := (diagram D).toPseudofunctor'

variable (B : Set X) (a b : Set (Key D B))

abbrev homs : (Over B)ᵒᵖ ⥤ Type :=
  let a0 : (system D).obj ⟨op B⟩ := a
  let b0 : (system D).obj ⟨op B⟩ := b
  (system D).presheafHom a0 b0

def Cell (q : X × X) := PLift (∀ z : Key D B, z.val = q → z ∈ a → z ∈ b)
instance cellUnique (q : X × X) : Subsingleton (Cell D B a b q) := by
  constructor
  intro x y
  cases x
  cases y
  rfl

def localEquiv (V : Over B) :
    ((trim D V.hom).obj a ⟶ (trim D V.hom).obj b) ≃
      ((q : At D V) → Cell D B a b q.val) where
  toFun f q := ⟨by
    intro z eq k
    have same : z = send D V.hom q := Subtype.ext eq
    rw [same] at k ⊢
    have sub : (trim D V.hom).obj a ⊆ (trim D V.hom).obj b := leOfHom f
    exact @sub q k⟩
  invFun w := homOfLE (by
    intro q k
    exact (w q).down (send D V.hom q) rfl k)
  left_inv _ := Subsingleton.elim _ _
  right_inv _ := Subsingleton.elim _ _

def build : Coordinates D (homs D B a b) where
  Value := Cell D B a b
  read := localEquiv D B a b
  restrict _ _ _ := Subsingleton.elim _ _

variable (s : KanshoK3.Env) (r : Polygon)

theorem generated : Charted s r (system (demand s r)) := by
  intro U x y
  exact ⟨build (demand s r) U x y⟩

theorem prestack : (system (demand s r)).IsPrestack (generatedJ s r) :=
  direct s r _ (generated s r)

theorem preserve (U : Set (Paths s r))
    {x y : (system (demand s r)).obj ⟨op U⟩} (f : x ⟶ y) (bad : ¬ IsIso f) :
    ¬ IsIso ((KUOS.Architecture.DependentOriginationEtaV126.observe
      (generatedJ s r) (system (demand s r)) U).map f) :=
  retainNonIso s r _ (generated s r) U f bad

theorem noReturn {U : Set (Paths s r)} (q : Key (demand s r) U) :
    ¬ Nonempty ((Set.univ : Set (Key (demand s r) U)) ⟶ (∅ : Set (Key (demand s r) U))) := by
  rintro ⟨f⟩
  exact (show q ∈ (∅ : Set (Key (demand s r) U)) from leOfHom f (Set.mem_univ q))

theorem actualKey (x : Paths s r) :
    Nonempty (Key (demand s r) (Set.univ : Set (Paths s r))) :=
  ⟨⟨(x,x),Or.inl rfl,Set.mem_univ _,Set.mem_univ _⟩⟩

theorem strictExtension (x : Paths s r) :
    ∃ f : (∅ : Set (Key (demand s r) (Set.univ : Set (Paths s r)))) ⟶ Set.univ,
      ¬ IsIso f := by
  obtain ⟨q⟩ := actualKey s r x
  let f : (∅ : Set (Key (demand s r) (Set.univ : Set (Paths s r)))) ⟶ Set.univ :=
    homOfLE (Set.empty_subset _)
  refine ⟨f,?_⟩
  intro h
  letI := h
  exact noReturn s r q ⟨inv f⟩
end
end K10Site
#print axioms K10Site.generated
#print axioms K10Site.prestack
#print axioms K10Site.preserve
#print axioms K10Site.noReturn
#print axioms K10Site.actualKey
#print axioms K10Site.strictExtension
