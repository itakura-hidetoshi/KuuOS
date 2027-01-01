import KUOS.Architecture.QiC60KanV7_248

/-! Singular windows, signed descent and relative page comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7243
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7241
open KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 3200000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex

local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply



variable {p q : ℕ}
local notation "τ" => swap233
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)
local notation "d" => boundary236 U
local notation "D₀" => boundary236 X₀


local notation "B₀" => basis231 (X := X₀)
local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ





section Windows
variable {A : Type}
def trace249 : ℕ → (ℕ → A) → List A
  | 0,_ => []
  | m+1,x => x 0 :: trace249 m (fun i => x (i+1))

def read249 (a : A) : List A → ℕ → A
  | [],_ => a
  | b::_,0 => b
  | _::l,i+1 => read249 a l i

theorem selectedV7249Read (a : A) (m : ℕ) (x : ℕ → A) :
    ∀ i, i < m → read249 a (trace249 m x) i = x i := by
  induction m generalizing x with
  | zero => intro i h; omega
  | succ m ih =>
    intro i h
    cases i with
    | zero => rfl
    | succ i => exact ih (fun j => x (j+1)) i (by omega)

theorem selectedV7249Alt (m : ℕ) (x : ℕ → A) (f : Fn248 A) :
    faces248 f (trace249 (m+1) x) =
      alt242 (m+1) (fun i => f (trace249 m (x ∘ skip242 i))) := by
  induction m generalizing x f with
  | zero => simp [trace249,faces248,alt242]
  | succ m ih =>
    rw [trace249,faces248,selectedV7242Next,ih (fun j => x (j+1)) (fun l => f (x 0::l))]
    have z : x ∘ skip242 0 = fun j => x (j+1) := by funext j; simp [skip242]
    rw [z]
    apply congrArg (fun v => f (trace249 (m+1) (fun j => x (j+1))) - v)
    apply selectedV7242Eq
    intro i _
    have e : (fun j => x (j+1)) ∘ skip242 i =
        fun j => x (skip242 (i+1) (j+1)) := by
      funext j
      simp only [Function.comp_apply,skip242,Nat.succ_lt_succ_iff]; split <;> rfl
    rw [e,trace249 (m+1) (x ∘ skip242 (i+1))]
    simp only [Function.comp_apply,skip242,Nat.zero_lt_succ,if_true]

abbrev Index249 (n : ℕ) := Fin (n+1)
def local249 (F : Co242 p) (s : Sim231 U n) (l : List (Index249 n)) :=
  win242 F s (read249 0 l)

theorem selectedV7249Eval (F : Co242 p) (s : Sim231 U n) (x : ℕ → Index249 n) :
    local249 F s (trace249 (p+1) x) = win242 F s x :=
  selectedV7242Win _ _ fun i h => selectedV7249Read _ _ _ i (by omega)

theorem selectedV7249Natural (F : Co242 p) (s : Sim231 U n)
    (θ : Index249 q → Index249 n) (x : ℕ → Index249 q) :
    local249 F (pack242 s θ) (trace249 (p+1) x) =
      local249 F s (trace249 (p+1) (θ ∘ x)) := by
  rw [selectedV7249Eval,selectedV7249Eval,win242,win242,
    selectedV7244Pack _ θ _ (fun i : Fin (p+1) => θ (x i.val)) rfl]

theorem selectedV7249Differential (F : Co242 p) (s : Sim231 U n) (x : ℕ → Index249 n) :
    faces248 (local249 F s) (trace249 (p+2) x) =
      local249 (del242 F) s (trace249 (p+2) x) := by
  rw [selectedV7249Alt,selectedV7249Eval,selectedV7242Del]
  exact selectedV7242Eq _ fun _ _ => selectedV7249Eval _ _ _

def label249 (e : Bool) (x : ℕ → Bool × Index249 n) :=
  fun i => (if e then !(x i).1 else (x i).1, (x i).2)
def signed249 (k : ℤ) (F : Co242 p) := turn243 F = k • F

theorem selectedV7249Deck (k : ℤ) (F : Co242 p) (h : signed249 k F)
    (s : Sim231 U n) (x : ℕ → Bool × Index249 n) :
    local249 F (deck233.hom.comp s) (trace249 (p+1) (Prod.snd ∘ label249 true x)) =
      k * local249 F s (trace249 (p+1) (Prod.snd ∘ x)) := by
  rw [selectedV7249Eval,selectedV7249Eval,← selectedV7243Window]
  unfold signed249 at h
  rw [h,win242,AddMonoidHom.smul_apply,zsmul_eq_mul]
  rfl

theorem selectedV7249Product (k j : ℤ) (F : Co242 p) (G : Co242 q)
    (h : signed249 k F) (g : signed249 j G) :
    signed249 (k*j) (aw242 F G) := by
  unfold signed249 at *
  rw [selectedV7243AW,h,g]
  apply selectedV7231Ext
  intro s
  rw [AddMonoidHom.smul_apply,zsmul_eq_mul,← selectedV7242Id,selectedV7242AW,
    ← selectedV7242Id (aw242 F G),selectedV7242AW]
  simp only [win242,AddMonoidHom.smul_apply,zsmul_eq_mul]
  ring

