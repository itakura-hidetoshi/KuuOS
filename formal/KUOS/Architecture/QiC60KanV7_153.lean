import KUOS.Architecture.QiC60KanV7_152

/-! Support sections, collar deformation and classification of fixed-edge fillings.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7153
open KUOS.Architecture.QiC60KanV7152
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




theorem selectedV7153Interior (p : K.nonDegenerate n) (x : S₂ n) :
    SelectedV7145Seen p.val x p.val ↔ x ∉ R₂ n := by
  constructor
  · rintro ⟨g,h,e⟩
    rw [selectedV7145Rigid p g h] at e
    rintro ⟨i,a⟩
    exact e i a
  exact fun h => ⟨𝟙 _,by rw [op_id,K.map_id]; rfl,fun i a => h ⟨i,a⟩⟩

theorem selectedV7153Degree {l : ℕ} (p : K.nonDegenerate n) (q : K.nonDegenerate l)
    (x : S₂ n) (y : S₂ l) (a : x ∉ R₂ n) (b : y ∉ R₂ l)
    (e : R₇ K p.val x = R₇ K q.val y) :
    n = l ∧ ∃ f : ⦋n⦌ ⟶ ⦋l⦌, K.map f.op q.val = p.val ∧ Mono f := by
  obtain ⟨V,_,_,h⟩ := selectedV7145Stars K n
  obtain ⟨W,_,_,k⟩ := selectedV7145Stars K l
  have r := (h n p.val x p.val).mpr ((selectedV7153Interior p x).mpr a)
  have s := (k l q.val y q.val).mpr ((selectedV7153Interior q y).mpr b)
  rw [e] at r
  rw [← e] at s
  obtain ⟨f,u,_⟩ := (h l q.val y p.val).mp r
  obtain ⟨g,v,_⟩ := (k n p.val x q.val).mp s
  have fg : f ≫ g = 𝟙 _ := by
    apply selectedV7145Rigid p
    rw [op_comp,K.map_comp,comp_apply,v,u]
  have gf : g ≫ f = 𝟙 _ := by
    apply selectedV7145Rigid q
    rw [op_comp,K.map_comp,comp_apply,u,v]
  haveI : Mono f := mono_of_mono_fac fg
  haveI : Mono g := mono_of_mono_fac gf
  exact ⟨le_antisymm (SimplexCategory.len_le_of_mono f)
    (SimplexCategory.len_le_of_mono g),f,u,inferInstance⟩

def SelectedV7153Range (q : K _⦋m⦌) : Set (S₂ m) :=
  {z | ∃ (n : ℕ) (p : K.nonDegenerate n) (f : ⦋n⦌ ⟶ ⦋m⦌) (x : S₂ n),
    K.map f.op q = p.val ∧ (∀ g : ⦋n⦌ ⟶ ⦋m⦌, K.map g.op q = p.val → g = f) ∧
    SelectedV7145Seen p.val x p.val ∧ M₂ f x = z}

theorem selectedV7153Injective (q : K _⦋m⦌) :
    Set.InjOn (R₇ K q) (SelectedV7153Range (K := K) q) := by
  rintro _ ⟨n,p,f,x,a,b,c,rfl⟩ _ ⟨l,r,g,y,d,_,h,rfl⟩ e
  rw [← selectedV7143Unit K f q x,← selectedV7143Unit K g q y,a,d] at e
  have hx := (selectedV7153Interior p x).mp c
  have hy := (selectedV7153Interior r y).mp h
  obtain ⟨eq,u,v,w⟩ := selectedV7153Degree p r x y hx hy e
  subst l
  haveI : Mono u := w
  rw [SimplexCategory.eq_id_of_mono u,op_id,K.map_id] at v
  have z : r = p := Subtype.ext v
  subst r
  rw [b g d,selectedV7149Injective p hx hy e]

