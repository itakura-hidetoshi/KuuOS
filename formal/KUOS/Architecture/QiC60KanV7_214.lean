import KUOS.Architecture.QiC60KanV7_213

/-! Relative cylinders and cohomology comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 1000000
noncomputable section


local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "P₆" => selectedV7120Pull
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "N₆" => selectedV7120Nerve
local notation "Y₆" => TopCat.of (Subtype (Set.range selectedV7129Matrix))
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}


local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj
local notation "L₇" => selectedV7136Lift
local notation "c₇" => selectedV7136Color
local notation "U₇" => selectedV7136Transition
local notation "A₇" => selectedV7133Cell

local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "R₉" => selectedV7143Simplex
local notation "Y₉" => (SSet.toTop.obj bar207)
local notation "Z₉" => (SSet.toTop.obj K208)
local notation "p₉" => (SSet.toTop.map project207)
local notation "par₀" => selectedV7120Parity
local notation "p₀" => selectedV7128Parity
local notation "s₀" => selectedV7120Section
local notation "d₈" => selectedV7138Winding
local notation "a₀" => selectedV7128Integer
local notation "v₀" => selectedV7120Vector
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "base₀" => selectedV7124Base
open CategoryTheory.MonoidalCategory


variable {A : SSet.{0}} {f : A ⟶ bar207}
open CategoryTheory.Limits

/- The support clause is needed to transport the time coordinate. -/
theorem selectedV7214Merge (G : Mesh210 n m) {a b : ℕ} (D : Mesh210 a b) (f : J n →o J a) (g : J m →o J b)
    (x : S₆ n) (y : S₆ m) :
    ∃ (u : J G.d →o J G.d) (v : J G.d →o J D.d),
      (∀ i, (joint210 G x y).val i ≠ 0 → u i = i) ∧
      M₆ u (joint210 G x y) = joint210 G x y ∧
      M₆ v (joint210 G x y) = joint210 D (M₆ f x) (M₆ g y) ∧
      (∀ i, row210 D (v i) = f (row210 G (u i))) ∧
      (∀ i, col210 D (v i) = g (col210 G (u i))) := by
  let z := joint210 G x y
  obtain ⟨p,l,h,r⟩ := selectedV7205Support z
  let u := p.toOrderHom
  let F := fun i => D.E.symm (f (row210 G i),g (col210 G i))
  have t (i) : D.E (F i) = (f (row210 G i),g (col210 G i)) := D.E.apply_symm_apply _
  have mono : Monotone (F ∘ u) := by
    intro i j a
    apply (D.ord _ _).mpr
    simp only [Function.comp_apply,t]
    rcases (f.monotone ((row210 G).monotone (u.monotone a))).lt_or_eq with b|b
    · exact Or.inl b
    exact Or.inr ⟨b,g.monotone (selectedV7210Sorted G x y u h a)⟩
  let v : J G.d →o J D.d := ⟨_,mono⟩
  refine ⟨u,v,r,l,?_,fun i => congrArg Prod.fst (t (u i)),fun i => congrArg Prod.snd (t (u i))⟩
  apply Subtype.ext
  funext i
  change FunOnFinite.linearMap ℝ ℝ v z.val i = mass210 _ _ (row210 D i) (col210 D i)
  rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter]
  refine Eq.trans ?_ ((selectedV7210Sum G (fun s k => if f s = row210 D i ∧ g k = col210 D i
    then mass210 x y s k else 0)).trans (selectedV7210Block f g x y _ _))
  apply Finset.sum_congr rfl
  intro j _
  by_cases b : z.val j = 0
  · change (if v j = i then z.val j else 0) = (if _ then z.val j else 0)
    simp [b]
  have a : v j = F j := congrArg F (show u j = j from r j b)
  have e : v j = i ↔ f (row210 G j) = row210 D i ∧ g (col210 G j) = col210 D i := by
    rw [a,← D.E.injective.eq_iff,t,Prod.ext_iff]
    rfl
  simp only [e]
  rfl

abbrev Z₁₄ (A : SSet.{0}) := SSet.toTop.obj A
abbrev H₁₄ (A : SSet.{0}) := Z₁₄ (A ⊗ T₁)