theorem selectedV7249Descend (F : closed242 p) (G : closed242 q)
    (h : anti246 F) (g : anti246 G) :
    ∃ W : Ch231 X₀ (p+q) →+ ℤ, (∀ c, W (D₀ (p+q) c) = 0) ∧
      W.comp (dn (p+q)) = aw242 F.val G.val := by
  apply selectedV7243Descend (prod242 F G)
  have e := selectedV7249Product (-1) (-1) F.val G.val
    (by unfold signed249; simpa [anti246] using h) (by unfold signed249; simpa [anti246] using g)
  unfold signed249 at e
  simpa [prod242] using e
end Windows

section Transport
variable {A E : Type} (u : A → E) (k : ℤ)
def intertwine249 (f : Fn248 A) (g : Fn248 E) :=
  ∀ l, g (l.map u) = k * f l

theorem selectedV7249Faces (f : Fn248 A) (g : Fn248 E) (h : intertwine249 u k f g) :
    intertwine249 u k (faces248 f) (faces248 g) := by
  intro l
  induction l generalizing f g with
  | nil => simp [faces248]
  | cons a l ih =>
    rw [List.map_cons,faces248,faces248,h l,
      ih (fun x => f (a::x)) (fun x => g (u a::x)) (fun x => h (a::x)),mul_sub]

theorem selectedV7249Diff (f : Fn248 A) (g : Fn248 E) (h : intertwine249 u k f g)
    (a : A) : intertwine249 u k (diff248 a f) (diff248 (u a) g) := by
  intro l
  induction l generalizing f g a with
  | nil => exact h []
  | cons b l ih =>
    rw [List.map_cons,diff248,diff248]
    apply ih (fun x => f (b::x) - f (a::x)) (fun x => g (u b::x) - g (u a::x))
    intro x
    rw [mul_sub,← h (b::x),← h (a::x),List.map_cons,List.map_cons]

theorem selectedV7249Norm (f : Fn248 A) (g : Fn248 E) (h : intertwine249 u k f g) :
    intertwine249 u k (norm248 f) (norm248 g) := by
  intro l
  cases l with
  | nil => exact h []
  | cons a l =>
    exact selectedV7249Diff u k (fun x => f (a::x)) (fun x => g (u a::x))
      (fun x => h (a::x)) a l

theorem selectedV7249Prism (P : Fn248 A → Fn248 A) (Q : Fn248 E → Fn248 E)
    (t : ∀ f g, intertwine249 u k f g → intertwine249 u k (P f) (Q g))
    (m : ℕ) (f : Fn248 A) (g : Fn248 E) (h : intertwine249 u k f g) :
    intertwine249 u k (prism248 P m f) (prism248 Q m g) := by
  induction m generalizing f g with
  | zero => intro l; simp [prism248]
  | succ m ih =>
    intro l
    cases l with
    | nil => simp [prism248]
    | cons a l =>
      have b : intertwine249 u k (fun x => f (a::x)) (fun x => g (u a::x)) :=
        fun x => h (a::x)
      have d := selectedV7249Faces u k _ _ (ih _ _ b) (a::l)
      have c := t _ _ b (a::l)
      have e := b (a::l)
      simp only [List.map_cons] at d c e
      simp only [List.map_cons,prism248,d,c,e,mul_sub]

theorem selectedV7249Flip (a : Bool) (l : List Bool) :
    variation248 (!a) (l.map Bool.not) = variation248 a l := by
  induction l generalizing a with
  | nil => rfl
  | cons b l ih => simp [variation248,ih]

theorem selectedV7249Skeleton (m : ℕ) (l : List Bool) :
    skeleton248 m (l.map Bool.not) ↔ skeleton248 m l := by
  constructor
  · rintro ⟨a,h⟩
    refine ⟨!a,?_⟩
    rw [← selectedV7249Flip, Bool.not_not]
    exact h
  · rintro ⟨a,h⟩
    exact ⟨!a,by rw [selectedV7249Flip]; exact h⟩
end Transport

section Relative
variable {M N : Type} [AddCommGroup M] [AddCommGroup N]
variable {S : Tower245 M} {T : Tower245 N}
variable (F : FilterMap245 S T) (G : FilterMap245 T S)

/-- A separate homotopy on each layer suffices. No global chain homotopy required. -/
def layer249 (i : ℤ) :=
  ∃ H : M → M, (∀ x, x ∈ S.level i → H x ∈ S.level i) ∧
    (∀ x, x ∈ S.level (i+1) → H x ∈ S.level (i+1)) ∧
    ∀ x, x ∈ S.level i →
      G.f (F.f x) - x - S.delta (H x) - H (S.delta x) ∈ S.level (i+1)

