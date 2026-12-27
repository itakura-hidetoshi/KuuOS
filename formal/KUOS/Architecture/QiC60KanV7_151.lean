import KUOS.Architecture.QiC60KanV7_150

/-! Compact face occurrences, variable carriers and paired triangle fillings.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7151
open KUOS.Architecture.QiC60KanV7150
open KUOS.Architecture.QiC60KanV7149
open KUOS.Architecture.QiC60KanV7148
open KUOS.Architecture.QiC60KanV7147
open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7145
open KUOS.Architecture.QiC60KanV7144
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7142
open KUOS.Architecture.QiC60KanV7141
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7140
open KUOS.Architecture.QiC60KanV7139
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
open KUOS.Architecture.QiC60SharedEdgeV7121
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve

local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)

local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}

local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)

local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}

local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "w₀" => selectedV7130Sphere
local notation "Γ₈" => Path z₀ z₀
local notation "e₈" => selectedV7138Eval
local notation "d₈" => selectedV7138Winding
local notation "b₉" => selectedV7139Boundary
local notation "z₉" => selectedV7139Base
local notation "q₉" => selectedV7139Proj


open CategoryTheory.Limits
local notation "N₂" => selectedV7120Nerve
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "A₂" => selectedV7133Cell
local notation "M₂" => _root_.stdSimplex.map
local notation "R₂" => SelectedV7134Rim




