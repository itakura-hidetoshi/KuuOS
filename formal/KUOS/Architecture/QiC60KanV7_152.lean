import KUOS.Architecture.QiC60KanV7_151

/-! Finite carriers, triangular restrictions and relative comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7152
open KUOS.Architecture.QiC60KanV7151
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



theorem selectedV7152Cover {J D Y : Type} [TopologicalSpace D] [CompactSpace D]
    [TopologicalSpace Y] [CompactSpace Y] [T2Space Y]
    (q : K _⦋m⦌) (F : C(Y,SSet.toTop.obj K)) (a : J → C(D,Y))
    (d : J → ℕ) (g : ∀ j, ⦋d j⦌ ⟶ ⦋m⦌) (v : ∀ j, C(D,S₂ (d j)))
    (cov : ∀ y, ∃ j, y ∈ interior (Set.range (a j)))
    (rep : ∀ j x, R₇ K (K.map (g j).op q) (v j x) = F (a j x))
    (S : Set (S₂ m)) (mem : ∀ j x, M₂ (g j) (v j x) ∈ S)
    (inj : Set.InjOn (R₇ K q) S) :
    ∃ t : Finset J, (∀ y, ∃ j : ↥t, ∃ x, a j.val x = y) ∧
      ∃! u : C(Y,S₂ m), ∀ y, u y ∈ S ∧ R₇ K q (u y) = F y := by
  obtain ⟨t,h⟩ := isCompact_univ.elim_finite_subcover
    (fun j => interior (Set.range (a j))) (fun _ => isOpen_interior)
    (fun y _ => Set.mem_iUnion.mpr (cov y))
  have c (y : Y) : ∃ j : ↥t, ∃ x, a j.val x = y := by
    obtain ⟨j,hj⟩ := Set.mem_iUnion.mp (h (Set.mem_univ y))
    obtain ⟨b,r⟩ := Set.mem_iUnion.mp hj
    exact ⟨⟨j,b⟩,show y ∈ Set.range (a j) from interior_subset r⟩
  have eq (j : J) (x : D) : R₇ K q (M₂ (g j) (v j x)) = F (a j x) := by
    rw [← rep j x]
    exact (selectedV7143Unit K (g j) q (v j x)).symm
  obtain ⟨u,⟨read,hu⟩,_⟩ := selectedV7151Graph (K := K) q F
    (fun j : ↥t => a j.val) (fun j => d j.val) (fun j => g j.val)
    (fun j => v j.val) c (fun j => rep j.val)
    (fun i j x y e => inj (mem i.val x) (mem j.val y) ((eq i.val x).trans ((congrArg F e).trans (eq j.val y).symm)))
  have hs (y : Y) : u y ∈ S := by
    obtain ⟨j,x,rfl⟩ := c y
    rw [read j x]
    exact mem j.val x
  refine ⟨t,c,u,fun y => ⟨hs y,hu y⟩,?_⟩
  intro w hw
  exact ContinuousMap.ext (fun y => inj (hw y).1 (hs y) ((hw y).2.trans (hu y).symm))

theorem selectedV7152Bridge {Y : Type} (d : Y → ℕ) (q : ∀ j, K _⦋d j⦌)
    (u v : ∀ j, S₂ (d j)) (i j : Y) :
    let R := SelectedV7151Link (K := K) d q u v
    (∃ k, R i k ∧ R j k) →
      Relation.EqvGen R i j ∧ ∀ t, R₇ K (q i) (L₇ (u i) (v i) t) =
        R₇ K (q j) (L₇ (u j) (v j) t) := by
  intro R
  rintro ⟨k,a,b⟩
  have e : Relation.EqvGen R i j := .trans i k j (.rel i k a) (.symm j k (.rel j k b))
  exact ⟨e,selectedV7151Chain (K := K) d q u v e⟩