theorem selectedV7249Layer (i : ℤ) (h : layer249 F G i) (x : Page245 S 0 i) :
    pageMap245 G 0 i (pageMap245 F 0 i x) = x := by
  obtain ⟨H,a,b,c⟩ := h
  obtain ⟨v,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 S 0 i) x
  change pageClass245 S 0 i (onCycle245 G 0 i (onCycle245 F 0 i v)) = pageClass245 S 0 i v
  rw [← sub_eq_zero,← map_sub,selectedV7245Boundary]
  refine ⟨H v.val,S.lower (by omega : i-(0:ℕ) ≤ i) (a _ v.property.1),?_⟩
  change G.f (F.f v.val) - v.val - S.delta (H v.val) ∈ _
  have d := (S.level (i+1)).add_mem (c _ v.property.1)
    (b _ (S.lower (by omega : i+1 ≤ i+(0:ℕ)+1) v.property.2))
  rwa [sub_add_cancel] at d

theorem selectedV7249Initial (i : ℤ) (h : layer249 F G i) (g : layer249 G F i) :
    Function.Bijective (pageMap245 F 0 i) :=
  ⟨Function.LeftInverse.injective (selectedV7249Layer F G i h),
    Function.RightInverse.surjective (selectedV7249Layer G F i g)⟩

theorem selectedV7249Pages (h : ∀ i, layer249 F G i) (g : ∀ i, layer249 G F i) (r : ℕ) :
    ∃ e : ∀ i, Page245 S r i ≃+ Page245 T r i,
      (∀ i x, e i x = pageMap245 F r i x) ∧
      ∀ i x, pageD245 T r i (e i x) = e (i+r+1) (pageD245 S r i x) :=
  selectedV7246Comparison F 0 (fun i => selectedV7249Initial F G i (h i) (g i)) r (Nat.zero_le _)
end Relative

section Faces
def admissible249 (w : Metric248 n) (i : Chord248 n) :=
  proper248 i ∧ ∀ j, w.val j ≠ 0 → ¬interlace248 i j ∧ ¬interlace248 j i

def insert249 (w : Metric248 n) (i : Chord248 n) (h : admissible249 w i) (r : I) :
    Metric248 n :=
  ⟨fun j => if j = i then r else w.val j,by
    constructor
    · intro j a
      by_cases e : j = i
      · exact e.symm ▸ h.1
      exact w.property.1 j (by simpa [e] using a)
    intro j l a b
    by_cases e : j = i
    · subst j
      by_cases f : l = i
      · subst l; exact fun z => (lt_irrefl _) z.1
      exact (h.2 l (by simpa [f] using b)).1
    have c : w.val j ≠ 0 := by simpa [e] using a
    by_cases f : l = i
    · subst l; exact (h.2 j c).2
    exact w.property.2 j l c (by simpa [f] using b)⟩

theorem selectedV7249Rim (w : Metric248 n) (i : Chord248 n) (h : admissible249 w i) :
    (insert249 w i h 1).val i = 1 := by simp [insert249]

theorem selectedV7249Continuous (w : Metric248 n) (i : Chord248 n) (h : admissible249 w i) :
    Continuous (insert249 w i h) := by
  apply Continuous.subtype_mk
  apply continuous_pi
  intro j
  by_cases e : j = i
  · simp only [if_pos e]; exact continuous_id
  · simp only [if_neg e]; exact continuous_const

theorem selectedV7249Keep (w : Metric248 n) (i j : Chord248 n)
    (a : admissible249 w i) (b : admissible249 w j)
    (c : ¬ interlace248 i j) (d : ¬ interlace248 j i) (r : I) :
    admissible249 (insert249 w i a r) j := by
  refine ⟨b.1,?_⟩
  intro l e
  by_cases f : l = i
  · subst l; exact ⟨d,c⟩
  exact b.2 l (by simpa [insert249,f] using e)

theorem selectedV7249Glue (w : Metric248 n) (i j : Chord248 n)
    (a : admissible249 w i) (b : admissible249 w j)
    (c : ¬ interlace248 i j) (d : ¬ interlace248 j i) (e : i ≠ j) (r t : I) :
    insert249 (insert249 w i a r) j (selectedV7249Keep w i j a b c d r) t =
    insert249 (insert249 w j b t) i (selectedV7249Keep w j i b a d c t) r := by
  apply Subtype.ext
  funext l
  by_cases f : l = i
  · subst l; simp [insert249,e]
  simp [insert249,f]
end Faces

#print axioms selectedV7249Read
#print axioms selectedV7249Alt
#print axioms selectedV7249Eval
#print axioms selectedV7249Natural
#print axioms selectedV7249Differential
#print axioms selectedV7249Deck
#print axioms selectedV7249Product
#print axioms selectedV7249Descend
#print axioms selectedV7249Faces
#print axioms selectedV7249Diff
#print axioms selectedV7249Norm
#print axioms selectedV7249Prism
#print axioms selectedV7249Flip
#print axioms selectedV7249Skeleton
#print axioms selectedV7249Layer
#print axioms selectedV7249Initial
#print axioms selectedV7249Pages
#print axioms selectedV7249Rim
#print axioms selectedV7249Continuous
#print axioms selectedV7249Keep
#print axioms selectedV7249Glue
end
end KUOS.Architecture.QiC60KanV7249