theorem selectedV7153Chain {Y : Type} (R : Y → Y → Prop) (i j : Y)
    (cross : ∀ P : Y → Prop, P i → ¬ P j →
      ∃ a b, P a ∧ ¬ P b ∧ (R a b ∨ R b a)) :
    Relation.EqvGen R i j := by
  by_contra h
  obtain ⟨P,a,b,c⟩ := (selectedV7152Cut R i j).mp h
  obtain ⟨x,y,u,v,w⟩ := cross P a b
  exact v (w.elim (fun e => (c x y e).mp u) (fun e => (c y x e).mpr u))

local notation "Band" => SelectedV7150Band
open scoped Classical
local notation "Tile" => (fun s : Finset I => Band s × Band s)
local notation "Tri" => (fun s : Finset I => Tile s × Bool)
local notation "A₅" => selectedV7150Map
local notation "B₅" => selectedV7150Rect


theorem selectedV7153Approx (γ : Γ₈) (l : ℕ)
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
          ∀ P : Tri s × S₂ 2 → Prop, P (i,x) → ¬ P (j,y) →
            ∃ a b, P a ∧ ¬ P b ∧ (R a b ∨ R b a)) :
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
      exact selectedV7153Chain _ _ _ (c i j x y e))
  exact ⟨s,G,fun j => (N₂).map (f j).op (q j),cov,h,g⟩


local notation "D₈" => selectedV7148Disk
local notation "P₅" => selectedV7150Product

