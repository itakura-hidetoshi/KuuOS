import KUOS.Architecture.QiC60KanV7_207

/-!
The relative Kan property of the parity projection. The actual fibre,
its normalized integral cocycle model, and obstruction to a section.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7198
open KUOS.Architecture.QiC60KanV7177
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite
open CategoryTheory.MonoidalCategory
open scoped Classical

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 3000000
noncomputable section

local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "N₂" => selectedV7120Nerve
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "pull₄" => selectedV7120Pull
local notation "B₀" => selectedV7124Base
local notation "par₀" => selectedV7120Parity
local notation "s₀" => selectedV7120Section
local notation "v₀" => selectedV7120Vector
local notation "sp₀" => selectedV7120Sphere
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "Vis" => SelectedV7123Visible
variable {n m d : ℕ} {p : J n}
variable {A B : SSet.{0}}

def radial208 (b : J n → J n → Bool) (r i : J n) :=
  if r ≤ i then b r i else b i r

theorem selectedV7208Root (b : J n → J n → Bool) (r i j : J n) (h : i ≤ j)
    (l : r ≤ i → b r j = xor (b r i) (b i j))
    (u : i ≤ r → r ≤ j → b i j = xor (b i r) (b r j))
    (v : j ≤ r → b i r = xor (b i j) (b j r)) :
    b i j = xor (radial208 b r i) (radial208 b r j) := by
  unfold radial208
  by_cases a : r ≤ i
  · rw [if_pos a,if_pos (a.trans h),l a]
    exact (show ∀ x y : Bool, y = xor x (xor x y) from by decide) _ _
  rw [if_neg a]
  split
  · exact u (le_of_not_ge a) (by assumption)
  rename_i c
  rw [v (le_of_not_ge c)]
  exact (show ∀ x y : Bool, x = xor (xor x y) y from by decide) _ _

theorem selectedV7208Flat (b : Bar207 n) (r i j : J n) (h : i ≤ j) :
    b.val i j = xor (radial208 b.val r i) (radial208 b.val r j) :=
  selectedV7208Root _ _ _ _ h (fun a => b.property.2 r i j a h)
    (b.property.2 i r j) (b.property.2 i j r h)

theorem selectedV7208Visible (h : 2 ≤ n) (i j : J n) :
    ∃ k : J n, k ≠ i ∧ k ≠ j := by
  by_contra a
  have e : ({i,j} : Finset (J n)) = Finset.univ := by
    ext r
    simp only [Finset.mem_univ,iff_true,Finset.mem_insert,Finset.mem_singleton]
    by_contra r'
    exact a ⟨r,fun v => r' (.inl v),fun v => r' (.inr v)⟩
  have t : ({i,j} : Finset (J n)).card ≤ 2 :=
    le_trans (Finset.card_insert_le _ _) (by simp)
  rw [e,Finset.card_univ,Fintype.card_fin] at t
  omega

theorem selectedV7208Forced (h : 2 ≤ n) (f g : Δ[n] ⟶ bar207)
    (a : Λ[n,p].ι ≫ f = Λ[n,p].ι ≫ g) : f = g := by
  obtain ⟨b,rfl⟩ := (SSet.yonedaEquiv (X := bar207) (n := ⦋n⦌)).symm.surjective f
  obtain ⟨c,rfl⟩ := (SSet.yonedaEquiv (X := bar207) (n := ⦋n⦌)).symm.surjective g
  have hit (i j : J n) (e : i ≤ j) (w : Vis p i j j j) : b.val i j = c.val i j := by
    let x := selectedV7123Point i j j j e le_rfl le_rfl w
    exact congrArg (fun q : Bar207 3 => q.val 0 1) (ConcreteCategory.congr_hom
      (NatTrans.congr_app a (op ⦋3⦌)) x)
  have t (i : J n) : radial208 b.val p i = radial208 c.val p i := by
    obtain ⟨k,l,r⟩ := selectedV7208Visible h p i
    unfold radial208
    split
    · exact hit p i (by assumption) ⟨k,l,l,r,r,r⟩
    exact hit i p (le_of_not_ge (by assumption)) ⟨k,l,r,l,l,l⟩
  apply congrArg
  apply Subtype.ext
  funext i j
  rcases le_total i j with r|r
  · rw [selectedV7208Flat b p i j r,selectedV7208Flat c p i j r,t,t]
  exact (b.property.1 i j r).trans (c.property.1 i j r).symm