local notation "j₇" => { j : Fin 2 // j ≠ i₀ }
local notation "Sph₃" => selectedV7124Sphere


local notation "L₇" => selectedV7133Line
local notation "R₇" => selectedV7143Simplex


variable {K : SSet.{0}}


theorem selectedV7151Graph {J D Y : Type} [Finite J] [TopologicalSpace D] [CompactSpace D]
    [TopologicalSpace Y] [CompactSpace Y] [T2Space Y]
    (q : K _⦋m⦌) (F : C(Y,SSet.toTop.obj K)) (a : J → C(D,Y))
    (d : J → ℕ) (g : ∀ j, ⦋d j⦌ ⟶ ⦋m⦌) (v : ∀ j, C(D,S₂ (d j)))
    (cov : ∀ y, ∃ j x, a j x = y)
    (rep : ∀ j x, R₇ K (K.map (g j).op q) (v j x) = F (a j x))
    (compatible : ∀ i j x y, a i x = a j y → M₂ (g i) (v i x) = M₂ (g j) (v j y)) :
    ∃! u : C(Y,S₂ m), (∀ j x, u (a j x) = M₂ (g j) (v j x)) ∧
      ∀ y, R₇ K q (u y) = F y := by
  let b (j : J) : C(D,S₂ m) := ⟨fun x => M₂ (g j) (v j x),
    (_root_.stdSimplex.continuous_map (g j)).comp (v j).continuous⟩
  let P := fun (y : Y) (z : S₂ m) => ∃ j x, a j x = y ∧ b j x = z
  have closed : IsClosed (setOf (fun z : Y × S₂ m => P z.1 z.2)) := by
    have eq : setOf (fun z : Y × S₂ m => P z.1 z.2) =
        ⋃ j, Set.range (fun x => (a j x,b j x)) := by
      ext z
      constructor
      · rintro ⟨j,x,h,k⟩
        exact Set.mem_iUnion.mpr ⟨j,x,Prod.ext h k⟩
      intro h
      obtain ⟨j,x,e⟩ := Set.mem_iUnion.mp h
      exact ⟨j,x,congrArg Prod.fst e,congrArg Prod.snd e⟩
    rw [eq]
    exact isClosed_iUnion_of_finite fun j =>
      (isCompact_range ((a j).continuous.prodMk (b j).continuous)).isClosed
  have total (y) : ∃ z, P y z := by
    obtain ⟨j,x,e⟩ := cov y
    exact ⟨b j x,j,x,e,rfl⟩
  have single : ∀ y x z, P y x → P y z → x = z := by
    rintro y _ _ ⟨i,u,h,rfl⟩ ⟨j,v',k,rfl⟩
    exact compatible i j u v' (h.trans k.symm)
  have read : ∀ y x, P y x → R₇ K q x = F y := by
    rintro _ _ ⟨j,x,rfl,rfl⟩
    exact (selectedV7143Unit K (g j) q (v j x)).symm.trans (rep j x)
  obtain ⟨u,h⟩ := selectedV7150Graph (K := K) q F P closed total single read
  have e (j x) : u (a j x) = b j x := single _ _ _ (h _).1 ⟨j,x,rfl,rfl⟩
  refine ⟨u,⟨e,fun y => (h y).2⟩,?_⟩
  intro w hw
  apply ContinuousMap.ext
  intro y
  obtain ⟨j,x,rfl⟩ := cov y
  exact (hw.1 j x).trans (e j x).symm

theorem selectedV7151Common {l : ℕ} (p : K _⦋m⦌) (q : K _⦋n⦌)
    (g : ⦋l⦌ ⟶ ⦋m⦌) (h : ⦋l⦌ ⟶ ⦋n⦌) (e : K.map g.op p = K.map h.op q)
    (x y : S₂ l) (t : I) :
    R₇ K p (L₇ (M₂ g x) (M₂ g y) t) = R₇ K q (L₇ (M₂ h x) (M₂ h y) t) := by
  rw [← selectedV7147Affine,← selectedV7147Affine,← selectedV7143Unit,← selectedV7143Unit,e]

def SelectedV7151Link {Y : Type} (d : Y → ℕ) (q : ∀ j, K _⦋d j⦌)
    (u v : ∀ j, S₂ (d j)) (i j : Y) : Prop :=
  (∃ (k : ℕ) (g : ⦋k⦌ ⟶ ⦋d i⦌) (h : ⦋k⦌ ⟶ ⦋d j⦌) (x y : S₂ k),
    K.map g.op (q i) = K.map h.op (q j) ∧ u i = M₂ g x ∧ v i = M₂ g y ∧
    u j = M₂ h x ∧ v j = M₂ h y) ∨
  (∃ (k : ℕ) (p : K _⦋k⦌) (g : ⦋d i⦌ ⟶ ⦋k⦌) (h : ⦋d j⦌ ⟶ ⦋k⦌),
    K.map g.op p = q i ∧ K.map h.op p = q j ∧
    M₂ g (u i) = M₂ h (u j) ∧ M₂ g (v i) = M₂ h (v j))

theorem selectedV7151Chain {Y : Type} (d : Y → ℕ) (q : ∀ j, K _⦋d j⦌)
    (u v : ∀ j, S₂ (d j)) {i j : Y}
    (e : Relation.EqvGen (SelectedV7151Link (K := K) d q u v) i j) (t : I) :
    R₇ K (q i) (L₇ (u i) (v i) t) = R₇ K (q j) (L₇ (u j) (v j) t) := by
  apply selectedV7148Chain (K := K) (fun a s => R₇ K (q a) (L₇ (u a) (v a) s)) _ _ e t
  intro a b link s
  change R₇ K (q a) (L₇ (u a) (v a) s) = R₇ K (q b) (L₇ (u b) (v b) s)
  rcases link with ⟨k,g,h,x,y,r,c,f,l,w⟩|⟨k,p,g,h,c,f,l,w⟩
  · rw [c,f,l,w]
    exact selectedV7151Common (K := K) _ _ g h r x y s
  rw [← c,← f]
  exact selectedV7148Coface (K := K) p g h _ _ _ _ l w s

theorem selectedV7151Approx {J : Type} [Finite J] (γ : Γ₈)
    (a : J → C(S₂ 2,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌) (u : ∀ j, C(S₂ 2,S₂ (d j)))
    (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌)
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (a j x))
    (rim : ∀ j x, a j x ∈ b₉ → u j x = M₂ (f j) x)
    (seam : ∀ i j x y, a i x = a j y →
      Relation.EqvGen (SelectedV7151Link (K := N₂) (fun z : J × S₂ 2 => d z.1)
        (fun z => q z.1) (fun z => u z.1 z.2) (fun z => M₂ (f z.1) z.2)) (i,x) (j,y)) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (a j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  let H (j : J) : C(I × S₂ 2,S₂ (d j)) :=
    ⟨fun z => L₇ (u j z.2) (M₂ (f j) z.2) z.1,by
      have c : Continuous (fun x : S₂ 2 => M₂ (f j) x) := _root_.stdSimplex.continuous_map (f j)
      apply Continuous.subtype_mk
      change Continuous (fun z : I × S₂ 2 =>
        (1-z.1.val) • (u j z.2).val + z.1.val • (M₂ (f j) z.2).val)
      fun_prop⟩
  let P := fun j => (R₇ N₂ (q j)).comp (H j)
  have fixed (j : J) (t : I) (x : S₂ 2) (h : u j x = M₂ (f j) x) :
      P j (t,x) = e₈ γ (a j x) := by
    change R₇ N₂ (q j) (L₇ (u j x) (M₂ (f j) x) t) = _
    rw [← h,selectedV7147Fixed]
    exact start j x
  have coh (i j : J) (t : I) (x y : S₂ 2) (e : a i x = a j y) : P i (t,x) = P j (t,y) :=
    selectedV7151Chain (K := N₂) _ _ _ _ (seam i j x y e) t
  let endMap : J → C(S₂ 2,X₀) := fun j => ⟨fun x => P j (1,x),
    (P j).continuous.comp (continuous_const.prodMk continuous_id)⟩
  obtain ⟨G,h,_⟩ := selectedV7146Glue a cov endMap (fun i j => coh i j 1)
  refine ⟨G,selectedV7146Relative a cov _ _ _ P ?_ ?_ ?_ coh,?_⟩
  · exact fun j x => (congrArg (R₇ N₂ (q j)) (L₇ (u j x) (M₂ (f j) x)).source).trans (start j x)
  · exact fun j x => (h j x).symm
  · exact fun j t x b => fixed j t x (rim j x b)
  intro j x
  exact (h j x).trans ((congrArg (R₇ N₂ (q j)) (L₇ (u j x) (M₂ (f j) x)).target).trans
    (selectedV7143Unit N₂ (f j) (q j) x).symm)


local notation "Band" => SelectedV7150Band
open scoped Classical
local notation "Tile" => (fun s : Finset I => Band s × Band s)
local notation "Tri" => (fun s : Finset I => Tile s × Bool)
local notation "A₅" => selectedV7150Map
local notation "B₅" => selectedV7150Rect

theorem selectedV7151Singular (γ : Γ₈) (l : ℕ) :
    ∃ (s : Finset I) (L : (N₂).Subcomplex) (_ : SSet.Finite L)
      (T : Tri s → (TopCat.toSSet.obj X₀) _⦋2⦌),
      (∀ y, ∃ (j : Tri s) (x : S₂ 2), A₅ s j x = y) ∧
      (∀ j x, TopCat.toSSetObjEquiv X₀ (op ⦋2⦌) (T j) x = e₈ γ (A₅ s j x)) ∧
      (∀ j x, A₅ s j x ∈ b₉ → TopCat.toSSetObjEquiv X₀ (op ⦋2⦌) (T j) x = o₀) ∧
      ∀ j : Tile s, ∃ p : L.toSSet _⦋l⦌, ∀ side u,
        ∃ (k : ℕ) (q : L.toSSet _⦋k⦌) (x : S₂ k),
          SSet.toTop.map L.ι (R₇ L.toSSet q x) =
            TopCat.toSSetObjEquiv X₀ (op ⦋2⦌) (T (j,side)) u ∧ SelectedV7145Seen q x p := by
  obtain ⟨s,L,fin,cov,h⟩ := selectedV7150Mesh γ l
  let E := TopCat.toSSetObjEquiv X₀ (op ⦋2⦌)
  let T := fun j : Tri s => E.symm ((e₈ γ).comp (A₅ s j))
  have val (j x) : E (T j) x = e₈ γ (A₅ s j x) := by
    unfold T
    rw [Equiv.apply_symm_apply]
    rfl
  refine ⟨s,L,fin,T,cov,val,fun j x b => (val j x).trans (selectedV7146Rim γ _ b),?_⟩
  intro j
  obtain ⟨p,w⟩ := h j
  refine ⟨p,?_⟩
  intro side u
  obtain ⟨k,q,x,b,r⟩ := w side u
  exact ⟨k,q,x,b.trans (val _ _).symm,r⟩

theorem selectedV7151Corner (s : Finset I) (j : Tile s) (x y : I) (h : y ≤ x) :
    ∃ u, A₅ s (j,false) u = B₅ s j (x,y) ∧ A₅ s (j,true) u = B₅ s j (y,x) := by
  obtain ⟨u,w⟩ := selectedV7143Bary x y h
  exact ⟨u,congrArg (B₅ s j) w,congrArg (fun z : T₈ => B₅ s j z.swap) w⟩

theorem selectedV7151Vertex (s : Finset I) (a b c d : Band s)
    (h : a.val.2.val = b.val.1.val) (k : c.val.2.val = d.val.1.val) :
    let v : T₈ := (a.val.2.val,c.val.2.val)
    v ∉ b₉ ∧ ∃ u w r t,
      A₅ s ((a,c),false) u = v ∧ A₅ s ((a,c),true) u = v ∧
      A₅ s ((b,d),false) w = v ∧ A₅ s ((b,d),true) w = v ∧
      A₅ s ((a,d),false) r = v ∧ A₅ s ((b,c),true) t = v := by
  intro v
  have ax : (0 : I) < a.val.2.val := lt_of_le_of_lt a.val.1.val.property.1 a.property.2.2.1
  have ay : a.val.2.val < (1 : I) := h ▸ (show b.val.1.val < (1 : I) from
    lt_of_lt_of_le b.property.2.2.1 b.val.2.val.property.2)
  have cx : (0 : I) < c.val.2.val := lt_of_le_of_lt c.val.1.val.property.1 c.property.2.2.1
  have cy : c.val.2.val < (1 : I) := k ▸ (show d.val.1.val < (1 : I) from
    lt_of_lt_of_le d.property.2.2.1 d.val.2.val.property.2)
  obtain ⟨u,u₁,u₂⟩ := selectedV7151Corner s (a,c) 1 1 le_rfl
  obtain ⟨w,w₁,w₂⟩ := selectedV7151Corner s (b,d) 0 0 le_rfl
  obtain ⟨r,r₁,_⟩ := selectedV7151Corner s (a,d) 1 0 zero_le_one
  obtain ⟨t,_,t₂⟩ := selectedV7151Corner s (b,c) 1 0 zero_le_one
  have e (i : Band s) := selectedV7143Ends i.val.1.val i.val.2.val
  have ac : B₅ s (a,c) (1,1) = v := Prod.ext (e a).2 (e c).2
  have bd : B₅ s (b,d) (0,0) = v := Prod.ext ((e b).1.trans h.symm) ((e d).1.trans k.symm)
  refine ⟨?_,u,w,r,t,u₁.trans ac,u₂.trans ac,w₁.trans bd,w₂.trans bd,
    r₁.trans (Prod.ext (e a).2 ((e d).1.trans k.symm)),
    t₂.trans (Prod.ext ((e b).1.trans h.symm) (e c).2)⟩
  rintro ((p|p)|(p|p))
  · exact ax.ne' p
  · exact ay.ne p
  · exact cx.ne' p
  · exact cy.ne p

local notation "D₈" => selectedV7148Disk
local notation "P₅" => selectedV7150Product
local notation "Tr₁" => SelectedV7120Triangle

theorem selectedV7151Fill (b : Fin 4 → Fin 4 → ℤ) (x y z : ℤ × ℤ)
    (u : Tr₁ (b 0 1) (b 1 2) (b 0 2) x) (v : Tr₁ (b 0 2) (b 2 3) (b 0 3) y) :
    ∃ q : D₂ 3, (∀ i j, i < j → (i ≠ 1 ∨ j ≠ 3) → q.val.1 i j = b i j) ∧
      q.val.1 1 3 = b 1 2 + b 2 3 - selectedV7120D z ∧
      q.val.2 0 1 2 = x ∧ q.val.2 0 2 3 = y ∧ q.val.2 1 2 3 = z ∧
      ((R₇ N₂ q).comp (D₈ true)).HomotopicRel ((R₇ N₂ q).comp P₅) b₉ := by
  let c := fun i j : Fin 4 => if i = 1 ∧ j = 3 then b 1 2 + b 2 3 - selectedV7120D z else b i j
  have w : Tr₁ (c 1 2) (c 2 3) (c 1 3) z := by
    change b 1 2 + b 2 3 = b 1 2 + b 2 3 - selectedV7120D z + selectedV7120D z
    exact (sub_add_cancel _ _).symm
  obtain ⟨_,⟨q,h,a,d,e,_,_⟩,_⟩ := selectedV7148Labelled c x y z u v w
  refine ⟨q,?_,h 1 3 (by decide),a,d,e,selectedV7150Smooth (K := N₂) q⟩
  intro i j p r
  rw [h i j p]
  exact if_neg (fun m => r.elim (fun f => f m.1) (fun f => f m.2))

theorem selectedV7151Parity (b : Fin 4 → Fin 4 → ℤ) (x y : ℤ × ℤ)
    (u : Tr₁ (b 0 1) (b 1 2) (b 0 2) x) (v : Tr₁ (b 0 2) (b 2 3) (b 0 3) y) :
    (∃ q : D₂ 3, (∀ i j, i < j → q.val.1 i j = b i j) ∧
      q.val.2 0 1 2 = x ∧ q.val.2 0 2 3 = y) ↔
      2 ∣ b 1 2 + b 2 3 - b 1 3 := by
  constructor
  · rintro ⟨q,h,_,_⟩
    have e := q.property.2.2.1 1 2 3 (by decide) (by decide)
    change q.val.1 1 2 + q.val.1 2 3 = q.val.1 1 3 +
      2 * ((q.val.2 1 2 3).1 + (q.val.2 1 2 3).2) at e
    rw [h 1 2 (by decide),h 2 3 (by decide),h 1 3 (by decide)] at e
    exact ⟨(q.val.2 1 2 3).1 + (q.val.2 1 2 3).2,by omega⟩
  rintro ⟨k,h⟩
  have w : Tr₁ (b 1 2) (b 2 3) (b 1 3) (k,0) := by
    change b 1 2 + b 2 3 = b 1 3 + 2 * (k + 0)
    omega
  obtain ⟨_,⟨q,e,a,c,_,_,_⟩,_⟩ := selectedV7148Labelled b x y (k,0) u v w
  exact ⟨q,e,a,c⟩

theorem selectedV7151Rejoin (s : Finset I) (z : (0 : I) ∈ s) (o : (1 : I) ∈ s)
    (F : C(T₈,X₀)) (q : Tile s → D₂ 3)
    (tiles : ∀ j, F.comp (B₅ s j) = (R₇ N₂ (q j)).comp (D₈ true)) :
    ∃! G : C(T₈,X₀), F.HomotopicRel G b₉ ∧
      ∀ j, G.comp (B₅ s j) = (R₇ N₂ (q j)).comp P₅ := by
  obtain ⟨D,_,b,_⟩ := selectedV7150Remove s z o F q tiles
  have k (j) : (D ∅).comp (B₅ s j) = (R₇ N₂ (q j)).comp P₅ := by
    rw [b,if_neg (Finset.notMem_empty j)]
  have cov := selectedV7150Cover s z o
  refine ⟨D ∅,⟨?_,k⟩,?_⟩
  · apply selectedV7149Global _ cov (selectedV7150Meet s) (selectedV7150Rim s)
    intro j
    rw [tiles,k]
    exact selectedV7150Smooth (K := N₂) (q j)
  intro G h
  apply ContinuousMap.ext
  intro y
  obtain ⟨j,x,rfl⟩ := cov y
  exact DFunLike.congr_fun ((h.2 j).trans (k j).symm) x

theorem selectedV7151Kernel
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (s : Finset I) (_ : (0 : I) ∈ s) (_ : (1 : I) ∈ s)
        (F : C(T₈,X₀)) (q : Tile s → D₂ 3) (l : List ℤ),
        (e₈ γ).HomotopicRel F b₉ ∧
        (∀ j, F.comp (B₅ s j) = (R₇ N₂ (q j)).comp (D₈ true)) ∧
        ∀ j, ((R₇ N₂ (q j)).comp P₅).HomotopicRel
          ((e₈ (selectedV7146Word l)).comp (B₅ s j)) b₉) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  have h : ∀ y, d₈ y = 0 → y = 0 := by
    apply selectedV7138Complete.mp
    apply selectedV7139Projection.mpr
    intro γ c
    obtain ⟨s,z,o,F,q,l,a,b,d⟩ := data γ c
    obtain ⟨G,⟨p,r⟩,_⟩ := selectedV7151Rejoin s z o F q b
    apply selectedV7143Zero γ c (l.map Sph₃)
    apply (selectedV7146Square γ (selectedV7146Word l)).mpr
    refine (a.trans p).trans ?_
    apply selectedV7149Global _ (selectedV7150Cover s z o) (selectedV7150Meet s) (selectedV7150Rim s)
    intro j
    rw [r]
    exact d j
  exact ⟨h,⟨selectedV7145Equiv (selectedV7145Finite.mpr (selectedV7138Complete.mpr h))⟩⟩

section Comparison
variable {A B X Y : SSet.{0}}
local notation "U₆" => sSetTopAdj.unit.app
local notation "S₆" => (fun K : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj K))

