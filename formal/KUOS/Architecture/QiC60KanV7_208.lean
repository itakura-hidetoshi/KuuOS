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
open scoped Classical SSet.modelCategoryQuillen

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 480000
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
    change (idx x.val 0).val = (idx x.val i).val
    exact congrArg Fin.val <| (show ∀ t v w : Fin 2, t ≠ v → t ≠ w → v = w from by decide) t _ _ l u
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

/-! In the base there is one vertex. A free homotopy of endomorphisms
acts by conjugation along its vertical edge, trivial for the parity group. -/
def seg208 (i j : J n) (a : i ≤ j) : Fin 2 →o J n where
  toFun x := if x = 0 then i else j
  monotone' := by
    intro x y h
    dsimp only
    split_ifs <;> omega

theorem selectedV7208Edge (b : Bar207 1) : b = edgeBar207 (b.val 0 1) := by
  apply Subtype.ext
  funext i j
  rcases lt_or_ge i j with a|a
  · obtain ⟨rfl,rfl⟩ := (show ∀ i j : Fin 2, i < j → i = 0 ∧ j = 1 from by decide) i j a
    exact (show ∀ x : Bool, x = (edgeBar207 x).val 0 1 from by decide) _
  exact (b.property.1 _ _ a).trans ((edgeBar207 _).property.1 _ _ a).symm

def bitMap208 (f : bar207 ⟶ bar207) (x : Bool) :=
  (show Bar207 1 from f.app (op ⦋1⦌) (edgeBar207 x)).val 0 1

theorem selectedV7208Read (f : bar207 ⟶ bar207) (b : Bar207 n) (i j : J n) (a : i ≤ j) :
    (show Bar207 n from f.app (op ⦋n⦌) b).val i j = bitMap208 f (b.val i j) := by
  let g : ⦋1⦌ ⟶ ⦋n⦌ := SimplexCategory.Hom.mk (seg208 i j a)
  have e : f.app (op ⦋1⦌) (restrict207 g.toOrderHom b) =
      restrict207 g.toOrderHom (f.app (op ⦋n⦌) b) :=
    ConcreteCategory.congr_hom (f.naturality g.op) b
  have v : restrict207 g.toOrderHom b = edgeBar207 (b.val i j) := selectedV7208Edge _
  rw [v] at e
  exact congrArg (fun q : Bar207 1 => q.val 0 1) e.symm

theorem selectedV7208Identity {f g : bar207 ⟶ bar207}
    (e : bitMap208 f true = bitMap208 g true) : f = g := by
  have u (r : bar207 ⟶ bar207) : bitMap208 r false = false := by
    let b := edgeBar207 false
    exact (selectedV7208Read r b 0 0 le_rfl).symm.trans
      ((show Bar207 1 from r.app (op ⦋1⦌) b).property.1 _ _ le_rfl)
  have h (x : Bool) : bitMap208 f x = bitMap208 g x := by
    cases x
    · exact (u f).trans (u g).symm
    exact e
  apply NatTrans.ext
  funext X
  obtain ⟨⟨k⟩⟩ := X
  apply ConcreteCategory.hom_ext
  intro x
  apply Subtype.ext
  funext i j
  rcases le_total i j with a|a
  · exact (selectedV7208Read f x i j a).trans
      ((h _).trans (selectedV7208Read g x i j a).symm)
  exact ((show Bar207 k from f.app (op ⦋k⦌) x).property.1 _ _ a).trans
    ((show Bar207 k from g.app (op ⦋k⦌) x).property.1 _ _ a).symm

section
variable (H : bar207 ⊗ T₁ ⟶ bar207)
def prism208 (b : Bar207 n) (t : J n →o Fin 2) : Bar207 n :=
  H.app (op ⦋n⦌) (b,SSet.stdSimplex.objMk (m := op ⦋n⦌) t)

def link208 (x : Bool) (i j : Fin 2) (a : i ≤ j) :=
  (prism208 H (edgeBar207 x) (seg208 i j a)).val 0 1

theorem selectedV7208Link (b : Bar207 n) (t : J n →o Fin 2) (i j : J n) (a : i ≤ j) :
    (prism208 H b t).val i j = link208 H (b.val i j) (t i) (t j) (t.monotone a) := by
  let g : ⦋1⦌ ⟶ ⦋n⦌ := SimplexCategory.Hom.mk (seg208 i j a)
  let y : (bar207 ⊗ T₁) _⦋n⦌ := (b,SSet.stdSimplex.objMk (m := op ⦋n⦌) t)
  have e : prism208 H (restrict207 g.toOrderHom b) (t.comp g.toOrderHom) =
      restrict207 g.toOrderHom (prism208 H b t) :=
    ConcreteCategory.congr_hom (H.naturality g.op) y
  have v : restrict207 g.toOrderHom b = edgeBar207 (b.val i j) := selectedV7208Edge _
  have w : t.comp g.toOrderHom = seg208 (t i) (t j) (t.monotone a) := by
    apply DFunLike.ext
    intro r
    fin_cases r <;> rfl
  rw [v,w] at e
  exact congrArg (fun q : Bar207 1 => q.val 0 1) e.symm

theorem selectedV7208Square :
    link208 H true 0 0 le_rfl = link208 H true 1 1 le_rfl := by
  have a (b : Bar207 2) (t : J 2 →o Fin 2) :
      link208 H (b.val 0 2) (t 0) (t 2) (t.monotone (by decide)) =
        xor (link208 H (b.val 0 1) (t 0) (t 1) (t.monotone (by decide)))
            (link208 H (b.val 1 2) (t 1) (t 2) (t.monotone (by decide))) := by
    rw [← selectedV7208Link H b t 0 2 (by decide),← selectedV7208Link H b t 0 1 (by decide),
      ← selectedV7208Link H b t 1 2 (by decide)]
    exact (prism208 H b t).property.2 0 1 2 (by decide) (by decide)
  have l : link208 H true 0 1 (by decide) =
      xor (link208 H true 0 0 le_rfl) (link208 H false 0 1 (by decide)) :=
    a (triBar207 true false) (SimplexCategory.σ (0 : Fin 2)).toOrderHom
  have r : link208 H true 0 1 (by decide) =
      xor (link208 H false 0 1 (by decide)) (link208 H true 1 1 le_rfl) :=
    a (triBar207 false true) (SimplexCategory.σ (1 : Fin 2)).toOrderHom
  exact (show ∀ x y z : Bool, xor x y = xor y z → x = z from by decide) _ _ _ (l.symm.trans r)