/-- Horn maps in dimension one into the incidence nerve have no edge choices. -/
theorem selectedV7208One {r : Fin 2} (f g : (Λ[1,r] : SSet.{0}) ⟶ N₂) : f = g := by
  apply NatTrans.ext
  funext X
  obtain ⟨⟨k⟩⟩ := X
  apply ConcreteCategory.hom_ext
  intro x
  let a : ⦋k⦌ ⟶ ⦋k⦌ := SimplexCategory.Hom.mk (OrderHom.const _ 0)
  have c : (Λ[1,r] : SSet.{0}).map a.op x = x := by
    apply Subtype.ext
    apply SSet.stdSimplex.objEquiv.injective
    ext i
    obtain ⟨t,_,l,u,_,_⟩ := selectedV7123Omit x 0 i i i
    change idx x.val 0 = idx x.val i
    exact (show ∀ t v w : Fin 2, t ≠ v → t ≠ w → v = w from by decide) t _ _ l u
  have e (q : D₂ k) : (N₂).map a.op q = B₀ k := by
    let l := OrderHom.const (J 0) (0 : J k)
    let u := OrderHom.const (J k) (0 : J 0)
    exact congrArg (pull₄ u) (selectedV7198Vertex (pull₄ l q) (B₀ 0))
  have v (b : (Λ[1,r] : SSet.{0}) ⟶ N₂) : b.app _ x = B₀ k := by
    have w : b.app _ ((Λ[1,r] : SSet.{0}).map a.op x) = (N₂).map a.op (b.app _ x) :=
      ConcreteCategory.congr_hom (b.naturality a.op) x
    rw [c,e] at w
    exact w
  exact (v f).trans (v g).symm

theorem selectedV7208Lift (h : 1 ≤ n) (f : (Λ[n,p] : SSet.{0}) ⟶ N₂)
    (g : Δ[n] ⟶ bar207) (w : f ≫ project207 = Λ[n,p].ι ≫ g) :
    ∃ l : Δ[n] ⟶ N₂, Λ[n,p].ι ≫ l = f ∧ l ≫ project207 = g := by
  rcases h.eq_or_lt with r|r
  · subst n
    obtain ⟨q,u⟩ := selectedV7207OntoBase 1 (SSet.yonedaEquiv g)
    refine ⟨selectedV7124Write q,selectedV7208One _ _,?_⟩
    apply SSet.yonedaEquiv.injective
    rw [SSet.yonedaEquiv_comp]
    exact u
  obtain ⟨l,t⟩ := selectedV7123Fill f
  refine ⟨l,t,selectedV7208Forced (p := p) r _ _ ?_⟩
  rw [← Category.assoc,t,w]

theorem selectedV7208Fibration : HomotopicalAlgebra.Fibration project207 := by
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X Y i hi
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hi
  obtain ⟨k,⟨r⟩⟩ := hi
  constructor
  intro f g sq
  obtain ⟨l,h,t⟩ := selectedV7208Lift (Nat.succ_pos k) f g sq.w
  exact CommSq.HasLift.mk' { l := l, fac_left := h, fac_right := t }

/-! Existence of the base fillers is separate from relative lifting. -/
section
variable (f : (Λ[n,p] : SSet.{0}) ⟶ bar207)
def read208 (i j k l : J n) (u : i ≤ j) (v : j ≤ k) (w : k ≤ l)
    (t : Vis p i j k l) : Bar207 3 :=
  f.app _ (selectedV7123Point i j k l u v w t)

def edge208 (i j : J n) : Bool :=
  if h : i ≤ j ∧ Vis p i j j j then
    (read208 f i j j j h.1 le_rfl le_rfl h.2).val 0 1 else false

def value208 {d : ℕ} (x : (Λ[n,p] : SSet.{0}).obj (op ⦋d⦌)) :
    Bar207 d := f.app _ x

local notation "ev₈" => value208

theorem selectedV7208Natural {d : ℕ} (x : (Λ[n,p] : SSet.{0}).obj (op ⦋d⦌))
    (i j k l : Fin (d+1)) (u : i ≤ j) (v : j ≤ k) (w : k ≤ l) :
    read208 f _ _ _ _ ((idx x.val).monotone u) ((idx x.val).monotone v)
      ((idx x.val).monotone w) (selectedV7123Omit x i j k l) =
      restrict207 (selectedV7123Tuple i j k l u v w) (ev₈ f x) := by
  let a : ⦋3⦌ ⟶ ⦋d⦌ := SimplexCategory.Hom.mk (selectedV7123Tuple i j k l u v w)
  have h : selectedV7123Point _ _ _ _ ((idx x.val).monotone u) ((idx x.val).monotone v)
      ((idx x.val).monotone w) (selectedV7123Omit x i j k l) =
      (Λ[n,p] : SSet.{0}).map a.op x := by
    apply Subtype.ext
    apply stdSimplex.objEquiv.injective
    ext b
    fin_cases b <;> rfl
  unfold read208
  rw [h]
  exact ConcreteCategory.congr_hom (f.naturality a.op) x

