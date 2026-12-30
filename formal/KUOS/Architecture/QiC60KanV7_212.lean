import KUOS.Architecture.QiC60KanV7_211
import Mathlib.Topology.TietzeExtension

/-! Countable compact presentations and ordinary product topology.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7212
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



open Set
variable {K : SSet.{0}}
local notation "rim" => SelectedV7134Rim

theorem selectedV7212Point (p : SSet.toTop.obj K) : IsClosed ({p} : Set (SSet.toTop.obj K)) := by
  obtain ⟨c,h,closed⟩ := selectedV7143Code K
  have e : ({p} : Set (SSet.toTop.obj K)) = c ⁻¹' {c p} := by
    ext x
    change x = p ↔ c x = c p
    exact ⟨congrArg c,fun t => (h x).1.symm.trans
      ((congrArg (selectedV7143Read K) t).trans (h p).1)⟩
  rw [e]
  exact closed _ (fun _ ha _ hb _ => (mem_singleton_iff.mp ha).trans (mem_singleton_iff.mp hb).symm)

theorem selectedV7212Rim (n : ℕ) : IsClosed (rim n) := by
  have e : rim n = ⋃ i : J n, setOf (fun x : S₆ n => x.val i = 0) := by
    ext x
    rw [mem_iUnion]
    rfl
  rw [e]
  exact isClosed_iUnion_of_finite fun i =>
    isClosed_eq ((continuous_apply i).comp continuous_subtype_val) continuous_const

def good212 (a b : SSet.toTop.obj K) (i : ℕ) (q : K _⦋i⦌) (v : S₆ i → ℝ) :=
  Continuous v ∧ ∀ x, (R₉ K q x = a → v x = 0) ∧ (R₉ K q x = b → v x = 1)

theorem selectedV7212Cell (a b : SSet.toTop.obj K) (ne : a ≠ b)
    (n : ℕ) (d : SelectedV7134Data K ℝ) (h : SelectedV7134Coherent n d)
    (hd : ∀ i q, SelectedV7134Old K n q → good212 a b i q (d i q))
    (p : K.nonDegenerate n) :
    ∃ v, good212 a b n p.val v ∧ SelectedV7134Matches n d p v := by
  classical
  obtain ⟨u,hu⟩ := selectedV7134RimValue d h p.val
  let v := fun x : S₆ n => if hx : x ∈ rim n then u ⟨x,hx⟩ else
    if R₉ K p.val x = a then (0 : ℝ) else 1
  have edge (x : S₆ n) (hx : x ∈ rim n) : v x = u ⟨x,hx⟩ := dif_pos hx
  have face (i : Fin (n+1)) (x : S₆ n) (hi : x.val i = 0) :
      ∃ r : ⦋n⦌ ⟶ ⦋n⦌, ¬ Epi r ∧ ∀ y : S₆ n, y.val i = 0 →
        v y = d n ((K).map r.op p.val) y ∧ M₆ r y = y := by
    obtain ⟨r,a,c⟩ := selectedV7134Omit i x hi
    have hr : ¬ Epi r := fun e => by
      obtain ⟨k,hk⟩ := SimplexCategory.epi_iff_surjective.mp e i
      exact a k hk
    refine ⟨r,hr,?_⟩
    intro y hy
    have fix : ∀ k, y.val k ≠ 0 → r k = k :=
      fun k hk => c k (fun e => hk (e.symm ▸ hy))
    exact ⟨(edge y ⟨i,hy⟩).trans (hu ⟨y,⟨i,hy⟩⟩ r hr fix),selectedV7134Fix r _ fix⟩
  have cv : ContinuousOn v (rim n) := by
    apply continuousOn_iff_continuous_restrict.mpr
    apply continuous_def.mpr
    intro W o
    refine selectedV7134Finite (fun i : J n => setOf (fun x : ↥(rim n) => x.val.val i = 0))
      (fun i => isClosed_eq ((continuous_apply i).comp
        (continuous_subtype_val.comp continuous_subtype_val)) continuous_const)
      (fun z => z.property) _ ?_
    intro i
    by_cases t : ∃ x : S₆ n, x.val i = 0
    · obtain ⟨x,hx⟩ := t
      obtain ⟨r,hr,f⟩ := face i x hx
      refine ⟨_,o.preimage ((hd n _ (selectedV7134Boundary r hr p.val)).1.comp
        (show Continuous (fun x : ↥(rim n) => x.val) from continuous_subtype_val)),?_⟩
      intro y hy
      change v y.val ∈ W ↔ d n (K.map r.op p.val) y.val ∈ W
      rw [(f y.val hy).1]
    exact ⟨Set.univ,isOpen_univ,fun y hy => (t ⟨y.val,hy⟩).elim⟩
  have values (x : S₆ n) :
      (R₉ K p.val x = a → v x = 0) ∧ (R₉ K p.val x = b → v x = 1) := by
    by_cases hx : x ∈ rim n
    · obtain ⟨i,hi⟩ := hx
      obtain ⟨r,hr,f⟩ := face i x hi
      have g := (hd n _ (selectedV7134Boundary r hr p.val)).2 x
      rw [selectedV7143Unit,(f x hi).2,← (f x hi).1] at g
      exact g

    simp only [v,dif_neg hx]
    exact ⟨fun t => if_pos t,fun t => if_neg (fun e => ne (e.symm.trans t))⟩
  let A := (R₉ K p.val) ⁻¹' {a}
  let B := (R₉ K p.val) ⁻¹' {b}
  have ca : IsClosed A := (selectedV7212Point a).preimage (R₉ K p.val).continuous
  have cb : IsClosed B := (selectedV7212Point b).preimage (R₉ K p.val).continuous
  have va : ContinuousOn v A := continuousOn_const.congr fun x hx => (values x).1 hx
  have vb : ContinuousOn v B := continuousOn_const.congr fun x hx => (values x).2 hx
  let S := rim n ∪ (A ∪ B)
  have cs : IsClosed S := (selectedV7212Rim n).union (ca.union cb)
  have vs : ContinuousOn v S := cv.union_of_isClosed (va.union_of_isClosed vb ca cb)
    (selectedV7212Rim n) (ca.union cb)
  let w : C(↥S,ℝ) := ⟨S.restrict v,continuousOn_iff_continuous_restrict.mp vs⟩
  obtain ⟨g,e⟩ := ContinuousMap.exists_restrict_eq cs w
  have gv (x : S₆ n) (hx : x ∈ S) : g x = v x := DFunLike.congr_fun e ⟨x,hx⟩
  refine ⟨g,⟨g.continuous,fun x => ⟨fun t => (gv x (.inr (.inl t))).trans ((values x).1 t),
    fun t => (gv x (.inr (.inr t))).trans ((values x).2 t)⟩⟩,?_⟩
  intro i f hf x
  have r := selectedV7134Miss f hf x
  rw [gv _ (.inl r),edge _ r]
  exact selectedV7134RimMap d h p.val u hu f hf x

