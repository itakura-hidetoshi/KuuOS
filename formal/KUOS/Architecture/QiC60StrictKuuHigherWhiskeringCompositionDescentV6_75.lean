import KUOS.Architecture.QiC60StrictKuuHigherReplacementDescentV6_74

/-! Qi v6.75 R1 candidate. A typed context-closed extension of the actual
native five-cell sequential presentation. The earlier quotient is retained.
The new equations are declared explicitly, not by observer kernels.
No geometric six-cell, faithfulness of the comparison, or identification of
the aligned v6.73 paths in the extended quotient is claimed. -/
namespace KUOS.Architecture.QiC60SharedEdgeV675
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
open KUOS.Architecture.QiC60SharedEdgeV674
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
local notation "Obj" => SelectedV674Obj
local notation "arr" => selectedV674Arrow

def selectedV675PrePref {r s t : Rte} (k : Tri r s) (f g : Tri s t) :
    Obj f g ⥤q Kuu.Raw (Obj (.trans k f) (.trans k g)) where
  obj u := ⟨.precompose k u.val⟩
  map w := arr (.pre k w)

def selectedV675PreRaw {r s t : Rte} (k : Tri r s) (f g : Tri s t) :
    Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj (.trans k f) (.trans k g)) :=
  Paths.lift (selectedV675PrePref k f g)

def selectedV675PostPref {r s t : Rte} (f g : Tri r s) (k : Tri s t) :
    Obj f g ⥤q Kuu.Raw (Obj (.trans f k) (.trans g k)) where
  obj u := ⟨.postcompose u.val k⟩
  map w := arr (.post w k)

def selectedV675PostRaw {r s t : Rte} (f g : Tri r s) (k : Tri s t) :
    Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj (.trans f k) (.trans g k)) :=
  Paths.lift (selectedV675PostPref f g k)

def selectedV675LeftPref {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h) :
    Obj f g ⥤q Kuu.Raw (Obj f h) where
  obj u := ⟨.trans u.val beta₀⟩
  map w := arr (.vcomp w (.refl beta₀))

def selectedV675LeftRaw {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h) :
    Kuu.Raw (Obj f g) ⥤ Kuu.Raw (Obj f h) :=
  Paths.lift (selectedV675LeftPref f g beta₀)

def selectedV675RightPref {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s) :
    Obj g h ⥤q Kuu.Raw (Obj f h) where
  obj u := ⟨.trans alpha₀ u.val⟩
  map w := arr (.vcomp (.refl alpha₀) w)

def selectedV675RightRaw {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s) :
    Kuu.Raw (Obj g h) ⥤ Kuu.Raw (Obj f h) :=
  Paths.lift (selectedV675RightPref alpha₀ h)

