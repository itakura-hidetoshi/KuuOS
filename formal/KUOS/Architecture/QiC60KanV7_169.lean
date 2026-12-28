import KUOS.Architecture.QiC60KanV7_168
import KUOS.Architecture.DependentOriginationEtaV139

/-! Incidence symmetries, closed branch selection and paired observations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7169
open KUOS.Architecture.QiC60KanV7168
open KUOS.Architecture.QiC60KanV7167
open KUOS.Architecture.QiC60KanV7166
open KUOS.Architecture.QiC60KanV7165
open KUOS.Architecture.QiC60KanV7164
open KUOS.Architecture.QiC60KanV7163
open KUOS.Architecture.QiC60KanV7162
open KUOS.Architecture.QiC60KanV7161
open KUOS.Architecture.QiC60KanV7160
open KUOS.Architecture.QiC60KanV7159
open KUOS.Architecture.QiC60KanV7158
open KUOS.Architecture.QiC60KanV7157
open KUOS.Architecture.QiC60KanV7156
open KUOS.Architecture.QiC60KanV7155
open KUOS.Architecture.QiC60KanV7154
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

local notation "P₅" => selectedV7150Product
local notation "D₈" => selectedV7148Disk
local notation "V₅" => _root_.stdSimplex.vertex
local notation "δ₅" => SimplexCategory.δ
local notation "Q₅" => selectedV7137Square
local notation "F₅" => selectedV7128Face
local notation "J₅" => stdSimplexHomeomorphUnitInterval

local notation "Gap" => SelectedV7144Gap
local notation "Tri" => (fun s : Finset I => (SelectedV7150Band s × SelectedV7150Band s) × Bool)
local notation "A₅" => selectedV7150Map

local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "cl₈" => selectedV7128Class
local notation "ρ₇" => selectedV7157Residual
open scoped Classical

local notation "P₇" => selectedV7157Prefix

local notation "C₉" => selectedV7159Class

local notation "W₉" => selectedV7159Piece
local notation "L₉" => selectedV7159Level
local notation "Pair₉" => selectedV7159Pair

local notation "T₀" => selectedV7160Tail

local notation "J₁" => selectedV7161Jump

local notation "α₈" => (⟨1/3,by constructor <;> norm_num⟩ : I)
local notation "β₈" => (⟨2/3,by constructor <;> norm_num⟩ : I)


open KUOS.Architecture.DependentOriginationEtaV139

def supported169 {D : Type} (a b c : D) (P : D → Prop) : Prop :=
  (P a ∧ P b) ∨ (P b ∧ P c) ∨ (P c ∧ P a)

theorem selectedV7169Meet {D : Type} {a b c : D} {P Q : D → Prop}
    (u : supported169 a b c P) (v : supported169 a b c Q) :
    ∃ i, P i ∧ Q i := by
  rcases u with ⟨l,r⟩ | ⟨l,r⟩ | ⟨l,r⟩ <;>
    rcases v with ⟨s,t⟩ | ⟨s,t⟩ | ⟨s,t⟩
  · exact ⟨a,l,s⟩
  · exact ⟨b,r,s⟩
  · exact ⟨a,l,t⟩
  · exact ⟨b,l,t⟩
  · exact ⟨b,l,s⟩
  · exact ⟨c,r,s⟩
  · exact ⟨a,r,s⟩
  · exact ⟨c,l,t⟩
  · exact ⟨c,l,s⟩

theorem selectedV7169Incidence (q : N₂ _⦋m⦌) (p : (N₂).nonDegenerate 0) (x : S₂ m)
    (a b c : SelectedV7158Occurrence (K := N₂) q p x) (ab : a ≠ b) (bc : b ≠ c) (ac : a ≠ c) :
    ∃ s t : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x),
      s ∈ selectedV7159Incidence (K := N₂) q p x ∧
      t ∈ selectedV7159Incidence (K := N₂) q p x ∧
      s a = b ∧ s b = a ∧ s c = c ∧ t a = b ∧ t b = c ∧ t c = a ∧
      ∀ P, (supported169 a b c (P ∘ s) ↔ supported169 a b c P) ∧
        (supported169 a b c (P ∘ t) ↔ supported169 a b c P) := by
  obtain ⟨s,t,hs,ht,l,k,h,o,r,w,_⟩ := selectedV7168Incidence q p x a b c ab bc ac
  refine ⟨s,t,hs,ht,l,k,h,o,r,w,?_⟩
  intro P
  simp only [supported169,Function.comp_apply,l,k,h,o,r,w]
  tauto

