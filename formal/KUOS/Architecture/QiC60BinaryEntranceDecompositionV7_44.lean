import KUOS.Architecture.QiC60AtomicEntrancesV7_43

/-! Binary path and flag decompositions of atomic genuine entrances.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV744
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV698
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV743
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

section Costructured
variable {C E : Type} [Category.{0} C] [Category.{0} E]
variable (S : C ⥤ E) (T : E)
variable {X Y : CostructuredArrow S T} {Z : C}
variable (f : X ⟶ Y) (u : X.left ⟶ Z) (v : Z ⟶ Y.left)
variable (h : u ≫ v = f.left)

def selectedV744Middle : CostructuredArrow S T :=
  CostructuredArrow.mk (S.map v ≫ Y.hom)

def selectedV744First : X ⟶ selectedV744Middle S T v :=
  CostructuredArrow.homMk u (by
    change S.map u ≫ (S.map v ≫ Y.hom) = X.hom
    rw [← Category.assoc, ← S.map_comp, h]
    exact CostructuredArrow.w f)

def selectedV744Second : selectedV744Middle S T v ⟶ Y :=
  CostructuredArrow.homMk' Y v

theorem selectedV744Comp :
    selectedV744First S T f u v h ≫ selectedV744Second S T v = f := by
  apply CostructuredArrow.hom_ext
  exact h

theorem selectedV744Iso {P Q : CostructuredArrow S T} (g : P ⟶ Q) :
    IsIso g ↔ IsIso g.left := by
  constructor
  · intro hg
    letI := hg
    exact (CostructuredArrow.proj S T).map_isIso g
  · intro hg
    letI := hg
    let i : P ≅ Q := CostructuredArrow.isoMk (asIso g.left) (CostructuredArrow.w g)
    have he : g = i.hom := CostructuredArrow.hom_ext _ _ rfl
    rw [he]
    infer_instance

theorem selectedV744AtomicSplit
    (h : u ≫ v = f.left)
    (atom : ¬ IsIso f ∧ ∀ (W : CostructuredArrow S T) (a : X ⟶ W) (b : W ⟶ Y),
      a ≫ b = f → IsIso a ∨ IsIso b) :
    IsIso u ∨ IsIso v := by
  have q := atom.2 (selectedV744Middle S T v)
    (selectedV744First S T f u v h) (selectedV744Second S T v)
    (selectedV744Comp S T f u v h)
  exact q.imp ((selectedV744Iso S T _).mp) ((selectedV744Iso S T _).mp)

theorem selectedV744Underlying
    (atom : ¬ IsIso f ∧ ∀ (W : CostructuredArrow S T) (a : X ⟶ W) (b : W ⟶ Y),
      a ≫ b = f → IsIso a ∨ IsIso b) :
    ¬ IsIso f.left ∧ ∀ (W : C) (a : X.left ⟶ W) (b : W ⟶ Y.left),
      a ≫ b = f.left → IsIso a ∨ IsIso b := by
  refine ⟨fun hf => atom.1 ((selectedV744Iso S T f).mpr hf),?_⟩
  intro W a b hab
  exact selectedV744AtomicSplit S T f a b hab atom

theorem selectedV744Exchange {M W : CostructuredArrow S T}
    {a : X ⟶ M} {b : X ⟶ W} {c : M ⟶ Y} {d : W ⟶ Y}
    (e : a.left ≫ c.left = b.left ≫ d.left) : a ≫ c = b ≫ d :=
  CostructuredArrow.hom_ext _ _ e
end Costructured