variable {x : K _⦋0⦌}

def selectedV7151Unit (f : SSet.PtSimplex K n x) :
    SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) :=
  f.comp (SSet.RelativeMorphism.ofSimplex₀ (U₆ K) x _ rfl) (by simp; rfl)

theorem selectedV7151Rep (f : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x)) :
    (∃! g : SSet.PtSimplex K n x, selectedV7151Unit g = f) ↔
      ∃ q : K _⦋n⦌, (U₆ K).app (op ⦋n⦌) q = SSet.yonedaEquiv f.map := by
  constructor
  · rintro ⟨g,rfl,_⟩
    exact ⟨SSet.yonedaEquiv g.map,rfl⟩
  intro h
  obtain ⟨u,e,k⟩ := (selectedV7146Descent K f.map).mpr ((selectedV7149Top K f.map).mpr h)
  have b : (SSet.boundary n).ι ≫ u = SSet.const x := by
    apply selectedV7145Faithful K
    rw [Category.assoc,e,SSet.const_comp]
    exact f.comm.trans (by rw [SSet.const_comp]; rfl)
  let g : SSet.PtSimplex K n x := ⟨u,by rw [b,SSet.const_comp]; rfl⟩
  refine ⟨g,?_,?_⟩
  · apply SSet.RelativeMorphism.ext
    exact e
  intro v hv
  apply SSet.RelativeMorphism.ext
  exact k v.map (congrArg (fun w : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) => w.map) hv)