theorem selectedV7152Cut {Y : Type} (R : Y → Y → Prop) (i j : Y) :
    ¬ Relation.EqvGen R i j ↔
      ∃ P : Y → Prop, P i ∧ ¬ P j ∧ ∀ a b, R a b → (P a ↔ P b) := by
  constructor
  · intro h
    refine ⟨Relation.EqvGen R i,.refl i,h,?_⟩
    intro a b e
    exact ⟨fun r => .trans i a b r (.rel a b e),
      fun r => .trans i b a r (.symm a b (.rel a b e))⟩
  rintro ⟨P,a,b,c⟩ e
  apply b
  suffices P i ↔ P j from this.mp a
  clear a b
  induction e with
  | rel x y r => exact c x y r
  | refl => exact Iff.rfl
  | symm _ _ _ ih => exact ih.symm
  | trans _ _ _ _ _ h k => exact h.trans k

local notation "Band" => SelectedV7150Band
open scoped Classical
local notation "Tile" => (fun s : Finset I => Band s × Band s)
local notation "Tri" => (fun s : Finset I => Tile s × Bool)
local notation "A₅" => selectedV7150Map
local notation "B₅" => selectedV7150Rect


theorem selectedV7152Approx (γ : Γ₈) (l : ℕ)
    (lift : ∀ (s : Finset I) (L : (N₂).Subcomplex) [SSet.Finite L]
      (T : Tri s → (TopCat.toSSet.obj X₀) _⦋2⦌),
      (∀ j x, A₅ s j x ∈ b₉ → TopCat.toSSetObjEquiv X₀ (op ⦋2⦌) (T j) x = o₀) →
      (∀ j : Tile s, ∃ p : L.toSSet _⦋l⦌, ∀ side u,
        ∃ (k : ℕ) (q : L.toSSet _⦋k⦌) (x : S₂ k),
          SSet.toTop.map L.ι (R₇ L.toSSet q x) =
            TopCat.toSSetObjEquiv X₀ (op ⦋2⦌) (T (j,side)) u ∧ SelectedV7145Seen q x p) →
      (∀ i j x y, A₅ s i x = A₅ s j y →
        TopCat.toSSetObjEquiv X₀ (op ⦋2⦌) (T i) x = TopCat.toSSetObjEquiv X₀ (op ⦋2⦌) (T j) y) →
      ∃ (d : Tri s → ℕ) (q : ∀ j, (N₂) _⦋d j⦌) (u : ∀ j, C(S₂ 2,S₂ (d j)))
        (f : ∀ j, ⦋2⦌ ⟶ ⦋d j⦌),
        (∀ j x, R₇ N₂ (q j) (u j x) = TopCat.toSSetObjEquiv X₀ (op ⦋2⦌) (T j) x) ∧
        (∀ j x, A₅ s j x ∈ b₉ → u j x = M₂ (f j) x) ∧
        ∀ i j x y, A₅ s i x = A₅ s j y →
          let R := SelectedV7151Link (K := N₂) (fun z : Tri s × S₂ 2 => d z.1)
            (fun z => q z.1) (fun z => u z.1 z.2) (fun z => M₂ (f z.1) z.2)
          ∃ k, R (i,x) k ∧ R (j,y) k) :
    ∃ (s : Finset I) (G : C(T₈,X₀)) (p : Tri s → D₂ 2),
      (∀ y, ∃ j x, A₅ s j x = y) ∧ (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (A₅ s j x) = R₇ N₂ (p j) x := by
  obtain ⟨s,L,fin,T,cov,val,rim,seen⟩ := selectedV7151Singular γ l
  obtain ⟨d,q,u,f,a,b,c⟩ := @lift s L fin T rim seen (by
    intro i j x y e
    rw [val,val,e])
  obtain ⟨G,h,g⟩ := selectedV7151Approx γ (A₅ s) cov d q u f
    (fun j x => (a j x).trans (val j x)) b (by
      intro i j x y e
      obtain ⟨k,r,t⟩ := c i j x y e
      exact .trans _ k _ (.rel _ _ r) (.symm _ _ (.rel _ _ t)))
  exact ⟨s,G,fun j => (N₂).map (f j).op (q j),cov,h,g⟩

theorem selectedV7152Ring (s : Finset I) (a b c d : Band s)
    (h : a.val.2.val = b.val.1.val) (k : c.val.2.val = d.val.1.val) (t : I) :
    ∃ u v w,
      A₅ s ((a,c),false) u = A₅ s ((a,c),true) u ∧
      A₅ s ((a,c),true) v = A₅ s ((a,d),false) w ∧
      A₅ s ((a,d),false) v = A₅ s ((b,d),true) w ∧
      A₅ s ((b,d),true) u = A₅ s ((b,d),false) u ∧
      A₅ s ((b,d),false) w = A₅ s ((b,c),true) v ∧
      A₅ s ((b,c),true) w = A₅ s ((a,c),false) v := by
  obtain ⟨u,hu⟩ := selectedV7143Bary t t le_rfl
  obtain ⟨v,hv⟩ := selectedV7143Bary 1 t t.property.2
  obtain ⟨w,hw⟩ := selectedV7143Bary t 0 t.property.1
  have e (i : Band s) := selectedV7143Ends i.val.1.val i.val.2.val
  have x := ((e a).2.trans h).trans (e b).1.symm
  have y := ((e c).2.trans k).trans (e d).1.symm
  have lo (j : Tile s) (p : S₂ 2) : A₅ s (j,false) p = B₅ s j (selectedV7143Half p) := rfl
  have hi (j : Tile s) (p : S₂ 2) : A₅ s (j,true) p = B₅ s j (selectedV7143Half p).swap := rfl
  refine ⟨u,v,w,?_⟩
  simp only [lo,hi,hu,hv,hw]
  exact ⟨rfl,Prod.ext rfl y,Prod.ext x rfl,rfl,Prod.ext rfl y.symm,Prod.ext x.symm rfl⟩

local notation "D₈" => selectedV7148Disk
local notation "P₅" => selectedV7150Product

theorem selectedV7152Pair (p r : D₂ 2) (e : p.val.1 0 2 = r.val.1 0 1) (z : ℤ × ℤ) :
    ∃ q : D₂ 3, q.val.1 0 1 = p.val.1 0 1 ∧ q.val.1 1 2 = p.val.1 1 2 ∧
      q.val.1 0 2 = p.val.1 0 2 ∧ q.val.1 2 3 = r.val.1 1 2 ∧
      q.val.1 0 3 = r.val.1 0 2 ∧ q.val.2 0 1 2 = p.val.2 0 1 2 ∧
      q.val.2 0 2 3 = r.val.2 0 1 2 ∧ q.val.2 1 2 3 = z ∧
      ((R₇ N₂ q).comp (D₈ true)).HomotopicRel ((R₇ N₂ q).comp P₅) b₉ := by
  let b : Fin 4 → Fin 4 → ℤ :=
    ![![0,p.val.1 0 1,p.val.1 0 2,r.val.1 0 2],![0,0,p.val.1 1 2,0],
      ![0,0,0,r.val.1 1 2],![0,0,0,0]]
  have v := r.property.2.2.1 0 1 2 (by decide) (by decide)
  rw [← e] at v
  obtain ⟨q,h,_,a,c,d,f⟩ := selectedV7151Fill b (p.val.2 0 1 2) (r.val.2 0 1 2) z
    (p.property.2.2.1 0 1 2 (by decide) (by decide)) v
  exact ⟨q,h 0 1 (by decide) (by decide),h 1 2 (by decide) (by decide),
    h 0 2 (by decide) (by decide),h 2 3 (by decide) (by decide),
    h 0 3 (by decide) (by decide),a,c,d,f⟩


theorem selectedV7152Family (b : Fin 4 → Fin 4 → ℤ) (x y : ℤ × ℤ)
    (u : SelectedV7120Triangle (b 0 1) (b 1 2) (b 0 2) x)
    (v : SelectedV7120Triangle (b 0 2) (b 2 3) (b 0 3) y) :
    (∃ Q : ℤ → D₂ 3, Function.Injective Q ∧ ∀ t,
      (∀ i j, i < j → (Q t).val.1 i j = b i j) ∧
      (Q t).val.2 0 1 2 = x ∧ (Q t).val.2 0 2 3 = y ∧
      ((Q t).val.2 1 2 3).1 = t ∧
      ((R₇ N₂ (Q t)).comp (D₈ true)).HomotopicRel ((R₇ N₂ (Q t)).comp P₅) b₉) ↔
      2 ∣ b 1 2 + b 2 3 - b 1 3 := by
  constructor
  · rintro ⟨Q,_,h⟩
    obtain ⟨a,c,d,_,_⟩ := h 0
    exact (selectedV7151Parity b x y u v).mp ⟨Q 0,a,c,d⟩
  rintro ⟨k,h⟩
  have ex (t : ℤ) : ∃ q : D₂ 3, (∀ i j, i < j → q.val.1 i j = b i j) ∧
      q.val.2 0 1 2 = x ∧ q.val.2 0 2 3 = y ∧ (q.val.2 1 2 3).1 = t ∧
      ((R₇ N₂ q).comp (D₈ true)).HomotopicRel ((R₇ N₂ q).comp P₅) b₉ := by
    have w : SelectedV7120Triangle (b 1 2) (b 2 3) (b 1 3) (t,k-t) := by
      change b 1 2 + b 2 3 = b 1 3 + 2 * (t + (k-t))
      omega
    obtain ⟨_,⟨q,e,a,c,d,_,_⟩,_⟩ := selectedV7148Labelled b x y (t,k-t) u v w
    exact ⟨q,e,a,c,congrArg Prod.fst d,selectedV7150Smooth (K := N₂) q⟩
  choose Q H using ex
  refine ⟨Q,?_,H⟩
  intro i j e
  exact (H i).2.2.2.1.symm.trans
    ((congrArg (fun q : D₂ 3 => (q.val.2 1 2 3).1) e).trans (H j).2.2.2.1)

def selectedV7152Half (side : Bool) (u : S₂ 2) : T₈ :=
  if side then (selectedV7143Half u).swap else selectedV7143Half u

theorem selectedV7152Tile (s : Finset I) (F : C(T₈,X₀)) (j : Tile s) (q : D₂ 3) :
    F.comp (B₅ s j) = (R₇ N₂ q).comp (D₈ true) ↔
      ∀ side u, F (A₅ s (j,side) u) = R₇ N₂ q (D₈ true (selectedV7152Half side u)) := by
  have e (side u) : A₅ s (j,side) u = B₅ s j (selectedV7152Half side u) := by
    cases side <;> rfl
  constructor
  · intro h side u
    rw [e]
    exact DFunLike.congr_fun h (selectedV7152Half side u)
  intro h
  apply ContinuousMap.ext
  rintro ⟨x,y⟩
  have cover : ∃ side u, selectedV7152Half side u = (x,y) := by
    rcases le_total x y with a|a
    · obtain ⟨u,b⟩ := selectedV7143Bary y x a
      exact ⟨true,u,congrArg Prod.swap b⟩
    obtain ⟨u,b⟩ := selectedV7143Bary x y a
    exact ⟨false,u,b⟩
  obtain ⟨side,u,b⟩ := cover
  have r := h side u
  rw [e,b] at r
  exact r

theorem selectedV7152Kernel
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (s : Finset I) (_ : (0 : I) ∈ s) (_ : (1 : I) ∈ s)
        (F : C(T₈,X₀)) (l : List ℤ),
        (e₈ γ).HomotopicRel F b₉ ∧
        ∀ j : Tile s, ∃ q : D₂ 3,
          (∀ side u, F (A₅ s (j,side) u) = R₇ N₂ q (D₈ true (selectedV7152Half side u))) ∧
          ((R₇ N₂ q).comp P₅).HomotopicRel
            ((e₈ (selectedV7146Word l)).comp (B₅ s j)) b₉) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7151Kernel
  intro γ c
  obtain ⟨s,z,o,F,l,a,h⟩ := data γ c
  choose q b d using h
  exact ⟨s,z,o,F,q,l,a,fun j => (selectedV7152Tile s F j (q j)).mpr (b j),d⟩