end

theorem selectedV7208Rigid (f g : bar207 ⟶ bar207) (h : step206 f g) : f = g := by
  obtain ⟨H,rfl,rfl⟩ := h
  apply selectedV7208Identity
  have e (i : Fin 2) : seg208 i i le_rfl = OrderHom.const _ i := by
    apply DFunLike.ext
    intro j
    fin_cases j <;> rfl
  have k := selectedV7208Square H
  rw [link208,link208,e,e] at k
  exact k

theorem selectedV7208Zigzag {f g : bar207 ⟶ bar207} (h : Relation.EqvGen step206 f g) :
    f = g := by
  induction h with
  | rel a b e => exact selectedV7208Rigid a b e
  | refl => rfl
  | symm _ _ _ h => exact h.symm
  | trans _ _ _ _ _ l r => exact l.trans r

theorem selectedV7208Chain {f g : bar207 ⟶ bar207} (h : chain206 f g) : f = g := by
  unfold chain206 at h
  induction h with
  | refl => rfl
  | tail _ a ih => exact ih.trans (selectedV7208Rigid _ _ a)

theorem selectedV7208NoHomotopySection :
    ¬ ∃ s : bar207 ⟶ N₂, Relation.EqvGen step206 (s ≫ project207) (𝟙 bar207) := by
  rintro ⟨s,h⟩
  exact selectedV7207NoRightInverse ⟨s,selectedV7208Zigzag h⟩

theorem selectedV7208NoChain :
    ¬ ∃ s : bar207 ⟶ N₂, chain206 (s ≫ project207) (𝟙 bar207) := by
  rintro ⟨s,h⟩
  exact selectedV7207NoRightInverse ⟨s,selectedV7208Chain h⟩

theorem selectedV7208Collapse (s : bar207 ⟶ N₂) :
    s ≫ project207 = SSet.const (show bar207 _⦋0⦌ from base207 (B₀ 0)) := by
  apply selectedV7208Identity
  change bitMap208 (s ≫ project207) true = false
  cases h : bitMap208 (s ≫ project207) true with
  | false => rfl
  | true =>
    exact False.elim (selectedV7207NoRightInverse
      ⟨s,selectedV7208Identity (g := 𝟙 bar207) h⟩)

