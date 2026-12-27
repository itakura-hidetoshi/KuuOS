import KUOS.Architecture.QiC60KanV7_153

/-! Repeated occurrences, collar meshes and integral patch transport.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7154
open KUOS.Architecture.QiC60KanV7153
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





theorem selectedV7154Occurrence (p : K.nonDegenerate n) (q : K _⦋m⦌)
    (f g : ⦋n⦌ ⟶ ⦋m⦌) (a : K.map f.op q = p.val) (b : K.map g.op q = p.val)
    (x : S₂ n) (h : x ∉ R₂ n) :
    (∀ i, (M₂ g x).val (f i) ≠ 0) ↔ f = g := by
  constructor
  · intro H
    obtain ⟨r,e,_⟩ := selectedV7145LiftIndex g f (fun i => x.val i ≠ 0)
      (fun i => (selectedV7144Support g x _).mp (H i))
    have u : K.map r.op p.val = p.val := by
      rw [← b,← comp_apply,← K.map_comp,← op_comp,e,a,b]
    rw [selectedV7145Rigid p r u,Category.id_comp] at e
    exact e.symm
  rintro rfl i
  exact (selectedV7144Support _ _ _).mpr ⟨i,rfl,fun e => h ⟨i,e⟩⟩

theorem selectedV7154Obstruction (p : K.nonDegenerate n) (q : K _⦋m⦌)
    (f g : ⦋n⦌ ⟶ ⦋m⦌) (a : K.map f.op q = p.val) (b : K.map g.op q = p.val)
    (x : S₂ n) (h : x ∉ R₂ n) :
    R₇ K q (M₂ f x) = R₇ K q (M₂ g x) ∧ (M₂ f x = M₂ g x ↔ f = g) ∧
      (f ≠ g ↔ ∃ i, (M₂ f x).val (f i) ≠ 0 ∧ (M₂ g x).val (f i) = 0) := by
  have one := (selectedV7154Occurrence p q f f a a x h).mpr rfl
  have two := selectedV7154Occurrence p q f g a b x h
  refine ⟨by rw [← selectedV7143Unit,← selectedV7143Unit,a,b],⟨?_,?_⟩,⟨?_,?_⟩⟩
  · intro e
    apply two.mp
    rw [← e]
    exact one
  · rintro rfl
    rfl
  · intro e
    obtain ⟨i,t⟩ := not_forall.mp (mt two.mp e)
    exact ⟨i,one i,not_not.mp t⟩
  rintro ⟨i,r,t⟩ rfl
  exact r t

theorem selectedV7154Branch (p : K.nonDegenerate n) (q : K _⦋m⦌)
    (f : ⦋n⦌ ⟶ ⦋m⦌) (a : K.map f.op q = p.val) (T : Set (S₂ n))
    (ht : IsClosed T) (hi : ∀ x ∈ T, x ∉ R₂ n)
    {Y : Type} [TopologicalSpace Y] (F : C(Y,SSet.toTop.obj K))
    (h : ∀ y, F y ∈ (R₇ K p.val) '' T) :
    ∃! u : C(Y,S₂ m), ∀ y, u y ∈ M₂ f '' T ∧ R₇ K q (u y) = F y := by
  obtain ⟨v,e,_⟩ := selectedV7149Lift p T ht hi F h
  let u : C(Y,S₂ m) := ⟨fun y => M₂ f (v y),
    (_root_.stdSimplex.continuous_map f).comp v.continuous⟩
  refine ⟨u,fun y => ⟨⟨v y,(e y).1,rfl⟩,?_⟩,?_⟩
  · change R₇ K q (M₂ f (v y)) = _
    rw [← selectedV7143Unit,a]
    exact (e y).2
  intro w hw
  apply ContinuousMap.ext
  intro y
  obtain ⟨⟨z,hz,d⟩,r⟩ := hw y
  rw [← d,← selectedV7143Unit,a] at r
  exact d.symm.trans (congrArg (M₂ f) (selectedV7149Injective p (hi z hz)
    (hi _ (e y).1) (r.trans (e y).2.symm)))