section Comparison
variable {A B X Y : SSet.{0}}
local notation "U₆" => sSetTopAdj.unit.app
local notation "S₆" => (fun K : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj K))

variable {x : K _⦋0⦌}


theorem selectedV7152Reflect {i : Fin (n+1)} {f g : SSet.PtSimplex K n x}
    (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) i)
    (p : S₆ K ⟶ K) (a : U₆ K ≫ p = 𝟙 K) :
    Nonempty (SSet.PtSimplex.RelStruct f g i) := by
  have e (j : SSet.PtSimplex K n x) : (selectedV7151Unit j).map ≫ p = j.map := by
    change (j.map ≫ U₆ K) ≫ p = _
    exact (Category.assoc j.map (U₆ K) p).trans
      ((congrArg (fun w : K ⟶ K => j.map ≫ w) a).trans (Category.comp_id j.map))
  have b : p.app _ ((U₆ K).app _ x) = x := by
    change (U₆ K ≫ p).app _ x = x
    rw [a]
    rfl
  refine ⟨⟨r.map ≫ p,?_,?_,?_,?_⟩⟩
  · rw [← Category.assoc,r.δ_castSucc_map,e]
  · rw [← Category.assoc,r.δ_succ_map,e]
  · intro j h
    rw [← Category.assoc,r.δ_map_of_lt j h,SSet.const_comp,b]
  · intro j h
    rw [← Category.assoc,r.δ_map_of_gt j h,SSet.const_comp,b]