theorem selectedV7214Map {B : SSet.{0}} (g : A ⟶ B) (q : A _⦋n⦌) (x : S₆ n) :
    SSet.toTop.map g (R₉ A q x) = R₉ B (g.app (op ⦋n⦌) q) x := by
  have e := ConcreteCategory.congr_hom
    (NatTrans.congr_app (sSetTopAdj.unit.naturality g) (op ⦋n⦌)) q
  exact congrArg (fun u => TopCat.toSSetObjEquiv (Z₁₄ B) (op ⦋n⦌) u x) e.symm

def piece214 (q : A _⦋n⦌) (r : J m →o J n) (t : J m →o Fin 2) :=
  R₉ (A ⊗ T₁) (xy210 q r t)

theorem selectedV7214Piece {d : ℕ} (q : A _⦋n⦌) (r : J m →o J n)
    (t : J m →o Fin 2) (u : J d →o J m) (x : S₆ d) :
    piece214 q r t (M₆ u x) = piece214 q (r.comp u) (t.comp u) x := by
  unfold piece214
  rw [← selectedV7210XY]
  exact (selectedV7143Unit _ (SimplexCategory.Hom.mk u) _ _).symm

theorem selectedV7214Agree (q : A _⦋n⦌) (r : J m →o J n)
    (t v : J m →o Fin 2) (z : S₆ m) (e : ∀ i, z.val i ≠ 0 → t i = v i) :
    piece214 q r t z = piece214 q r v z := by
  obtain ⟨p,h,a,_⟩ := selectedV7205Support z
  have w : t.comp p.toOrderHom = v.comp p.toOrderHom :=
    DFunLike.ext _ _ fun i => e _ (a i)
  have k : M₆ p.toOrderHom z = z := h
  rw [← k,selectedV7214Piece,selectedV7214Piece,w]

section
variable (G : Mesh210 n 1)

def fits214 (t : J G.d →o Fin 2) (z : S₆ G.d) :=
  ∀ i, z.val i ≠ 0 → t i = col210 G i

theorem selectedV7214Time (x : S₆ n) (y : S₆ 1) :
    ∃ t, fits214 G t (joint210 G x y) := by
  obtain ⟨p,_,h,r⟩ := selectedV7205Support (joint210 G x y)
  refine ⟨⟨_,selectedV7210Sorted G x y p.toOrderHom h⟩,fun i hi => ?_⟩
  exact congrArg (col210 G) (r i hi)

def prism214 (q : A _⦋n⦌) (x : S₆ n) (y : S₆ 1) :=
  piece214 q (row210 G) (Classical.choose (selectedV7214Time G x y)) (joint210 G x y)

theorem selectedV7214Prism (q : A _⦋n⦌) (x : S₆ n) (y : S₆ 1) (t : J G.d →o Fin 2)
    (h : fits214 G t (joint210 G x y)) :
    prism214 G q x y = piece214 q (row210 G) t (joint210 G x y) :=
  selectedV7214Agree _ _ _ _ _ fun i hi =>
    (Classical.choose_spec (selectedV7214Time G x y) i hi).trans (h i hi).symm