theorem selectedV7151Reflect {i : Fin (n+1)} {f g : SSet.PtSimplex K n x}
    (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) i)
    (h : SelectedV7146Image K r.map) :
    Nonempty (SSet.PtSimplex.RelStruct f g i) := by
  obtain ⟨u,e,_⟩ := (selectedV7146Descent K r.map).mpr h
  refine ⟨⟨u,?_,?_,?_,?_⟩⟩
  · apply selectedV7145Faithful K
    rw [Category.assoc,e]
    exact r.δ_castSucc_map
  · apply selectedV7145Faithful K
    rw [Category.assoc,e]
    exact r.δ_succ_map
  · intro j a
    apply selectedV7145Faithful K
    rw [Category.assoc,e,SSet.const_comp]
    exact r.δ_map_of_lt j a
  · intro j a
    apply selectedV7145Faithful K
    rw [Category.assoc,e,SSet.const_comp]
    exact r.δ_map_of_gt j a


theorem selectedV7151Inject {C : Type} (cl : SSet.PtSimplex K n x → C)
    (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    {D : Type} (cmp : C → D)
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n),
        ∃ q : K _⦋n+1⦌, (U₆ K).app (op ⦋n+1⦌) q = SSet.yonedaEquiv r.map) :
    Function.Injective cmp := by
  intro a b h
  obtain ⟨f,rfl⟩ := onto a
  obtain ⟨g,rfl⟩ := onto b
  obtain ⟨r,p⟩ := lift f g h
  exact eq f g (selectedV7151Reflect r ((selectedV7149Top K r.map).mpr p))