theorem selectedV7169Panels {D : Type} (a b c : D)
    (p : Panels (fun _ => X₀ × X₀))
    (V : D → Panels (fun _ => X₀ × X₀))
    (coh : ∀ i, compatiblePanels (V i))
    (votes : ∀ f e h, supported169 a b c (fun i => V i f e h = p f e h)) :
    ∃! y, panelsOf (A := fun _ => X₀ × X₀) y = p := by
  apply (starDescent (A := fun _ => X₀ × X₀) p).mp
  intro f g e h k
  obtain ⟨i,l,r⟩ := selectedV7169Meet (votes f e h) (votes g e k)
  exact l.symm.trans ((coh i f g e h k).trans r)

theorem selectedV7169Closed {D Y : Type} [TopologicalSpace Y] (a b c : D)
    (V : D → Set Y) (h : ∀ i, IsClosed (V i)) :
    IsClosed (setOf fun y => supported169 a b c (fun i => y ∈ V i)) :=
  ((h a).inter (h b)).union (((h b).inter (h c)).union ((h c).inter (h a)))

theorem selectedV7169Refine (γ : Γ₈) {J : Type} (U : J → Set T₈)
    (cl : ∀ j, IsClosed (U j)) (cov : ∀ x, ∃ j, x ∈ U j) :
    ∃ (s : Finset (Σ i : ℕ, (N₂) _⦋i⦌)) (B : ↥s × J → Set T₈),
      (∀ k, IsClosed (B k) ∧ B k ⊆ U k.2) ∧ (∀ x, ∃ k, x ∈ B k) ∧
      ∀ k x, x ∈ B k ↔ x ∈ U k.2 ∧ ∃ u v : S₂ k.1.val.1,
        R₇ N₂ k.1.val.2 u = e₈ (γ.trans γ) x ∧
        R₇ N₂ k.1.val.2 v = e₈ ((γ.trans γ).trans γ) x := by
  obtain ⟨s,B,h,t,e⟩ := selectedV7167Cover γ
  refine ⟨s,fun k => U k.2 ∩ B k.1,fun k =>
    ⟨(cl k.2).inter (h k.1),Set.inter_subset_left⟩,?_,fun k x => and_congr_right fun _ => e k.1 x⟩
  intro x
  obtain ⟨i,l⟩ := t x
  obtain ⟨j,r⟩ := cov x
  exact ⟨(i,j),r,l⟩


theorem selectedV7169Closure {D Y : Type} [TopologicalSpace Y] (a b c : D)
    (V : D → Set Y) :
    closure (setOf fun y => supported169 a b c (fun i => y ∈ V i)) ⊆
      setOf fun y => supported169 a b c (fun i => y ∈ closure (V i)) := by
  refine closure_minimal ?_ (selectedV7169Closed a b c (fun i => closure (V i))
    (fun _ => isClosed_closure))
  intro y h
  rcases h with ⟨l,r⟩ | ⟨l,r⟩ | ⟨l,r⟩
  · exact Or.inl ⟨subset_closure l,subset_closure r⟩
  · exact Or.inr (Or.inl ⟨subset_closure l,subset_closure r⟩)
  · exact Or.inr (Or.inr ⟨subset_closure l,subset_closure r⟩)