/-- Sequential laws, local functoriality, and closure under the four
typed raw context maps. The two orders of vcomp are declared separately. -/
inductive SelectedV675Rel : {r s : Rte} → (f g : Tri r s) →
    {X Y : Obj f g} → Quiver.Path X Y → Quiver.Path X Y → Prop where
  | sequential {r s : Rte} {f g : Tri r s} {X Y : Obj f g}
      {l r' : Quiver.Path X Y} (e : SelectedV674Rel f g l r') :
      SelectedV675Rel f g l r'
  | preId {r s t : Rte} (k : Tri r s) {f g : Tri s t} (alpha : Four f g) :
      SelectedV675Rel (.trans k f) (.trans k g)
        (arr (.pre k (.refl alpha))) (arr (.refl (.precompose k alpha)))
  | preComp {r s t : Rte} (k : Tri r s) {f g : Tri s t} {alpha beta gamma : Four f g}
      (u : Five alpha beta) (v : Five beta gamma) :
      SelectedV675Rel (.trans k f) (.trans k g)
        (arr (.pre k (.trans u v)))
        ((arr (.pre k u)).comp (arr (.pre k v)))
  | preContext {r s t : Rte} (k : Tri r s) {f g : Tri s t} {X Y : Obj f g}
      {l r' : Quiver.Path X Y} (e : SelectedV675Rel f g l r') :
      SelectedV675Rel (.trans k f) (.trans k g)
        ((selectedV675PreRaw k f g).map l)
        ((selectedV675PreRaw k f g).map r')
  | postId {r s t : Rte} {f g : Tri r s} (k : Tri s t) (alpha : Four f g) :
      SelectedV675Rel (.trans f k) (.trans g k)
        (arr (.post (.refl alpha) k)) (arr (.refl (.postcompose alpha k)))
  | postComp {r s t : Rte} {f g : Tri r s} (k : Tri s t) {alpha beta gamma : Four f g}
      (u : Five alpha beta) (v : Five beta gamma) :
      SelectedV675Rel (.trans f k) (.trans g k)
        (arr (.post (.trans u v) k))
        ((arr (.post u k)).comp (arr (.post v k)))
  | postContext {r s t : Rte} {f g : Tri r s} (k : Tri s t) {X Y : Obj f g}
      {l r' : Quiver.Path X Y} (e : SelectedV675Rel f g l r') :
      SelectedV675Rel (.trans f k) (.trans g k)
        ((selectedV675PostRaw f g k).map l)
        ((selectedV675PostRaw f g k).map r')
  | leftId {r s : Rte} {f g h : Tri r s} (beta₀ : Four g h) (alpha : Four f g) :
      SelectedV675Rel f h
        (arr (.vcomp (.refl alpha) (.refl beta₀))) (arr (.refl (.trans alpha beta₀)))
  | leftComp {r s : Rte} {f g h : Tri r s} (beta₀ : Four g h) {alpha beta gamma : Four f g}
      (u : Five alpha beta) (v : Five beta gamma) :
      SelectedV675Rel f h
        (arr (.vcomp (.trans u v) (.refl beta₀)))
        ((arr (.vcomp u (.refl beta₀))).comp (arr (.vcomp v (.refl beta₀))))
  | leftContext {r s : Rte} {f g h : Tri r s} (beta₀ : Four g h) {X Y : Obj f g}
      {l r' : Quiver.Path X Y} (e : SelectedV675Rel f g l r') :
      SelectedV675Rel f h
        ((selectedV675LeftRaw f g beta₀).map l)
        ((selectedV675LeftRaw f g beta₀).map r')
  | rightId {r s : Rte} {f g h : Tri r s} (alpha₀ : Four f g) (alpha : Four g h) :
      SelectedV675Rel f h
        (arr (.vcomp (.refl alpha₀) (.refl alpha))) (arr (.refl (.trans alpha₀ alpha)))
  | rightComp {r s : Rte} {f g h : Tri r s} (alpha₀ : Four f g) {alpha beta gamma : Four g h}
      (u : Five alpha beta) (v : Five beta gamma) :
      SelectedV675Rel f h
        (arr (.vcomp (.refl alpha₀) (.trans u v)))
        ((arr (.vcomp (.refl alpha₀) u)).comp (arr (.vcomp (.refl alpha₀) v)))
  | rightContext {r s : Rte} {f g h : Tri r s} (alpha₀ : Four f g) {X Y : Obj g h}
      {l r' : Quiver.Path X Y} (e : SelectedV675Rel g h l r') :
      SelectedV675Rel f h
        ((selectedV675RightRaw alpha₀ h).map l)
        ((selectedV675RightRaw alpha₀ h).map r')
  | splitLR {r s : Rte} {f g h : Tri r s}
      {alpha alpha' : Four f g} {beta beta' : Four g h}
      (u : Five alpha alpha') (v : Five beta beta') :
      SelectedV675Rel f h (arr (.vcomp u v))
        ((arr (.vcomp u (.refl beta))).comp (arr (.vcomp (.refl alpha') v)))
  | splitRL {r s : Rte} {f g h : Tri r s}
      {alpha alpha' : Four f g} {beta beta' : Four g h}
      (u : Five alpha alpha') (v : Five beta beta') :
      SelectedV675Rel f h (arr (.vcomp u v))
        ((arr (.vcomp (.refl alpha) v)).comp (arr (.vcomp u (.refl beta'))))

def selectedV675Relations {r s : Rte} (f g : Tri r s) :
    Kuu.Relations (Obj f g) :=
  fun {_ _} u v => SelectedV675Rel f g u v

abbrev SelectedV675Space {r s : Rte} (f g : Tri r s) :=
  Kuu.Space (Obj f g) (selectedV675Relations f g)

def selectedV675Project {r s : Rte} (f g : Tri r s) :
    Kuu.Raw (Obj f g) ⥤ SelectedV675Space f g :=
  Kuu.project _ (selectedV675Relations f g)

def selectedV675Step {r s : Rte} {f g : Tri r s} {alpha beta : Four f g}
    (w : Five alpha beta) : (selectedV675Project f g).obj ⟨alpha⟩ ⟶
      (selectedV675Project f g).obj ⟨beta⟩ :=
  (selectedV675Project f g).map (arr w)

theorem selectedV675Exact {r s : Rte} {f g : Tri r s}
    {alpha beta : Four f g} (u v : Five alpha beta) :
    selectedV675Step u = selectedV675Step v ↔
      Kuu.Replaceable (selectedV675Relations f g) (arr u) (arr v) :=
  Kuu.project_exact _ _ _

theorem selectedV675Refl {r s : Rte} {f g : Tri r s} (alpha : Four f g) :
    selectedV675Step (.refl alpha) = 𝟙 ((selectedV675Project f g).obj ⟨alpha⟩) := by
  calc
    _ = (selectedV675Project f g).map
        (Quiver.Path.nil : Quiver.Path (⟨alpha⟩ : Obj f g) ⟨alpha⟩) :=
      Kuu.declared_replacement (selectedV675Relations f g) (.sequential (.ident alpha))
    _ = _ := (selectedV675Project f g).map_id _

theorem selectedV675Comp {r s : Rte} {f g : Tri r s}
    {alpha beta gamma : Four f g} (u : Five alpha beta) (v : Five beta gamma) :
    selectedV675Step (.trans u v) = selectedV675Step u ≫ selectedV675Step v := by
  calc
    _ = (selectedV675Project f g).map ((arr u).comp (arr v)) :=
      Kuu.declared_replacement (selectedV675Relations f g) (.sequential (.compose u v))
    _ = _ := (selectedV675Project f g).map_comp _ _

theorem selectedV675ObserverUnique {r s : Rte} (f g : Tri r s)
    {C : Type uR} [Category.{vR} C] (F : Kuu.Raw (Obj f g) ⥤ C)
    (h : Kuu.Respects (selectedV675Relations f g) F) :
    ∃! G : SelectedV675Space f g ⥤ C, selectedV675Project f g ⋙ G = F :=
  Kuu.observer_existsUnique _ F h

def selectedV675OldToNew {r s : Rte} (f g : Tri r s) :
    SelectedV674Space f g ⥤ SelectedV675Space f g :=
  Kuu.descend _ (selectedV675Project f g) (by
    intro X Y l r' h
    exact Kuu.declared_replacement (selectedV675Relations f g) (.sequential h))

theorem selectedV675PreRespects {r s t : Rte} (k : Tri r s) (f g : Tri s t) :
    Kuu.Respects (selectedV675Relations f g)
      (selectedV675PreRaw k f g ⋙ selectedV675Project (.trans k f) (.trans k g)) := by
  intro X Y l r' h
  exact Kuu.declared_replacement (selectedV675Relations (.trans k f) (.trans k g))
    (.preContext k h)

def selectedV675Pre {r s t : Rte} (k : Tri r s) (f g : Tri s t) :
    SelectedV675Space f g ⥤ SelectedV675Space (.trans k f) (.trans k g) :=
  Kuu.descend _ _ (selectedV675PreRespects k f g)

theorem selectedV675PreStep {r s t : Rte} (k : Tri r s) (f g : Tri s t) {alpha beta : Four f g}
    (w : Five alpha beta) :
    (selectedV675Pre k f g).map (selectedV675Step w) =
      selectedV675Step (.pre k w) := by
  change (selectedV675Project f g ⋙ selectedV675Pre k f g).map (arr w) = _
  rw [show selectedV675Project f g ⋙ selectedV675Pre k f g =
      selectedV675PreRaw k f g ⋙ selectedV675Project (.trans k f) (.trans k g) from Kuu.descend_spec _ _ _]
  change (selectedV675Project (.trans k f) (.trans k g)).map ((selectedV675PreRaw k f g).map (arr w)) = _
  rw [show (selectedV675PreRaw k f g).map (arr w) = arr (.pre k w) from
    Paths.lift_toPath (selectedV675PrePref k f g) w]

theorem selectedV675PostRespects {r s t : Rte} (f g : Tri r s) (k : Tri s t) :
    Kuu.Respects (selectedV675Relations f g)
      (selectedV675PostRaw f g k ⋙ selectedV675Project (.trans f k) (.trans g k)) := by
  intro X Y l r' h
  exact Kuu.declared_replacement (selectedV675Relations (.trans f k) (.trans g k))
    (.postContext k h)

def selectedV675Post {r s t : Rte} (f g : Tri r s) (k : Tri s t) :
    SelectedV675Space f g ⥤ SelectedV675Space (.trans f k) (.trans g k) :=
  Kuu.descend _ _ (selectedV675PostRespects f g k)

theorem selectedV675PostStep {r s t : Rte} (f g : Tri r s) (k : Tri s t) {alpha beta : Four f g}
    (w : Five alpha beta) :
    (selectedV675Post f g k).map (selectedV675Step w) =
      selectedV675Step (.post w k) := by
  change (selectedV675Project f g ⋙ selectedV675Post f g k).map (arr w) = _
  rw [show selectedV675Project f g ⋙ selectedV675Post f g k =
      selectedV675PostRaw f g k ⋙ selectedV675Project (.trans f k) (.trans g k) from Kuu.descend_spec _ _ _]
  change (selectedV675Project (.trans f k) (.trans g k)).map ((selectedV675PostRaw f g k).map (arr w)) = _
  rw [show (selectedV675PostRaw f g k).map (arr w) = arr (.post w k) from
    Paths.lift_toPath (selectedV675PostPref f g k) w]

theorem selectedV675LeftRespects {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h) :
    Kuu.Respects (selectedV675Relations f g)
      (selectedV675LeftRaw f g beta₀ ⋙ selectedV675Project f h) := by
  intro X Y l r' h
  exact Kuu.declared_replacement (selectedV675Relations f h)
    (.leftContext beta₀ h)

def selectedV675Left {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h) :
    SelectedV675Space f g ⥤ SelectedV675Space f h :=
  Kuu.descend _ _ (selectedV675LeftRespects f g beta₀)

theorem selectedV675LeftStep {r s : Rte} (f g : Tri r s) {h : Tri r s} (beta₀ : Four g h) {alpha beta : Four f g}
    (w : Five alpha beta) :
    (selectedV675Left f g beta₀).map (selectedV675Step w) =
      selectedV675Step (.vcomp w (.refl beta₀)) := by
  change (selectedV675Project f g ⋙ selectedV675Left f g beta₀).map (arr w) = _
  rw [show selectedV675Project f g ⋙ selectedV675Left f g beta₀ =
      selectedV675LeftRaw f g beta₀ ⋙ selectedV675Project f h from Kuu.descend_spec _ _ _]
  change (selectedV675Project f h).map ((selectedV675LeftRaw f g beta₀).map (arr w)) = _
  rw [show (selectedV675LeftRaw f g beta₀).map (arr w) = arr (.vcomp w (.refl beta₀)) from
    Paths.lift_toPath (selectedV675LeftPref f g beta₀) w]

theorem selectedV675RightRespects {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s) :
    Kuu.Respects (selectedV675Relations g h)
      (selectedV675RightRaw alpha₀ h ⋙ selectedV675Project f h) := by
  intro X Y l r' h
  exact Kuu.declared_replacement (selectedV675Relations f h)
    (.rightContext alpha₀ h)

def selectedV675Right {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s) :
    SelectedV675Space g h ⥤ SelectedV675Space f h :=
  Kuu.descend _ _ (selectedV675RightRespects alpha₀ h)

theorem selectedV675RightStep {r s : Rte} {f g : Tri r s} (alpha₀ : Four f g) (h : Tri r s) {alpha beta : Four g h}
    (w : Five alpha beta) :
    (selectedV675Right alpha₀ h).map (selectedV675Step w) =
      selectedV675Step (.vcomp (.refl alpha₀) w) := by
  change (selectedV675Project g h ⋙ selectedV675Right alpha₀ h).map (arr w) = _
  rw [show selectedV675Project g h ⋙ selectedV675Right alpha₀ h =
      selectedV675RightRaw alpha₀ h ⋙ selectedV675Project f h from Kuu.descend_spec _ _ _]
  change (selectedV675Project f h).map ((selectedV675RightRaw alpha₀ h).map (arr w)) = _
  rw [show (selectedV675RightRaw alpha₀ h).map (arr w) = arr (.vcomp (.refl alpha₀) w) from
    Paths.lift_toPath (selectedV675RightPref alpha₀ h) w]

theorem selectedV675SplitLR {r s : Rte} {f g h : Tri r s}
    {alpha alpha' : Four f g} {beta beta' : Four g h}
    (u : Five alpha alpha') (v : Five beta beta') :
    selectedV675Step (.vcomp u v) =
      selectedV675Step (.vcomp u (.refl beta)) ≫ selectedV675Step (.vcomp (.refl alpha') v) := by
  calc
    _ = (selectedV675Project f h).map
        ((arr (.vcomp u (.refl beta))).comp (arr (.vcomp (.refl alpha') v))) :=
      Kuu.declared_replacement (selectedV675Relations f h) (.splitLR u v)
    _ = _ := (selectedV675Project f h).map_comp _ _

theorem selectedV675SplitRL {r s : Rte} {f g h : Tri r s}
    {alpha alpha' : Four f g} {beta beta' : Four g h}
    (u : Five alpha alpha') (v : Five beta beta') :
    selectedV675Step (.vcomp u v) =
      selectedV675Step (.vcomp (.refl alpha) v) ≫ selectedV675Step (.vcomp u (.refl beta')) := by
  calc
    _ = (selectedV675Project f h).map
        ((arr (.vcomp (.refl alpha) v)).comp (arr (.vcomp u (.refl beta')))) :=
      Kuu.declared_replacement (selectedV675Relations f h) (.splitRL u v)
    _ = _ := (selectedV675Project f h).map_comp _ _

theorem selectedV675MiddleFour {r s : Rte} {f g h : Tri r s}
    {alpha alpha' : Four f g} {beta beta' : Four g h}
    (u : Five alpha alpha') (v : Five beta beta') :
    selectedV675Step (.vcomp u (.refl beta)) ≫ selectedV675Step (.vcomp (.refl alpha') v) =
      selectedV675Step (.vcomp (.refl alpha) v) ≫ selectedV675Step (.vcomp u (.refl beta')) :=
  (selectedV675SplitLR u v).symm.trans (selectedV675SplitRL u v)

/-- The old quotient fails to preserve identity under these raw contexts. -/
theorem selectedV675OldPreObstruction {r s t : Rte} (k : Tri r s)
    {f g : Tri s t} (alpha : Four f g) :
    selectedV674Step (.pre k (.refl alpha)) ≠
      selectedV674Step (.refl (.precompose k alpha)) := by
  intro h
  have q := selectedV674Weight_sound _ _ h
  change (1 : Nat) = 0 at q
  exact (by decide : (1 : Nat) ≠ 0) q

theorem selectedV675OldPostObstruction {r s t : Rte} {f g : Tri r s}
    (alpha : Four f g) (k : Tri s t) :
    selectedV674Step (.post (.refl alpha) k) ≠
      selectedV674Step (.refl (.postcompose alpha k)) := by
  intro h
  have q := selectedV674Weight_sound _ _ h
  change (1 : Nat) = 0 at q
  exact (by decide : (1 : Nat) ≠ 0) q

theorem selectedV675PreIdentity {r s t : Rte} (k : Tri r s)
    {f g : Tri s t} (alpha : Four f g) :
    selectedV675Step (.pre k (.refl alpha)) =
      selectedV675Step (.refl (.precompose k alpha)) :=
  Kuu.declared_replacement (selectedV675Relations (.trans k f) (.trans k g)) (.preId k alpha)

theorem selectedV675PostIdentity {r s t : Rte} {f g : Tri r s}
    (alpha : Four f g) (k : Tri s t) :
    selectedV675Step (.post (.refl alpha) k) =
      selectedV675Step (.refl (.postcompose alpha k)) :=
  Kuu.declared_replacement (selectedV675Relations (.trans f k) (.trans g k)) (.postId k alpha)

#print axioms selectedV675PrePref
#print axioms selectedV675PreRaw
#print axioms selectedV675PostPref
#print axioms selectedV675PostRaw
#print axioms selectedV675LeftPref
#print axioms selectedV675LeftRaw
#print axioms selectedV675RightPref
#print axioms selectedV675RightRaw
#print axioms SelectedV675Rel
#print axioms selectedV675Relations
#print axioms SelectedV675Space
#print axioms selectedV675Project
#print axioms selectedV675Step
#print axioms selectedV675Exact
#print axioms selectedV675Refl
#print axioms selectedV675Comp
#print axioms selectedV675ObserverUnique
#print axioms selectedV675OldToNew
#print axioms selectedV675PreRespects
#print axioms selectedV675Pre
#print axioms selectedV675PreStep
#print axioms selectedV675PostRespects
#print axioms selectedV675Post
#print axioms selectedV675PostStep
#print axioms selectedV675LeftRespects
#print axioms selectedV675Left
#print axioms selectedV675LeftStep
#print axioms selectedV675RightRespects
#print axioms selectedV675Right
#print axioms selectedV675RightStep
#print axioms selectedV675SplitLR
#print axioms selectedV675SplitRL
#print axioms selectedV675MiddleFour
#print axioms selectedV675OldPreObstruction
#print axioms selectedV675OldPostObstruction
#print axioms selectedV675PreIdentity
#print axioms selectedV675PostIdentity
end Native
end
end KUOS.Architecture.QiC60SharedEdgeV675
