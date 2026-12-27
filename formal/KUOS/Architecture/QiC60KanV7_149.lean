import KUOS.Architecture.QiC60KanV7_148

/-! Interior coordinates, global relative moves and terminating reductions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7149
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


def SelectedV7149Good (u : K.nonDegenerate m) (i : ℕ) (q : K _⦋i⦌)
    (v : S₂ i → Option (S₂ m)) : Prop :=
  (∀ f : ⦋m⦌ ⟶ ⦋i⦌, K.map f.op q = u.val → ∀ x : S₂ m, x ∉ R₂ m →
    v (M₂ f x) = some x) ∧
  ∀ T : Set (S₂ m), IsClosed T → (∀ x ∈ T, x ∉ R₂ m) → IsClosed (v ⁻¹' (some '' T))

theorem selectedV7149Raw (u : K.nonDegenerate m) (p : K.nonDegenerate n) :
    ∃ r : S₂ n → Option (S₂ m),
      (∀ f : ⦋m⦌ ⟶ ⦋n⦌, Epi f → K.map f.op p.val = u.val →
        ∀ x : S₂ m, x ∉ R₂ m → M₂ f x ∉ R₂ n ∧ r (M₂ f x) = some x) ∧
      ∀ T : Set (S₂ m), IsClosed T → (∀ x ∈ T, x ∉ R₂ m) →
        IsClosed (r ⁻¹' (some '' T)) ∧ ∀ x ∈ r ⁻¹' (some '' T), x ∉ R₂ n := by
  by_cases e : m = n
  · subst n
    refine ⟨some,?_,?_⟩
    · intro f hf _ x hx
      have hi : Function.Injective (fun i => f i) := Finite.injective_iff_surjective.mpr
        (SimplexCategory.epi_iff_surjective.mp hf)
      haveI : Mono f := SimplexCategory.mono_iff_injective.mpr hi
      have d : M₂ f x = x := selectedV7134Fix f x (by
        intro i _
        rw [SimplexCategory.eq_id_of_mono f]
        rfl)
      rw [d]
      exact ⟨hx,rfl⟩
    intro T ht h
    have z : (some : S₂ m → Option (S₂ m)) ⁻¹' (some '' T) = T := by ext; simp
    rw [z]
    exact ⟨ht,h⟩
  refine ⟨fun _ => none,?_,?_⟩
  · intro f hf h
    have a : K.map (𝟙 ⦋m⦌).op u.val = K.map f.op p.val := by
      rw [h,op_id,K.map_id]
      rfl
    exact (e (selectedV7145Degree u p (𝟙 _) f (congrArg ((sSetTopAdj.unit.app K).app _) a))).elim
  intro T _ _
  have z : (fun _ : S₂ n => (none : Option (S₂ m))) ⁻¹' (some '' T) = ∅ := by ext; simp
  rw [z]
  exact ⟨isClosed_empty,fun _ h => h.elim⟩

theorem selectedV7149Attach (u : K.nonDegenerate m) (n : ℕ)
    (d : SelectedV7134Data K (Option (S₂ m))) (h : SelectedV7134Coherent n d)
    (hd : ∀ i q, SelectedV7134Old K n q → SelectedV7149Good u i q (d i q))
    (p : K.nonDegenerate n) :
    ∃ v, SelectedV7149Good u n p.val v ∧ SelectedV7134Matches n d p v := by
  classical
  obtain ⟨b,hb⟩ := selectedV7134RimValue d h p.val
  obtain ⟨raw,read,closedRaw⟩ := selectedV7149Raw u p
  let v : S₂ n → Option (S₂ m) := fun x => if hx : x ∈ R₂ n then b ⟨x,hx⟩ else raw x
  have rim (x : S₂ n) (hx : x ∈ R₂ n) : v x = b ⟨x,hx⟩ := dif_pos hx
  have mat : SelectedV7134Matches n d p v := by
    intro i f hf x
    exact (selectedV7134RimMap d h p.val b hb f hf x).trans
      (rim _ (selectedV7134Miss f hf x)).symm
  have face (i : Fin (n+1)) (x : S₂ n) (hi : x.val i = 0) :
      ∃ r : ⦋n⦌ ⟶ ⦋n⦌, ¬ Epi r ∧ ∀ y : S₂ n, y.val i = 0 →
        v y = d n ((K).map r.op p.val) y ∧ M₂ r y = y := by
    obtain ⟨r,a,c⟩ := selectedV7134Omit i x hi
    have hr : ¬ Epi r := fun e => by
      obtain ⟨k,hk⟩ := SimplexCategory.epi_iff_surjective.mp e i
      exact a k hk
    refine ⟨r,hr,?_⟩
    intro y hy
    have fix : ∀ k, y.val k ≠ 0 → r k = k :=
      fun k hk => c k (fun e => hk (e.symm ▸ hy))
    exact ⟨(rim y ⟨i,hy⟩).trans (hb ⟨y,⟨i,hy⟩⟩ r hr fix),selectedV7134Fix r _ fix⟩
  refine ⟨v,⟨?_,?_⟩,mat⟩
  · intro f e x hx
    by_cases ep : Epi f
    · obtain ⟨a,c⟩ := read f ep e x hx
      exact (show v (M₂ f x) = raw (M₂ f x) from dif_neg a).trans c
    have t := (hd m _ (selectedV7134Boundary f ep p.val)).1 (𝟙 _) (by
      rw [op_id,K.map_id]
      exact e) x hx
    rw [selectedV7134Fix (𝟙 _) x (fun _ _ => rfl)] at t
    exact (mat f ep x).symm.trans t
  · intro T ht hiT
    let B := fun i : Fin (n+1) => setOf (fun x : S₂ n => x.val i = 0) ∩ (v ⁻¹' (some '' T))
    have closed (i : Fin (n+1)) : IsClosed (B i) := by
      by_cases u : ∃ x : S₂ n, x.val i = 0
      · obtain ⟨x,hx⟩ := u
        obtain ⟨r,hr,f⟩ := face i x hx
        have eq : B i = setOf (fun y : S₂ n => y.val i = 0) ∩ (d n ((K).map r.op p.val) ⁻¹' (some '' T)) := by
          ext y
          exact and_congr_right fun hy => by
            simp only [Set.mem_preimage,(f y hy).1]
        rw [eq]
        exact (isClosed_eq ((continuous_apply i).comp continuous_subtype_val) continuous_const).inter
          ((hd n _ (selectedV7134Boundary r hr p.val)).2 T ht hiT)
      · have e : B i = ∅ := Set.eq_empty_iff_forall_notMem.mpr fun x hx => u ⟨x,hx.1⟩
        rw [e]
        exact isClosed_empty
    obtain ⟨z,k⟩ := closedRaw T ht hiT
    have decomp : v ⁻¹' (some '' T) = raw ⁻¹' (some '' T) ∪ ⋃ i, B i := by
      ext x
      constructor
      · intro hx
        by_cases e : x ∈ R₂ n
        · obtain ⟨i,hi⟩ := e
          exact .inr (Set.mem_iUnion.mpr ⟨i,hi,hx⟩)
        left
        change v x ∈ some '' T at hx
        rw [show v x = raw x from dif_neg e] at hx
        exact hx
      rintro (hx|hx)
      · change v x ∈ some '' T
        rw [show v x = raw x from dif_neg (k x hx)]
        exact hx
      obtain ⟨i,hi⟩ := Set.mem_iUnion.mp hx
      exact hi.2
    rw [decomp]
    exact z.union (isClosed_iUnion_of_finite closed)

theorem selectedV7149Read (u : K.nonDegenerate m) :
    ∃ c : SSet.toTop.obj K → Option (S₂ m),
      (∀ x : S₂ m, x ∉ R₂ m → c (R₇ K u.val x) = some x) ∧
      ∀ T : Set (S₂ m), IsClosed T → (∀ x ∈ T, x ∉ R₂ m) →
        IsClosed (c ⁻¹' (some '' T)) := by
  let G := fun (_ : ℕ) => SelectedV7149Good u
  let z : SelectedV7134Data K (Option (S₂ m)) := fun _ _ _ => none
  have pull : ∀ l {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : K _⦋j⦌) v,
      G l j q v → G l i (K.map f.op q) (fun x => v (M₂ f x)) := by
    intro l i j f q v h
    refine ⟨?_,fun T ht a => (h.2 T ht a).preimage (_root_.stdSimplex.continuous_map f)⟩
    intro g e x hx
    rw [← comp_apply,← Functor.map_comp,← op_comp] at e
    have d : M₂ f (M₂ g x) = M₂ (g ≫ f) x := by
      rw [_root_.stdSimplex.map_comp_apply]
      rfl
    exact (congrArg v d).trans (h.1 _ e x hx)
  obtain ⟨a,h,g⟩ := selectedV7134Tower G z (fun _ _ _ _ t => t) pull (selectedV7149Attach u)
  have nat : ∀ {i j : ℕ} (f : ⦋i⦌ ⟶ ⦋j⦌) (q : K _⦋j⦌) (x : S₂ i),
      a i (K.map f.op q) x = a j q (M₂ f x) := by
    intro i j f q x
    exact h (j+1) f q (K.mem_skeleton q (by omega)) x
  obtain ⟨c,eq⟩ := selectedV7143Descend (K := K) a nat
  refine ⟨c,?_,?_⟩
  · intro x hx
    rw [eq]
    have t := (g m u.val).1 (𝟙 _) (by rw [op_id,K.map_id]; rfl) x hx
    rwa [selectedV7134Fix (𝟙 _) x (fun _ _ => rfl)] at t
  intro T ht hT
  apply isOpen_compl_iff.mp
  apply selectedV7143Open
  intro k q
  have e : (R₇ K q) ⁻¹' (c ⁻¹' (some '' T))ᶜ = (a k q ⁻¹' (some '' T))ᶜ := by
    ext x
    simp only [Set.mem_preimage,Set.mem_compl_iff,eq]
  rw [e]
  exact ((g k q).2 T ht hT).isOpen_compl


theorem selectedV7149Injective (p : K.nonDegenerate m) :
    Set.InjOn (R₇ K p.val) (R₂ m)ᶜ := by
  obtain ⟨c,h,_⟩ := selectedV7149Read p
  intro x hx y hy e
  exact Option.some.inj ((h x hx).symm.trans ((congrArg c e).trans (h y hy)))

theorem selectedV7149Box (x : S₂ m) (hx : x ∉ R₂ m) :
    ∃ T : Set (S₂ m), IsCompact T ∧ T ∈ 𝓝 x ∧ ∀ y ∈ T, y ∉ R₂ m := by
  have o := selectedV7134Interior m
  obtain ⟨s,h,a,c⟩ := local_compact_nhds (o.mem_nhds (show x ∈ (R₂ m)ᶜ from hx))
  exact ⟨s,c,h,fun _ h => a h⟩

theorem selectedV7149Lift (p : K.nonDegenerate m) (T : Set (S₂ m))
    (ht : IsClosed T) (hi : ∀ x ∈ T, x ∉ R₂ m)
    {Y : Type} [TopologicalSpace Y] (F : C(Y,SSet.toTop.obj K))
    (h : ∀ y, F y ∈ (R₇ K p.val) '' T) :
    ∃! u : C(Y,S₂ m), ∀ y, u y ∈ T ∧ R₇ K p.val (u y) = F y := by
  obtain ⟨c,e,closed⟩ := selectedV7149Read p
  have a (y : Y) : ∃ x ∈ T, R₇ K p.val x = F y := h y
  choose f hf b using a
  have cf : Continuous f := by
    rw [continuous_iff_isClosed]
    intro S hs
    have eq : f ⁻¹' S = F ⁻¹' (c ⁻¹' (some '' (T ∩ S))) := by
      ext y
      change f y ∈ S ↔ c (F y) ∈ some '' (T ∩ S)
      rw [← b y,e _ (hi _ (hf y))]
      simp [hf y]
    rw [eq]
    exact (closed _ (ht.inter hs) (fun x h => hi x h.1)).preimage F.continuous
  refine ⟨⟨f,cf⟩,fun y => ⟨hf y,b y⟩,?_⟩
  intro u hu
  exact ContinuousMap.ext fun y => selectedV7149Injective p (hi _ (hu y).1) (hi _ (hf y))
    ((hu y).2.trans (b y).symm)

theorem selectedV7149Interior (p : K.nonDegenerate m) (T : Set (S₂ m))
    (ht : IsClosed T) (hi : ∀ x ∈ T, x ∉ R₂ m)
    {Y : Type} [TopologicalSpace Y] (F G : C(Y,SSet.toTop.obj K)) (B : Set Y)
    (a : ∀ y, F y ∈ (R₇ K p.val) '' T) (b : ∀ y, G y ∈ (R₇ K p.val) '' T)
    (eq : ∀ y ∈ B, F y = G y) : F.HomotopicRel G B := by
  obtain ⟨u,h,_⟩ := selectedV7149Lift p T ht hi F a
  obtain ⟨v,k,_⟩ := selectedV7149Lift p T ht hi G b
  let H : C(I × Y,S₂ m) := ⟨fun z => L₇ (u z.2) (v z.2) z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × Y => (1-z.1.val) • (u z.2).val + z.1.val • (v z.2).val)
    fun_prop⟩
  refine ⟨{ toFun := (R₇ K p.val).comp H
            continuous_toFun := ((R₇ K p.val).comp H).continuous
            map_zero_left := fun y => (congrArg (R₇ K p.val) (L₇ (u y) (v y)).source).trans (h y).2
            map_one_left := fun y => (congrArg (R₇ K p.val) (L₇ (u y) (v y)).target).trans (k y).2
            prop' := ?_ }⟩
  intro t y hy
  have d : u y = v y := selectedV7149Injective p (hi _ (h y).1) (hi _ (k y).1)
    ((h y).2.trans ((eq y hy).trans (k y).2.symm))
  change R₇ K p.val (L₇ (u y) (v y) t) = F y
  rw [← d,selectedV7147Fixed]
  exact (h y).2

theorem selectedV7149Overlap (p : K.nonDegenerate m)
    (x y a b : S₂ m) (hx : x ∉ R₂ m) (hy : y ∉ R₂ m) (ha : a ∉ R₂ m) (hb : b ∉ R₂ m)
    (u : R₇ K p.val x = R₇ K p.val a) (v : R₇ K p.val y = R₇ K p.val b) (t : I) :
    R₇ K p.val (L₇ x y t) = R₇ K p.val (L₇ a b t) := by
  rw [selectedV7149Injective p hx ha u,selectedV7149Injective p hy hb v]

local notation "D₈" => selectedV7148Disk

theorem selectedV7149Global {J : Type} [Finite J] (a : J → C(T₈,T₈))
    (cov : ∀ y, ∃ j x, a j x = y)
    (meet : ∀ i j x y, a i x = a j y → (i = j ∧ x = y) ∨ (x ∈ b₉ ∧ y ∈ b₉))
    (rim : ∀ j x, a j x ∈ b₉ → x ∈ b₉)
    (F G : C(T₈,X₀))
    (localH : ∀ j, (F.comp (a j)).HomotopicRel (G.comp (a j)) b₉) :
    F.HomotopicRel G b₉ := by
  let H := fun j => Classical.choice (localH j)
  apply selectedV7146Relative a cov F G b₉ (fun j => ⟨H j,(H j).continuous⟩)
  · exact fun j x => (H j).apply_zero x
  · exact fun j x => (H j).apply_one x
  · exact fun j t x hx => (H j).eq_fst t (rim j x hx)
  intro i j t x y e
  rcases meet i j x y e with ⟨rfl,rfl⟩|⟨u,v⟩
  · rfl
  exact ((H i).eq_fst t u).trans ((congrArg F e).trans ((H j).eq_fst t v).symm)

theorem selectedV7149Flip {J : Type} [Finite J] (a : J → C(T₈,T₈))
    (cov : ∀ y, ∃ j x, a j x = y)
    (meet : ∀ i j x y, a i x = a j y → (i = j ∧ x = y) ∨ (x ∈ b₉ ∧ y ∈ b₉))
    (rim : ∀ j x, a j x ∈ b₉ → x ∈ b₉)
    (F G : C(T₈,X₀))
    (tiles : ∀ j, F.comp (a j) = G.comp (a j) ∨
      ∃ q : D₂ 3, F.comp (a j) = (R₇ N₂ q).comp (D₈ true) ∧
        G.comp (a j) = (R₇ N₂ q).comp (D₈ false)) :
    F.HomotopicRel G b₉ := by
  apply selectedV7149Global a cov meet rim F G
  intro j
  rcases tiles j with h|⟨q,u,v⟩
  · rw [h]
    exact ContinuousMap.HomotopicRel.refl _
  rw [u,v]
  exact selectedV7148Flip (K := N₂) q


theorem selectedV7149Approx {J : Type} [Finite J] (γ : Γ₈)
    (a : J → C(S₂ 2,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (q : J → (N₂) _⦋m⦌) (u : J → C(S₂ 2,S₂ m)) (f : J → (⦋2⦌ ⟶ ⦋m⦌))
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (a j x))
    (rim : ∀ j x, a j x ∈ b₉ → u j x = M₂ (f j) x)
    (seam : ∀ i j x y, a i x = a j y →
      (u i x = M₂ (f i) x ∧ u j y = M₂ (f j) y) ∨
      ∃ (k : ℕ) (p : (N₂) _⦋k⦌) (g h : ⦋m⦌ ⟶ ⦋k⦌),
        (N₂).map g.op p = q i ∧ (N₂).map h.op p = q j ∧
        M₂ g (u i x) = M₂ h (u j y) ∧ M₂ g (M₂ (f i) x) = M₂ h (M₂ (f j) y)) :
    ∃ G : C(T₈,X₀), (e₈ γ).HomotopicRel G b₉ ∧
      ∀ j x, G (a j x) = R₇ N₂ ((N₂).map (f j).op (q j)) x := by
  let H (j : J) : C(I × S₂ 2,S₂ m) :=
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
  have coh (i j : J) (t : I) (x y : S₂ 2) (e : a i x = a j y) : P i (t,x) = P j (t,y) := by
    rcases seam i j x y e with ⟨b,d⟩|⟨k,p,g,h,b,d,l,r⟩
    · exact (fixed i t x b).trans ((congrArg (e₈ γ) e).trans (fixed j t y d).symm)
    change R₇ N₂ (q i) (L₇ (u i x) (M₂ (f i) x) t) =
      R₇ N₂ (q j) (L₇ (u j y) (M₂ (f j) y) t)
    rw [← b,← d]
    exact selectedV7148Coface (K := N₂) p g h _ _ _ _ l r t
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

theorem selectedV7149Erase {E J : Type} [DecidableEq E] [Fintype J]
    (inc : J → E → ℤ) (w : E → ℤ) (s : Finset E) (e : E) (he : e ∈ s)
    (cancel : ∑ j, inc j e = 0) :
    (s.erase e).card + 1 = s.card ∧
      (∑ i ∈ s.erase e, (∑ j, inc j i) * w i) = ∑ i ∈ s, (∑ j, inc j i) * w i := by
  have a : (∑ i ∈ s.erase e, (∑ j, inc j i) * w i) + (∑ j, inc j e) * w e =
      ∑ i ∈ s, (∑ j, inc j i) * w i := Finset.sum_erase_add (s := s) (fun i => (∑ j, inc j i) * w i) he
  rw [cancel,zero_mul,add_zero] at a
  exact ⟨Finset.card_erase_add_one he,a⟩

theorem selectedV7149Stop {E S : Type} [DecidableEq E]
    (edges : S → Finset E) (D : S → C(T₈,X₀)) (step : S → S → Prop)
    (legal : ∀ s t, step s t → ∃ e ∈ edges s, edges t = (edges s).erase e)
    (sound : ∀ s t, step s t → (D s).HomotopicRel (D t) b₉) (s : S) :
    ∃ t, Relation.ReflTransGen step s t ∧ (∀ u, ¬ step t u) ∧
      (D s).HomotopicRel (D t) b₉ := by
  classical
  suffices ∀ n : ℕ, ∀ v, (edges v).card = n →
      ∃ t, Relation.ReflTransGen step v t ∧ (∀ u, ¬ step t u) ∧
        (D v).HomotopicRel (D t) b₉ from this _ s rfl
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro v hv
    by_cases a : ∃ w, step v w
    · obtain ⟨w,k⟩ := a
      obtain ⟨e,he,d⟩ := legal v w k
      have lt : (edges w).card < n := by
        rw [d,← hv]
        exact Finset.card_erase_lt_of_mem he
      obtain ⟨t,r,p,f⟩ := ih _ lt w rfl
      exact ⟨t,Relation.ReflTransGen.head k r,p,(sound v w k).trans f⟩
    exact ⟨v,.refl,fun w h => a ⟨w,h⟩,ContinuousMap.HomotopicRel.refl _⟩

theorem selectedV7149NoInfinite {E S : Type} [DecidableEq E]
    (edges : S → Finset E) (u : ℕ → S)
    (h : ∀ n, ∃ e ∈ edges (u n), edges (u (n+1)) = (edges (u n)).erase e) : False := by
  have a (n : ℕ) : (edges (u n)).card + n = (edges (u 0)).card := by
    induction n with
    | zero => rfl
    | succ n ih =>
      obtain ⟨e,he,d⟩ := h n
      have k := Finset.card_erase_add_one he
      rw [d]
      omega
  have t := a ((edges (u 0)).card+1)
  omega

theorem selectedV7149Kernel {E S : Type} [DecidableEq E]
    (edges : S → Finset E) (D : S → C(T₈,X₀)) (step : S → S → Prop)
    (legal : ∀ s t, step s t → ∃ e ∈ edges s, edges t = (edges s).erase e)
    (sound : ∀ s t, step s t → (D s).HomotopicRel (D t) b₉)
    (start : ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ s, (e₈ γ).HomotopicRel (D s) b₉) :
    (∀ y, d₈ y = 0 → y = 0) ↔
      ∀ (γ : Γ₈) (s : S), SelectedV7139Closed γ → (e₈ γ).HomotopicRel (D s) b₉ →
        (∀ t, ¬ step s t) → ∃ l : List ℤ, (D s).HomotopicRel (e₈ (selectedV7146Word l)) b₉ := by
  constructor
  · intro h γ s _ a _
    obtain ⟨l,b⟩ := selectedV7144Approx.mpr h γ
    exact ⟨l,a.symm.trans ((selectedV7146Square γ (selectedV7146Word l)).mp b)⟩
  intro h
  apply selectedV7138Complete.mp
  apply selectedV7139Projection.mpr
  intro γ c
  obtain ⟨s,k⟩ := start γ c
  obtain ⟨t,_,u,v⟩ := selectedV7149Stop edges D step legal sound s
  obtain ⟨l,b⟩ := h γ t c (k.trans v) u
  exact selectedV7143Zero γ c (l.map Sph₃)
    ((selectedV7146Square γ (selectedV7146Word l)).mpr ((k.trans v).trans b))

theorem selectedV7149Terminal {E S : Type} [DecidableEq E]
    (edges : S → Finset E) (D : S → C(T₈,X₀)) (step : S → S → Prop)
    (legal : ∀ s t, step s t → ∃ e ∈ edges s, edges t = (edges s).erase e)
    (sound : ∀ s t, step s t → (D s).HomotopicRel (D t) b₉)
    (start : ∀ γ : Γ₈, SelectedV7139Closed γ → ∃ s, (e₈ γ).HomotopicRel (D s) b₉)
    (progress : ∀ s, (edges s).Nonempty → ∃ t, step s t)
    (finish : ∀ s, edges s = ∅ → ∃ l : List ℤ, (D s).HomotopicRel (e₈ (selectedV7146Word l)) b₉) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  have k : ∀ y, d₈ y = 0 → y = 0 := by
    apply (selectedV7149Kernel edges D step legal sound start).mpr
    intro γ s _ _ stop
    apply finish
    by_contra h
    obtain ⟨t,b⟩ := progress s (Finset.nonempty_iff_ne_empty.mpr h)
    exact stop t b
  exact ⟨k,⟨selectedV7145Equiv (selectedV7145Finite.mpr (selectedV7138Complete.mpr k))⟩⟩

section Comparison
variable {A B X Y : SSet.{0}}

theorem selectedV7149Top (K : SSet.{0}) (F : Δ[n] ⟶ TopCat.toSSet.obj (SSet.toTop.obj K)) :
    SelectedV7146Image K F ↔
      ∃ q : K _⦋n⦌, (sSetTopAdj.unit.app K).app (op ⦋n⦌) q = SSet.yonedaEquiv F := by
  constructor
  · intro h
    obtain ⟨f,e,_⟩ := (selectedV7146Descent K F).mpr h
    subst F
    exact ⟨SSet.yonedaEquiv f,rfl⟩
  rintro ⟨q,e⟩
  let f := (SSet.yonedaEquiv (X := K) (n := ⦋n⦌)).symm q
  have h : f ≫ sSetTopAdj.unit.app K = F := by
    apply (SSet.yonedaEquiv (X := TopCat.toSSet.obj (SSet.toTop.obj K)) (n := ⦋n⦌)).injective
    have d : SSet.yonedaEquiv f = q :=
      (SSet.yonedaEquiv (X := K) (n := ⦋n⦌)).apply_symm_apply q
    exact (congrArg ((sSetTopAdj.unit.app K).app (op ⦋n⦌)) d).trans e
  exact (selectedV7146Descent K F).mp ⟨f,h,fun y b => selectedV7145Faithful K y f (Eq.trans b h.symm)⟩

theorem selectedV7149Compare (i j : A ⟶ Δ[n]) (f g : A ⟶ K) :
    (∃ H : Δ[n] ⟶ K, i ≫ H = f ∧ j ≫ H = g) ↔
      ∃ F : Δ[n] ⟶ TopCat.toSSet.obj (SSet.toTop.obj K),
        i ≫ F = f ≫ sSetTopAdj.unit.app K ∧ j ≫ F = g ≫ sSetTopAdj.unit.app K ∧
        ∃ q : K _⦋n⦌, (sSetTopAdj.unit.app K).app (op ⦋n⦌) q = SSet.yonedaEquiv F := by
  constructor
  · rintro ⟨H,rfl,rfl⟩
    exact ⟨H ≫ sSetTopAdj.unit.app K,(Category.assoc _ _ _).symm,(Category.assoc _ _ _).symm,
      SSet.yonedaEquiv H,rfl⟩
  rintro ⟨F,a,b,h⟩
  apply (selectedV7148Cylinder i j f g).mpr
  refine ⟨F,a,b,?_⟩
  intro k x _ _
  exact (selectedV7149Top K F).mpr h k x

local notation "Row₉" => selectedV7125Row
local notation "res₉" => selectedV7125Restrict

theorem selectedV7149Frame (i : A ⟶ B) (j : X ⟶ Δ[n]) (f : X ⟶ Row₉ B) (g : Δ[n] ⟶ Row₉ A)
    (sq : CommSq f j (res₉ i) g) :
    sq.HasLift ↔ ∃ F : Δ[n] ⟶ TopCat.toSSet.obj (SSet.toTop.obj (Row₉ B)),
      j ≫ F = f ≫ sSetTopAdj.unit.app (Row₉ B) ∧
      F ≫ TopCat.toSSet.map (SSet.toTop.map (res₉ i)) = g ≫ sSetTopAdj.unit.app (Row₉ A) ∧
      ∃ q : (Row₉ B) _⦋n⦌, (sSetTopAdj.unit.app (Row₉ B)).app (op ⦋n⦌) q = SSet.yonedaEquiv F := by
  rw [selectedV7147Square j (res₉ i) f g sq]
  exact exists_congr fun F => and_congr_right fun _ =>
    and_congr_right fun _ => selectedV7149Top _ F

end Comparison

#print axioms SelectedV7149Good
#print axioms selectedV7149Raw
#print axioms selectedV7149Attach
#print axioms selectedV7149Read
#print axioms selectedV7149Injective
#print axioms selectedV7149Box
#print axioms selectedV7149Lift
#print axioms selectedV7149Interior
#print axioms selectedV7149Overlap
#print axioms selectedV7149Global
#print axioms selectedV7149Flip
#print axioms selectedV7149Approx
#print axioms selectedV7149Erase
#print axioms selectedV7149Stop
#print axioms selectedV7149NoInfinite
#print axioms selectedV7149Kernel
#print axioms selectedV7149Terminal
#print axioms selectedV7149Top
#print axioms selectedV7149Compare
#print axioms selectedV7149Frame
end
end KUOS.Architecture.QiC60KanV7149
