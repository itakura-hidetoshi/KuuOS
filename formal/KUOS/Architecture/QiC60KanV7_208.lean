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
    split_ifs <;> first | exact a | exact le_rfl | omega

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
      ((show Bar207 1 from r.app _ b).property.1 _ _ le_rfl)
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
  exact ((show Bar207 k from f.app _ x).property.1 _ _ a).trans
    ((show Bar207 k from g.app _ x).property.1 _ _ a).symm

section
variable (H : bar207 ⊗ T₁ ⟶ bar207)
def prism208 (b : Bar207 n) (t : J n →o Fin 2) : Bar207 n :=
  H.app (op ⦋n⦌) (b,SSet.stdSimplex.objMk (m := op ⦋n⦌) t)

def link208 (x : Bool) (i j : Fin 2) (a : i ≤ j) :=
  (prism208 H (edgeBar207 x) (seg208 i j a)).val 0 1

theorem selectedV7208Link (b : Bar207 n) (t : J n →o Fin 2) (i j : J n) (a : i ≤ j) :
    (prism208 H b t).val i j = link208 H (b.val i j) (t i) (t j) (t.monotone a) := by
  let g : ⦋1⦌ ⟶ ⦋n⦌ := SimplexCategory.Hom.mk (seg208 i j a)
  have e : prism208 H (restrict207 g.toOrderHom b) (t.comp g.toOrderHom) =
      restrict207 g.toOrderHom (prism208 H b t) :=
    ConcreteCategory.congr_hom (H.naturality g.op)
      (b,SSet.stdSimplex.objMk (m := op ⦋n⦌) t)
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
    rw [← selectedV7208Link,← selectedV7208Link,← selectedV7208Link]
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
local notation "o₈" => (show bar207 _⦋0⦌ from base207 (B₀ 0))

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
  app i := TypeCat.ofHom fun x => ⟨f.app i x,fun a b =>
    congrArg (fun q : Bar207 i.unop.len => q.val a b)
      (ConcreteCategory.congr_hom (NatTrans.congr_app h i) x)⟩
  naturality _ _ g := by
    apply ConcreteCategory.hom_ext
    intro x
    exact Subtype.ext (ConcreteCategory.congr_hom (f.naturality g) x)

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
    fun _ _ _ h => z.property.1 _ _ _ (h.imp f.monotone f.monotone),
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
  · exact selectedV7208Slide.2
  exact selectedV7208Slide.1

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
end
end KUOS.Architecture.QiC60KanV7208