theorem selectedV7214Cont (q : A _⦋n⦌) :
    Continuous (fun z : S₆ n × S₆ 1 => prism214 G q z.1 z.2) := by
  classical
  apply continuous_iff_isClosed.mpr
  intro W hW
  let Jt := fun z : S₆ n × S₆ 1 => joint210 G z.1 z.2
  let D := fun t : J G.d →o Fin 2 => {z | fits214 G t (Jt z)}
  have c (t) : IsClosed (D t) := by
    have e : D t = ⋂ i, {z | (Jt z).val i = 0 ∨ t i = col210 G i} := by
      ext z
      simp [D,fits214,imp_iff_not_or]
    rw [e]
    apply isClosed_iInter
    intro i
    by_cases a : t i = col210 G i
    · simp [a]
    simp only [a,or_false]
    exact isClosed_eq ((continuous_apply i).comp
      (continuous_subtype_val.comp (selectedV7210Joint G))) continuous_const
  have e : (fun z : S₆ n × S₆ 1 => prism214 G q z.1 z.2) ⁻¹' W =
      ⋃ t, D t ∩ ((piece214 q (row210 G) t ∘ Jt) ⁻¹' W) := by
    ext z
    simp only [Set.mem_preimage,Set.mem_iUnion,Set.mem_inter_iff,Function.comp_apply]
    constructor
    · intro h
      exact ⟨_,Classical.choose_spec (selectedV7214Time G z.1 z.2),h⟩
    rintro ⟨t,k,h⟩
    rwa [selectedV7214Prism G q _ _ t k]
  rw [e]
  letI : Finite (J G.d →o Fin 2) := Finite.of_injective
    (fun t : J G.d →o Fin 2 => (⇑t : J G.d → Fin 2)) DFunLike.coe_injective
  exact isClosed_iUnion_of_finite fun t => (c t).inter
    (hW.preimage ((piece214 q (row210 G) t).continuous.comp (selectedV7210Joint G)))

set_option maxHeartbeats 2400000 in
theorem selectedV7214Natural (D : Mesh210 m 1) (q : A _⦋m⦌)
    (f : J n →o J m) (x : S₆ n) (y : S₆ 1) :
    prism214 G (sub209 q f) x y = prism214 D q (M₆ f x) y := by
  let g : J 1 →o J 1 := OrderHom.id
  obtain ⟨u,v,fixu,l,r,e,h⟩ := selectedV7214Merge G D f g x y
  have idy : M₆ g y = y := _root_.stdSimplex.map_id_apply y
  rw [idy] at r
  let t := Classical.choose (selectedV7214Time D (M₆ f x) y)
  have b : fits214 G (t.comp v) (joint210 G x y) := by
    intro i hi
    have a : (joint210 D (M₆ f x) y).val (v i) ≠ 0 := by
      rw [← r]
      intro bad
      have w : (joint210 G x y).val i ≤ (M₆ v (joint210 G x y)).val (v i) := by
        change _ ≤ FunOnFinite.linearMap ℝ ℝ v (joint210 G x y).val (v i)
        rw [FunOnFinite.linearMap_apply_apply]
        exact Finset.single_le_sum (fun j _ => (joint210 G x y).property.1 j)
          (Finset.mem_filter.mpr ⟨Finset.mem_univ _,rfl⟩)
      exact hi (le_antisymm (w.trans_eq bad) ((joint210 G x y).property.1 i))
    exact (Classical.choose_spec (selectedV7214Time D (M₆ f x) y) _ a).trans
      ((h i).trans (congrArg (col210 G) (fixu i hi)))
  have p : (row210 D).comp v = f.comp ((row210 G).comp u) := DFunLike.ext _ _ e
  rw [selectedV7214Prism G _ _ _ _ b]
  change _ = piece214 q (row210 D) t (joint210 D (M₆ f x) y)
  rw [← r,selectedV7214Piece,p]
  conv_lhs => rw [← l,selectedV7214Piece]
  have a : sub209 (sub209 q f) ((row210 G).comp u) =
      sub209 q (f.comp ((row210 G).comp u)) :=
    ConcreteCategory.congr_hom (A.map_comp (op209 f) (op209 ((row210 G).comp u))).symm q
  refine (selectedV7214Agree (sub209 q f) ((row210 G).comp u) ((t.comp v).comp u) (t.comp v) (joint210 G x y) (fun i hi =>
    congrArg (t.comp v) (fixu i hi))).trans ?_
  unfold piece214 xy210
  rw [a]
end

theorem selectedV7214Descend (A : SSet.{0}) :
    ∃ d : C(Z₁₄ A × S₆ 1,H₁₄ A), ∀ n (q : A _⦋n⦌) x y,
      d (R₉ A q x,y) = prism214 (mesh210 n 1) q x y := by
  obtain ⟨D,h⟩ := selectedV7143Descend (K := A) (B := S₆ 1 → H₁₄ A)
    (fun n q => prism214 (mesh210 n 1) q) (by
      intro a b g q x
      exact funext fun y => selectedV7214Natural _ _ q g.toOrderHom x y)
  have c (p) : Continuous (D p) := by
    obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := A) p
    rw [h]
    exact (selectedV7214Cont _ _).comp (continuous_const.prodMk continuous_id)
  let F := fun p => (⟨_,c p⟩ : C(S₆ 1,H₁₄ A))
  have k : Continuous F := by
    apply continuous_def.mpr
    intro W o
    apply selectedV7143Open
    intro n q
    have a : Continuous (F ∘ R₉ A q) := by
      apply ContinuousMap.continuous_of_continuous_uncurry
      change Continuous (fun z : S₆ n × S₆ 1 => D (R₉ A q z.1) z.2)
      simp only [h]
      exact selectedV7214Cont _ _
    exact o.preimage a
  exact ⟨⟨fun z => F z.1 z.2,continuous_eval.comp ((k.comp continuous_fst).prodMk continuous_snd)⟩,
    fun n q x y => congrFun (h n q x) y⟩