theorem selectedV7169Slices {D J : Type} [Finite J] (a b c : D)
    (d : J → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
    (V : ∀ j, D → Set (T₈ × S₂ (d j) × S₂ (d j)))
    (cov : ∀ x, ∃ j u v, supported169 a b c (fun i => (x,u,v) ∈ V j i))
    (localPair : ∀ i j k x u v w z, (x,u,v) ∈ closure (V j i) →
      (x,w,z) ∈ closure (V k i) →
      R₇ N₂ (q j) (L₇ u v α₈) = R₇ N₂ (q k) (L₇ w z α₈) ∧
      R₇ N₂ (q j) (L₇ u v β₈) = R₇ N₂ (q k) (L₇ w z β₈)) :
    ∃ A B : C(T₈,X₀), ∀ j x u v, supported169 a b c (fun i => (x,u,v) ∈ V j i) →
      R₇ N₂ (q j) (L₇ u v α₈) = A x ∧ R₇ N₂ (q j) (L₇ u v β₈) = B x := by
  let G := fun j => setOf fun y => supported169 a b c (fun i => y ∈ V j i)
  apply (selectedV7168Exact d q G cov).mp
  apply (selectedV7167Exact d q G cov).mpr
  intro j k x u v w z l r t
  have l' : supported169 a b c (fun i => (x,u,v) ∈ closure (V j i)) :=
    selectedV7169Closure a b c (V j) l
  have r' : supported169 a b c (fun i => (x,w,z) ∈ closure (V k i)) :=
    selectedV7169Closure a b c (V k) r
  obtain ⟨i,h,e⟩ := selectedV7169Meet l' r'
  exact subset_closure ((selectedV7168Seam (K := N₂) (q j) (q k) u v w z).mpr
    (localPair i j k x u v w z h e) t)

theorem selectedV7169Kernel {D : Type} (a b c : D)
    (data : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (n : ℕ) (d : Fin n → ℕ) (q : ∀ j, (N₂) _⦋d j⦌)
        (V : ∀ j, D → Set (T₈ × S₂ (d j) × S₂ (d j))),
        (∀ x, ∃ j u v, supported169 a b c (fun i => (x,u,v) ∈ V j i)) ∧
        (∀ j i x u v, (x,u,v) ∈ V j i → R₇ N₂ (q j) u = e₈ (γ.trans γ) x ∧
          R₇ N₂ (q j) v = e₈ ((γ.trans γ).trans γ) x ∧ (x ∈ b₉ → u = v)) ∧
        ∀ i j k x u v w z, (x,u,v) ∈ closure (V j i) → (x,w,z) ∈ closure (V k i) →
          R₇ N₂ (q j) (L₇ u v α₈) = R₇ N₂ (q k) (L₇ w z α₈) ∧
          R₇ N₂ (q j) (L₇ u v β₈) = R₇ N₂ (q k) (L₇ w z β₈)) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7168Kernel
  intro γ h
  obtain ⟨n,d,q,V,cov,e,l⟩ := data γ h
  refine ⟨n,d,q,fun j => setOf fun y => supported169 a b c (fun i => y ∈ V j i),
    cov,?_,selectedV7169Slices a b c d q V cov l⟩
  intro j x u v p
  change supported169 a b c (fun i => (x,u,v) ∈ V j i) at p
  obtain ⟨i,r,_⟩ := selectedV7169Meet p p
  exact e j i x u v r


theorem selectedV7169Triple (q : N₂ _⦋2⦌) :
    ∃ (p : (N₂).nonDegenerate 0) (x : S₂ 2)
      (a b c : SelectedV7158Occurrence (K := N₂) q p x), a ≠ b ∧ b ≠ c ∧ a ≠ c := by
  obtain ⟨k,f,h,p,_⟩ := (N₂).exists_nonDegenerate
    (show (N₂) _⦋0⦌ from selectedV7124Base 0)
  have e : k ≤ 0 := SimplexCategory.len_le_of_epi f
  have ek : k = 0 := Nat.eq_zero_of_le_zero e
  subst k
  let x : S₂ 2 := ⟨fun _ => 1/3,fun _ => by norm_num,by norm_num [Fin.sum_univ_succ]⟩
  let u (i : Fin 3) : ⦋0⦌ ⟶ ⦋2⦌ := SimplexCategory.mkHom (OrderHom.const (Fin 1) i)
  let a (i : Fin 3) : SelectedV7158Occurrence (K := N₂) q p x :=
    ⟨u i,(selectedV7133Point ((N₂).map (u i).op q)).trans (selectedV7133Point p.val).symm,
      fun _ => by change (1:ℝ)/3 ≠ 0; norm_num⟩
  have inj : Function.Injective a := by
    intro i j eq
    exact congrArg (fun b : SelectedV7158Occurrence (K := N₂) q p x => b.val 0) eq
  exact ⟨p,x,a 0,a 1,a 2,fun l => (by decide : (0 : Fin 3) ≠ 1) (inj l),
    fun l => (by decide : (1 : Fin 3) ≠ 2) (inj l),fun l => (by decide : (0 : Fin 3) ≠ 2) (inj l)⟩

theorem selectedV7169Outlier :
    ∃ (q : N₂ _⦋1⦌) (V : Fin 3 → Set (S₂ 1 × S₂ 1)),
      (∀ i, (V₅ 0,V₅ 0) ∈ V i) ∧ (V₅ 0,V₅ 1) ∈ V 2 ∧
      (∀ y, supported169 (0 : Fin 3) 1 2 (fun i => y ∈ V i) ↔ y = (V₅ 0,V₅ 0)) ∧
      R₇ N₂ q (L₇ (V₅ 0) (V₅ 1) α₈) ≠ R₇ N₂ q (L₇ (V₅ 0) (V₅ 0) α₈) := by
  obtain ⟨q,l,_,edge⟩ := selectedV7168Edge
  let V := fun i : Fin 3 => setOf fun y : S₂ 1 × S₂ 1 =>
    y = (V₅ 0,V₅ 0) ∨ (i = 2 ∧ y = (V₅ 0,V₅ 1))
  refine ⟨q,V,fun _ => Or.inl rfl,Or.inr ⟨rfl,rfl⟩,?_,?_⟩
  · intro y
    have h : (0 : Fin 3) ≠ 2 := by decide
    have k : (1 : Fin 3) ≠ 2 := by decide
    simp only [supported169,V,Set.mem_setOf_eq,h,k,false_and,or_false]
    tauto
  · rw [selectedV7147Fixed,l]
    exact edge _ (by change (0:ℝ) < 1/3; norm_num) (by change (1:ℝ)/3 < 1; norm_num)

local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "U₆" => sSetTopAdj.unit.app

theorem selectedV7169FiniteTest {A B : Type} [Finite A] (ok : A → B → Prop) :
    (∃ a, ∀ b, ok a b) ↔ ∀ s : Finset B, ∃ a, ∀ b ∈ s, ok a b := by
  refine ⟨fun ⟨a,h⟩ _ => ⟨a,fun b _ => h b⟩,?_⟩
  intro h
  by_contra no
  have fail (a : A) : ∃ b, ¬ ok a b := not_forall.mp (fun e => no ⟨a,e⟩)
  choose bad hb using fail
  letI := Fintype.ofFinite A
  obtain ⟨a,l⟩ := h (Finset.univ.image bad)
  exact hb a (l _ (Finset.mem_image.mpr ⟨a,Finset.mem_univ _,rfl⟩))

theorem selectedV7169Compare {x : K _⦋0⦌} {C D : Type}
    (cl : SSet.PtSimplex K n x → C) (onto : Function.Surjective cl)
    (eq : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g (Fin.last n)) → cl f = cl g)
    (val : SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x) → D)
    (cmp : C → D) (nat : ∀ f, cmp (cl f) = val (selectedV7151Unit f))
    (lift : ∀ f g, cmp (cl f) = cmp (cl g) →
      ∃ (r : SSet.PtSimplex.RelStruct (selectedV7151Unit f) (selectedV7151Unit g) (Fin.last n))
        (q : K _⦋n+1⦌), ∀ j : Fin (n+2), ∀ t : S₂ n,
          R₇ K q (F₅ j t) = selectedV7128Eval r.map (F₅ j t))
    {A : Type} [Finite A] (q : D → A → K _⦋n⦌)
    (r : D → A → SSet.PtSimplex (S₆ K) n ((U₆ K).app _ x))
    (value : ∀ y a, val (r y a) = y)
    (test : ∀ y (s : Finset (S₂ n)), ∃ a, ∀ t ∈ s,
      R₇ K (q y a) t = selectedV7128Eval (r y a).map t) :
    Function.Bijective cmp := by
  refine ⟨selectedV7158Inject cl onto eq cmp lift,selectedV7151Surject cl val cmp nat ?_⟩
  intro y
  obtain ⟨a,e⟩ := (selectedV7169FiniteTest (fun a t =>
    R₇ K (q y a) t = selectedV7128Eval (r y a).map t)).mpr (test y)
  refine ⟨r y a,value y a,q y a,?_⟩
  apply (TopCat.toSSetObjEquiv (SSet.toTop.obj K) (op ⦋n⦌)).injective
  exact ContinuousMap.ext (fun t => e t)