/-! Strict fibre over the unique vertex of the base.
A map into the fibre is equivalent to a map with zero parity. -/
def even208 (q : D₂ n) : Prop := ∀ i j, par₀ (q.val.1 i j) = false
abbrev F208 (n : ℕ) := {q : D₂ n // even208 q}

def fibre208 : (N₂).Subcomplex where
  obj _ := {q | even208 q}
  map f _ h := fun i j => h (f.unop.toOrderHom i) (f.unop.toOrderHom j)

local notation "F₈" => fibre208.toSSet
abbrev origin208 : bar207 _⦋0⦌ := base207 (B₀ 0)
local notation "o₈" => origin208

theorem selectedV7208Zero : fibre208.ι ≫ project207 = SSet.const o₈ := by
  apply NatTrans.ext
  funext X
  obtain ⟨⟨k⟩⟩ := X
  apply ConcreteCategory.hom_ext
  intro q
  apply Subtype.ext
  funext i j
  exact (show F208 k from q).property i j

def factor208 (f : A ⟶ N₂) (h : f ≫ project207 = SSet.const o₈) : A ⟶ F₈ where
  app i := TypeCat.ofHom fun x => ⟨f.app i x,by
    obtain ⟨⟨k⟩⟩ := i
    have e : base207 (n := k) (f.app (op ⦋k⦌) x) = base207 (B₀ k) :=
      congrArg (fun g : A ⟶ bar207 => g.app (op ⦋k⦌) x) h
    intro a b
    exact congrArg (fun q : Bar207 k => q.val a b) e⟩
  naturality i j g := by
    apply ConcreteCategory.hom_ext
    intro x
    apply Subtype.ext
    change f.app j (A.map g x) = (N₂).map g (f.app i x)
    exact congrArg (fun v : A.obj i ⟶ (N₂).obj j => v x) (f.naturality g)

theorem selectedV7208Factor (f : A ⟶ N₂) :
    f ≫ project207 = SSet.const o₈ ↔ ∃! g : A ⟶ F₈, g ≫ fibre208.ι = f := by
  constructor
  · intro h
    exact ⟨factor208 f h,rfl,fun g e => (cancel_mono fibre208.ι).mp e⟩
  rintro ⟨g,rfl,_⟩
  rw [Category.assoc,selectedV7208Zero,SSet.comp_const]

theorem selectedV7208FibreKan : SSet.KanComplex F₈ := by
  change HomotopicalAlgebra.Fibration (terminal.from F₈)
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X Y i hi
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hi
  obtain ⟨k,⟨r⟩⟩ := hi
  constructor
  intro f g sq
  obtain ⟨l,a,e⟩ := selectedV7208Lift (p := r) (Nat.succ_pos k) (f ≫ fibre208.ι)
    (SSet.const o₈) (by rw [Category.assoc,selectedV7208Zero,SSet.comp_const,SSet.comp_const])
  refine CommSq.HasLift.mk' { l := factor208 l e, fac_left := ?_, fac_right := Subsingleton.elim _ _ }
  apply (cancel_mono fibre208.ι).mp
  exact a

theorem selectedV7208Move (q : D₂ n) (u : J n → Fin 2) :
    base207 (move207 q u) = base207 q := by
  apply Subtype.ext
  funext i j
  change par₀ (q.val.1 i j + selectedV7120D (offset207 q u i j)) = par₀ (q.val.1 i j)
  unfold offset207
  split
  · rw [map_zero,add_zero]
  rw [selectedV7207Adjust,(selectedV7120SectionLaw _ false).1]

theorem selectedV7208Even (q : F208 n) (u : J n → Fin 2) :
    even208 (move207 q.val u) := fun i j =>
  (congrArg (fun b : Bar207 n => b.val i j) (selectedV7208Move q.val u)).trans (q.property i j)

theorem selectedV7208Normalize (q : F208 n) (i j : J n) :
    (normal207 q.val).val.1 i j = 0 := by
  have a : (normal207 q.val).val.1 i j = s₀ (par₀ (q.val.val.1 i j)) :=
    selectedV7207Adjust _
  rw [a,q.property]
  rfl

def slideF208 : F₈ ⊗ T₁ ⟶ F₈ where
  app _ := TypeCat.ofHom fun x =>
    ⟨move207 x.1.val (idx x.2),selectedV7208Even x.1 (idx x.2)⟩
  naturality _ _ f := by
    apply ConcreteCategory.hom_ext
    intro x
    exact Subtype.ext (selectedV7207Natural x.1.val (idx x.2) f.unop.toOrderHom).symm

/-! Normalized integral two-cocycles on each standard simplex. -/
abbrev Z208 (n : ℕ) := {z : J n → J n → J n → ℤ //
    (∀ i j k, j ≤ i ∨ k ≤ j → z i j k = 0) ∧
    ∀ i j k l, i ≤ j → j ≤ k → k ≤ l → z i j k + z i k l = z j k l + z i j l}

def res208 (f : J m →o J n) (z : Z208 n) : Z208 m :=
  ⟨fun i j k => z.val (f i) (f j) (f k),
    fun _ _ _ h => z.property.1 _ _ _ (h.imp (fun a => f.monotone a) (fun a => f.monotone a)),
    fun _ _ _ _ a b c => z.property.2 _ _ _ _ (f.monotone a) (f.monotone b) (f.monotone c)⟩

def K208 : SSet.{0} where
  obj i := Z208 i.unop.len
  map f := TypeCat.ofHom (res208 f.unop.toOrderHom)
  map_id _ := rfl
  map_comp _ _ := rfl

def encode208 (z : Z208 n) : D₂ n := by
  refine ⟨(fun _ _ => 0,fun i j k => v₀ (z.val i j k)),fun _ _ _ => rfl,?_,?_,?_⟩
  · intro i j k h
    dsimp only
    rw [z.property.1 _ _ _ h]
    rfl
  · intro i j k _ _
    change (0 : ℤ) + 0 = 0 + selectedV7120D (v₀ (z.val i j k))
    rw [(selectedV7120Kernel _).mpr rfl]
  intro i j k l a b c
  have e := z.property.2 i j k l a b c
  change v₀ (z.val i j k) + v₀ (z.val i k l) = v₀ (z.val j k l) + v₀ (z.val i j l)
  apply Prod.ext
  · change -(z.val i j k) + -(z.val i k l) = -(z.val j k l) + -(z.val i j l)
    omega
  exact e

def extract208 (q : D₂ n) (h : ∀ i j, q.val.1 i j = 0) : Z208 n := by
  refine ⟨fun i j k => (q.val.2 i j k).2,?_,?_⟩
  · intro i j k a
    dsimp only
    rw [q.property.2.1 _ _ _ a]
    rfl
  intro i j k l a b c
  have e := q.property.2.2.2 i j k l a b c
  rw [h] at e
  exact congrArg Prod.snd e

theorem selectedV7208Decode (q : D₂ n) (h : ∀ i j, q.val.1 i j = 0) :
    encode208 (extract208 q h) = q := by
  apply Subtype.ext
  refine Prod.ext (funext fun i => funext fun j => (h i j).symm) ?_
  funext i j k
  change v₀ (q.val.2 i j k).2 = q.val.2 i j k
  symm
  apply (selectedV7120Kernel _).mp
  rcases le_total i j with a|a
  · rcases le_total j k with b|b
    · have e := q.property.2.2.1 i j k a b
      rw [SelectedV7120Triangle,h,h,h,zero_add,zero_add] at e
      exact e.symm
    rw [q.property.2.1 _ _ _ (.inr b),map_zero]
  rw [q.property.2.1 _ _ _ (.inl a),map_zero]

def put208 (z : Z208 n) : F208 n := ⟨encode208 z,fun _ _ => rfl⟩
def get208 (q : F208 n) : Z208 n :=
  extract208 (normal207 q.val) (selectedV7208Normalize q)

def embed208 : K208 ⟶ F₈ where
  app _ := TypeCat.ofHom put208
  naturality _ _ _ := rfl

def reduce208 : F₈ ⟶ K208 where
  app _ := TypeCat.ofHom get208
  naturality _ y f := by
    apply ConcreteCategory.hom_ext
    intro q
    apply Subtype.ext
    exact congrArg (fun a : D₂ y.unop.len => fun i j k => (a.val.2 i j k).2)
      (selectedV7207Natural q.val (fun _ => 1) f.unop.toOrderHom).symm

theorem selectedV7208Stationary (z : Z208 n) (u : J n → Fin 2) :
    move207 (encode208 z) u = encode208 z :=
  selectedV7207Stationary _ _ (.inr (fun _ _ => rfl))

theorem selectedV7208Return : embed208 ≫ reduce208 = 𝟙 K208 := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro z
  apply Subtype.ext
  exact congrArg (fun a : D₂ i.unop.len => fun j k l => (a.val.2 j k l).2)
    (selectedV7208Stationary z (fun _ => 1))

theorem selectedV7208Other (q : F208 n) : (put208 (get208 q)).val = normal207 q.val :=
  selectedV7208Decode _ _

theorem selectedV7208Slide :
    SSet.ι₀ ≫ slideF208 = 𝟙 F₈ ∧ SSet.ι₁ ≫ slideF208 = reduce208 ≫ embed208 := by
  constructor
  · apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro q
    exact Subtype.ext (selectedV7207Stationary q.val (fun _ => 0) (.inl fun _ => rfl))
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro q
  exact Subtype.ext (selectedV7208Other q).symm

def backF208 : F₈ ⊗ T₁ ⟶ F₈ where
  app _ := TypeCat.ofHom fun x =>
    ⟨move207 x.1.val (fun i => 1 - idx x.2 i),selectedV7208Even x.1 _⟩
  naturality _ _ f := by
    apply ConcreteCategory.hom_ext
    intro x
    exact Subtype.ext (selectedV7207Natural x.1.val (fun i => 1 - idx x.2 i)
      f.unop.toOrderHom).symm

theorem selectedV7208Equivalence : equiv206 embed208 := by
  refine ⟨reduce208,?_,Relation.ReflTransGen.single
    (show step206 (reduce208 ≫ embed208) (𝟙 F₈) from ⟨backF208,?_,?_⟩)⟩
  · rw [selectedV7208Return]
    exact Relation.ReflTransGen.refl
  · apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro q
    exact Subtype.ext (selectedV7208Other q).symm
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro q
  exact Subtype.ext (selectedV7207Stationary q.val (fun _ => 0) (.inl fun _ => rfl))

theorem selectedV7208KFill (h : 1 ≤ n) (f : (Λ[n,p] : SSet.{0}) ⟶ K208) :
    ∃ l : Δ[n] ⟶ K208, Λ[n,p].ι ≫ l = f := by
  obtain ⟨l,a,e⟩ := selectedV7208Lift (p := p) h ((f ≫ embed208) ≫ fibre208.ι)
    (SSet.const o₈) (by rw [Category.assoc,selectedV7208Zero,SSet.comp_const,SSet.comp_const])
  have t : Λ[n,p].ι ≫ factor208 l e = f ≫ embed208 := (cancel_mono fibre208.ι).mp a
  exact ⟨factor208 l e ≫ reduce208,by rw [← Category.assoc,t,Category.assoc,
    selectedV7208Return,Category.comp_id]⟩

theorem selectedV7208KKan : SSet.KanComplex K208 := by
  change HomotopicalAlgebra.Fibration (terminal.from K208)
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X Y i hi
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hi
  obtain ⟨k,⟨r⟩⟩ := hi
  constructor
  intro f g sq
  obtain ⟨l,a⟩ := selectedV7208KFill (Nat.succ_pos k) f
  exact CommSq.HasLift.mk' { l := l, fac_left := a, fac_right := Subsingleton.elim _ _ }

/-! Identify the homotopy groups in the based Kan convention of v7.124.
Both inclusions are monic and contain every simplex with zero edges. -/
def zeroZ208 (n : ℕ) : Z208 n := ⟨fun _ _ _ => 0,fun _ _ _ _ => rfl,fun _ _ _ _ _ _ _ => rfl⟩
abbrev kPoint208 : K208 _⦋0⦌ := zeroZ208 0
abbrev fPoint208 : F₈ _⦋0⦌ := ⟨B₀ 0,fun _ _ => rfl⟩
def kin208 : K208 ⟶ N₂ := embed208 ≫ fibre208.ι

theorem selectedV7208Mono : Mono kin208 := by
  constructor
  intro Y a b e
  have v : a ≫ embed208 = b ≫ embed208 := by
    apply (cancel_mono fibre208.ι).mp
    rw [Category.assoc,Category.assoc]
    exact e
  have w := congrArg (fun g : Y ⟶ F₈ => g ≫ reduce208) v
  dsimp only at w
  rwa [Category.assoc,Category.assoc,selectedV7208Return,Category.comp_id,Category.comp_id] at w

local notation "rd₄" => selectedV7124Read
local notation "wr₄" => selectedV7124Write
local notation "P₄" => (fun n => SSet.PtSimplex N₂ n point177)
local notation "S₄" => selectedV7124Sphere

def covers208 (j : A ⟶ N₂) : Prop :=
  ∀ (k : ℕ) (q : D₂ k), (∀ a b, q.val.1 a b = 0) → ∃ f : Δ[k] ⟶ A, f ≫ j = wr₄ q

theorem selectedV7208KCovers : covers208 kin208 := by
  intro k q h
  refine ⟨(SSet.yonedaEquiv (X := K208) (n := ⦋k⦌)).symm (extract208 q h),?_⟩
  exact congrArg (fun t : D₂ k => wr₄ t) (selectedV7208Decode q h)

theorem selectedV7208FCovers : covers208 fibre208.ι := by
  intro k q h
  obtain ⟨f,e⟩ := selectedV7208KCovers k q h
  exact ⟨f ≫ embed208,by rw [Category.assoc]; exact e⟩

section
variable {x : A _⦋0⦌} (j : A ⟶ N₂) (a : j.app _ x = point177)

def into208 (j : A ⟶ N₂) (a : j.app _ x = point177) (f : A.PtSimplex n x) : P₄ n :=
  f.comp (SSet.RelativeMorphism.ofSimplex₀ j x point177 a) (by simp)

include a in
theorem selectedV7208Inject [Mono j] : Function.Injective (into208 (n := n) j a) := by
  intro u v e
  apply SSet.RelativeMorphism.ext
  apply (cancel_mono j).mp
  exact congrArg (fun f : P₄ n => f.map) e

include a in
theorem selectedV7208Sphere [Mono j] (c : covers208 j) :
    ∀ z : ℤ, ∃! u : A.PtSimplex 2 x, into208 j a u = S₄ z := by
  intro z
  obtain ⟨f,e⟩ := c 2 (sp₀ z) (fun _ _ => rfl)
  have v : f ≫ j = (S₄ z).map := e
  have h : (SSet.boundary 2).ι ≫ f = SSet.const x := by
    apply (cancel_mono j).mp
    rw [Category.assoc,v,SSet.const_comp,a]
    exact (S₄ z).comm
  let u : A.PtSimplex 2 x := ⟨f,by exact h⟩
  have k : into208 j a u = S₄ z := by apply SSet.RelativeMorphism.ext; exact v
  exact ⟨u,k,fun _ b => selectedV7208Inject j a (b.trans k.symm)⟩

include a in
theorem selectedV7208Two [Mono j] (c : covers208 j) :
    Function.Bijective (into208 (n := 2) j a) := by
  refine ⟨selectedV7208Inject j a,?_⟩
  intro f
  obtain ⟨z,rfl⟩ := selectedV7124Bijection.2 f
  exact (selectedV7208Sphere j a c z).exists

include a in
theorem selectedV7208Higher [Mono j] (h : 3 ≤ n) : Subsingleton (A.PtSimplex n x) :=
  ⟨fun _ _ => selectedV7208Inject j a ((selectedV7124Vanish n h).elim _ _)⟩

include a in
theorem selectedV7208Relation [Mono j] (f g : A.PtSimplex 2 x) :
    Nonempty (SSet.PtSimplex.RelStruct f g 2) ↔ f = g := by
  constructor
  · rintro ⟨r⟩
    have v : Nonempty (SSet.PtSimplex.RelStruct (into208 j a f) (into208 j a g) 2) := by
      refine ⟨⟨r.map ≫ j,?_,?_,?_,?_⟩⟩
      · rw [← Category.assoc,r.δ_castSucc_map]; rfl
      · rw [← Category.assoc,r.δ_succ_map]; rfl
      · intro i h
        rw [← Category.assoc,r.δ_map_of_lt i h,SSet.const_comp,a]
      intro i h
      rw [← Category.assoc,r.δ_map_of_gt i h,SSet.const_comp,a]
    apply selectedV7208Inject j a
    obtain ⟨u,e⟩ := selectedV7124Bijection.2 (into208 j a f)
    obtain ⟨w,k⟩ := selectedV7124Bijection.2 (into208 j a g)
    rw [← e,← k] at v ⊢
    exact congrArg S₄ ((selectedV7124Rel u w).mp v)
  intro e
  exact ⟨SSet.PtSimplex.RelStruct.ofEq e _⟩
end

theorem selectedV7208Tetra (u v w : ℤ)
    (r : SSet.PtSimplex.MulStruct (S₄ u) (S₄ v) (S₄ w) 1) :
    ∀ i j, (rd₄ r.map).val.1 i j = 0 := by
  let q := rd₄ r.map
  have d0 : selectedV7120Nerve.δ 0 q = B₀ 2 := by
    change selectedV7120Nerve.δ 0 (rd₄ r.map) = _
    rw [selectedV7124Face,r.δ_map_of_lt 0 (by decide)]
    rfl
  have d1 : selectedV7120Nerve.δ 1 q = sp₀ v := by
    change selectedV7120Nerve.δ (1 : Fin 2).castSucc.castSucc (rd₄ r.map) = _
    rw [selectedV7124Face,r.δ_castSucc_castSucc_map,selectedV7124ReadSphere]
  have d2 : selectedV7120Nerve.δ 2 q = sp₀ w := by
    change selectedV7120Nerve.δ (1 : Fin 2).castSucc.succ (rd₄ r.map) = _
    rw [selectedV7124Face,r.δ_succ_castSucc_map,selectedV7124ReadSphere]
  have d3 : selectedV7120Nerve.δ 3 q = sp₀ u := by
    change selectedV7120Nerve.δ (1 : Fin 2).succ.succ (rd₄ r.map) = _
    rw [selectedV7124Face,r.δ_succ_succ_map,selectedV7124ReadSphere]
  have z (a : Fin 4) (i j : Fin 3) :
      (show D₂ 2 from (N₂).δ a q).val.1 i j = 0 := by
    fin_cases a
    · exact congrArg (fun b : D₂ 2 => b.val.1 i j) d0
    · exact congrArg (fun b : D₂ 2 => b.val.1 i j) d1
    · exact congrArg (fun b : D₂ 2 => b.val.1 i j) d2
    exact congrArg (fun b : D₂ 2 => b.val.1 i j) d3
  intro i j
  obtain ⟨t,h,g⟩ := selectedV7208Visible (n := 3) (by decide) i j
  obtain ⟨b,rfl⟩ := Fin.exists_succAbove_eq (Ne.symm h)
  obtain ⟨c,rfl⟩ := Fin.exists_succAbove_eq (Ne.symm g)
  exact z t b c

section
variable {x : A _⦋0⦌} (j : A ⟶ N₂) (a : j.app _ x = point177) [Mono j] (c : covers208 j)
def representative208 (u : ℤ) : A.PtSimplex 2 x := Classical.choose (selectedV7208Sphere j a c u)

theorem selectedV7208Rep (u : ℤ) :
    into208 j a (representative208 j a c u) = S₄ u :=
  (Classical.choose_spec (selectedV7208Sphere j a c u)).1

theorem selectedV7208Coordinates : Function.Bijective (representative208 j a c) := by
  constructor
  · intro u v h
    exact selectedV7124Bijection.1 (by
      rw [← selectedV7208Rep j a c u,← selectedV7208Rep j a c v,h])
  intro f
  obtain ⟨z,e⟩ := selectedV7124Bijection.2 (into208 j a f)
  exact ⟨z,selectedV7208Inject j a ((selectedV7208Rep j a c z).trans e)⟩

theorem selectedV7208Mul (u v w : ℤ) :
    Nonempty (SSet.PtSimplex.MulStruct (representative208 j a c u)
      (representative208 j a c v) (representative208 j a c w) 1) ↔ u+v = w := by
  constructor
  · rintro ⟨r⟩
    apply (selectedV7124MulTwo u v w).mp
    rw [← selectedV7208Rep j a c u,← selectedV7208Rep j a c v,← selectedV7208Rep j a c w]
    refine ⟨⟨r.map ≫ j,?_,?_,?_,?_,?_⟩⟩
    · rw [← Category.assoc,r.δ_castSucc_castSucc_map]; rfl
    · rw [← Category.assoc,r.δ_succ_castSucc_map]; rfl
    · rw [← Category.assoc,r.δ_succ_succ_map]; rfl
    · intro i h
      rw [← Category.assoc,r.δ_map_of_lt i h,SSet.const_comp,a]
    intro i h
    rw [← Category.assoc,r.δ_map_of_gt i h,SSet.const_comp,a]
  intro h
  obtain ⟨r⟩ := (selectedV7124MulTwo u v w).mpr h
  obtain ⟨l,e⟩ := c 3 (rd₄ r.map) (selectedV7208Tetra u v w r)
  have t : l ≫ j = r.map :=
    e.trans ((SSet.yonedaEquiv (X := N₂) (n := ⦋3⦌)).symm_apply_apply _)
  have s (z : ℤ) : (representative208 j a c z).map ≫ j = (S₄ z).map :=
    congrArg (fun f : P₄ 2 => f.map) (selectedV7208Rep j a c z)
  refine ⟨⟨l,?_,?_,?_,?_,?_⟩⟩
  · apply (cancel_mono j).mp
    rw [Category.assoc,t,r.δ_castSucc_castSucc_map,s]
  · apply (cancel_mono j).mp
    rw [Category.assoc,t,r.δ_succ_castSucc_map,s]
  · apply (cancel_mono j).mp
    rw [Category.assoc,t,r.δ_succ_succ_map,s]
  · intro i k
    apply (cancel_mono j).mp
    rw [Category.assoc,t,r.δ_map_of_lt i k,SSet.const_comp,a]
  intro i k
  apply (cancel_mono j).mp
  rw [Category.assoc,t,r.δ_map_of_gt i k,SSet.const_comp,a]
end

local notation "PF" => (fun n => SSet.PtSimplex F₈ n fPoint208)
local notation "PK" => (fun n => SSet.PtSimplex K208 n kPoint208)

theorem selectedV7208ZeroEdge (f : PF 1) :
    par₀ (selectedV7124Edge (into208 fibre208.ι (x := fPoint208) rfl f)) = false :=
  (show F208 1 from SSet.yonedaEquiv f.map).property 0 1

theorem selectedV7208Simply (f g : PF 1) :
    Nonempty (SSet.PtSimplex.RelStruct f g 1) := by
  let a := into208 fibre208.ι (x := fPoint208) (n := 1) rfl
  obtain ⟨r⟩ := (selectedV7124PiOne (a f) (a g)).mpr
    ((selectedV7208ZeroEdge f).trans (selectedV7208ZeroEdge g).symm)
  let q := rd₄ r.map
  have v : q.val.1 0 1 = selectedV7124Edge (a g) :=
    (selectedV7124EdgeFace _ _ _).mp r.δ_succ_map
  have w : q.val.1 0 2 = selectedV7124Edge (a f) :=
    (selectedV7124EdgeFace _ _ _).mp r.δ_castSucc_map
  have t : q.val.1 1 2 = 0 := (selectedV7124EdgeFace _ _ _).mp (r.δ_map_of_lt 0 (by decide))
  have h : even208 q := by
    intro i j
    rcases lt_or_ge i j with e|e
    · rcases (show ∀ i j : Fin 3, i < j →
        (i = 0 ∧ j = 1) ∨ (i = 0 ∧ j = 2) ∨ (i = 1 ∧ j = 2) from by decide)
        i j e with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩
      · rw [v]; exact selectedV7208ZeroEdge g
      · rw [w]; exact selectedV7208ZeroEdge f
      rw [t]; rfl
    rw [q.property.1 i j e]
    rfl
  let l := (SSet.yonedaEquiv (X := F₈) (n := ⦋2⦌)).symm (show F208 2 from ⟨q,h⟩)
  have e : l ≫ fibre208.ι = r.map := (SSet.yonedaEquiv (X := N₂) (n := ⦋2⦌)).symm_apply_apply _
  refine ⟨⟨l,?_,?_,?_,?_⟩⟩
  · apply (cancel_mono fibre208.ι).mp
    rw [Category.assoc,e,r.δ_castSucc_map]
    rfl
  · apply (cancel_mono fibre208.ι).mp
    rw [Category.assoc,e,r.δ_succ_map]
    rfl
  · intro i b
    apply (cancel_mono fibre208.ι).mp
    rw [Category.assoc,e,r.δ_map_of_lt i b,SSet.const_comp]
    rfl
  intro i b
  exact False.elim ((show ∀ i : Fin 3, ¬ (1 : Fin 2).succ < i from by decide) i b)

theorem selectedV7208Discrete : Subsingleton (K208 _⦋1⦌) := by
  constructor
  intro u v
  apply Subtype.ext
  funext i j k
  have t : j ≤ i ∨ k ≤ j := (show ∀ i j k : Fin 2, j ≤ i ∨ k ≤ j from by decide) i j k
  exact ((show Z208 1 from u).property.1 _ _ _ t).trans
    ((show Z208 1 from v).property.1 _ _ _ t).symm

/-- Based Kan tests. Degree two is expressed with its actual multiplication
and relation, not just a count or a bijection of representatives. -/
def em208 (X : SSet.{0}) (x : X _⦋0⦌) : Prop :=
  SSet.KanComplex X ∧ Subsingleton (X _⦋0⦌) ∧
  (∀ f g : X.PtSimplex 1 x, Nonempty (SSet.PtSimplex.RelStruct f g 1)) ∧
  (∃ e : ℤ ≃ X.PtSimplex 2 x,
    (∀ u v, Nonempty (SSet.PtSimplex.RelStruct (e u) (e v) 2) ↔ u = v) ∧
    (∀ u v w, Nonempty (SSet.PtSimplex.MulStruct (e u) (e v) (e w) 1) ↔ u+v = w)) ∧
  ∀ n, 3 ≤ n → Subsingleton (X.PtSimplex n x)

theorem selectedV7208EM {x : A _⦋0⦌} (j : A ⟶ N₂) (a : j.app _ x = point177)
    [Mono j] (c : covers208 j) (k : SSet.KanComplex A)
    (h : ∀ f g : A.PtSimplex 1 x, Nonempty (SSet.PtSimplex.RelStruct f g 1)) :
    em208 A x := by
  let e := Equiv.ofBijective _ (selectedV7208Coordinates j a c)
  refine ⟨k,?_,h,⟨e,?_,selectedV7208Mul j a c⟩,fun n v => selectedV7208Higher j a v⟩
  · constructor
    intro b d
    let E := SSet.yonedaEquiv (X := A) (n := ⦋0⦌)
    apply E.symm.injective
    apply (cancel_mono j).mp
    apply SSet.yonedaEquiv.injective
    exact selectedV7198Vertex _ _
  intro u v
  exact (selectedV7208Relation j a _ _).trans e.injective.eq_iff

theorem selectedV7208FibreType : em208 F₈ fPoint208 :=
  selectedV7208EM (x := fPoint208) fibre208.ι rfl selectedV7208FCovers selectedV7208FibreKan selectedV7208Simply

theorem selectedV7208IntegralType : em208 K208 kPoint208 := by
  letI : Mono kin208 := selectedV7208Mono
  refine selectedV7208EM (x := kPoint208) kin208 rfl selectedV7208KCovers selectedV7208KKan ?_
  intro f g
  have e : f = g := by
    apply SSet.RelativeMorphism.ext
    apply SSet.yonedaEquiv.injective
    exact selectedV7208Discrete.elim _ _
  exact ⟨SSet.PtSimplex.RelStruct.ofEq e _⟩

/-! The actual two-sphere comparison, compatible with winding and
transport. The coefficient action is read from the total space. -/
local notation "X₀" => SSet.toTop.obj N₂
local notation "o₀" => selectedV7128Base
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "a₀" => selectedV7128Integer
local notation "d₈" => selectedV7138Winding
local notation "sig₀" => selectedV7120Sign

def sphereF208 (z : ℤ) : PF 2 :=
  representative208 fibre208.ι (x := fPoint208) rfl selectedV7208FCovers z

def seen208 (f : PF 2) : M₂ :=
  Additive.ofMul (real206 2 (into208 fibre208.ι (x := fPoint208) rfl f))

theorem selectedV7208Seen (z : ℤ) : seen208 (sphereF208 z) = a₀ z := by
  rw [seen208,sphereF208,selectedV7208Rep]
  rfl

theorem selectedV7208Winding : Function.Bijective (fun f : PF 2 => d₈ (seen208 f)) := by
  have e : Function.Bijective sphereF208 :=
    selectedV7208Coordinates fibre208.ι (x := fPoint208) rfl selectedV7208FCovers
  constructor
  · intro f g
    obtain ⟨u,rfl⟩ := e.2 f
    obtain ⟨v,rfl⟩ := e.2 g
    dsimp only
    rw [selectedV7208Seen,selectedV7208Seen,selectedV7138Retract,selectedV7138Retract]
    exact congrArg sphereF208
  exact fun z => ⟨sphereF208 z,by change d₈ (seen208 (sphereF208 z)) = z; rw [selectedV7208Seen,selectedV7138Retract]⟩

theorem selectedV7208Monodromy (p : _root_.Path o₀ o₀) (f : PF 2) :
    change207 p (seen208 f) =
      seen208 (sphereF208 (sig₀ (bit207 (lineClass207 p)) (d₈ (seen208 f)))) := by
  apply selectedV7205Winding.1
  rw [selectedV7207Topological,selectedV7208Seen,selectedV7138Retract]
  have e := selectedV7207Action (bit207 (lineClass207 p)) (seen208 f)
  rw [selectedV7207Read] at e
  exact e

/-! A fibre correction is forced by the winding observation. Every other
choice retains the recurrence obstruction. -/
open KUOS.Architecture.QiC60KanV7203
open KUOS.Architecture.QiC60KanV7202
open KUOS.Architecture.QiC60KanV7201
open KUOS.Architecture.QiC60KanV7200
open KUOS.Architecture.QiC60KanV7198
open KUOS.Architecture.QiC60KanV7195
open KUOS.Architecture.QiC60KanV7193
open KUOS.Architecture.QiC60KanV7181
open KUOS.Architecture.QiC60KanV7178
open KUOS.Architecture.QiC60KanV7176
open KUOS.Architecture.QiC60KanV7173
open KUOS.Architecture.QiC60KanV7172
open KUOS.Architecture.QiC60KanV7159
open KUOS.Architecture.QiC60KanV7197
open KUOS.Architecture.QiC60KanV7182
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV135 (Link)
open KUOS.Architecture.MandalaInclusionV1

open KUOS.Architecture.QiC60KanV7171
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7130
open unitInterval
local notation "T₈" => (I × I)
local notation "C₉" => selectedV7159Class

def residual208 (γ : Loop207 o₀) (f : PF 2) :=
  γ.trans (selectedV7130Sphere (d₈ (seen208 f))).symm

theorem selectedV7208Residual (γ : Loop207 o₀) (f : PF 2) :
    C₉ (residual208 γ f) = C₉ γ - seen208 f := by
  rw [residual208,selectedV7159Add,selectedV7173Reverse,selectedV7171Sphere,
    selectedV7205Recover,sub_eq_add_neg]

theorem selectedV7208Criterion (γ : Loop207 o₀) (f : PF 2) :
    SelectedV7139Closed (residual208 γ f) ↔ C₉ γ = seen208 f := by
  rw [← selectedV7139Kernel _ _ (selectedV7159Read _),selectedV7208Residual,← sub_eq_zero (a := C₉ γ) (b := seen208 f)]
  exact ⟨selectedV7205Kernel _,fun e => by rw [e,map_zero]⟩

theorem selectedV7208Unique (γ : Loop207 o₀) : ∃! f : PF 2, SelectedV7139Closed (residual208 γ f) := by
  obtain ⟨f,h⟩ := selectedV7208Winding.2 (d₈ (C₉ γ))
  refine ⟨f,(selectedV7208Criterion _ _).mpr (selectedV7205Winding.1 h.symm),?_⟩
  intro g k
  exact selectedV7208Winding.1 ((congrArg d₈ ((selectedV7208Criterion γ g).mp k).symm).trans h.symm)

theorem selectedV7208Descent (γ : Loop207 o₀) (f : PF 2) (h : C₉ γ = seen208 f) :
    ∃ (v w : Loop207 o₀) (B : Plan178 (normalized173 v) (normalized173 w)),
      track172 (residual208 γ f).symm v ∧ track172 (sq172 (residual208 γ f)).symm w ∧ good178 B ∧ ∀ x : T₈,
        (∀ a b : fibre182 B Set.univ x, ∃ g ∈ group182 B Set.univ x, g a = b) ∧
        ∀ p : Panels (fun _ => fibre182 B Set.univ x),
          ∃! u : Link → Bool → I → X₀, panelsOf (A := fun _ => Bool → I → X₀) u =
            (fun f c i => read182 B Set.univ x (p f c i)) :=
  selectedV7205Panels _ ((selectedV7208Criterion γ f).mpr h)

theorem selectedV7208Recurrence (γ : Loop207 o₀) (f : PF 2) :
    C₉ γ ≠ seen208 f ↔
      ∀ (v w : Loop207 o₀) (S : Finset Cell200)
        (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
        track172 (residual208 γ f).symm v → track172 (sq172 (residual208 γ f)).symm w →
        (∀ G, uses201 (B G) S ∧ ready197 v w G (B G)) →
        ∃ x, ∃ c ∈ S ×ˢ S, recurs203 B x c := by
  rw [← selectedV7205Recurrence (residual208 γ f),Ne,← selectedV7208Criterion γ f,
    ← selectedV7139Kernel _ _ (selectedV7159Read (residual208 γ f))]

/-! Pullback and invariance under changing the presentation of the base. -/
theorem selectedV7208Pullback :
    IsPullback fibre208.ι (terminal.from F₈) project207 (SSet.const o₈) := by
  have w : fibre208.ι ≫ project207 = terminal.from F₈ ≫ SSet.const o₈ := by
    rw [selectedV7208Zero,SSet.comp_const]
  have z (s : PullbackCone project207 ((SSet.const o₈ : (⊤_ SSet.{0}) ⟶ bar207))) :
      s.fst ≫ project207 = SSet.const o₈ := by rw [s.condition,SSet.comp_const]
  exact IsPullback.of_isLimit (PullbackCone.IsLimit.mk w
    (fun s => factor208 s.fst (z s)) (fun _ => rfl) (fun _ => Subsingleton.elim _ _)
    (fun _ _ e _ => (cancel_mono fibre208.ι).mp e))

theorem selectedV7208Pre (u : bar207 ⟶ A) {f g : A ⟶ bar207}
    (h : step206 f g) : step206 (u ≫ f) (u ≫ g) := by
  obtain ⟨H,rfl,rfl⟩ := h
  refine ⟨(u ▷ T₁) ≫ H,?_,?_⟩
  · rw [← Category.assoc,← Category.assoc]
    rfl
  rw [← Category.assoc,← Category.assoc]
  rfl

theorem selectedV7208Detect (u : bar207 ⟶ A) {f g : A ⟶ bar207}
    (h : Relation.EqvGen step206 f g) : u ≫ f = u ≫ g := by
  induction h with
  | rel _ _ e => exact selectedV7208Rigid _ _ (selectedV7208Pre u e)
  | refl => rfl
  | symm _ _ _ a => exact a.symm
  | trans _ _ _ _ _ l r => exact l.trans r

theorem selectedV7208NoReplacement (e : A ⟶ bar207) (k : equiv206 e) :
    ¬ ∃ s : A ⟶ N₂, Relation.EqvGen step206 (s ≫ project207) e := by
  rintro ⟨s,h⟩
  obtain ⟨u,_,v⟩ := k
  apply selectedV7207NoRightInverse
  refine ⟨u ≫ s,?_⟩
  rw [Category.assoc,selectedV7208Detect u h,selectedV7208Chain v]

def post208 : Quot (step206 (A := bar207) (B := N₂)) →
    Quot (step206 (A := bar207) (B := bar207)) :=
  Quot.lift (fun f => Quot.mk step206 (f ≫ project207)) (by
    rintro f g ⟨H,rfl,rfl⟩
    apply Quot.sound
    exact ⟨H ≫ project207,(Category.assoc _ _ _).symm,(Category.assoc _ _ _).symm⟩)

theorem selectedV7208NoClass :
    Quot.mk step206 (𝟙 bar207) ∉ Set.range post208 := by
  rintro ⟨u,h⟩
  induction u using Quot.ind with
  | _ f =>
    let read : Quot (step206 (A := bar207) (B := bar207)) → (bar207 ⟶ bar207) :=
      Quot.lift id selectedV7208Rigid
    exact selectedV7207NoRightInverse ⟨f,congrArg read h⟩

/-- Control example. Strict right inverses cannot in general be inferred
from homotopy right inverses. -/
theorem selectedV7208Interval :
    let c : T₁ ⟶ T₁ := SSet.const (SSet.stdSimplex.obj₀Equiv.symm 0)
    (∃ s : T₁ ⟶ T₁, chain206 (s ≫ c) (𝟙 T₁)) ∧ ¬ ∃ s : T₁ ⟶ T₁, s ≫ c = 𝟙 T₁ := by
  intro c
  constructor
  · refine ⟨𝟙 _,?_⟩
    rw [Category.id_comp]
    have h := (selectedV7206Steps 1 1).1
    rw [(selectedV7206Trim 1).1,(selectedV7206Trim 1).2] at h
    exact h
  rintro ⟨s,h⟩
  unfold c at h
  rw [SSet.comp_const] at h
  have q := ConcreteCategory.congr_hom (NatTrans.congr_app h (op ⦋0⦌))
    (SSet.stdSimplex.obj₀Equiv.symm (1 : Fin 2))
  have a : (0 : Fin 2) = 1 := congrArg (fun b : T₁ _⦋0⦌ => idx b 0) q
  exact zero_ne_one a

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
#print axioms selectedV7208Edge
#print axioms selectedV7208Read
#print axioms selectedV7208Identity
#print axioms selectedV7208Link
#print axioms selectedV7208Square
#print axioms selectedV7208Rigid
#print axioms selectedV7208Zigzag
#print axioms selectedV7208Chain
#print axioms selectedV7208NoHomotopySection
#print axioms selectedV7208NoChain
#print axioms selectedV7208Collapse
#print axioms selectedV7208Zero
#print axioms selectedV7208Factor
#print axioms selectedV7208FibreKan
#print axioms selectedV7208Move
#print axioms selectedV7208Even
#print axioms selectedV7208Normalize
#print axioms selectedV7208Decode
#print axioms selectedV7208Stationary
#print axioms selectedV7208Return
#print axioms selectedV7208Other
#print axioms selectedV7208Slide
#print axioms selectedV7208Equivalence
#print axioms selectedV7208KFill
#print axioms selectedV7208KKan
#print axioms selectedV7208Mono
#print axioms selectedV7208KCovers
#print axioms selectedV7208FCovers
#print axioms selectedV7208Inject
#print axioms selectedV7208Sphere
#print axioms selectedV7208Two
#print axioms selectedV7208Higher
#print axioms selectedV7208Relation
#print axioms selectedV7208Tetra
#print axioms selectedV7208Rep
#print axioms selectedV7208Coordinates
#print axioms selectedV7208Mul
#print axioms selectedV7208ZeroEdge
#print axioms selectedV7208Simply
#print axioms selectedV7208Discrete
#print axioms selectedV7208EM
#print axioms selectedV7208FibreType
#print axioms selectedV7208IntegralType
#print axioms selectedV7208Seen
#print axioms selectedV7208Winding
#print axioms selectedV7208Monodromy
#print axioms selectedV7208Residual
#print axioms selectedV7208Criterion
#print axioms selectedV7208Unique
#print axioms selectedV7208Descent
#print axioms selectedV7208Recurrence
#print axioms selectedV7208Pullback
#print axioms selectedV7208Pre
#print axioms selectedV7208Detect
#print axioms selectedV7208NoReplacement
#print axioms selectedV7208NoClass
#print axioms selectedV7208Interval
end
end KUOS.Architecture.QiC60KanV7208