theorem selectedV7151Surject {C D : Type} (cl : SSet.PtSimplex K n x → C)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (hit : ∀ y, ∃ f, val f = y ∧
      ∃ q : K _⦋n⦌, (U₆ K).app (op ⦋n⦌) q = SSet.yonedaEquiv f.map) :
    Function.Surjective cmp := by
  intro y
  obtain ⟨f,e,p⟩ := hit y
  obtain ⟨g,r,_⟩ := (selectedV7151Rep (K := K) (x := x) f).mpr p
  exact ⟨cl g,(nat g).trans ((congrArg val r).trans e)⟩

local notation "Row₉" => selectedV7125Row
local notation "res₉" => selectedV7125Restrict

theorem selectedV7151Square (p : A ⟶ B) (i : X ⟶ Y)
    (f : X ⟶ A) (g : Y ⟶ B) (sq : CommSq f i p g)
    (r : S₆ A ⟶ A) (s : S₆ B ⟶ B) (a : U₆ A ≫ r = 𝟙 A) (b : U₆ B ≫ s = 𝟙 B)
    (nat : r ≫ p = TopCat.toSSet.map (SSet.toTop.map p) ≫ s)
    (F : Y ⟶ S₆ A) (l : i ≫ F = f ≫ U₆ A)
    (h : F ≫ TopCat.toSSet.map (SSet.toTop.map p) = g ≫ U₆ B) :
    sq.HasLift := by
  refine CommSq.HasLift.mk' { l := F ≫ r, fac_left := ?_, fac_right := ?_ }
  · rw [← Category.assoc,l]
    exact (Category.assoc f _ _).trans ((congrArg (fun w : A ⟶ A => f ≫ w) a).trans (Category.comp_id f))
  rw [Category.assoc,nat,← Category.assoc,h]
  exact (Category.assoc g _ _).trans ((congrArg (fun w : B ⟶ B => g ≫ w) b).trans (Category.comp_id g))