theorem selectedV7153Collar (γ : Γ₈) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ x : T₈, (x.1.val ≤ 1/4 ∨ 3/4 ≤ x.1.val) ∨
        (x.2.val ≤ 1/4 ∨ 3/4 ≤ x.2.val) → G x = o₀ := by
  let r : C(I,I) := ⟨fun x => ⟨max 0 (min 1 (2*x.val-1/2)),
    le_max_left _ _,max_le zero_le_one (min_le_left _ _)⟩,
    Continuous.subtype_mk (by fun_prop) _⟩
  have left (x : I) (h : x.val ≤ 1/4) : r x = 0 := by
    apply Subtype.ext
    change max 0 (min 1 (2*x.val-1/2)) = 0
    exact max_eq_left (le_trans (min_le_right _ _) (by linarith))
  have right (x : I) (h : 3/4 ≤ x.val) : r x = 1 := by
    apply Subtype.ext
    change max 0 (min 1 (2*x.val-1/2)) = 1
    rw [min_eq_left (by linarith : 1 ≤ 2*x.val-1/2),max_eq_right zero_le_one]
  let h (t x : I) := selectedV7143Interval x (r x) t
  have fixed (t x : I) (e : x = 0 ∨ x = 1) : h t x = 0 ∨ h t x = 1 := by
    have k : r x = x := by
      rcases e with rfl|rfl
      · exact left 0 (by norm_num)
      exact right 1 (by norm_num)
    have a : h t x = x := by
      apply Subtype.ext
      change (1-t.val)*x.val + t.val*(r x).val = x.val
      rw [k]
      ring
    rwa [a]
  let H : C(I × T₈,T₈) := ⟨fun z => (h z.1 z.2.1,h z.1 z.2.2),by
    apply Continuous.prodMk
    · apply Continuous.subtype_mk
      change Continuous (fun z : I × T₈ => (1-z.1.val)*z.2.1.val + z.1.val*(r z.2.1).val)
      fun_prop
    apply Continuous.subtype_mk
    change Continuous (fun z : I × T₈ => (1-z.1.val)*z.2.2.val + z.1.val*(r z.2.2).val)
    fun_prop⟩
  let G : C(T₈,X₀) := (e₈ γ).comp ⟨fun x => (r x.1,r x.2),by fun_prop⟩
  refine ⟨G,⟨{ toFun := (e₈ γ).comp H
               continuous_toFun := ((e₈ γ).comp H).continuous
               map_zero_left := fun x => congrArg (e₈ γ) (Prod.ext
                 (selectedV7143Ends x.1 (r x.1)).1 (selectedV7143Ends x.2 (r x.2)).1)
               map_one_left := fun x => congrArg (e₈ γ) (Prod.ext
                 (selectedV7143Ends x.1 (r x.1)).2 (selectedV7143Ends x.2 (r x.2)).2)
               prop' := ?_ }⟩,?_⟩
  · intro t x hx
    exact (selectedV7146Rim γ (H (t,x)) (hx.imp (fixed t x.1) (fixed t x.2))).trans
      (selectedV7146Rim γ x hx).symm
  intro x hx
  exact selectedV7146Rim γ (r x.1,r x.2)
    (hx.imp (Or.imp (left x.1) (right x.1)) (Or.imp (left x.2) (right x.2)))

theorem selectedV7153Erase {J : Type} [Finite J] (a : J → C(S₂ 2,T₈))
    (cov : ∀ y, ∃ j x, a j x = y) (F : C(T₈,X₀)) (q : D₂ 3)
    (u : J → C(S₂ 2,S₂ 3)) (rep : ∀ j x, R₇ N₂ q (u j x) = F (a j x))
    (coh : ∀ i j x y, a i x = a j y → u i x = u j y)
    (rim : ∀ j x, a j x ∈ b₉ → u j x = D₈ true (a j x)) :
    F.HomotopicRel ((R₇ N₂ q).comp (D₈ true)) b₉ ∧
    F.HomotopicRel ((R₇ N₂ q).comp P₅) b₉ := by
  obtain ⟨U,e,_⟩ := selectedV7146Glue a cov u coh
  have h (x : T₈) : R₇ N₂ q (U x) = F x := by
    obtain ⟨j,y,rfl⟩ := cov x
    rw [e,rep]
  let H : C(I × T₈,S₂ 3) := ⟨fun z => L₇ (U z.2) (D₈ true z.2) z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × T₈ =>
      (1-z.1.val) • (U z.2).val + z.1.val • (D₈ true z.2).val)
    fun_prop⟩
  suffices w : F.HomotopicRel ((R₇ N₂ q).comp (D₈ true)) b₉ from
    ⟨w,w.trans (selectedV7150Smooth (K := N₂) q)⟩
  refine ⟨{ toFun := (R₇ N₂ q).comp H
            continuous_toFun := ((R₇ N₂ q).comp H).continuous
            map_zero_left := fun x => (congrArg (R₇ N₂ q) (L₇ (U x) (D₈ true x)).source).trans (h x)
            map_one_left := fun x => congrArg (R₇ N₂ q) (L₇ (U x) (D₈ true x)).target
            prop' := ?_ }⟩
  intro t x hx
  obtain ⟨j,y,rfl⟩ := cov x
  change R₇ N₂ q (L₇ (U (a j y)) (D₈ true (a j y)) t) = F (a j y)
  rw [e,← rim j y hx,selectedV7147Fixed,rep]

def SelectedV7153Fill (b : Fin 4 → Fin 4 → ℤ) (x y : ℤ × ℤ) :=
  {q : D₂ 3 // (∀ i j, i < j → q.val.1 i j = b i j) ∧
    q.val.2 0 1 2 = x ∧ q.val.2 0 2 3 = y}

theorem selectedV7153Classify (b : Fin 4 → Fin 4 → ℤ) (x y : ℤ × ℤ)
    (u : SelectedV7120Triangle (b 0 1) (b 1 2) (b 0 2) x)
    (v : SelectedV7120Triangle (b 0 2) (b 2 3) (b 0 3) y) :
    Function.Bijective (fun q : SelectedV7153Fill b x y => (q.val.val.2 1 2 3).1) ↔
      2 ∣ b 1 2 + b 2 3 - b 1 3 := by
  constructor
  · intro e
    obtain ⟨q,_⟩ := e.2 0
    exact (selectedV7151Parity b x y u v).mp ⟨q.val,q.property⟩
  intro h
  obtain ⟨Q,_,H⟩ := (selectedV7152Family b x y u v).mpr h
  constructor
  · rintro ⟨p,a,c,d⟩ ⟨q,e,f,g⟩ t
    change (p.val.2 1 2 3).1 = (q.val.2 1 2 3).1 at t
    have tri (r : D₂ 3) (k : ∀ i j, i < j → r.val.1 i j = b i j) :
        SelectedV7120Triangle (b 1 2) (b 2 3) (b 1 3) (r.val.2 1 2 3) := by
      rw [← k 1 2 (by decide),← k 2 3 (by decide),← k 1 3 (by decide)]
      exact r.property.2.2.1 1 2 3 (by decide) (by decide)
    have z : p.val.2 1 2 3 = q.val.2 1 2 3 := by
      have m := tri p a
      have n₁ := tri q e
      change b 1 2 + b 2 3 = b 1 3 + 2 * ((p.val.2 1 2 3).1 + (p.val.2 1 2 3).2) at m
      change b 1 2 + b 2 3 = b 1 3 + 2 * ((q.val.2 1 2 3).1 + (q.val.2 1 2 3).2) at n₁
      exact Prod.ext t (by omega)
    obtain ⟨w,_,uniq⟩ := selectedV7147Flip b x y (q.val.2 1 2 3) u v (tri q e)
    have r := uniq _ ⟨p,a,c,d,z,rfl⟩
    have s := uniq _ ⟨q,e,f,g,rfl,rfl⟩
    apply Subtype.ext
    change p = q
    apply Subtype.ext
    apply Prod.ext
    · funext i j
      rcases lt_or_ge i j with l|l
      · exact (a i j l).trans (e i j l).symm
      exact (p.property.1 i j l).trans (q.property.1 i j l).symm
    funext i j k
    by_cases l : j ≤ i ∨ k ≤ j
    · exact (p.property.2.1 i j k l).trans (q.property.2.1 i j k l).symm
    have cases₄ := (show ∀ i j k : Fin 4, i < j → j < k →
      (i = 0 ∧ j = 1 ∧ k = 2) ∨ (i = 0 ∧ j = 1 ∧ k = 3) ∨
      (i = 0 ∧ j = 2 ∧ k = 3) ∨ (i = 1 ∧ j = 2 ∧ k = 3) by decide)
      i j k (by omega) (by omega)
    rcases cases₄ with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩
    · exact c.trans f.symm
    · exact r.trans s.symm
    · exact d.trans g.symm
    exact z
  intro t
  obtain ⟨a,c,d,k,_⟩ := H t
  exact ⟨⟨Q t,a,c,d⟩,k⟩


theorem selectedV7153Disk {b : Fin 4 → Fin 4 → ℤ} {x y : ℤ × ℤ}
    (p q : SelectedV7153Fill b x y) :
    (R₇ N₂ p.val).comp (D₈ true) = (R₇ N₂ q.val).comp (D₈ true) := by
  apply ContinuousMap.ext
  intro t
  let z := D₈ true t
  have miss : ∃ i : Fin 4, (i = 1 ∨ i = 3) ∧ z.val i = 0 := by
    rcases (selectedV7148Faces t).1 with a|a
    · exact ⟨1,.inl rfl,a⟩
    exact ⟨3,.inr rfl,a⟩
  obtain ⟨i,hi,hz⟩ := miss
  obtain ⟨r,a,c⟩ := selectedV7134Omit i z hz
  have fix : M₂ r z = z := selectedV7134Fix r z (fun j h => c j (fun e => h (e.symm ▸ hz)))
  have e : (N₂).map r.op p.val = (N₂).map r.op q.val := by
    change selectedV7120Pull r.toOrderHom p.val = selectedV7120Pull r.toOrderHom q.val
    apply Subtype.ext
    apply Prod.ext
    · funext j k
      change p.val.val.1 (r j) (r k) = q.val.val.1 (r j) (r k)
      rcases lt_or_ge (r j) (r k) with h|h
      · exact (p.property.1 _ _ h).trans (q.property.1 _ _ h).symm
      exact (p.val.property.1 _ _ h).trans (q.val.property.1 _ _ h).symm
    funext j k l
    change p.val.val.2 (r j) (r k) (r l) = q.val.val.2 (r j) (r k) (r l)
    by_cases h : r k ≤ r j ∨ r l ≤ r k
    · exact (p.val.property.2.1 _ _ _ h).trans (q.val.property.2.1 _ _ _ h).symm
    have v := (show ∀ i j k l : Fin 4, (i = 1 ∨ i = 3) → j ≠ i → k ≠ i → l ≠ i →
        ¬ (k ≤ j ∨ l ≤ k) → (j = 0 ∧ k = 1 ∧ l = 2) ∨ (j = 0 ∧ k = 2 ∧ l = 3)
        by decide) i (r j) (r k) (r l) hi (a j) (a k) (a l) h
    rcases v with ⟨u,v,w⟩|⟨u,v,w⟩
    · rw [u,v,w,p.property.2.1,q.property.2.1]
    rw [u,v,w,p.property.2.2,q.property.2.2]
  have h := congrArg (fun w => R₇ N₂ w z) e
  change R₇ N₂ ((N₂).map r.op p.val) z = R₇ N₂ ((N₂).map r.op q.val) z at h
  rw [selectedV7143Unit,selectedV7143Unit,fix] at h
  exact h

theorem selectedV7153Product {b : Fin 4 → Fin 4 → ℤ} {x y : ℤ × ℤ}
    (p q : SelectedV7153Fill b x y) :
    ((R₇ N₂ p.val).comp P₅).HomotopicRel ((R₇ N₂ q.val).comp P₅) b₉ := by
  have h := selectedV7150Smooth (K := N₂) p.val
  rw [selectedV7153Disk p q] at h
  exact h.symm.trans (selectedV7150Smooth (K := N₂) q.val)

theorem selectedV7153Kernel
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (s : Finset I) (_ : (0 : I) ∈ s) (_ : (1 : I) ∈ s)
        (F : C(T₈,X₀)) (l : List ℤ),
        (e₈ γ).HomotopicRel F b₉ ∧
        ∀ j : Tile s, ∃ (q : D₂ 3) (u : Bool → C(S₂ 2,S₂ 3)),
          (∀ side x, F (A₅ s (j,side) x) = R₇ N₂ q (D₈ true (selectedV7152Half side x))) ∧
          (∀ side x, R₇ N₂ q (u side x) =
            e₈ (selectedV7146Word l) (B₅ s j (selectedV7152Half side x))) ∧
          (∀ i k x y, selectedV7152Half i x = selectedV7152Half k y → u i x = u k y) ∧
          ∀ side x, selectedV7152Half side x ∈ b₉ → u side x = D₈ true (selectedV7152Half side x)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  let a : Bool → C(S₂ 2,T₈) := fun i => ⟨selectedV7152Half i,by
    cases i
    · exact selectedV7143Half.continuous
    exact continuous_swap.comp selectedV7143Half.continuous⟩
  have cov : ∀ y, ∃ i x, a i x = y := by
    rintro ⟨x,y⟩
    rcases le_total x y with h|h
    · obtain ⟨u,b⟩ := selectedV7143Bary y x h
      exact ⟨true,u,congrArg Prod.swap b⟩
    obtain ⟨u,b⟩ := selectedV7143Bary x y h
    exact ⟨false,u,b⟩
  apply selectedV7152Kernel
  intro γ c
  obtain ⟨s,z,o,F,l,h,k⟩ := data γ c
  refine ⟨s,z,o,F,l,h,?_⟩
  intro j
  obtain ⟨q,u,b,r,t,w⟩ := k j
  exact ⟨q,b,(selectedV7153Erase a cov ((e₈ (selectedV7146Word l)).comp (B₅ s j))
    q u r t w).2.symm⟩

section Comparison
variable {A B X Y : SSet.{0}}
local notation "U₆" => sSetTopAdj.unit.app
local notation "S₆" => (fun K : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj K))