theorem selectedV7152Surject {C D : Type} (cl : SSet.PtSimplex K n x → C)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (onto : Function.Surjective val)
    (p : S₆ K ⟶ K) (a : U₆ K ≫ p = 𝟙 K)
    (stable : ∀ f g : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x), f.map ≫ p ≫ U₆ K = g.map → val f = val g) :
    Function.Surjective cmp := by
  intro y
  obtain ⟨f,rfl⟩ := onto y
  have b : p.app _ ((U₆ K).app _ x) = x := by
    change (U₆ K ≫ p).app _ x = x
    rw [a]
    rfl
  let g : SSet.PtSimplex K n x :=
    f.comp (SSet.RelativeMorphism.ofSimplex₀ p _ x b) (by simp)
  exact ⟨cl g,(nat g).trans (stable f (selectedV7151Unit g) (Category.assoc f.map p _).symm).symm⟩

local notation "Row₉" => selectedV7125Row
local notation "res₉" => selectedV7125Restrict
open scoped SSet.modelCategoryQuillen

theorem selectedV7152Split (p : A ⟶ B) (i : X ⟶ Y)
    (f : X ⟶ A) (g : Y ⟶ B) (sq : CommSq f i p g)
    (s : B ⟶ A) (a : s ≫ p = 𝟙 B) (b : f ≫ p ≫ s = f) :
    sq.HasLift := by
  refine CommSq.HasLift.mk' { l := g ≫ s, fac_left := ?_, fac_right := ?_ }
  · rw [← Category.assoc,← sq.w,Category.assoc,b]
  rw [Category.assoc,a,Category.comp_id]

theorem selectedV7152Frame (i : A ⟶ B) (v : A _⦋0⦌)
    (s : Row₉ A ⟶ Row₉ B) (a : s ≫ res₉ i = 𝟙 _) (b : res₉ i ≫ s = 𝟙 _) :
    HomotopicalAlgebra.Fibration (res₉ i) := by
  apply selectedV7142Fibration i v
  intro n p f g sq _
  exact selectedV7152Split _ _ f g sq s a (by rw [b,Category.comp_id])

end Comparison

#print axioms selectedV7152Cover
#print axioms selectedV7152Bridge
#print axioms selectedV7152Cut
#print axioms selectedV7152Approx
#print axioms selectedV7152Ring
#print axioms selectedV7152Pair
#print axioms selectedV7152Family
#print axioms selectedV7152Half
#print axioms selectedV7152Tile
#print axioms selectedV7152Kernel
#print axioms selectedV7152Reflect
#print axioms selectedV7152Surject
#print axioms selectedV7152Split
#print axioms selectedV7152Frame
end
end KUOS.Architecture.QiC60KanV7152