theorem selectedV7169Unit {J : Type} (A : J → SSet.{0}) (p : ∀ j, A j ⟶ K)
    (cover : ∀ n (b : K.nonDegenerate n), ∃ j x, (p j).app (op ⦋n⦌) x = b.val)
    (reach : ∀ n (b : (S₆ K).nonDegenerate n),
      ∃ j x, (p j ≫ U₆ K).app (op ⦋n⦌) x = b.val)
    (reflect : ∀ k i j (x : (A i).obj k) (y : (A j).obj k),
      (p i ≫ U₆ K).app k x = (p j ≫ U₆ K).app k y → (p i).app k x = (p j).app k y) :
    IsIso (U₆ K) := by
  obtain ⟨e,h,_⟩ := selectedV7168Family A p (fun j => p j ≫ U₆ K) cover reach
    (fun k i j x y => ⟨fun l => congrArg ((U₆ K).app k) l,reflect k i j x y⟩)
  have iden : e.hom = U₆ K := selectedV7168Detect A p cover _ _ h
  rw [← iden]
  infer_instance


def core169 {D Y : Type} (a b c : D) (T : D → Set Y) : Set Y :=
  setOf fun x => supported169 a b c (fun i => x ∈ T i)

theorem selectedV7169Core {D Y Z : Type} (a b c : D) (T : D → Set Y)
    (f : Y → Z) (inj : ∀ i, Set.InjOn f (T i)) :
    Set.InjOn f (core169 a b c T) := by
  intro x hx y hy e
  change supported169 a b c (fun i => x ∈ T i) at hx
  change supported169 a b c (fun i => y ∈ T i) at hy
  obtain ⟨i,l,r⟩ := selectedV7169Meet hx hy
  exact inj i l r e