def cyl214 (A : SSet.{0}) := Classical.choose (selectedV7214Descend A)

theorem selectedV7214Cell (q : A _⦋n⦌) (x : S₆ n) (y : S₆ 1) :
    cyl214 A (R₉ A q x,y) = prism214 (mesh210 n 1) q x y :=
  Classical.choose_spec (selectedV7214Descend A) _ _ _ _

theorem selectedV7214Vertex (G : Mesh210 n 1) (x : S₆ n) (i : Fin 2) :
    fits214 G (OrderHom.const _ i) (joint210 G x (V₆ i)) := by
  intro j h
  change i = col210 G j
  by_contra a
  have b : (V₆ i : S₆ 1).val (col210 G j) = 0 := by
    simp [_root_.stdSimplex.vertex,Pi.single_apply,a,Ne.symm a]
  apply h
  change mass210 x (V₆ i) _ _ = 0
  unfold mass210
  rw [b,add_zero]
  exact max_eq_right (sub_nonpos.mpr ((min_le_right _ _).trans (le_max_right _ _)))

theorem selectedV7214Ends (p : Z₁₄ A) :
    cyl214 A (p,V₆ 0) = SSet.toTop.map SSet.ι₀ p ∧
    cyl214 A (p,V₆ 1) = SSet.toTop.map SSet.ι₁ p := by
  obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := A) p
  let G := mesh210 n 1
  constructor
  · rw [selectedV7214Cell,selectedV7214Prism G _ _ _ _ (selectedV7214Vertex G x 0),
      selectedV7214Map]
    refine Eq.trans (selectedV7143Unit (A ⊗ T₁) (SimplexCategory.Hom.mk (row210 G))
      (SSet.ι₀.app (op ⦋n⦌) q) (joint210 G x (V₆ 0))) ?_
    exact congrArg (R₉ _ _) (selectedV7210Rows G x _)
  rw [selectedV7214Cell,selectedV7214Prism G _ _ _ _ (selectedV7214Vertex G x 1),
    selectedV7214Map]
  refine Eq.trans (selectedV7143Unit (A ⊗ T₁) (SimplexCategory.Hom.mk (row210 G))
    (SSet.ι₁.app (op ⦋n⦌) q) (joint210 G x (V₆ 1))) ?_
  exact congrArg (R₉ _ _) (selectedV7210Rows G x _)

theorem selectedV7214Base (f : A ⟶ bar207) (p : Z₁₄ A) (y : S₆ 1) :
    SSet.toTop.map (wide210 f) (cyl214 A (p,y)) = SSet.toTop.map f p := by
  obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := A) p
  let G := mesh210 n 1
  rw [selectedV7214Cell,prism214,piece214,selectedV7214Map]
  refine Eq.trans (selectedV7214Map f (sub209 q (row210 G)) (joint210 G x y)).symm ?_
  apply congrArg (SSet.toTop.map f)
  exact (selectedV7143Unit A (SimplexCategory.Hom.mk (row210 G)) q (joint210 G x y)).trans
    (congrArg (R₉ A q) (selectedV7210Rows G x y))