theorem selectedV7212Separate (a b : SSet.toTop.obj K) (ne : a ≠ b) :
    ∃ f : C(SSet.toTop.obj K,ℝ), f a = 0 ∧ f b = 1 := by
  let G := fun (_ : ℕ) => good212 a b
  let z : SelectedV7134Data K ℝ := fun _ _ _ => 0
  have pull : ∀ l {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : K _⦋j⦌) v,
      G l j q v → G l i (K.map f.op q) (fun x => v (M₆ f x)) := by
    intro l i j f q v h
    refine ⟨h.1.comp (_root_.stdSimplex.continuous_map f),?_⟩
    intro x
    rw [selectedV7143Unit]
    exact h.2 _
  obtain ⟨d,h,g⟩ := selectedV7134Tower G z (fun _ _ _ _ u => u) pull
    (selectedV7212Cell a b ne)
  have nat : ∀ {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : K _⦋j⦌) (x : S₆ i),
      d i (K.map f.op q) x = d j q (M₆ f x) := by
    intro i j f q x
    exact h (j+1) f q (K.mem_skeleton q (by omega)) x
  obtain ⟨F,e⟩ := selectedV7143Descend (K := K) d nat
  have c : Continuous F := by
    apply continuous_def.mpr
    intro W o
    apply selectedV7143Open
    intro i q
    change IsOpen ((F ∘ R₉ K q) ⁻¹' W)
    rw [show F ∘ R₉ K q = d i q from funext (e i q)]
    exact o.preimage (g i q).1
  refine ⟨⟨F,c⟩,?_,?_⟩
  · obtain ⟨i,q,x,r⟩ := selectedV7143Present a
    exact (congrArg F r.symm).trans ((e i q x).trans (((g i q).2 x).1 r))
  obtain ⟨i,q,x,r⟩ := selectedV7143Present b
  exact (congrArg F r.symm).trans ((e i q x).trans (((g i q).2 x).2 r))

theorem selectedV7212Hausdorff (K : SSet.{0}) : T2Space (SSet.toTop.obj K) := by
  constructor
  intro x y h
  obtain ⟨f,a,b⟩ := selectedV7212Separate x y h
  have n : f x ≠ f y := by rw [a,b]; exact zero_ne_one
  obtain ⟨U,V,u,v,p,q,d⟩ := t2_separation n
  exact ⟨f ⁻¹' U,f ⁻¹' V,u.preimage f.continuous,v.preimage f.continuous,p,q,d.preimage f⟩


section Products
variable {X Y : Type} [TopologicalSpace X] [TopologicalSpace Y]

/-- An increasing compact family which detects opens. -/
def presented212 (X : Type) [TopologicalSpace X] : Prop :=
  ∃ F : ℕ → Set X, (∀ n, IsCompact (F n)) ∧ Monotone F ∧
    ∀ U : Set X, (∀ i, IsOpen ((Subtype.val : ↥(F i) → X) ⁻¹' U)) → IsOpen U

theorem selectedV7212Present {ι : Type} [Countable ι] (d : ι → ℕ)
    (c : ∀ i, C(S₆ (d i),X))
    (h : ∀ U : Set X, (∀ i, IsOpen (c i ⁻¹' U)) → IsOpen U) :
    presented212 X := by
  obtain ⟨e,he⟩ := Countable.exists_injective_nat ι
  let F := fun n : ℕ => ⋃ i ∈ e ⁻¹' Set.Iic n, Set.range (c i)
  refine ⟨F,?_,?_,?_⟩
  · intro n
    exact ((Set.finite_Iic n).preimage he.injOn).isCompact_biUnion
      (fun i _ => isCompact_range (c i).continuous)
  · intro i j hij x hx
    obtain ⟨k,hk,r⟩ := Set.mem_iUnion₂.mp hx
    exact Set.mem_iUnion₂.mpr ⟨k,le_trans (show e k ≤ i from hk) hij,r⟩
  intro U o
  apply h
  intro i
  have t (x : S₆ (d i)) : c i x ∈ F (e i) :=
    Set.mem_iUnion₂.mpr ⟨i,(show e i ≤ e i from le_rfl),⟨x,rfl⟩⟩
  let g : C(S₆ (d i),↥(F (e i))) := ⟨fun x => ⟨c i x,t x⟩,
    Continuous.subtype_mk (c i).continuous _⟩
  exact (o (e i)).preimage g.continuous

def grows212 (F K L : Set X) :=
  K ⊆ L ∧ ∃ V : Set X, IsOpen V ∧ K ⊆ V ∧ V ∩ F ⊆ L

variable [T2Space X] [T2Space Y]

def checked212 (W : Set (X × Y)) :=
  ∀ (K : Set X) (L : Set Y), IsCompact K → IsCompact L →
    IsOpen ((fun p : ↥K × ↥L => (p.1.val,p.2.val)) ⁻¹' W)

omit [T2Space Y] in
theorem selectedV7212Grow (W : Set (X × Y)) (h : checked212 W)
    (K F : Set X) (L : Set Y) (k : IsCompact K) (f : IsCompact F) (l : IsCompact L)
    (e : K ×ˢ L ⊆ W) :
    ∃ A : Set X, IsCompact A ∧ grows212 F K A ∧ A ×ˢ L ⊆ W := by
  let D := K ∪ F
  have d : IsCompact D := k.union f
  letI : CompactSpace ↥D := isCompact_iff_compactSpace.mp d
  letI : CompactSpace ↥L := isCompact_iff_compactSpace.mp l
  let S := (Subtype.val : ↥D → X) ⁻¹' K
  have c : IsCompact S := (k.isClosed.preimage continuous_subtype_val).isCompact
  have sub : S ×ˢ (Set.univ : Set ↥L) ⊆ (fun p : ↥D × ↥L => (p.1.val,p.2.val)) ⁻¹' W :=
    fun p hp => e ⟨hp.1,p.2.property⟩
  obtain ⟨U,V,o,_,inc,all,good⟩ := generalized_tube_lemma c isCompact_univ (h D L d l) sub
  obtain ⟨T,t,a,b⟩ := c.exists_isOpen_closure_subset (o.mem_nhdsSet.mpr inc)
  obtain ⟨O,r,s⟩ := isOpen_induced_iff.mp t
  refine ⟨Subtype.val '' closure T,(isClosed_closure.isCompact.image continuous_subtype_val),
    ⟨?_,O,r,?_,?_⟩,?_⟩
  · intro x hx
    let p : ↥D := ⟨x,Or.inl hx⟩
    exact ⟨p,subset_closure (a (show p ∈ S from hx)),rfl⟩
  · intro x hx
    let p : ↥D := ⟨x,Or.inl hx⟩
    have m : p ∈ T := a hx
    rw [← s] at m
    exact m
  · intro x hx
    let p : ↥D := ⟨x,Or.inr hx.2⟩
    refine ⟨p,subset_closure ?_,rfl⟩
    rw [← s]
    exact hx.1
  rintro ⟨x,y⟩ ⟨⟨p,hp,rfl⟩,hy⟩
  exact @good (p,⟨y,hy⟩) ⟨b hp,all (Set.mem_univ _)⟩

omit [T2Space X] [T2Space Y] in
theorem selectedV7212Swap (W : Set (X × Y)) (h : checked212 W) :
    checked212 (Prod.swap ⁻¹' W) := by
  intro L K l k
  exact (h K L k l).preimage continuous_swap

omit [T2Space X] [T2Space Y] in
theorem selectedV7212Union (F : ℕ → Set X) (m : Monotone F)
    (d : ∀ U : Set X, (∀ i, IsOpen ((Subtype.val : ↥(F i) → X) ⁻¹' U)) → IsOpen U)
    (A : ℕ → Set X) (h : ∀ n, grows212 (F n) (A n) (A (n+1))) :
    IsOpen (⋃ n, A n) := by
  have a : Monotone A := monotone_nat_of_le_succ fun n => (h n).1
  apply d
  intro i
  apply isOpen_iff_mem_nhds.mpr
  intro x hx
  obtain ⟨n,hn⟩ := Set.mem_iUnion.mp (show x.val ∈ ⋃ n, A n from hx)
  obtain ⟨V,v,u,s⟩ := (h (max n i)).2
  have t : x.val ∈ V := u (a (le_max_left n i) hn)
  refine Filter.mem_of_superset ((v.preimage continuous_subtype_val).mem_nhds
    (show x ∈ (Subtype.val : ↥(F i) → X) ⁻¹' V from t)) ?_
  intro y hy
  exact Set.mem_iUnion.mpr ⟨max n i + 1,s ⟨hy,m (le_max_right n i) y.property⟩⟩

theorem selectedV7212Rectangle (x : X) (y : Y) (W : Set (X × Y)) (h : checked212 W)
    (p : (x,y) ∈ W) (u : presented212 X) (v : presented212 Y) :
    ∃ A B, IsOpen A ∧ IsOpen B ∧ x ∈ A ∧ y ∈ B ∧ A ×ˢ B ⊆ W := by
  obtain ⟨F,f,m,d⟩ := u
  obtain ⟨G,g,r,t⟩ := v
  let R := {z : Set X × Set Y // IsCompact z.1 ∧ IsCompact z.2 ∧ z.1 ×ˢ z.2 ⊆ W}
  let z : R := ⟨({x},{y}),isCompact_singleton,isCompact_singleton,by
    rintro ⟨a,b⟩ ⟨ha,hb⟩
    change a = x at ha
    change b = y at hb
    subst a; subst b; exact p⟩
  have grow (i : ℕ) (q : R) : ∃ w : R,
      grows212 (F i) q.val.1 w.val.1 ∧ grows212 (G i) q.val.2 w.val.2 := by
    obtain ⟨A,a,j,l⟩ := selectedV7212Grow W h q.val.1 (F i) q.val.2
      q.property.1 (f i) q.property.2.1 q.property.2.2
    obtain ⟨B,b,k,s⟩ := selectedV7212Grow _ (selectedV7212Swap W h) q.val.2 (G i) A
      q.property.2.1 (g i) a (fun _ e => l ⟨e.2,e.1⟩)
    exact ⟨⟨(A,B),a,b,fun w e => @s (w.2,w.1) ⟨e.2,e.1⟩⟩,j,k⟩
  choose step hs using grow
  let q : ℕ → R := Nat.rec (motive := fun _ => R) z step
  let A := fun i => (q i).val.1
  let B := fun i => (q i).val.2
  have ha (i) : grows212 (F i) (A i) (A (i+1)) := (hs i (q i)).1
  have hb (i) : grows212 (G i) (B i) (B (i+1)) := (hs i (q i)).2
  refine ⟨⋃ i, A i,⋃ i, B i,selectedV7212Union F m d A ha,selectedV7212Union G r t B hb,
    Set.mem_iUnion.mpr ⟨0,rfl⟩,Set.mem_iUnion.mpr ⟨0,rfl⟩,?_⟩
  have ma : Monotone A := monotone_nat_of_le_succ fun i => (ha i).1
  have mb : Monotone B := monotone_nat_of_le_succ fun i => (hb i).1
  intro w e
  obtain ⟨i,hi⟩ := Set.mem_iUnion.mp e.1
  obtain ⟨j,hj⟩ := Set.mem_iUnion.mp e.2
  exact (q (max i j)).property.2.2 ⟨ma (le_max_left i j) hi,mb (le_max_right i j) hj⟩

theorem selectedV7212Product (u : presented212 X) (v : presented212 Y) :
    CompactlyGeneratedSpace (X × Y) := by
  apply compactlyGeneratedSpace_of_continuous_maps
  intro Z _ f h
  apply continuous_def.mpr
  intro U o
  have c : checked212 (f ⁻¹' U) := by
    intro K L k l
    letI : CompactSpace ↥K := isCompact_iff_compactSpace.mp k
    letI : CompactSpace ↥L := isCompact_iff_compactSpace.mp l
    exact o.preimage (h (↥K × ↥L) (fun p => (p.1.val,p.2.val))
      ((continuous_subtype_val.comp continuous_fst).prodMk
        (continuous_subtype_val.comp continuous_snd)))
  apply isOpen_iff_mem_nhds.mpr
  rintro ⟨x,y⟩ p
  obtain ⟨A,B,a,b,j,k,e⟩ := selectedV7212Rectangle x y _ c p u v
  exact Filter.mem_of_superset ((a.prod b).mem_nhds (show (x,y) ∈ A ×ˢ B from ⟨j,k⟩)) e
end Products


theorem selectedV7212Total : presented212 B₆ := by
  letI : ∀ n, Countable (D₆ n) := fun n => by
    let u : D₆ n → (J n → J n → ℤ) × (J n → J n → J n → ℤ × ℤ) := fun q => q.val
    exact Function.Injective.countable (f := u) (fun _ _ h => Subtype.ext h)
  let D := Σ n : ℕ, D₆ n × Bool
  let c : ∀ i : D, C(S₆ i.1,B₆) := fun i => L₇ i.2.1 i.2.2
  apply selectedV7212Present (fun i : D => i.1) c
  intro W h
  exact selectedV7137Open W (fun n q b => h ⟨n,q,b⟩)

theorem selectedV7212Base : presented212 Up209 := by
  let D := Σ n : ℕ, Bar207 n × Bool
  let c : ∀ i : D, C(S₆ i.1,Up209) := fun i => chart209 i.2.1 i.2.2
  apply selectedV7212Present (fun i : D => i.1) c
  intro W h
  exact selectedV7209UpOpen W (fun n q b => h ⟨n,q,b⟩)

theorem selectedV7212Generated : CompactlyGeneratedSpace (B₆ × Up209) := by
  letI : T2Space X₀ := selectedV7212Hausdorff N₆
  letI : T2Space Y₉ := selectedV7212Hausdorff bar207
  exact selectedV7212Product selectedV7212Total selectedV7212Base

theorem selectedV7212Joint : joint211 := by
  letI := selectedV7212Generated
  exact selectedV7211Product

theorem selectedV7212Hurewicz {P : Type} [TopologicalSpace P]
    (g : C(P,X₀)) (H : C(I × P,Y₉)) (h : ∀ x, H (0,x) = proj209 (g x)) : lifts210 g H :=
  selectedV7211Hurewicz selectedV7212Joint g H h

theorem selectedV7212Local (y : Y₉) (z : Up209) :
    ∃ U : Set Y₉, y ∈ U ∧ IsOpen U ∧ ∃ s : C(↥U,Up209),
      (∀ x, upProj209 (s x) = x.val) ∧
      ∃ e : (↥U × Fibre210 (upProj209 z)) ≃ₜ pull211 s, ∀ x, (e x).val.1 = x.1 :=
  selectedV7211Local selectedV7212Joint y z


/- Even normalization changes only the first triangle coordinate. -/
theorem selectedV7212Even (q : F208 n) (i j k : J n) :
    (get208 q).val i j k = (q.val.val.2 i j k).2 := by
  have e (b : ℤ × ℤ) : selectedV7120Act (q.val.val.1 i j) b = b := by
    rw [← selectedV7206Even _ (adjust207 (q.val.val.1 i j)),selectedV7207Adjust,q.property]
    exact (selectedV7120Action 0 0 b 0).1
  let a := offset207 q.val (fun _ => 1)
  change (if i ≤ j ∧ j ≤ k then q.val.val.2 i j k + a i j +
    selectedV7120Act (q.val.val.1 i j) (a j k) - a i k else (0 : ℤ × ℤ)).2 = _
  split
  · rw [e]
    change (q.val.val.2 i j k).2 + 0 + 0 - 0 = _
    simp
  rename_i h
  rw [q.val.property.2.1 i j k (by omega)]

theorem selectedV7212Gauge (q : D₆ n) (b : Bool) (w : J n → Bool) :
    get208 (even209 (coat210 q b w) (w 0)) = get208 (even209 q b) := by
  apply Subtype.ext
  funext i j k
  rw [selectedV7212Even,selectedV7212Even]
  change (selectedV7120Act (s₀ (c₇ (coat210 q b w) (w 0) i))
    (selectedV7120Act (s₀ (xor (c₇ q b i) (w i))) (q.val.2 i j k))).2 =
    (selectedV7120Act (s₀ (c₇ q b i)) (q.val.2 i j k)).2
  rw [selectedV7210Colour]
  cases c₇ q b i <;> cases w i <;> rfl

theorem selectedV7212Invariant (p : B₆) (y : Up209) :
    red209 (retag210 p y) = red209 p := by
  obtain ⟨d,q,b,w,v,t,rfl,rfl,_⟩ := selectedV7211Common p y y
  rw [selectedV7211Diagonal,paint210,red209,
    Classical.choose_spec selectedV7209Reduce d _ _ t,
    Classical.choose_spec selectedV7209Reduce d q b t,selectedV7212Gauge]

theorem selectedV7212Deck (p : B₆) (y : Up209) :
    red209 (swap210 (retag210 p y)) = red209 (swap210 p) := by
  change red209 (deck209 (retag210 p y)) = red209 (deck209 p)
  rw [← selectedV7210Equivariant,selectedV7212Invariant]

theorem selectedV7212Endpoint (z : Z₉) :
    retag210 (swap210 (inc209 z)) anchor209 = inc209 (sign210 z) := by
  obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := K208) z
  have h : coat210 (encode208 q) true (fun _ => false) = encode208 (opp210 q) := by
    change gauge206 (encode208 q) (fun _ => 1) = encode208 (opp210 q)
    rw [selectedV7206Constant]
    apply Subtype.ext
    refine Prod.ext rfl ?_
    funext i j k
    change (v₀ (q.val i j k)).swap = v₀ (-q.val i j k)
    simp [selectedV7120Vector]
  change retag210 (deck209 (inc209 _)) _ = _
  rw [selectedV7210Sign,inc209,Classical.choose_spec selectedV7209Include n q x,
    Classical.choose_spec selectedV7209Include n (opp210 q) x,selectedV7209Deck,
    ← selectedV7209Anchor x,selectedV7211Diagonal,paint210,show (!false) = true from rfl,h]


theorem selectedV7212Fixed (q : Z208 n) (x : S₆ n) (t : I) :
    track209 (encode208 q) false x t = L₇ (encode208 q) false x := by
  let G := grid209 n
  let u := G.key
  let z := res208 G.row q
  have e : move209 (encode208 z) false u = encode208 z := by
    have r : (fun i => s₀ (push209 (u i) (c₇ (encode208 z) false i))) = fun _ => 0 := by
      funext i
      unfold push209
      split <;> rfl
    rw [move209,r,selectedV7209Zero,selectedV7208Stationary]
  have a : mask209 (u 0) false = false := by unfold mask209; split <;> rfl
  change L₇ (move209 (encode208 z) false u) (mask209 (u 0) false) (mass209 x t) = _
  rw [e,a]
  exact (selectedV7136LiftMap G.row (encode208 q) false (mass209 x t)).trans
    (congrArg (L₇ (encode208 q) false) (selectedV7209Law x t).1)

theorem selectedV7212Strong :
    ∃ T : C(B₆,C(I,B₆)), (∀ p, T p 0 = p ∧ T p 1 = inc209 (red209 p)) ∧
    ∀ z t, T (inc209 z) t = inc209 z := by
  obtain ⟨F,h⟩ := selectedV7137Descend (fun _ => track209) selectedV7209Track
  have c : Continuous F := by
    apply selectedV7137Cont
    intro k q b
    simp only [h]
    apply ContinuousMap.continuous_of_continuous_uncurry
    exact (stage209 q b _ _).continuous.comp (selectedV7209MassCont k)
  refine ⟨⟨F,c⟩,?_,?_⟩
  · intro p
    obtain ⟨k,q,b,x,rfl⟩ := selectedV7137Present p
    change F _ 0 = _ ∧ F _ 1 = _
    rw [h]
    exact ⟨selectedV7209Start _ _ _,selectedV7209Finish _ _ _⟩
  intro z t
  obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := K208) z
  change F (inc209 _) t = _
  rw [inc209,Classical.choose_spec selectedV7209Include n q x,h]
  exact selectedV7212Fixed q x t

theorem selectedV7212Loop :
    ∃ (H : C(Z₉,C(I,B₆))) (a : ContinuousMap.Homotopy inc209 (swap210.comp (inc209.comp sign210)))
        (b : ContinuousMap.Homotopy (swap210.comp (inc209.comp sign210)) inc209),
      (∀ z, H z 0 = swap210 (inc209 z) ∧ H z 1 = inc209 (sign210 z)) ∧
      (∀ t z, a (t,z) = swap210 (H z t) ∧ b (t,z) = H (sign210 z) t) ∧
      (∀ t z, red209 (a.trans b (t,z)) = z) ∧
      ∃ D : C(I × (I × Z₉),B₆), (∀ t z, D (0,t,z) = a.trans b (t,z)) ∧
        (∀ t z, D (1,t,z) = inc209 z) ∧
        (∀ s z, D (s,0,z) = inc209 z ∧ D (s,1,z) = inc209 z) := by
  obtain ⟨contract,hC,_⟩ := selectedV7209Contraction
  let p := swap210.comp inc209
  let y := contract.comp (over209.comp p)
  let H : C(Z₉,C(I,B₆)) := ⟨fun z => ⟨fun t => retag210 (p z) (y z t),
    selectedV7210Continuous (ContinuousMap.const _ (p z)) (y z)⟩,by
      apply ContinuousMap.continuous_of_continuous_uncurry
      have j := selectedV7212Joint
      unfold joint211 at j
      exact j.comp ((p.continuous.comp continuous_fst).prodMk
        (continuous_eval.comp ((y.continuous.comp continuous_fst).prodMk continuous_snd)))⟩
  have h (z : Z₉) : H z 0 = swap210 (inc209 z) ∧ H z 1 = inc209 (sign210 z) := by
    change retag210 (p z) (contract (over209 (p z)) 0) = _ ∧
      retag210 (p z) (contract (over209 (p z)) 1) = _
    rw [(hC _).1,(hC _).2]
    exact ⟨selectedV7210Unit _,selectedV7212Endpoint z⟩
  let a : ContinuousMap.Homotopy inc209 (swap210.comp (inc209.comp sign210)) :=
    { toFun := fun z => swap210 (H z.2 z.1)
      continuous_toFun := swap210.continuous.comp (continuous_eval.comp
        ((H.continuous.comp continuous_snd).prodMk continuous_fst))
      map_zero_left := fun z => (congrArg swap210 (h z).1).trans (selectedV7210Twice _)
      map_one_left := fun z => congrArg swap210 (h z).2 }
  let b : ContinuousMap.Homotopy (swap210.comp (inc209.comp sign210)) inc209 :=
    { toFun := fun z => H (sign210 z.2) z.1
      continuous_toFun := continuous_eval.comp
        ((H.continuous.comp (sign210.continuous.comp continuous_snd)).prodMk continuous_fst)
      map_zero_left := fun z => (h _).1
      map_one_left := fun z => (h (sign210 z)).2.trans (congrArg inc209 (selectedV7210Involution z)) }
  have left (t : I) (z : Z₉) : red209 (a (t,z)) = z := by
    change red209 (swap210 (retag210 (swap210 (inc209 z)) (y z t))) = z
    rw [selectedV7212Deck,selectedV7210Twice,selectedV7209Retract]
  have right (t : I) (z : Z₉) : red209 (b (t,z)) = z := by
    change red209 (retag210 (swap210 (inc209 (sign210 z))) (y (sign210 z) t)) = z
    rw [selectedV7212Invariant,selectedV7210Transfer,selectedV7210Involution]
  have red (t : I) (z : Z₉) : red209 (a.trans b (t,z)) = z := by
    rw [ContinuousMap.Homotopy.trans_apply]
    split
    · exact left _ _
    exact right _ _
  obtain ⟨T,r,fixed⟩ := selectedV7212Strong
  let D : C(I × (I × Z₉),B₆) :=
    ⟨fun x => T (a.trans b x.2) x.1,continuous_eval.comp
      ((T.continuous.comp ((a.trans b).continuous.comp continuous_snd)).prodMk continuous_fst)⟩
  refine ⟨H,a,b,h,fun _ _ => ⟨rfl,rfl⟩,red,D,fun _ _ => (r _).1,
    fun t z => (r _).2.trans (congrArg inc209 (red t z)),?_⟩
  intro s z
  change T (a.trans b (0,z)) s = _ ∧ T (a.trans b (1,z)) s = _
  have a0 : a.trans b (0,z) = inc209 z := (a.trans b).map_zero_left z
  have a1 : a.trans b (1,z) = inc209 z := (a.trans b).map_one_left z
  rw [a0,a1]
  exact ⟨fixed z s,fixed z s⟩


/- A choice of fibre labels, with no global continuity assumption. -/
theorem selectedV7212Free (p : Up209) : flip210 p ≠ p := by
  intro e
  obtain ⟨t,h⟩ := p.val.2.property
  have w : -p.val.2.val t = p.val.2.val t := congrArg (fun x : Up209 => x.val.2.val t) e
  exact h (by linarith)

theorem selectedV7212Sheets (p q : Up209) (h : upProj209 q = upProj209 p) : q = p ∨ q = flip210 p := by
  let a := (selectedV7209UpDouble (upProj209 p)).fiberHomeomorph
  let u : Bool → ↥(upProj209 ⁻¹' {upProj209 p}) := fun b => if b then ⟨flip210 p,rfl⟩ else ⟨p,rfl⟩
  have v : Function.Injective u := by
    intro b c e
    have w := congrArg Subtype.val e
    cases b <;> cases c
    · rfl
    · exact (selectedV7212Free p w.symm).elim
    · exact (selectedV7212Free p w).elim
    rfl
  obtain ⟨b,e⟩ := Finite.surjective_of_injective (a.symm.injective.comp v) (a.symm ⟨q,h⟩)
  have t := congrArg Subtype.val (a.symm.injective e)
  cases b
  · exact Or.inl t.symm
  exact Or.inr t.symm

def orient212 (p : Up209) : Bool :=
  (selectedV7209UpDouble (upProj209 p)).fiberHomeomorph.symm ⟨p,rfl⟩

theorem selectedV7212Flip (p : Up209) : orient212 (flip210 p) = !(orient212 p) := by
  have h : orient212 (flip210 p) ≠ orient212 p := by
    intro e
    let a := (selectedV7209UpDouble (upProj209 p)).fiberHomeomorph
    have u : a.symm ⟨flip210 p,rfl⟩ = a.symm ⟨p,rfl⟩ := e
    exact selectedV7212Free p (congrArg Subtype.val (a.symm.injective u))
  revert h
  cases orient212 (flip210 p) <;> cases orient212 p <;> decide

theorem selectedV7212Lift (g : C(S₆ n,Y₉)) :
    ∃ u : C(S₆ n,Up209), ∀ x, upProj209 (u x) = g x := by
  let o : S₆ n := V₆ 0
  let H : C(I × S₆ n,S₆ n) := ⟨fun z => selectedV7133Line o z.2 z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × S₆ n => (1 - z.1.val) • o.val + z.1.val • z.2.val)
    fun_prop⟩
  have a (x) : H (0,x) = o := (selectedV7133Line o x).source
  have b (x) : H (1,x) = x := (selectedV7133Line o x).target
  let q := (selectedV7209UpDouble (g o)).fiberHomeomorph false
  let c := selectedV7209UpCover
  let d := ContinuousMap.const (S₆ n) q.val
  have h (z) : g.comp H (0,z) = upProj209 (d z) :=
    (congrArg g (a z)).trans (show upProj209 q.val = g o from q.property).symm
  let U := c.liftHomotopy (g.comp H) d h
  refine ⟨⟨fun z => U (1,z),U.continuous.comp (continuous_const.prodMk continuous_id)⟩,?_⟩
  intro z
  exact (congrFun (c.liftHomotopy_lifts (g.comp H) d h) (1,z)).trans (congrArg g (b z))

def mark212 (u : C(S₆ n,Up209)) (i : J n) := orient212 (u (V₆ i))

theorem selectedV7212Label (w : J n → Bool) {i j : J n} (a : i ≤ j) :
    (label209 w).val i j = xor (w i) (w j) := by
  change par₀ (if i ≤ j then s₀ (w i) + 0 - s₀ (w j) else 0) = _
  rw [if_pos a]
  cases w i <;> cases w j <;> decide

theorem selectedV7212Unique (u v : C(S₆ n,Up209))
    (h : ∀ x, upProj209 (v x) = upProj209 (u x)) (e : v (V₆ 0) = u (V₆ 0)) : v = u := by
  apply ContinuousMap.ext
  intro x
  let l := selectedV7133Line (V₆ 0) x
  let a := u.comp l.toContinuousMap
  let b := v.comp l.toContinuousMap
  let g : C(I,Y₉) := ⟨fun t => upProj209 (a t),selectedV7209UpCover.continuous.comp a.continuous⟩
  have p : g 0 = upProj209 (a 0) := rfl
  have q : b 0 = a 0 := by
    change v (l 0) = u (l 0)
    rw [l.source,e]
  have v1 : b = selectedV7209UpCover.liftPath g (a 0) p :=
    (selectedV7209UpCover.eq_liftPath_iff' p).mpr ⟨funext fun i => h (l i),q⟩
  have u1 : a = selectedV7209UpCover.liftPath g (a 0) p :=
    (selectedV7209UpCover.eq_liftPath_iff' p).mpr ⟨rfl,rfl⟩
  have t : b = a := v1.trans u1.symm
  have w : v (l 1) = u (l 1) := DFunLike.congr_fun t 1
  rw [l.target] at w
  exact w


def decode212 (g : C(S₆ n,Y₉)) : Bar207 n :=
  label209 (mark212 (Classical.choose (selectedV7212Lift g)))

theorem selectedV7212Decode (g : C(S₆ n,Y₉)) (v : C(S₆ n,Up209))
    (h : ∀ x, upProj209 (v x) = g x) :
    decode212 g = label209 (mark212 v) := by
  let u := Classical.choose (selectedV7212Lift g)
  have hu : ∀ x, upProj209 (u x) = g x := Classical.choose_spec (selectedV7212Lift g)
  have e (x) := (hu x).trans (h x).symm
  change label209 (mark212 u) = _
  rcases selectedV7212Sheets _ _ (e (V₆ 0)) with t|t
  · rw [selectedV7212Unique v u e t]
  rw [selectedV7212Unique (flip210.comp v) u e t]
  apply Subtype.ext
  funext i j
  by_cases a : i ≤ j
  · rw [selectedV7212Label _ a,selectedV7212Label _ a]
    simp only [mark212,ContinuousMap.comp_apply,selectedV7212Flip]
    cases orient212 (v (V₆ i)) <;> cases orient212 (v (V₆ j)) <;> rfl
  exact ((label209 _).property.1 i j (le_of_not_ge a)).trans
    ((label209 _).property.1 i j (le_of_not_ge a)).symm

theorem selectedV7212Natural (g : C(S₆ n,Y₉)) (f : J m →o J n) :
    decode212 (g.comp ⟨M₆ f,_root_.stdSimplex.continuous_map f⟩) =
      restrict207 f (decode212 g) := by
  obtain ⟨v,h⟩ := selectedV7212Lift g
  let r : C(S₆ m,S₆ n) := ⟨M₆ f,_root_.stdSimplex.continuous_map f⟩
  rw [selectedV7212Decode (g.comp r) (v.comp r) (fun x => h (r x)),
    selectedV7212Decode g v h,selectedV7209Label]
  apply congrArg label209
  funext i
  change orient212 (v (M₆ f (V₆ i))) = orient212 (v (V₆ (f i)))
  rw [_root_.stdSimplex.map_vertex]

def back212 : sing211 bar207 ⟶ bar207 where
  app i := TypeCat.ofHom fun x => decode212 (TopCat.toSSetObjEquiv Y₉ i x)
  naturality {i j} f := by
    apply ConcreteCategory.hom_ext
    intro x
    exact selectedV7212Natural (TopCat.toSSetObjEquiv Y₉ i x) f.unop.toOrderHom

theorem selectedV7212Chart (e : Bar207 n) (i : J n) :
    mark212 (chart209 e false) i = xor (orient212 anchor209) (e.val 0 i) := by
  let f : J 0 →o J n := ⟨fun _ => i,fun _ _ _ => le_rfl⟩
  have a := selectedV7209ChartMap f e false (V₆ 0)
  rw [_root_.stdSimplex.map_vertex] at a
  have k : restrict207 f e = label209 (n := 0) (fun _ => false) := by
    apply Subtype.ext
    funext j l
    change e.val i i = _
    rw [e.property.1 i i le_rfl]
    exact ((label209 (n := 0) (fun _ => false)).property.1 j l (le_of_eq (Subsingleton.elim l j))).symm
  have z : chart209 (restrict207 f e) false (V₆ 0) = anchor209 := by
    rw [k]
    rfl
  have t : colors209 e false (f 0) = e.val 0 i := by
    change xor false (e.val 0 i) = _
    cases e.val 0 i <;> rfl
  rw [t] at a
  change orient212 (chart209 e false (V₆ (f 0))) = _
  rw [← a]
  cases e.val 0 i
  · rw [z]
    cases orient212 anchor209 <;> rfl
  have l := selectedV7210Flip (restrict207 f e) false (V₆ 0)
  rw [z] at l
  change flip210 anchor209 = chart209 _ true _ at l
  rw [← l,selectedV7212Flip]
  cases orient212 anchor209 <;> rfl

theorem selectedV7212Back : unit211 bar207 ≫ back212 = 𝟙 bar207 := by
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro e
  change decode212 (R₉ bar207 e) = e
  rw [selectedV7212Decode _ (chart209 e false) (fun _ => rfl)]
  apply Subtype.ext
  funext j k
  by_cases a : j ≤ k
  · rw [selectedV7212Label _ a,selectedV7212Chart,selectedV7212Chart,
      e.property.2 0 j k (Fin.zero_le _) a]
    exact (show ∀ x y z : Bool, xor (xor x y) (xor x (xor y z)) = z from by decide) _ _ _
  exact ((label209 _).property.1 _ _ (le_of_not_ge a)).trans (e.property.1 _ _ (le_of_not_ge a)).symm

theorem selectedV7212Reflect (A : SSet.{0}) : reflect211 A := by
  intro s g h
  have r := selectedV7211Post h back212
  simp only [Category.assoc,selectedV7212Back,Category.comp_id] at r
  exact r

theorem selectedV7212Restore (o : onto211 U211) : ∃ c, test209 f211 c :=
  selectedV7211Single o (selectedV7212Reflect _)

theorem selectedV7212Square : project207 ≫ unit211 bar207 ≫ back212 =
    unit211 N₆ ≫ TopCat.toSSet.map p₉ ≫ back212 := by
  have e : project207 ≫ unit211 bar207 = unit211 N₆ ≫ TopCat.toSSet.map p₉ :=
    sSetTopAdj.unit.naturality project207
  rw [← Category.assoc,e,Category.assoc]

theorem selectedV7212LiftTest
    (h : HasLiftingProperty (unit211 N₆) project207) : ∃ c, test209 f211 c := by
  have sq : CommSq (𝟙 N₆) (unit211 N₆) project207 (TopCat.toSSet.map p₉ ≫ back212) := by
    constructor
    rw [Category.id_comp,← selectedV7212Square,selectedV7212Back,Category.comp_id]
  exact selectedV7211Retract back212 selectedV7212Back sq.lift sq.fac_right


/- The third signed discrepancy for normalized lifts of the half-turn. -/
def normalized212 (b : Bool → Bool → ℝ) :=
  (∀ i j, π₃ (b i j) = rot210 i j) ∧ (∀ i, b false i = 0) ∧ (∀ i, b i false = 0)

theorem selectedV7212Odd (t : ℝ) :
    (∃ b, normalized212 b ∧ deltaR210 b true true true = t) ↔
      ∃ k : ℤ, t = 1 + 2 * (k : ℝ) := by
  constructor
  · rintro ⟨b,⟨h,l,r⟩,rfl⟩
    obtain ⟨c,e⟩ := selectedV7210Integral b h
    refine ⟨-c true true,?_⟩
    change -b true true - b false true + b true false - b true true = _
    rw [l,r,e]
    change -(-(1/2) + (c true true : ℝ)) - 0 + 0 - (-(1/2) + (c true true : ℝ)) = _
    rw [Int.cast_neg]
    ring
  rintro ⟨k,rfl⟩
  let b := fun i j : Bool => if i && j then real210 i j - (k : ℝ) else 0
  have h (i j : Bool) : π₃ (b i j) = rot210 i j := by
    cases i <;> cases j
    · rfl
    · rfl
    · rfl
    change π₃ (real210 true true - (k : ℝ)) = π₃ (real210 true true)
    rw [AddCircle.coe_sub,selectedV7131Zero,sub_zero]
  refine ⟨b,⟨h,fun _ => rfl,fun i => by cases i <;> rfl⟩,?_⟩
  change -(-(1/2) - (k : ℝ)) - 0 + 0 - (-(1/2) - (k : ℝ)) = _
  ring

theorem selectedV7212Nonzero (b : Bool → Bool → ℝ) (h : normalized212 b) :
    deltaR210 b true true true ≠ 0 := by
  intro e
  obtain ⟨k,r⟩ := (selectedV7212Odd 0).mp ⟨b,h,e⟩
  have a : (0 : ℤ) = 1 + 2 * k := by exact_mod_cast r
  omega


/- Rectify a singular simplex without postulating a continuous global sheet. -/
theorem selectedV7212TotalLift (g : C(S₆ n,X₀)) :
    ∃ u : C(S₆ n,B₆), ∀ x, p₇ (u x) = g x := by
  let o : S₆ n := V₆ 0
  let H : C(I × S₆ n,S₆ n) := ⟨fun z => selectedV7133Line o z.2 z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × S₆ n => (1 - z.1.val) • o.val + z.1.val • z.2.val)
    fun_prop⟩
  have a (x) : H (0,x) = o := (selectedV7133Line o x).source
  have b (x) : H (1,x) = x := (selectedV7133Line o x).target
  exact selectedV7210Contract g o H a b

theorem selectedV7212TotalUnique (u v : C(S₆ n,B₆))
    (h : ∀ x, p₇ (v x) = p₇ (u x)) (e : v (V₆ 0) = u (V₆ 0)) : v = u := by
  apply ContinuousMap.ext
  intro x
  let l := selectedV7133Line (V₆ 0) x
  let a := u.comp l.toContinuousMap
  let b := v.comp l.toContinuousMap
  let g : C(I,X₀) := ⟨fun t => p₇ (a t),selectedV7131Cover.continuous.comp a.continuous⟩
  have p : g 0 = p₇ (a 0) := rfl
  have q : b 0 = a 0 := by
    change v (l 0) = u (l 0)
    rw [l.source,e]
  have v1 : b = selectedV7131Cover.liftPath g (a 0) p :=
    (selectedV7131Cover.eq_liftPath_iff' p).mpr ⟨funext fun i => h (l i),q⟩
  have u1 : a = selectedV7131Cover.liftPath g (a 0) p :=
    (selectedV7131Cover.eq_liftPath_iff' p).mpr ⟨rfl,rfl⟩
  have t : b = a := v1.trans u1.symm
  have w : v (l 1) = u (l 1) := DFunLike.congr_fun t 1
  rw [l.target] at w
  exact w

def first212 (u : C(S₆ n,B₆)) :=
  xor (orient212 anchor209) (orient212 (over209 (u (V₆ 0))))

def chartLift212 (g : C(S₆ n,X₀)) (u : C(S₆ n,B₆)) : C(S₆ n,X₀) :=
  let v := chart209 (decode212 (proj209.comp g)) (first212 u)
  ⟨fun x => p₇ (retag210 (u x) (v x)),selectedV7131Cover.continuous.comp
    (selectedV7210Continuous u v)⟩

def rectify212 (g : C(S₆ n,X₀)) := chartLift212 g (Classical.choose (selectedV7212TotalLift g))

theorem selectedV7212Choice (g : C(S₆ n,X₀)) (v : C(S₆ n,B₆))
    (h : ∀ x, p₇ (v x) = g x) :
    rectify212 g = chartLift212 g v := by
  let u := Classical.choose (selectedV7212TotalLift g)
  have hu : ∀ x, p₇ (u x) = g x := Classical.choose_spec (selectedV7212TotalLift g)
  have e (x) := (hu x).trans (h x).symm
  change chartLift212 g u = _
  rcases selectedV7210Sheets _ _ (e (V₆ 0)) with t|t
  · rw [selectedV7212TotalUnique v u e t]
  rw [selectedV7212TotalUnique (swap210.comp v) u e t]
  have a : first212 (swap210.comp v) = !(first212 v) := by
    change xor (orient212 anchor209) (orient212 (flip210 (over209 (v (V₆ 0))))) = _
    rw [selectedV7212Flip,first212]
    cases orient212 anchor209 <;> cases orient212 (over209 (v (V₆ 0))) <;> rfl
  apply ContinuousMap.ext
  intro x
  let q := decode212 (proj209.comp g)
  change p₇ (retag210 (deck209 (v x)) (chart209 q (first212 (swap210.comp v)) x)) = _
  rw [a,← selectedV7210Flip,selectedV7210Equivariant]
  rfl

theorem selectedV7212Restrict (g : C(S₆ n,X₀)) (f : J m →o J n) :
    let r : C(S₆ m,S₆ n) := ⟨M₆ f,_root_.stdSimplex.continuous_map f⟩
    rectify212 (g.comp r) = (rectify212 g).comp r := by
  intro r
  obtain ⟨v,h⟩ := selectedV7212TotalLift g
  let q := decode212 (proj209.comp g)
  have l (x) : upProj209 ((over209.comp v) x) = (proj209.comp g) x := congrArg proj209 (h x)
  have a : first212 (v.comp r) = colors209 q (first212 v) (f 0) := by
    change xor (orient212 anchor209) (orient212 (over209 (v (M₆ f (V₆ 0))))) = _
    unfold q colors209 first212
    rw [_root_.stdSimplex.map_vertex,selectedV7212Decode _ (over209.comp v) l,
      selectedV7212Label _ (Fin.zero_le _)]
    simp only [mark212,ContinuousMap.comp_apply]
    exact (show ∀ x y z : Bool, xor x z = xor (xor x y) (xor y z) from by decide) _ _ _
  rw [selectedV7212Choice (g.comp r) (v.comp r) (fun x => h (r x)),selectedV7212Choice g v h]
  apply ContinuousMap.ext
  intro x
  change p₇ (retag210 (v (r x)) (chart209 (decode212 ((proj209.comp g).comp r))
    (first212 (v.comp r)) x)) = _
  have w : decode212 ((proj209.comp g).comp r) = restrict207 f q :=
    selectedV7212Natural (proj209.comp g) f
  rw [w,a,selectedV7209ChartMap]
  rfl

def rect212 : sing211 N₆ ⟶ sing211 N₆ where
  app i := TypeCat.ofHom fun x => (TopCat.toSSetObjEquiv X₀ i).symm
    (rectify212 (TopCat.toSSetObjEquiv X₀ i x))
  naturality {i j} f := by
    apply ConcreteCategory.hom_ext
    intro x
    apply (TopCat.toSSetObjEquiv X₀ j).injective
    exact selectedV7212Restrict (TopCat.toSSetObjEquiv X₀ i x) f.unop.toOrderHom

abbrev parity212 := TopCat.toSSet.map p₉ ≫ back212

theorem selectedV7212Projection :
    parity212 ≫ unit211 bar207 = rect212 ≫ TopCat.toSSet.map p₉ := by
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro x
  apply (TopCat.toSSetObjEquiv Y₉ (op ⦋n⦌)).injective
  let g := TopCat.toSSetObjEquiv X₀ (op ⦋n⦌) x
  change R₉ bar207 (decode212 (proj209.comp g)) = proj209.comp (rectify212 g)
  obtain ⟨v,h⟩ := selectedV7212TotalLift g
  rw [selectedV7212Choice g v h]
  apply ContinuousMap.ext
  intro y
  exact (congrArg upProj209 (selectedV7210Over (v y)
    (chart209 (decode212 (proj209.comp g)) (first212 v) y))).symm

open CategoryTheory.Limits

theorem selectedV7212Singular :
    (∃ c, test209 f211 c) ↔ ∃ t : sing211 N₆ ⟶ N₆, t ≫ project207 = parity212 := by
  constructor
  · intro h
    exact selectedV7211Criterion.mpr h _ _ ((selectedV7211Factor parity212).mpr
      ⟨pullback.lift parity212 rect212 selectedV7212Projection,pullback.lift_fst ..⟩)
  rintro ⟨t,e⟩
  exact selectedV7211Retract back212 selectedV7212Back t e


theorem selectedV7212Origin (e : Bar207 n) (b : Bool) :
    xor (orient212 anchor209) (orient212 (chart209 e b (V₆ 0))) = b := by
  have a : orient212 (chart209 e false (V₆ 0)) = orient212 anchor209 := by
    have r := selectedV7212Chart e 0
    rw [e.property.1 0 0 le_rfl] at r
    exact r.trans (by cases orient212 anchor209 <;> rfl)
  cases b
  · rw [a,Bool.xor_self]
  have u : flip210 (chart209 e false (V₆ 0)) = chart209 e true (V₆ 0) :=
    selectedV7210Flip e false (V₆ 0)
  rw [← u,selectedV7212Flip,a]
  cases orient212 anchor209 <;> rfl

theorem selectedV7212BaseSection (e : Bar207 n) :
    decode212 (R₉ bar207 e) = e :=
  ConcreteCategory.congr_hom (NatTrans.congr_app selectedV7212Back (op ⦋n⦌)) e

set_option maxHeartbeats 3000000 in
theorem selectedV7212Standard (g : C(S₆ n,X₀)) (e : Bar207 n)
    (h : proj209.comp g = R₉ bar207 e) : rectify212 g = g := by
  obtain ⟨v,hv⟩ := selectedV7212TotalLift g
  have l (x) : upProj209 ((over209.comp v) x) = R₉ bar207 e x :=
    (congrArg proj209 (hv x)).trans (DFunLike.congr_fun h x)
  obtain ⟨b,t⟩ := selectedV7209UpFiber e (V₆ 0) _ (l (V₆ 0))
  have w : chart209 e b = over209.comp v :=
    selectedV7212Unique (over209.comp v) (chart209 e b) (fun x => (l x).symm) t
  have j : first212 v = b :=
    (congrArg (fun p : Up209 => xor (orient212 anchor209) (orient212 p)) t.symm).trans
      (selectedV7212Origin e b)
  have k := selectedV7212BaseSection e
  rw [selectedV7212Choice g v hv]
  apply ContinuousMap.ext
  intro x
  change p₇ (retag210 (v x) (chart209 (decode212 (proj209.comp g)) (first212 v) x)) = g x
  rw [h,k,j,w,ContinuousMap.comp_apply,selectedV7210Unit,hv]

theorem selectedV7212Fix : u211 ≫ rect212 = u211 := by
  have c : f211 ≫ unit211 bar207 = u211 ≫ TopCat.toSSet.map p₉ := pullback.condition
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro x
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
  have t := ConcreteCategory.congr_hom (NatTrans.congr_app c (op ⦋n⦌)) x
  exact selectedV7212Standard (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌) (u211.app _ x)) (f211.app _ x)
    (congrArg (TopCat.toSSetObjEquiv Y₉ (op ⦋n⦌)) t.symm)

def restrict212 : sing211 N₆ ⟶ U211 :=
  pullback.lift parity212 rect212 selectedV7212Projection

theorem selectedV7212Retract : u211 ≫ restrict212 = 𝟙 U211 := by
  have c : f211 ≫ unit211 bar207 = u211 ≫ TopCat.toSSet.map p₉ := pullback.condition
  apply pullback.hom_ext
  · have a : restrict212 ≫ f211 = parity212 := pullback.lift_fst ..
    change (u211 ≫ restrict212) ≫ f211 = 𝟙 U211 ≫ f211
    rw [Category.assoc,a,Category.id_comp,parity212,← Category.assoc,← c,
      Category.assoc,selectedV7212Back,Category.comp_id]
  have a : restrict212 ≫ u211 = rect212 := pullback.lift_snd ..
  change (u211 ≫ restrict212) ≫ u211 = 𝟙 U211 ≫ u211
  rw [Category.assoc,a,Category.id_comp,selectedV7212Fix]


def graph212 (U : Set Y₉) (s : C(↥U,Up209)) (h : ∀ x, upProj209 (s x) = x.val) :
    pull211 s ≃ₜ ↥(proj209 ⁻¹' U) where
  toFun x := ⟨x.val.2,show proj209 x.val.2 ∈ U from
    (x.property.trans (h x.val.1)).symm ▸ x.val.1.property⟩
  invFun x := ⟨(⟨proj209 x.val,x.property⟩,x.val),(h ⟨proj209 x.val,x.property⟩).symm⟩
  left_inv x := Subtype.ext (Prod.ext (Subtype.ext (x.property.trans (h x.val.1))) rfl)
  right_inv _ := rfl
  continuous_toFun := Continuous.subtype_mk (continuous_snd.comp continuous_subtype_val) _
  continuous_invFun := Continuous.subtype_mk
    ((Continuous.subtype_mk (proj209.continuous.comp continuous_subtype_val) _).prodMk
      continuous_subtype_val) _

theorem selectedV7212Trivial (y t : Y₉) :
    ∃ U : Set Y₉, y ∈ U ∧ IsOpen U ∧
      ∃ e : (↥U × Fibre210 t) ≃ₜ ↥(proj209 ⁻¹' U), ∀ x, proj209 (e x).val = x.1.val := by
  obtain ⟨z,hz⟩ := (selectedV7209UpDouble t).fiberHomeomorph false
  change upProj209 z = t at hz
  rw [← hz]
  obtain ⟨U,h,o,s,a,e,b⟩ := selectedV7212Local y z
  refine ⟨U,h,o,e.trans (graph212 U s a),?_⟩
  intro x
  exact (e x).property.trans ((a _).trans (congrArg Subtype.val (b x)))

/- The two ordered triangles of a colour edge times the deformation
interval. The diagonal is (0,0) to (1,1). Compute both readouts before
drawing any conclusion about the homotopy class of a glued surface. -/
def tile212 (b middle : Bool) (opposite : Bool) : ℤ :=
  let w : J 2 → Bool := fun i => xor b (decide (i.val = 0 ∨ (i.val = 1 ∧ middle = true)))
  let u : J 2 → ℤ := fun i => if i.val = 2 ∨ (i.val = 1 ∧ middle = true) then 1 else 0
  let q := coat210 (encode208 (zeroZ208 2)) b w
  let p := move209 q (w 0) u
  let a := mask209 (u 0) (w 0)
  (get208 (even209 p (xor a opposite))).val 0 1 2

theorem selectedV7212Tiles :
    (∀ b m, tile212 b m false = 0) ∧
    (∀ b m, tile212 b m true = if (!b && m) then -1 else 0) := by
  constructor <;> intro b m <;> cases b <;> cases m <;> rfl

def sum212 (a : Bool) :=
  tile212 false false a - tile212 false true a +
  (tile212 true false a - tile212 true true a)

theorem selectedV7212Readout :
    sum212 false = 0 ∧ sum212 true = 1 ∧
      sum212 true = read207 standard207 true true true := by
  have h : sum212 false = 0 := by simp [sum212,selectedV7212Tiles.1]
  have k : sum212 true = 1 := by norm_num [sum212,selectedV7212Tiles.2]
  refine ⟨h,k,?_⟩
  rw [k,selectedV7207Standard]
  norm_num [selectedV7120Class]

theorem selectedV7212Compare (t : ℝ) :
    (∃ b, normalized212 b ∧ deltaR210 b true true true = t) ↔
      ∃ k : ℤ, t = (sum212 true : ℝ) + 2 * (k : ℝ) := by
  rw [selectedV7212Readout.2.1,Int.cast_one,selectedV7212Odd]

#print axioms selectedV7212Point
#print axioms selectedV7212Rim
#print axioms selectedV7212Cell
#print axioms selectedV7212Separate
#print axioms selectedV7212Hausdorff
#print axioms selectedV7212Present
#print axioms selectedV7212Grow
#print axioms selectedV7212Swap
#print axioms selectedV7212Union
#print axioms selectedV7212Rectangle
#print axioms selectedV7212Product
#print axioms selectedV7212Total
#print axioms selectedV7212Base
#print axioms selectedV7212Generated
#print axioms selectedV7212Joint
#print axioms selectedV7212Hurewicz
#print axioms selectedV7212Local
#print axioms selectedV7212Even
#print axioms selectedV7212Gauge
#print axioms selectedV7212Invariant
#print axioms selectedV7212Deck
#print axioms selectedV7212Endpoint
#print axioms selectedV7212Fixed
#print axioms selectedV7212Strong
#print axioms selectedV7212Loop
#print axioms selectedV7212Free
#print axioms selectedV7212Sheets
#print axioms selectedV7212Flip
#print axioms selectedV7212Lift
#print axioms selectedV7212Label
#print axioms selectedV7212Unique
#print axioms selectedV7212Decode
#print axioms selectedV7212Natural
#print axioms selectedV7212Chart
#print axioms selectedV7212Back
#print axioms selectedV7212Reflect
#print axioms selectedV7212Restore
#print axioms selectedV7212Square
#print axioms selectedV7212LiftTest
#print axioms selectedV7212Odd
#print axioms selectedV7212Nonzero
#print axioms selectedV7212TotalLift
#print axioms selectedV7212TotalUnique
#print axioms selectedV7212Choice
#print axioms selectedV7212Restrict
#print axioms selectedV7212Projection
#print axioms selectedV7212Singular
#print axioms selectedV7212Origin
#print axioms selectedV7212BaseSection
#print axioms selectedV7212Standard
#print axioms selectedV7212Fix
#print axioms selectedV7212Retract
#print axioms selectedV7212Trivial
#print axioms selectedV7212Tiles
#print axioms selectedV7212Readout
#print axioms selectedV7212Compare
end
end KUOS.Architecture.QiC60KanV7212