theorem selectedV7208Edges {d : ℕ} (x : (Λ[n,p] : SSet.{0}).obj (op ⦋d⦌))
    (i j : Fin (d+1)) (u : i ≤ j) :
    edge208 f (idx x.val i) (idx x.val j) = (ev₈ f x).val i j := by
  rw [edge208,dif_pos ⟨(idx x.val).monotone u,selectedV7123Omit x i j j j⟩,
    selectedV7208Natural f x i j j j u le_rfl le_rfl]
  rfl

theorem selectedV7208Triple (i j k : J n) (a : i ≤ j) (b : j ≤ k)
    (t : Vis p i j k k) : edge208 f i k = xor (edge208 f i j) (edge208 f j k) := by
  let x := selectedV7123Point i j k k a b le_rfl t
  have e := (ev₈ f x).property.2 0 1 2 (by decide) (by decide)
  rw [← selectedV7208Edges f x 0 2 (by decide),← selectedV7208Edges f x 0 1 (by decide),
    ← selectedV7208Edges f x 1 2 (by decide)] at e
  exact e

theorem selectedV7208Potential (i j : J n) (a : i ≤ j) (t : Vis p i j j j) :
    edge208 f i j = xor (radial208 (edge208 f) p i) (radial208 (edge208 f) p j) := by
  obtain ⟨r,l,x,y,_,_⟩ := t
  exact selectedV7208Root _ _ _ _ a
    (fun b => selectedV7208Triple f p i j b a ⟨r,l,l,x,y,y⟩)
    (fun b c => selectedV7208Triple f i p j b c ⟨r,l,x,l,y,y⟩)
    (fun b => selectedV7208Triple f i j p a b ⟨r,l,x,y,l,l⟩)

theorem selectedV7208Fill : ∃ l : Δ[n] ⟶ bar207, Λ[n,p].ι ≫ l = f := by
  let u := radial208 (edge208 f) p
  let b := base207 (vertexLift207 u)
  let l : Δ[n] ⟶ bar207 := {
    app := fun _ => TypeCat.ofHom (fun x => restrict207 (idx x) b)
    naturality := by intros; rfl }
  refine ⟨l,?_⟩
  apply NatTrans.ext
  funext X
  obtain ⟨⟨k⟩⟩ := X
  apply ConcreteCategory.hom_ext
  intro x
  change restrict207 (idx x.val) b = ev₈ f x
  apply Subtype.ext
  funext i j
  let a := idx x.val
  change b.val (a i) (a j) = (ev₈ f x).val i j
  rcases le_total i j with e|e
  · have v (s t : Bool) : par₀ (s₀ s + 0 - s₀ t) = xor s t := by
      cases s <;> cases t <;> decide
    change par₀ (if a i ≤ a j then s₀ (u (a i)) + 0 - s₀ (u (a j)) else 0) = _
    rw [if_pos (a.monotone e),v,← selectedV7208Edges f x i j e]
    exact (selectedV7208Potential f _ _ (a.monotone e) (selectedV7123Omit x i j j j)).symm
  exact (b.property.1 _ _ (a.monotone e)).trans ((ev₈ f x).property.1 _ _ e).symm
end

open SSet.modelCategoryQuillen CategoryTheory.Limits
open scoped SSet.modelCategoryQuillen

theorem selectedV7208BarKan : SSet.KanComplex bar207 := by
  change HomotopicalAlgebra.Fibration (terminal.from bar207)
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X Y i hi
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hi
  obtain ⟨k,⟨r⟩⟩ := hi
  constructor
  intro f g sq
  obtain ⟨l,h⟩ := selectedV7208Fill f
  exact CommSq.HasLift.mk' { l := l, fac_left := h, fac_right := Subsingleton.elim _ _ }

#print axioms selectedV7208Root
#print axioms selectedV7208Flat
#print axioms selectedV7208Visible
#print axioms selectedV7208Forced
#print axioms selectedV7208One
#print axioms selectedV7208Lift
#print axioms selectedV7208Fibration
#print axioms selectedV7208Natural
#print axioms selectedV7208Edges
#print axioms selectedV7208Triple
#print axioms selectedV7208Potential
#print axioms selectedV7208Fill
#print axioms selectedV7208BarKan
end
end KUOS.Architecture.QiC60KanV7208