abbrev TopLift214 (f : A ⟶ bar207) :=
  {u : Z₁₄ A ⟶ X₀ // u ≫ p₉ = SSet.toTop.map f}

def realize214 (s : Lift210 f) : TopLift214 f :=
  ⟨SSet.toTop.map s.val,by rw [← SSet.toTop.map_comp,s.property]⟩

def path214 (s t : TopLift214 f) : Prop :=
  ∃ H : C(Z₁₄ A × S₆ 1,X₀), (∀ p, H (p,V₆ 0) = s.val p) ∧
    (∀ p, H (p,V₆ 1) = t.val p) ∧ ∀ p y, proj209 (H (p,y)) = SSet.toTop.map f p

theorem selectedV7214Realize (s t : Lift210 f) (h : rel210 s t) :
    path214 (realize214 s) (realize214 t) := by
  obtain ⟨H,a,b⟩ := h
  refine ⟨(SSet.toTop.map H.val).hom.comp (cyl214 A),fun p => ?_,fun p => ?_,fun p y => ?_⟩
  · change SSet.toTop.map H.val (cyl214 A (p,V₆ 0)) = SSet.toTop.map s.val p
    rw [(selectedV7214Ends p).1,← a,SSet.toTop.map_comp]
    rfl
  · change SSet.toTop.map H.val (cyl214 A (p,V₆ 1)) = SSet.toTop.map t.val p
    rw [(selectedV7214Ends p).2,← b,SSet.toTop.map_comp]
    rfl
  change (SSet.toTop.map H.val ≫ p₉) (cyl214 A (p,y)) = _
  rw [← SSet.toTop.map_comp,H.property,selectedV7214Base]

abbrev topClass214 (f : A ⟶ bar207) := Quot (path214 (f := f))
def compare214 (f : A ⟶ bar207) : Quot (rel210 (f := f)) → topClass214 f :=
  Quot.lift (fun s => Quot.mk _ (realize214 s)) (fun _ _ h => Quot.sound (selectedV7214Realize _ _ h))

theorem selectedV7214Const (x : S₆ n) (i : Fin 2) :
    M₆ (fun _ : J n => i) x = V₆ i := by
  let r := fun _ : J n => (0 : J 0)
  let t := fun _ : J 0 => i
  change M₆ (t ∘ r) x = _
  rw [← _root_.stdSimplex.map_comp_apply,show M₆ r x = V₆ 0 from Subsingleton.elim _ _,
    _root_.stdSimplex.map_vertex]
  rfl

def sample214 (H : C(Z₁₄ A × S₆ 1,X₀)) (q : (A ⊗ T₁) _⦋n⦌) : C(S₆ n,X₀) :=
  ⟨fun x => H (R₉ A q.1 x,M₆ (idx q.2) x),H.continuous.comp
    ((R₉ A q.1).continuous.prodMk (_root_.stdSimplex.continuous_map (idx q.2)))⟩

def trace214 (H : C(Z₁₄ A × S₆ 1,X₀)) : A ⊗ T₁ ⟶ sing211 N₆ where
  app i := TypeCat.ofHom fun q => (TopCat.toSSetObjEquiv X₀ i).symm (sample214 H q)
  naturality {i j} g := by
    obtain ⟨⟨n⟩⟩ := i
    obtain ⟨⟨m⟩⟩ := j
    apply ConcreteCategory.hom_ext
    intro q
    apply (TopCat.toSSetObjEquiv X₀ (op ⦋m⦌)).injective
    apply ContinuousMap.ext
    intro x
    change H (R₉ A (A.map g q.1) x,M₆ (idx q.2 ∘ g.unop.toOrderHom) x) =
      H (R₉ A q.1 (M₆ g.unop.toOrderHom x),M₆ (idx q.2) (M₆ g.unop.toOrderHom x))
    rw [← _root_.stdSimplex.map_comp_apply]
    exact congrArg (fun a => H (a,_)) (selectedV7143Unit A g.unop q.1 x)

theorem selectedV7214Trace (s t : TopLift214 f) (h : path214 s t) :
    ∃ R : A ⊗ T₁ ⟶ sing211 N₆, SSet.ι₀ ≫ R = adj211 s.val ∧ SSet.ι₁ ≫ R = adj211 t.val ∧
      R ≫ TopCat.toSSet.map p₉ = wide210 f ≫ unit211 bar207 := by
  obtain ⟨H,a,b,k⟩ := h
  refine ⟨trace214 H,?_,?_,?_⟩
  · apply NatTrans.ext
    funext i
    obtain ⟨⟨n⟩⟩ := i
    apply ConcreteCategory.hom_ext
    intro q
    apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
    apply ContinuousMap.ext
    intro x
    change H (R₉ A q x,M₆ (fun _ : J n => (0 : Fin 2)) x) = s.val (R₉ A q x)
    rw [selectedV7214Const,a]
  · apply NatTrans.ext
    funext i
    obtain ⟨⟨n⟩⟩ := i
    apply ConcreteCategory.hom_ext
    intro q
    apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
    apply ContinuousMap.ext
    intro x
    change H (R₉ A q x,M₆ (fun _ : J n => (1 : Fin 2)) x) = t.val (R₉ A q x)
    rw [selectedV7214Const,b]
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro q
  apply (TopCat.toSSetObjEquiv Y₉ (op ⦋n⦌)).injective
  apply ContinuousMap.ext
  intro x
  exact (k (R₉ A q.1 x) (M₆ (idx q.2) x)).trans (selectedV7214Map f q.1 x)

abbrev Decoder214 := Lift210 parity212

theorem selectedV7214Decoder : Nonempty Decoder214 := by
  obtain ⟨r,h⟩ := selectedV7213Singular
  exact ⟨⟨r,h⟩⟩

def restore214 (d : Decoder214) (s : TopLift214 f) : Lift210 f :=
  ⟨adj211 s.val ≫ d.val,by
    rw [Category.assoc,d.property,parity212,← Category.assoc,
      selectedV7211Square f _ s.property,Category.assoc,selectedV7212Back,Category.comp_id]⟩

theorem selectedV7214Restore (d : Decoder214) (s t : TopLift214 f) (h : path214 s t) :
    rel210 (restore214 d s) (restore214 d t) := by
  obtain ⟨R,a,b,k⟩ := selectedV7214Trace s t h
  refine ⟨⟨R ≫ d.val,?_⟩,?_,?_⟩
  · rw [Category.assoc,d.property,parity212,← Category.assoc,k,Category.assoc,
      selectedV7212Back,Category.comp_id]
  · exact (Category.assoc _ _ _).symm.trans (congrArg (· ≫ d.val) a)
  exact (Category.assoc _ _ _).symm.trans (congrArg (· ≫ d.val) b)

def read214 (d : Decoder214) (f : A ⟶ bar207) : topClass214 f → Quot (rel210 (f := f)) :=
  Quot.lift (fun s => Quot.mk _ (restore214 d s)) (fun _ _ h => Quot.sound (selectedV7214Restore d _ _ h))

def invariant214 (d : Decoder214) (s : Lift210 f) : topClass214 f → H210 f :=
  (classify210 s) ∘ read214 d f

theorem selectedV7214Invariant (d : Decoder214) (s : Lift210 f) (u v : TopLift214 f) :
    invariant214 d s (Quot.mk _ u) = invariant214 d s (Quot.mk _ v) ↔
      Relation.EqvGen rel210 (restore214 d u) (restore214 d v) :=
  selectedV7210Relative s _ _

#print axioms selectedV7214Merge
#print axioms selectedV7214Map
#print axioms selectedV7214Piece
#print axioms selectedV7214Agree
#print axioms selectedV7214Time
#print axioms selectedV7214Prism
#print axioms selectedV7214Cont
#print axioms selectedV7214Natural
#print axioms selectedV7214Descend
#print axioms selectedV7214Cell
#print axioms selectedV7214Vertex
#print axioms selectedV7214Ends
#print axioms selectedV7214Base
#print axioms selectedV7214Realize
#print axioms selectedV7214Const
#print axioms selectedV7214Trace
#print axioms selectedV7214Decoder
#print axioms selectedV7214Restore
#print axioms selectedV7214Invariant
end
end KUOS.Architecture.QiC60KanV7214