theorem selectedV7154Link {Y : Type} (d : Y → ℕ) (q : ∀ j, K _⦋d j⦌)
    (u v : ∀ j, S₂ (d j)) (i j : Y) (p : K.nonDegenerate n)
    (f : ⦋n⦌ ⟶ ⦋d i⦌) (g : ⦋n⦌ ⟶ ⦋d j⦌)
    (a : K.map f.op (q i) = p.val) (b : K.map g.op (q j) = p.val)
    (l : u i ∈ M₂ f '' (R₂ n)ᶜ) (r : u j ∈ M₂ g '' (R₂ n)ᶜ)
    (s : v i ∈ M₂ f '' (R₂ n)ᶜ) (t : v j ∈ M₂ g '' (R₂ n)ᶜ)
    (e : R₇ K (q i) (u i) = R₇ K (q j) (u j))
    (h : R₇ K (q i) (v i) = R₇ K (q j) (v j)) :
    SelectedV7151Link (K := K) d q u v i j := by
  obtain ⟨x,hx,X⟩ := l
  obtain ⟨y,hy,Y'⟩ := r
  obtain ⟨w,hw,W⟩ := s
  obtain ⟨z,hz,Z⟩ := t
  rw [← X,← Y',← selectedV7143Unit,← selectedV7143Unit,a,b] at e
  rw [← W,← Z,← selectedV7143Unit,← selectedV7143Unit,a,b] at h
  have ex := selectedV7149Injective p hx hy e
  have ew := selectedV7149Injective p hw hz h
  subst y
  subst z
  exact Or.inl ⟨n,f,g,x,w,a.trans b.symm,X.symm,W.symm,Y'.symm,Z.symm⟩


theorem selectedV7154Incidence {Y : Type} (d : Y → ℕ) (q : ∀ j, K _⦋d j⦌)
    (u v : ∀ j, S₂ (d j))
    (faces : ∀ i, ∃ (m : ℕ) (p : K.nonDegenerate m) (f : ⦋m⦌ ⟶ ⦋d i⦌),
      K.map f.op (q i) = p.val ∧ u i ∈ M₂ f '' (R₂ m)ᶜ ∧ v i ∈ M₂ f '' (R₂ m)ᶜ)
    (i j : Y) (e : R₇ K (q i) (u i) = R₇ K (q j) (u j))
    (h : R₇ K (q i) (v i) = R₇ K (q j) (v j)) :
    SelectedV7151Link (K := K) d q u v i j ∧
      ∀ P : Y → Prop, P i → ¬ P j →
        ∃ a b, P a ∧ ¬ P b ∧ SelectedV7151Link (K := K) d q u v a b := by
  obtain ⟨m,p,f,a,l,s⟩ := faces i
  obtain ⟨n,r,g,b,k,t⟩ := faces j
  obtain ⟨x,hx,X⟩ := l
  obtain ⟨y,hy,Y'⟩ := k
  have E := e
  rw [← X,← Y',← selectedV7143Unit,← selectedV7143Unit,a,b] at E
  obtain ⟨eq,w,c,z⟩ := selectedV7153Degree p r x y hx hy E
  subst n
  haveI : Mono w := z
  rw [SimplexCategory.eq_id_of_mono w,op_id,K.map_id] at c
  have same : r = p := Subtype.ext c
  subst r
  have L := selectedV7154Link (K := K) d q u v i j p f g a b ⟨x,hx,X⟩ ⟨y,hy,Y'⟩ s t e h
  exact ⟨L,fun _ A B => ⟨i,j,A,B,L⟩⟩

theorem selectedV7154Cross {Y : Type} (R : Y → Y → Prop) (rank : Y → ℕ)
    (root : Y) (step : ∀ i, i ≠ root → ∃ j, rank j < rank i ∧ (R i j ∨ R j i))
    (i j : Y) (P : Y → Prop) (a : P i) (b : ¬ P j) :
    ∃ u v, P u ∧ ¬ P v ∧ (R u v ∨ R v u) := by
  by_contra h
  have same (x : Y) : P x ↔ P root := by
    induction x using (measure rank).wf.induction with
    | h x ih =>
      by_cases e : x = root
      · rw [e]
      obtain ⟨y,k,r⟩ := step x e
      exact Iff.trans ⟨fun px => Classical.byContradiction (fun ny => h ⟨x,y,px,ny,r⟩),
        fun py => Classical.byContradiction (fun nx => h ⟨y,x,py,nx,Or.symm r⟩)⟩ (ih y k)
  exact b ((same j).mpr ((same i).mp a))

local notation "Band" => SelectedV7150Band
open scoped Classical
local notation "Tile" => (fun s : Finset I => Band s × Band s)
local notation "Tri" => (fun s : Finset I => Tile s × Bool)
local notation "A₅" => selectedV7150Map
local notation "B₅" => selectedV7150Rect



theorem selectedV7154Mesh (γ : Γ₈) (l : ℕ) :
    ∃ (G : C(T₈,X₀)) (s : Finset I) (L : (N₂).Subcomplex) (_ : SSet.Finite L),
      (e₈ γ).HomotopicRel G b₉ ∧ (0 : I) ∈ s ∧ (1 : I) ∈ s ∧
      (∀ y, ∃ j x, A₅ s j x = y) ∧
      ∀ j : Tile s,
        ((∀ side u, G (A₅ s (j,side) u) = o₀) ∨
         (∀ side u, A₅ s (j,side) u ∉ b₉)) ∧
        ∃ p : L.toSSet _⦋l⦌, ∀ side u,
          ∃ (k : ℕ) (q : L.toSSet _⦋k⦌) (x : S₂ k),
            SSet.toTop.map L.ι (R₇ L.toSSet q x) = G (A₅ s (j,side) u) ∧
            SelectedV7145Seen q x p := by
  obtain ⟨G,H,h⟩ := selectedV7153Collar γ
  obtain ⟨L,fin,F,rep,_⟩ := selectedV7143Factor N₂ G
  obtain ⟨V,o,cov,det⟩ := selectedV7145Stars L.toSSet l
  let U : Set T₈ := {x | (x.1.val < 1/4 ∨ 3/4 < x.1.val) ∨
    (x.2.val < 1/4 ∨ 3/4 < x.2.val)}
  have opU : IsOpen U := by
    have c : Continuous (fun x : T₈ => x.1.val) := by fun_prop
    have d : Continuous (fun x : T₈ => x.2.val) := by fun_prop
    exact ((isOpen_lt c continuous_const).union (isOpen_lt continuous_const c)).union
      ((isOpen_lt d continuous_const).union (isOpen_lt continuous_const d))
  have cl : IsClosed b₉ := by
    have a (t : I) : IsClosed (setOf (fun x : T₈ => x.1 = t)) := isClosed_eq continuous_fst continuous_const
    have b (t : I) : IsClosed (setOf (fun x : T₈ => x.2 = t)) := isClosed_eq continuous_snd continuous_const
    exact ((a 0).union (a 1)).union ((b 0).union (b 1))
  have sub : b₉ ⊆ U := by
    rintro x ((a|a)|(a|a))
    · exact Or.inl (Or.inl (by rw [a]; norm_num))
    · exact Or.inl (Or.inr (by rw [a]; norm_num))
    · exact Or.inr (Or.inl (by rw [a]; norm_num))
    exact Or.inr (Or.inr (by rw [a]; norm_num))
  let W := fun z : L.toSSet _⦋l⦌ × Bool => F ⁻¹' V z.1 ∩ (if z.2 then U else b₉ᶜ)
  have ow (z) : IsOpen (W z) := by
    apply ((o z.1).preimage F.continuous).inter
    split
    · exact opU
    exact cl.isOpen_compl
  have cw (y : T₈) : ∃ z, y ∈ W z := by
    obtain ⟨p,a⟩ := cov (F y)
    by_cases e : y ∈ b₉
    · exact ⟨(p,true),a,sub e⟩
    exact ⟨(p,false),a,e⟩
  obtain ⟨s,z,t,bands⟩ := selectedV7148Mesh (ContinuousMap.id T₈) W ow cw
  refine ⟨G,s,L,fin,H,z,t,?_,?_⟩
  · intro y
    obtain ⟨a,b,c,d,i,j,r,u,e⟩ := selectedV7144Triangles s z t y
    exact ⟨((⟨(⟨a,i.1⟩,⟨b,i.2.1⟩),i⟩,⟨(⟨c,j.1⟩,⟨d,j.2.1⟩),j⟩),r),u,e⟩
  intro j
  obtain ⟨⟨p,r⟩,v⟩ := bands _ _ _ _ j.1.property j.2.property
  refine ⟨?_,p,?_⟩
  · cases r
    · exact Or.inr (fun i u => (v i u).2)
    left
    intro i u
    have a : A₅ s (j,i) u ∈ U := (v i u).2
    apply h
    rcases a with (a|a)|(a|a)
    · exact Or.inl (Or.inl a.le)
    · exact Or.inl (Or.inr a.le)
    · exact Or.inr (Or.inl a.le)
    exact Or.inr (Or.inr a.le)
  intro i u
  obtain ⟨k,q,x,e⟩ := selectedV7143Present (K := L.toSSet) (F (A₅ s (j,i) u))
  refine ⟨k,q,x,(congrArg (SSet.toTop.map L.ι) e).trans (rep _),(det k q x p).mp ?_⟩
  rw [e]
  exact (v i u).1

local notation "D₈" => selectedV7148Disk
local notation "P₅" => selectedV7150Product


def SelectedV7154Unique (q : K _⦋m⦌) (allow : ∀ n : ℕ, (⦋n⦌ ⟶ ⦋m⦌) → Prop) : Prop :=
  ∀ (n : ℕ) (p : K.nonDegenerate n) (f g : ⦋n⦌ ⟶ ⦋m⦌),
    allow n f → allow n g → K.map f.op q = p.val → K.map g.op q = p.val → g = f

def SelectedV7154Range (q : K _⦋m⦌) (allow : ∀ n : ℕ, (⦋n⦌ ⟶ ⦋m⦌) → Prop) : Set (S₂ m) :=
  {z | ∃ (n : ℕ) (p : K.nonDegenerate n) (f : ⦋n⦌ ⟶ ⦋m⦌) (x : S₂ n),
    K.map f.op q = p.val ∧ allow n f ∧ SelectedV7145Seen p.val x p.val ∧ M₂ f x = z}

theorem selectedV7154Injective (q : K _⦋m⦌) (allow : ∀ n : ℕ, (⦋n⦌ ⟶ ⦋m⦌) → Prop)
    (h : SelectedV7154Unique (K := K) q allow) :
    Set.InjOn (R₇ K q) (SelectedV7154Range (K := K) q allow) := by
  rintro _ ⟨n,p,f,x,a,b,c,rfl⟩ _ ⟨l,r,g,y,d,k,t,rfl⟩ e
  rw [← selectedV7143Unit K f q x,← selectedV7143Unit K g q y,a,d] at e
  have hx := (selectedV7153Interior p x).mp c
  have hy := (selectedV7153Interior r y).mp t
  obtain ⟨eq,u,v,w⟩ := selectedV7153Degree p r x y hx hy e
  subst l
  haveI : Mono u := w
  rw [SimplexCategory.eq_id_of_mono u,op_id,K.map_id] at v
  have z : r = p := Subtype.ext v
  subst r
  rw [h n p f g b k a d,selectedV7149Injective p hx hy e]

theorem selectedV7154Erase {J : Type} [Finite J] (a : J → C(S₂ 2,T₈))
    (cov : ∀ y, ∃ j x, a j x = y) (F : C(T₈,X₀)) (q : D₂ 3)
    (d : J → ℕ) (f : ∀ j, ⦋d j⦌ ⟶ ⦋3⦌) (v : ∀ j, C(S₂ 2,S₂ (d j)))
    (rep : ∀ j x, R₇ N₂ ((N₂).map (f j).op q) (v j x) = F (a j x))
    (allow : T₈ → ∀ n : ℕ, (⦋n⦌ ⟶ ⦋3⦌) → Prop)
    (unique : ∀ z, SelectedV7154Unique (K := N₂) q (allow z))
    (inside : ∀ j x, M₂ (f j) (v j x) ∈ SelectedV7154Range (K := N₂) q (allow (a j x)))
    (rim : ∀ x ∈ b₉, D₈ true x ∈ SelectedV7154Range (K := N₂) q (allow x))
    (boundary : ∀ x ∈ b₉, F x = R₇ N₂ q (D₈ true x)) :
    F.HomotopicRel ((R₇ N₂ q).comp (D₈ true)) b₉ ∧
    F.HomotopicRel ((R₇ N₂ q).comp P₅) b₉ := by
  let u : J → C(S₂ 2,S₂ 3) := fun j => ⟨fun x => M₂ (f j) (v j x),
    (_root_.stdSimplex.continuous_map (f j)).comp (v j).continuous⟩
  have e (j x) : R₇ N₂ q (u j x) = F (a j x) :=
    (selectedV7143Unit N₂ (f j) q (v j x)).symm.trans (rep j x)
  exact selectedV7153Erase a cov F q u e
    (fun i j x y h => selectedV7154Injective (K := N₂) q _ (unique (a i x)) (inside i x)
      (by rw [h]; exact inside j y)
      ((e i x).trans ((congrArg F h).trans (e j y).symm)))
    (fun j x h => selectedV7154Injective (K := N₂) q _ (unique (a j x)) (inside j x) (rim _ h)
      ((e j x).trans (boundary _ h)))

local notation "Fill₄" => SelectedV7153Fill

theorem selectedV7154Normalize {b : Fin 4 → Fin 4 → ℤ} {x y : ℤ × ℤ}
    (p : Fill₄ b x y) (t : ℤ) :
    ∃! q : Fill₄ b x y, (q.val.val.2 1 2 3).1 = t ∧
      ((R₇ N₂ p.val).comp P₅).HomotopicRel ((R₇ N₂ q.val).comp P₅) b₉ := by
  have a := p.property.1
  have u := p.val.property.2.2.1 0 1 2 (by decide) (by decide)
  have v := p.val.property.2.2.1 0 2 3 (by decide) (by decide)
  rw [a 0 1 (by decide),a 1 2 (by decide),a 0 2 (by decide),p.property.2.1] at u
  rw [a 0 2 (by decide),a 2 3 (by decide),a 0 3 (by decide),p.property.2.2] at v
  have h := (selectedV7153Classify b x y u v).mpr
    ((selectedV7151Parity b x y u v).mp ⟨p.val,p.property⟩)
  obtain ⟨q,e⟩ := h.2 t
  exact ⟨q,⟨e,selectedV7153Product p q⟩,fun r k => h.1 (k.1.trans e.symm)⟩

theorem selectedV7154Kernel
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (s : Finset I) (_ : (0 : I) ∈ s) (_ : (1 : I) ∈ s)
        (F : C(T₈,X₀)) (l : List ℤ),
        (e₈ γ).HomotopicRel F b₉ ∧
        ∀ j : Tile s, ∃ (b : Fin 4 → Fin 4 → ℤ) (x y : ℤ × ℤ) (p : Fill₄ b x y),
          F.comp (B₅ s j) = (R₇ N₂ p.val).comp (D₈ true) ∧
          ∀ q : Fill₄ b x y, (q.val.val.2 1 2 3).1 = 0 →
            ((R₇ N₂ q.val).comp P₅).HomotopicRel
              ((e₈ (selectedV7146Word l)).comp (B₅ s j)) b₉) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7151Kernel
  intro γ c
  obtain ⟨s,z,o,F,l,h,k⟩ := data γ c
  choose b x y p a r using k
  refine ⟨s,z,o,F,fun j => (p j).val,l,h,a,?_⟩
  intro j
  obtain ⟨q,⟨e,w⟩,_⟩ := selectedV7154Normalize (p j) 0
  exact w.trans (r j q e)


theorem selectedV7154Free (F : C(S₂ n,SSet.toTop.obj K)) :
    ∃ q : K _⦋n⦌, F.HomotopicRel (R₇ K q) ∅ := by
  obtain ⟨x,_⟩ := selectedV7145Center n
  obtain ⟨k,p,y,e⟩ := selectedV7143Present (K := K) (F x)
  let g : ⦋n⦌ ⟶ ⦋k⦌ := SimplexCategory.mkHom (OrderHom.const _ 0)
  let C₀ := ContinuousMap.const (S₂ n) (F x)
  let H : C(I × S₂ n,S₂ n) := ⟨fun z => L₇ z.2 x z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × S₂ n => (1-z.1.val) • z.2.val + z.1.val • x.val)
    fun_prop⟩
  have a : F.HomotopicRel C₀ ∅ := by
    exact ⟨{ toFun := F.comp H
             continuous_toFun := (F.comp H).continuous
             map_zero_left := fun u => congrArg F (L₇ u x).source
             map_one_left := fun u => congrArg F (L₇ u x).target
             prop' := fun _ _ h => h.elim }⟩
  let J : C(I × S₂ n,S₂ k) := ⟨fun z => L₇ y (M₂ g z.2) z.1,by
    have c : Continuous (fun z : S₂ n => M₂ g z) := _root_.stdSimplex.continuous_map g
    apply Continuous.subtype_mk
    change Continuous (fun z : I × S₂ n => (1-z.1.val) • y.val + z.1.val • (M₂ g z.2).val)
    fun_prop⟩
  refine ⟨K.map g.op p,a.trans ?_⟩
  exact ⟨{ toFun := (R₇ K p).comp J
           continuous_toFun := ((R₇ K p).comp J).continuous
           map_zero_left := fun u => (congrArg (R₇ K p) (L₇ y (M₂ g u)).source).trans e
           map_one_left := fun u => (congrArg (R₇ K p) (L₇ y (M₂ g u)).target).trans
             (selectedV7143Unit K g p u).symm
           prop' := fun _ _ h => h.elim }⟩

theorem selectedV7154Relative (q : K _⦋m⦌) (f : ⦋n⦌ ⟶ ⦋m⦌)
    (u : C(S₂ n,S₂ m)) (rim : ∀ x ∈ R₂ n, u x = M₂ f x) :
    ((R₇ K q).comp u).HomotopicRel (R₇ K (K.map f.op q)) (R₂ n) := by
  let H : C(I × S₂ n,S₂ m) := ⟨fun z => L₇ (u z.2) (M₂ f z.2) z.1,by
    have c : Continuous (fun z : S₂ n => M₂ f z) := _root_.stdSimplex.continuous_map f
    apply Continuous.subtype_mk
    change Continuous (fun z : I × S₂ n => (1-z.1.val) • (u z.2).val + z.1.val • (M₂ f z.2).val)
    fun_prop⟩
  refine ⟨{ toFun := (R₇ K q).comp H
            continuous_toFun := ((R₇ K q).comp H).continuous
            map_zero_left := fun x => congrArg (R₇ K q) (L₇ (u x) (M₂ f x)).source
            map_one_left := fun x => (congrArg (R₇ K q) (L₇ (u x) (M₂ f x)).target).trans
              (selectedV7143Unit K f q x).symm
            prop' := ?_ }⟩
  intro t x h
  change R₇ K q (L₇ (u x) (M₂ f x) t) = R₇ K q (u x)
  rw [← rim x h,selectedV7147Fixed]

section Frame
variable {A B X : SSet.{0}} {J : Type}

def SelectedV7154Coordinates (p : A ⟶ B) (d : J → (A ⟶ N₂)) : Prop :=
  ∀ (i : SimplexCategoryᵒᵖ) (b : B.obj i) (v : J → (N₂).obj i),
    ∃! a : A.obj i, p.app i a = b ∧ ∀ j, (d j).app i a = v j

theorem selectedV7154Assemble (p : A ⟶ B) (d : J → (A ⟶ N₂))
    (h : SelectedV7154Coordinates p d) (g : X ⟶ B) (w : J → (X ⟶ N₂)) :
    ∃! F : X ⟶ A, F ≫ p = g ∧ ∀ j, F ≫ d j = w j := by
  have ex (i : SimplexCategoryᵒᵖ) (x : X.obj i) :=
    h i (g.app i x) (fun j => (w j).app i x)
  choose f a using fun i x => (ex i x).exists
  let F : X ⟶ A := {
    app := fun i => TypeCat.ofHom (f i)
    naturality := by
      intro i k r
      apply ConcreteCategory.hom_ext
      intro x
      change f k (X.map r x) = A.map r (f i x)
      apply (ex k (X.map r x)).unique (a k _)
      constructor
      · change p.app k (A.map r (f i x)) = g.app k (X.map r x)
        exact (ConcreteCategory.congr_hom (p.naturality r) (f i x)).trans
          ((congrArg (B.map r) (a i x).1).trans (ConcreteCategory.congr_hom (g.naturality r) x).symm)
      intro j
      exact (ConcreteCategory.congr_hom ((d j).naturality r) (f i x)).trans
        ((congrArg ((N₂).map r) ((a i x).2 j)).trans
          (ConcreteCategory.congr_hom ((w j).naturality r) x).symm) }
  refine ⟨F,⟨?_,?_⟩,?_⟩
  · apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro x
    exact (a i x).1
  · intro j
    apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro x
    exact (a i x).2 j
  intro G e
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro x
  exact (ex i x).unique ⟨ConcreteCategory.congr_hom (NatTrans.congr_app e.1 i) x,
    fun j => ConcreteCategory.congr_hom (NatTrans.congr_app (e.2 j) i) x⟩ (a i x)

theorem selectedV7154Horn (p : A ⟶ B) (d : J → (A ⟶ N₂))
    (h : SelectedV7154Coordinates p d) (n : ℕ) (k : Fin (n+2))
    (f : (Λ[n+1,k] : SSet.{0}) ⟶ A) (g : Δ[n+1] ⟶ B)
    (sq : CommSq f Λ[n+1,k].ι p g) : sq.HasLift := by
  choose w e using fun j => selectedV7123Fill (f ≫ d j)
  obtain ⟨F,⟨r,s⟩,_⟩ := selectedV7154Assemble p d h g w
  refine CommSq.HasLift.mk' { l := F, fac_left := ?_, fac_right := r }
  apply (selectedV7154Assemble p d h (f ≫ p) (fun j => f ≫ d j)).unique _ ⟨rfl,fun _ => rfl⟩
  constructor
  · rw [Category.assoc,r,sq.w]
  intro j
  rw [Category.assoc,s,e]

open scoped SSet.modelCategoryQuillen

theorem selectedV7154Frame (i : A ⟶ B) (d : J → (selectedV7125Row B ⟶ N₂))
    (h : SelectedV7154Coordinates (selectedV7125Restrict i) d) :
    HomotopicalAlgebra.Fibration (selectedV7125Restrict i) := by
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X' Y' j hj
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hj
  obtain ⟨n,⟨p⟩⟩ := hj
  constructor
  intro f g sq
  exact selectedV7154Horn _ d h n p f g sq

end Frame

#print axioms selectedV7154Occurrence
#print axioms selectedV7154Obstruction
#print axioms selectedV7154Branch
#print axioms selectedV7154Link
#print axioms selectedV7154Incidence
#print axioms selectedV7154Cross
#print axioms selectedV7154Mesh
#print axioms SelectedV7154Unique
#print axioms SelectedV7154Range
#print axioms selectedV7154Injective
#print axioms selectedV7154Erase
#print axioms selectedV7154Normalize
#print axioms selectedV7154Kernel
#print axioms selectedV7154Free
#print axioms selectedV7154Relative
#print axioms SelectedV7154Coordinates
#print axioms selectedV7154Assemble
#print axioms selectedV7154Horn
#print axioms selectedV7154Frame
end
end KUOS.Architecture.QiC60KanV7154