section Paths
variable {a b : Fin 9}
variable {A B U : SelectedV688Vertex a b}
variable (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "H₂" => selectedV688GlobalH

theorem selectedV744Path {p : Quiver.Path A U} {q : Quiver.Path U B}
    {x x' : selectedV688Fibre H₂ p} {y y' : selectedV688Fibre H₂ q}
    (f : x ⟶ x') (g : y ⟶ y')
    (r : (R₂).obj ((selectedV688Compose H₂ A U B).obj
      (⟨p,x'⟩,⟨q,y'⟩)) ⟶ D)
    (atom : selectedV743Atom A B D
      (CostructuredArrow.homMk' (CostructuredArrow.mk r)
        (selectedV698Cut H₂ p q x x' y y' (f,g)))) :
    IsIso f ∨ IsIso g := by
  let F := selectedV698Cut H₂ p q x x' y y' (f,g)
  let l := selectedV698Cut H₂ p q x x' y y (f,𝟙 y)
  let k := selectedV698Cut H₂ p q x' x' y y' (𝟙 x',g)
  have hlk : l ≫ k = F := by
    dsimp [l,k,F]
    rw [selectedV698Horizontal, selectedV698Horizontal, selectedV698Horizontal]
    change selectedV689Horizontal H₂ (selectedV689FibreMap H₂ p f) (𝟙 _) ≫
        selectedV689Horizontal H₂ (𝟙 _) (selectedV689FibreMap H₂ q g) =
      selectedV689Horizontal H₂ (selectedV689FibreMap H₂ p f)
        (selectedV689FibreMap H₂ q g)
    simpa only [Category.comp_id, Category.id_comp] using
      (selectedV689Interchange H₂
        (selectedV689FibreMap H₂ p f) (𝟙 _)
        (𝟙 _) (selectedV689FibreMap H₂ q g)).symm
  have s := selectedV744AtomicSplit R₂ D
    (CostructuredArrow.homMk' (CostructuredArrow.mk r) F) l k hlk atom
  rcases s with hl | hk
  · exact Or.inl ((selectedV699Cut H₂ p q f (𝟙 y)).mp hl).1
  · exact Or.inr ((selectedV699Cut H₂ p q (𝟙 x') g).mp hk).2

theorem selectedV744PathWeight {p : Quiver.Path A U} {q : Quiver.Path U B}
    {x x' : selectedV688Fibre H₂ p} {y y' : selectedV688Fibre H₂ q}
    (f : x ⟶ x') (g : y ⟶ y')
    (r : (R₂).obj ((selectedV688Compose H₂ A U B).obj
      (⟨p,x'⟩,⟨q,y'⟩)) ⟶ D)
    (atom : selectedV743Atom A B D
      (CostructuredArrow.homMk' (CostructuredArrow.mk r)
        (selectedV698Cut H₂ p q x x' y y' (f,g)))) :
    (∀ t e, selectedV699Weight p f t e = 0) ∨
      (∀ t e, selectedV699Weight q g t e = 0) := by
  rcases selectedV744Path D f g r atom with hf | hg
  · exact Or.inl ((selectedV699Zero p x x' f).mp
      ((selectedV699Factors H₂ p x x' f).mp hf))
  · exact Or.inr ((selectedV699Zero q y y' g).mp
      ((selectedV699Factors H₂ q y y' g).mp hg))

theorem selectedV744FibreExchange {p : Quiver.Path A U} {q : Quiver.Path U B}
    {x x' : selectedV688Fibre H₂ p} {y y' : selectedV688Fibre H₂ q}
    (f : x ⟶ x') (g : y ⟶ y') :
    selectedV698Cut H₂ p q x x' y y (f,𝟙 y) ≫
        selectedV698Cut H₂ p q x' x' y y' (𝟙 x',g) =
      selectedV698Cut H₂ p q x x y y' (𝟙 x,g) ≫
        selectedV698Cut H₂ p q x x' y' y' (f,𝟙 y') := by
  rw [selectedV698Horizontal, selectedV698Horizontal,
    selectedV698Horizontal, selectedV698Horizontal]
  exact selectedV689WhiskerExchange H₂
    (selectedV689FibreMap H₂ p f) (selectedV689FibreMap H₂ q g)
end Paths

section Flags
variable {a b : Fin 9}
variable {F G : SelectedV665Receiver a b}
variable {A : SelectedV671Steps F} {B : SelectedV671Steps G}
variable {X Y : SelectedV685Global A B}

def selectedV744FlagMid (q₀ : SelectedV623Flag)
    (X Y : SelectedV685Global A B) : SelectedV685Global A B :=
  fun q => if q = q₀ then Y q else X q

def selectedV744FlagFirst (q₀ : SelectedV623Flag) (u : X ⟶ Y) :
    X ⟶ selectedV744FlagMid q₀ X Y := fun q => by
  change X q ⟶ (if q = q₀ then Y q else X q)
  by_cases h : q = q₀
  · rw [if_pos h]
    exact u q
  · rw [if_neg h]
    exact 𝟙 (X q)

def selectedV744FlagSecond (q₀ : SelectedV623Flag) (u : X ⟶ Y) :
    selectedV744FlagMid q₀ X Y ⟶ Y := fun q => by
  change (if q = q₀ then Y q else X q) ⟶ Y q
  by_cases h : q = q₀
  · rw [if_pos h]
    exact 𝟙 (Y q)
  · rw [if_neg h]
    exact u q

theorem selectedV744FlagComp (q₀ : SelectedV623Flag) (u : X ⟶ Y) :
    selectedV744FlagFirst q₀ u ≫ selectedV744FlagSecond q₀ u = u := by
  funext q
  change selectedV744FlagFirst q₀ u q ≫
      selectedV744FlagSecond q₀ u q = u q
  by_cases h : q = q₀
  · simp only [selectedV744FlagFirst, selectedV744FlagSecond, h,
      Category.comp_id]
  · simp only [selectedV744FlagFirst, selectedV744FlagSecond, h,
      Category.id_comp]

def selectedV744FlagEval (q : SelectedV623Flag) :
    SelectedV685Global A B ⥤ SelectedV685Local A B q where
  obj X := X q
  map f := f q
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV744Flag
    (u : X ⟶ Y)
    (atom : ¬ IsIso u ∧ ∀ (Z : SelectedV685Global A B) (f : X ⟶ Z) (g : Z ⟶ Y),
      f ≫ g = u → IsIso f ∨ IsIso g)
    (q₀ : SelectedV623Flag) :
    IsIso (u q₀) ∨ ∀ q, q ≠ q₀ → IsIso (u q) := by
  have h := atom.2 (selectedV744FlagMid q₀ X Y)
    (selectedV744FlagFirst q₀ u) (selectedV744FlagSecond q₀ u)
    (selectedV744FlagComp q₀ u)
  rcases h with h | h
  · left
    letI := h
    haveI := (selectedV744FlagEval q₀).map_isIso (selectedV744FlagFirst q₀ u)
    simpa [selectedV744FlagEval,selectedV744FlagFirst] using
      (inferInstance : IsIso ((selectedV744FlagEval q₀).map
        (selectedV744FlagFirst q₀ u)))
  · right
    intro q hq
    letI := h
    haveI := (selectedV744FlagEval q).map_isIso (selectedV744FlagSecond q₀ u)
    simpa [selectedV744FlagEval,selectedV744FlagSecond,hq] using
      (inferInstance : IsIso ((selectedV744FlagEval q).map
        (selectedV744FlagSecond q₀ u)))

theorem selectedV744FlagWeight
    (u : X ⟶ Y)
    (atom : ¬ IsIso u ∧ ∀ (Z : SelectedV685Global A B) (f : X ⟶ Z) (g : Z ⟶ Y),
      f ≫ g = u → IsIso f ∨ IsIso g)
    (q₀ : SelectedV623Flag) :
    (∀ e, selectedV685ComponentWeight (u q₀) e = 0) ∨
      (∀ q, q ≠ q₀ → ∀ e, selectedV685ComponentWeight (u q) e = 0) := by
  rcases selectedV744Flag u atom q₀ with h | h
  · exact Or.inl ((selectedV699Local (u q₀)).mp h)
  · exact Or.inr (fun q hq => (selectedV699Local (u q)).mp (h q hq))
end Flags

#print axioms selectedV744Middle
#print axioms selectedV744First
#print axioms selectedV744Second
#print axioms selectedV744Comp
#print axioms selectedV744Iso
#print axioms selectedV744AtomicSplit
#print axioms selectedV744Underlying
#print axioms selectedV744Exchange
#print axioms selectedV744Path
#print axioms selectedV744PathWeight
#print axioms selectedV744FibreExchange
#print axioms selectedV744FlagMid
#print axioms selectedV744FlagFirst
#print axioms selectedV744FlagSecond
#print axioms selectedV744FlagComp
#print axioms selectedV744FlagEval
#print axioms selectedV744Flag
#print axioms selectedV744FlagWeight
end
end KUOS.Architecture.QiC60SharedEdgeV744
