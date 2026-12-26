import R85CMSite
import R85CN
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.EquivFin
open R85CI R85CL R85CM
namespace R85CN
variable {X A Y I : Type} {R S : X → A → Y}
variable (p : Stage R I) (q : Stage S I)

noncomputable def boundary (H : Sections p → Type) (z : Sigma H) : Data R p.obs :=
  readOut p z.1

theorem boundaryLaw (H : Sections p → Type) (z : Sigma H) :
    writeIn p (boundary p H z) = z.1 := writeRead p z.1

def pack (H : Sections p → Type) (x : Sections p) (a : H x) :
    Fill p (boundary p H) x := ⟨⟨x,a⟩,writeRead p x⟩

def unpack (H : Sections p → Type) (x : Sections p) (w : Fill p (boundary p H) x) : H x :=
  Eq.mp (congrArg H ((boundaryLaw p H w.val).symm.trans w.property)) w.val.2

def representation (H : Sections p → Type) (x : Sections p) :
    H x ≃ Fill p (boundary p H) x where
  toFun := pack p H x
  invFun := unpack p H x
  left_inv := by intro a; rfl
  right_inv := by
    rintro ⟨⟨y,a⟩,e⟩
    have eq : y = x := (writeRead p y).symm.trans e
    subst y
    rfl

noncomputable def induced (h : Link p q) (H : Sections p → Type) (x : Sections p) (a : H x) :
    Fill q (pushFace p q h (boundary p H)) (ship p q h x) :=
  generated p q h (boundary p H) x (pack p H x a)

theorem faithful (h : Link p q) (H : Sections p → Type) (x : Sections p) :
    Function.Injective (induced p q h H x) := by
  intro a b e
  apply (representation p H x).injective
  exact evidenceFaithful p q h (boundary p H) x e

theorem universalEmpty (h : Link p q) :
    (∀ H : Sections p → Type, ∀ x, IsEmpty (H x) →
      IsEmpty (Fill q (pushFace p q h (boundary p H)) (ship p q h x))) ↔
    Function.Injective (ship p q h) := by
  constructor
  · intro keep x y eq
    apply Classical.byContradiction
    intro ne
    let H : Sections p → Type := fun v => { _a : Unit // x = v }
    have empty : IsEmpty (H y) := ⟨fun a => ne a.property⟩
    apply (keep H y empty).false
    let z : Sigma H := ⟨x,(),rfl⟩
    exact ⟨z,(naturalFace p q h (boundary p H) z).trans
      ((congrArg (ship p q h) (boundaryLaw p H z)).trans eq)⟩
  · intro inj H x empty
    apply (obstructionIff p q h inj (boundary p H) x).mp
    exact ⟨fun a => empty.false ((representation p H x).symm a)⟩

theorem reflectEmpty (h : Link p q) (H : Sections p → Type) (x : Sections p)
    (e : IsEmpty (Fill q (pushFace p q h (boundary p H)) (ship p q h x))) :
    IsEmpty (H x) := ⟨fun a => e.false (induced p q h H x a)⟩

section Memory
variable (step : X → A → X) (out : X → Bool)

def test (w : List A) (s : States step out) : Bool :=
  Quotient.liftOn s (fun x => R85CL.trace step out x w)
    (by
      intro x y h
      change ∀ u : List A, True → R85CL.trace step out x u = R85CL.trace step out y u at h
      exact h w trivial)

theorem separate (s t : States step out) (e : ∀ w, test step out w s = test step out w t) :
    s = t := by
  revert e
  refine Quotient.inductionOn₂ s t ?_
  intro x y same
  exact (stateIff step out x y).mpr same

theorem finiteIff :
    Finite (States step out) ↔
      ∃ (J : Type) (_ : Finite J) (words : J → List A),
        Function.Injective (fun s : States step out => fun j => test step out (words j) s) := by
  classical
  constructor
  · intro fin
    letI : Finite (States step out) := fin
    letI : Fintype (States step out) := Fintype.ofFinite _
    have pick (s t : States step out) :
        ∃ w, test step out w s = test step out w t → s = t := by
      by_cases e : s = t
      · exact ⟨[],fun _ => e⟩
      apply Classical.byContradiction
      intro n
      exact e (separate step out s t (fun w => Classical.byContradiction
        (fun bad => n ⟨w,fun eq => False.elim (bad eq)⟩)))
    refine ⟨States step out × States step out,inferInstance,
      fun j => Classical.choose (pick j.1 j.2),?_⟩
    intro s t eq
    exact Classical.choose_spec (pick s t) (congrFun eq (s,t))
  · rintro ⟨J,fin,words,inj⟩
    letI : Finite J := fin
    letI : Fintype J := Fintype.ofFinite _
    exact Finite.of_injective _ inj

theorem refineTests {J K : Type} (w : J → List A) (more : K → List A)
    (x y : X) (d : ∃ j, R85CL.trace step out x (w j) ≠ R85CL.trace step out y (w j)) :
    (fun i => R85CL.trace step out x (Sum.elim w more i)) ≠
    (fun i => R85CL.trace step out y (Sum.elim w more i)) := by
  obtain ⟨j,n⟩ := d
  exact fun e => n (congrFun e (.inl j))

theorem boundedIff :
    Finite (States step out) ↔
      ∃ (M : Type) (_ : Finite M) (save : X → M) (decode : M → List A → Bool),
        ∀ x w, decode (save x) w = R85CL.trace step out x w := by
  constructor
  · intro fin
    obtain ⟨save,decode,h⟩ := (capacity (M := States step out) step out false).mpr
      ⟨id,fun _ _ e => e⟩
    exact ⟨States step out,fin,save,decode,h⟩
  · rintro ⟨M,fin,save,decode,h⟩
    letI : Finite M := fin
    obtain ⟨enc,inj⟩ := (capacity (M := M) step out false).mp ⟨save,decode,h⟩
    exact Finite.of_injective enc inj
end Memory
#print axioms boundaryLaw
#print axioms representation
#print axioms faithful
#print axioms universalEmpty
#print axioms reflectEmpty
#print axioms separate
#print axioms finiteIff
#print axioms refineTests
#print axioms boundedIff
end R85CN
