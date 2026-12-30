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
  have e : rim n = ⋃ i : J n, {x : S₆ n | x.val i = 0} := by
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
    Set.mem_iUnion₂.mpr ⟨i,le_rfl,⟨x,rfl⟩⟩
  let g : C(S₆ (d i),↥(F (e i))) := ⟨fun x => ⟨c i x,t x⟩,
    Continuous.subtype_mk (c i).continuous _⟩
  exact (o (e i)).preimage g.continuous

def grows212 (F K L : Set X) :=
  K ⊆ L ∧ ∃ V : Set X, IsOpen V ∧ K ⊆ V ∧ V ∩ F ⊆ L

variable [T2Space X] [T2Space Y]

def checked212 (W : Set (X × Y)) :=
  ∀ (K : Set X) (L : Set Y), IsCompact K → IsCompact L →
    IsOpen ((fun p : ↥K × ↥L => (p.1.val,p.2.val)) ⁻¹' W)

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
    exact ⟨⟨(A,B),a,b,fun _ e => s ⟨e.2,e.1⟩⟩,j,k⟩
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
end
end KUOS.Architecture.QiC60KanV7212