variable {x : K _⦋0⦌}



theorem selectedV7153Reflect {i : Fin (n+1)} {f g : SSet.PtSimplex K n x}
    (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) i)
    (F : Δ[n+1] ⟶ S₆ K)
    (fixed : ∀ j : Fin (n+2), SSet.stdSimplex.δ j ≫ F = SSet.stdSimplex.δ j ≫ r.map)
    (hit : ∃ q : K _⦋n+1⦌, (U₆ K).app (op ⦋n+1⦌) q = SSet.yonedaEquiv F) :
    Nonempty (SSet.PtSimplex.RelStruct f g i) := by
  let r' : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) i :=
    ⟨F,(fixed _).trans r.δ_castSucc_map,(fixed _).trans r.δ_succ_map,
      fun j a => (fixed _).trans (r.δ_map_of_lt j a),
      fun j a => (fixed _).trans (r.δ_map_of_gt j a)⟩
  exact selectedV7151Reflect r' ((selectedV7149Top K F).mpr hit)


theorem selectedV7153Surject {C D : Type} (cl : SSet.PtSimplex K n x → C)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D) (cmp : C → D)
    (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (onto : Function.Surjective val)
    (R : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → Prop) (stable : ∀ f g, R f g → val f = val g)
    (meet : ∀ P : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → Prop, (∃ f, P f) → (∀ f g, R f g → (P f ↔ P g)) →
      ∃ g, P g ∧ ∃ q : K _⦋n⦌, (U₆ K).app (op ⦋n⦌) q = SSet.yonedaEquiv g.map) :
    Function.Surjective cmp := by
  apply selectedV7151Surject cl val cmp nat
  intro y
  exact meet (fun f => val f = y) (onto y) (fun f g h =>
    ⟨fun a => (stable f g h).symm.trans a,fun a => (stable f g h).trans a⟩)

local notation "Row₉" => selectedV7125Row
local notation "res₉" => selectedV7125Restrict
open scoped SSet.modelCategoryQuillen

theorem selectedV7153Horn (p : A ⟶ B) (n : ℕ) (k : Fin (n+2))
    (f : (Λ[n+1,k] : SSet.{0}) ⟶ A) (g : Δ[n+1] ⟶ B)
    (sq : CommSq f Λ[n+1,k].ι p g)
    (d : (Λ[n+1,k] : SSet.{0}) ⟶ N₂)
    (s : B ⨯ N₂ ⟶ A) (a : s ≫ p = prod.fst)
    (b : prod.lift (f ≫ p) d ≫ s = f) : sq.HasLift := by
  obtain ⟨w,e⟩ := selectedV7123Fill d
  refine CommSq.HasLift.mk' { l := prod.lift g w ≫ s, fac_left := ?_, fac_right := ?_ }
  · rw [← Category.assoc,prod.comp_lift,← sq.w,e,b]
  rw [Category.assoc,a,prod.lift_fst]

theorem selectedV7153Frame (i : A ⟶ B) (v : A _⦋0⦌)
    (d : Row₉ B ⟶ N₂) (s : Row₉ A ⨯ N₂ ⟶ Row₉ B)
    (a : s ≫ res₉ i = prod.fst) (b : prod.lift (res₉ i) d ≫ s = 𝟙 _) :
    HomotopicalAlgebra.Fibration (res₉ i) := by
  apply selectedV7142Fibration i v
  intro n k f g sq _
  apply selectedV7153Horn _ n k f g sq (f ≫ d) s a
  rw [← prod.comp_lift,Category.assoc,b,Category.comp_id]

end Comparison

#print axioms selectedV7153Interior
#print axioms selectedV7153Degree
#print axioms SelectedV7153Range
#print axioms selectedV7153Injective
#print axioms selectedV7153Chain
#print axioms selectedV7153Approx
#print axioms selectedV7153Collar
#print axioms selectedV7153Erase
#print axioms SelectedV7153Fill
#print axioms selectedV7153Classify
#print axioms selectedV7153Disk
#print axioms selectedV7153Product
#print axioms selectedV7153Kernel
#print axioms selectedV7153Reflect
#print axioms selectedV7153Surject
#print axioms selectedV7153Horn
#print axioms selectedV7153Frame
end
end KUOS.Architecture.QiC60KanV7153
