import KUOS.Architecture.QiC60StrictKuuHigherWitnessPathCoherenceV6_73
import Kuu.Strict
import Mathlib.CategoryTheory.SingleObj

/-! Qi v6.74 R1 bounded authored candidate, not certified.
The actual native four-cells are objects and actual five-cells are arrows
of a new local presentation over each fixed lower boundary. Only the
sequential identity and composition laws are declared. Raw witnesses
remain available. No identification by an observer kernel, no six-cell
filler, no inverse or higher interchange relation is assumed. -/
namespace KUOS.Architecture.QiC60SharedEdgeV674
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe uD vD uE vE uR vR

section Native
variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)

structure SelectedV674Obj {r s : Rte} (f g : Tri r s) where
  val : Four f g

instance selectedV674Quiver {r s : Rte} (f g : Tri r s) :
    Quiver (SelectedV674Obj f g) where
  Hom x y := Five x.val y.val

def selectedV674Arrow {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    Quiver.Path (⟨alpha⟩ : SelectedV674Obj f g) ⟨beta⟩ :=
  Quiver.Hom.toPath w

/-- The only declared relations are the old sequential structural laws.
In particular the two interchange naturality routes are NOT declared equal. -/
inductive SelectedV674Rel {r s : Rte} (f g : Tri r s) :
    {x y : SelectedV674Obj f g} → Quiver.Path x y → Quiver.Path x y → Prop where
  | ident (alpha : Four f g) : SelectedV674Rel f g
      (selectedV674Arrow (.refl alpha))
      (Quiver.Path.nil : Quiver.Path (⟨alpha⟩ : SelectedV674Obj f g) ⟨alpha⟩)
  | compose {alpha beta gamma : Four f g}
      (u : Five alpha beta) (v : Five beta gamma) :
      SelectedV674Rel f g (selectedV674Arrow (.trans u v))
        ((selectedV674Arrow u).comp (selectedV674Arrow v))

def selectedV674Relations {r s : Rte} (f g : Tri r s) :
    Kuu.Relations (SelectedV674Obj f g) :=
  fun {_ _} u v => SelectedV674Rel f g u v

abbrev SelectedV674Space {r s : Rte} (f g : Tri r s) :=
  Kuu.Space (SelectedV674Obj f g) (selectedV674Relations f g)

def selectedV674Project {r s : Rte} (f g : Tri r s) :
    Kuu.Raw (SelectedV674Obj f g) ⥤ SelectedV674Space f g :=
  Kuu.project _ (selectedV674Relations f g)

def selectedV674Step {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV674Project f g).obj ⟨alpha⟩ ⟶
      (selectedV674Project f g).obj ⟨beta⟩ :=
  (selectedV674Project f g).map (selectedV674Arrow w)

theorem selectedV674Step_refl {r s : Rte} {f g : Tri r s}
    (alpha : Four f g) :
    selectedV674Step (NativeV621Five.refl alpha) = 𝟙 ((selectedV674Project f g).obj ⟨alpha⟩) := by
  calc
    _ = (selectedV674Project f g).map
        (Quiver.Path.nil : Quiver.Path (⟨alpha⟩ : SelectedV674Obj f g) ⟨alpha⟩) :=
      Kuu.declared_replacement (selectedV674Relations f g) (.ident alpha)
    _ = _ := (selectedV674Project f g).map_id _

theorem selectedV674Step_comp {r s : Rte} {f g : Tri r s}
    {alpha beta gamma : Four f g} (u : Five alpha beta) (v : Five beta gamma) :
    selectedV674Step (.trans u v) = selectedV674Step u ≫ selectedV674Step v := by
  calc
    _ = (selectedV674Project f g).map ((selectedV674Arrow u).comp (selectedV674Arrow v)) :=
      Kuu.declared_replacement (selectedV674Relations f g) (.compose u v)
    _ = _ := (selectedV674Project f g).map_comp _ _

theorem selectedV674Step_exact {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (u v : Five alpha beta) :
    selectedV674Step u = selectedV674Step v ↔
      Kuu.Replaceable (selectedV674Relations f g) (selectedV674Arrow u) (selectedV674Arrow v) :=
  Kuu.project_exact (selectedV674Relations f g) _ _

theorem selectedV674Step_assoc {r s : Rte} {f g : Tri r s}
    {alpha beta gamma delta : Four f g}
    (u : Five alpha beta) (v : Five beta gamma) (w : Five gamma delta) :
    selectedV674Step (.trans (.trans u v) w) = selectedV674Step (.trans u (.trans v w)) := by
  simp only [selectedV674Step_comp, Category.assoc]

theorem selectedV674ObserverUnique {r s : Rte} (f g : Tri r s)
    {C : Type uR} [Category.{vR} C]
    (F : Kuu.Raw (SelectedV674Obj f g) ⥤ C)
    (h : Kuu.Respects (selectedV674Relations f g) F) :
    ∃! G : SelectedV674Space f g ⥤ C, selectedV674Project f g ⋙ G = F :=
  Kuu.observer_existsUnique _ F h

/-- Sequential non-identity leaf count. Atomic higher constructors are
not expanded. It is a sound observer, not a definition of replacement. -/
def selectedV674Weight {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) : Nat :=
  match w with
  | .refl _ => 0
  | .trans u v => selectedV674Weight u + selectedV674Weight v
  | _ => 1
termination_by structural w

def selectedV674WeightPrefunctor {r s : Rte} (f g : Tri r s) :
    SelectedV674Obj f g ⥤q SingleObj (Multiplicative Nat)ᵐᵒᵖ where
  obj _ := SingleObj.star _
  map w := MulOpposite.op (Multiplicative.ofAdd (selectedV674Weight w))

def selectedV674RawWeight {r s : Rte} (f g : Tri r s) :
    Kuu.Raw (SelectedV674Obj f g) ⥤ SingleObj (Multiplicative Nat)ᵐᵒᵖ :=
  Paths.lift (selectedV674WeightPrefunctor f g)

theorem selectedV674RawWeight_arrow {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV674RawWeight f g).map (selectedV674Arrow w) =
      MulOpposite.op (Multiplicative.ofAdd (selectedV674Weight w)) :=
  Paths.lift_toPath (selectedV674WeightPrefunctor f g) w

theorem selectedV674WeightRespects {r s : Rte} (f g : Tri r s) :
    Kuu.Respects (selectedV674Relations f g) (selectedV674RawWeight f g) := by
  intro x y l r h
  cases h with
  | ident alpha =>
      rw [selectedV674RawWeight_arrow]
      rfl
  | compose u v =>
      change (selectedV674RawWeight f g).map (selectedV674Arrow (.trans u v)) =
        (selectedV674RawWeight f g).map (selectedV674Arrow u ≫ selectedV674Arrow v)
      simp only [Functor.map_comp, selectedV674RawWeight_arrow] <;> rfl

def selectedV674WeightObserver {r s : Rte} (f g : Tri r s) :
    SelectedV674Space f g ⥤ SingleObj (Multiplicative Nat)ᵐᵒᵖ :=
  Kuu.descend _ (selectedV674RawWeight f g) (selectedV674WeightRespects f g)

theorem selectedV674Weight_step {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (w : Five alpha beta) :
    (selectedV674WeightObserver f g).map (selectedV674Step w) =
      MulOpposite.op (Multiplicative.ofAdd (selectedV674Weight w)) := by
  change (selectedV674Project f g ⋙ selectedV674WeightObserver f g).map
      (selectedV674Arrow w) = _
  rw [show selectedV674Project f g ⋙ selectedV674WeightObserver f g =
      selectedV674RawWeight f g from Kuu.descend_spec _ _ _]
  exact selectedV674RawWeight_arrow w

theorem selectedV674Weight_sound {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (u v : Five alpha beta)
    (h : selectedV674Step u = selectedV674Step v) :
    selectedV674Weight u = selectedV674Weight v := by
  have k := congrArg (fun z => (selectedV674WeightObserver f g).map z) h
  change (selectedV674WeightObserver f g).map (selectedV674Step u) =
    (selectedV674WeightObserver f g).map (selectedV674Step v) at k
  rw [selectedV674Weight_step, selectedV674Weight_step] at k
  exact congrArg (fun z : (Multiplicative Nat)ᵐᵒᵖ =>
    Multiplicative.toAdd (MulOpposite.unop z)) k

end Native

variable {a b c : Fin 9}

/-- The two genuine v6.73 routes need not be equated even in the
minimal strict sequential quotient. This is not a geometric no-six-cell theorem. -/
theorem selectedV674InterchangeStillDistinct
    {F G K : SelectedV665Receiver a b} {H I L : SelectedV665Receiver b c}
    {A : SelectedV671Steps F} {B : SelectedV671Steps G} {E : SelectedV671Steps K}
    {C : SelectedV671Steps H} {D : SelectedV671Steps I} {J : SelectedV671Steps L}
    (W : SelectedV671Witnessed A B) (W' : SelectedV671Witnessed B E)
    (V : SelectedV671Witnessed C D) (V' : SelectedV671Witnessed D J)
    (g : SelectedV658Generator) (q : SelectedV623Flag) :
    selectedV674Step (selectedV673PathLeft W W' V V' g q) ≠
      selectedV674Step (selectedV673PathRight W W' V V' g q) := by
  intro h
  have k := selectedV674Weight_sound _ _ h
  change (9 : Nat) = 6 at k
  exact (by decide : (9 : Nat) ≠ 6) k

#print axioms SelectedV674Obj
#print axioms selectedV674Quiver
#print axioms selectedV674Arrow
#print axioms SelectedV674Rel
#print axioms selectedV674Relations
#print axioms SelectedV674Space
#print axioms selectedV674Project
#print axioms selectedV674Step
#print axioms selectedV674Step_refl
#print axioms selectedV674Step_comp
#print axioms selectedV674Step_exact
#print axioms selectedV674Step_assoc
#print axioms selectedV674ObserverUnique
#print axioms selectedV674Weight
#print axioms selectedV674WeightPrefunctor
#print axioms selectedV674RawWeight
#print axioms selectedV674RawWeight_arrow
#print axioms selectedV674WeightRespects
#print axioms selectedV674WeightObserver
#print axioms selectedV674Weight_step
#print axioms selectedV674Weight_sound
#print axioms selectedV674InterchangeStillDistinct
end
end KUOS.Architecture.QiC60SharedEdgeV674