theorem selectedV7169Atlas {D : Type} (a b c : D)
    (atlas : ∀ γ : Γ₈, SelectedV7139Closed γ →
      ∃ (n : ℕ) (d : Fin n → ℕ) (q : ∀ j, N₂ _⦋d j⦌)
        (T : ∀ j, D → Set (S₂ (d j))),
        (∀ j i, IsClosed (T j i)) ∧ (∀ j i, Set.InjOn (R₇ N₂ (q j)) (T j i)) ∧
        (∀ x, ∃ j, e₈ (γ.trans γ) x ∈ R₇ N₂ (q j) '' core169 a b c (T j) ∧
          e₈ ((γ.trans γ).trans γ) x ∈ R₇ N₂ (q j) '' core169 a b c (T j)) ∧
        ∀ j k, ∃ (l : ℕ) (r : N₂ _⦋l⦌) (f : ⦋d j⦌ ⟶ ⦋l⦌) (g : ⦋d k⦌ ⟶ ⦋l⦌),
          (N₂).map f.op r = q j ∧ (N₂).map g.op r = q k ∧
          ∀ i, Set.InjOn (R₇ N₂ r) ((M₂ f '' T j i) ∪ (M₂ g '' T k i))) :
    (∀ y, d₈ y = 0 → y = 0) ∧ Nonempty (ℤ ≃+ G₀) := by
  apply selectedV7167Kernel
  intro γ h
  obtain ⟨n,d,q,T,cl,inj,cov,gl⟩ := atlas γ h
  let U := fun j => core169 a b c (T j)
  have closed (j) : IsClosed (U j) := selectedV7169Closed a b c (T j) (cl j)
  let G := fun j => setOf fun z : T₈ × S₂ (d j) × S₂ (d j) =>
    (R₇ N₂ (q j) z.2.1 = e₈ (γ.trans γ) z.1 ∧
     R₇ N₂ (q j) z.2.2 = e₈ ((γ.trans γ).trans γ) z.1) ∧
    (z.2.1 ∈ U j ∧ z.2.2 ∈ U j)
  have cg (j) : IsClosed (G j) :=
    (selectedV7167Charts γ (q j)).inter
      (((closed j).preimage (continuous_fst.comp continuous_snd)).inter
       ((closed j).preimage (continuous_snd.comp continuous_snd)))
  refine ⟨n,d,q,G,?_,?_,?_⟩
  · intro x
    obtain ⟨j,⟨u,hu,l⟩,v,hv,r⟩ := cov x
    exact ⟨j,u,v,⟨l,r⟩,hu,hv⟩
  · intro j x u v hz
    obtain ⟨⟨l,r⟩,hu,hv⟩ := hz
    refine ⟨l,r,fun hx => selectedV7169Core a b c (T j) _ (inj j) hu hv ?_⟩
    change R₇ N₂ (q j) u = R₇ N₂ (q j) v
    change R₇ N₂ (q j) u = e₈ (γ.trans γ) x at l
    change R₇ N₂ (q j) v = e₈ ((γ.trans γ).trans γ) x at r
    rw [l,r,selectedV7146Rim _ _ hx,selectedV7146Rim _ _ hx]
  intro j k x u v w z h₁ h₂ t
  rw [(cg j).closure_eq] at h₁
  rw [(cg k).closure_eq] at h₂
  obtain ⟨⟨l,r⟩,hu,hv⟩ := h₁
  obtain ⟨⟨l',r'⟩,hw,hz⟩ := h₂
  obtain ⟨m,p,f,g,hf,hg,one⟩ := gl j k
  have matchPoint (y : S₂ (d j)) (s : S₂ (d k)) (hy : y ∈ U j) (hs : s ∈ U k)
      (e : R₇ N₂ (q j) y = R₇ N₂ (q k) s) : M₂ f y = M₂ g s := by
    change supported169 a b c (fun i => y ∈ T j i) at hy
    change supported169 a b c (fun i => s ∈ T k i) at hs
    obtain ⟨i,iy,is'⟩ := selectedV7169Meet hy hs
    have lf : M₂ f y ∈ (M₂ f '' T j i) ∪ (M₂ g '' T k i) := Or.inl ⟨y,iy,rfl⟩
    have rt : M₂ g s ∈ (M₂ f '' T j i) ∪ (M₂ g '' T k i) := Or.inr ⟨s,is',rfl⟩
    apply one i lf rt
    rw [← selectedV7143Unit,← selectedV7143Unit,hf,hg]
    exact e
  have e₁ := matchPoint u w hu hw (l.trans l'.symm)
  have e₂ := matchPoint v z hv hz (r.trans r'.symm)
  apply subset_closure
  change R₇ N₂ (q j) (L₇ u v t) = R₇ N₂ (q k) (L₇ w z t)
  have left (y : S₂ (d j)) : R₇ N₂ (q j) y = R₇ N₂ p (M₂ f y) := by
    rw [← selectedV7143Unit,hf]
  have right (y : S₂ (d k)) : R₇ N₂ (q k) y = R₇ N₂ p (M₂ g y) := by
    rw [← selectedV7143Unit,hg]
  rw [left,right,selectedV7147Affine,selectedV7147Affine,e₁,e₂]


theorem selectedV7169Intrinsic (q : N₂ _⦋2⦌) :
    ∃ (p : (N₂).nonDegenerate 0) (x : S₂ 2)
      (a b c : SelectedV7158Occurrence (K := N₂) q p x)
      (s t : Equiv.Perm (SelectedV7158Occurrence (K := N₂) q p x)),
      a ≠ b ∧ b ≠ c ∧ a ≠ c ∧
      s ∈ selectedV7159Incidence (K := N₂) q p x ∧
      t ∈ selectedV7159Incidence (K := N₂) q p x ∧
      s a = b ∧ s b = a ∧ s c = c ∧ t a = b ∧ t b = c ∧ t c = a ∧
      ∀ (Y : Type) (T : SelectedV7158Occurrence (K := N₂) q p x → Set Y),
        core169 a b c (T ∘ s) = core169 a b c T ∧
        core169 a b c (T ∘ t) = core169 a b c T ∧
        ∀ (f : Y → X₀), (∀ i, Set.InjOn f (T i)) → Set.InjOn f (core169 a b c T) := by
  obtain ⟨p,x,a,b,c,ab,bc,ac⟩ := selectedV7169Triple q
  obtain ⟨s,t,l,r,e,h,k,u,v,w,inv⟩ := selectedV7169Incidence q p x a b c ab bc ac
  refine ⟨p,x,a,b,c,s,t,ab,bc,ac,l,r,e,h,k,u,v,w,?_⟩
  intro Y T
  exact ⟨Set.ext (fun y => (inv (fun i => y ∈ T i)).1),
    Set.ext (fun y => (inv (fun i => y ∈ T i)).2),selectedV7169Core a b c T⟩

#print axioms selectedV7169Meet
#print axioms selectedV7169Incidence
#print axioms selectedV7169Panels
#print axioms selectedV7169Closed
#print axioms selectedV7169Refine
#print axioms selectedV7169Closure
#print axioms selectedV7169Slices
#print axioms selectedV7169Kernel
#print axioms selectedV7169Triple
#print axioms selectedV7169Outlier
#print axioms selectedV7169FiniteTest
#print axioms selectedV7169Compare
#print axioms selectedV7169Unit
#print axioms selectedV7169Core
#print axioms selectedV7169Atlas
#print axioms selectedV7169Intrinsic
end
end KUOS.Architecture.QiC60KanV7169