open scoped SSet.modelCategoryQuillen
local notation "const₂" => selectedV7126Const

theorem selectedV7151Frame (i : A ⟶ B) (v : A _⦋0⦌)
    (r : S₆ (Row₉ B) ⟶ Row₉ B) (s : S₆ (Row₉ A) ⟶ Row₉ A)
    (a : U₆ (Row₉ B) ≫ r = 𝟙 _) (b : U₆ (Row₉ A) ≫ s = 𝟙 _)
    (nat : r ≫ res₉ i = TopCat.toSSet.map (SSet.toTop.map (res₉ i)) ≫ s)
    (h : ∀ (n : ℕ) (p : Fin (n+2)) (f : (Λ[n+1,p] : SSet.{0}) ⟶ Row₉ B)
      (g : Δ[n+1] ⟶ Row₉ A), CommSq f Λ[n+1,p].ι (res₉ i) g →
      (¬ ∃ (c : (Λ[n+1,p] : SSet.{0}) ⟶ N₂) (d : Δ[n+1] ⟶ N₂),
        f = c ≫ const₂ B ∧ g = d ≫ const₂ A) →
      ∃ F : Δ[n+1] ⟶ S₆ (Row₉ B), Λ[n+1,p].ι ≫ F = f ≫ U₆ (Row₉ B) ∧
        F ≫ TopCat.toSSet.map (SSet.toTop.map (res₉ i)) = g ≫ U₆ (Row₉ A)) :
    HomotopicalAlgebra.Fibration (res₉ i) := by
  apply selectedV7142Fibration i v
  intro n p f g sq nc
  obtain ⟨F,l,d⟩ := h n p f g sq nc
  exact selectedV7151Square _ _ _ _ sq r s a b nat F l d

end Comparison

#print axioms selectedV7151Graph
#print axioms selectedV7151Common
#print axioms SelectedV7151Link
#print axioms selectedV7151Chain
#print axioms selectedV7151Approx
#print axioms selectedV7151Singular
#print axioms selectedV7151Corner
#print axioms selectedV7151Vertex
#print axioms selectedV7151Fill
#print axioms selectedV7151Parity
#print axioms selectedV7151Rejoin
#print axioms selectedV7151Kernel
#print axioms selectedV7151Unit
#print axioms selectedV7151Rep
#print axioms selectedV7151Reflect
#print axioms selectedV7151Inject
#print axioms selectedV7151Surject
#print axioms selectedV7151Square
#print axioms selectedV7151Frame
end
end KUOS.Architecture.QiC60KanV7151
