import KUOS.Architecture.QiC60KanV7_273

/-! Tailwise normalized bar splitting and relative obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7274
open KUOS.Architecture.QiC60KanV7273
open KUOS.Architecture.QiC60KanV7272
open KUOS.Architecture.QiC60KanV7271
open KUOS.Architecture.QiC60KanV7270
open KUOS.Architecture.QiC60KanV7269
open KUOS.Architecture.QiC60KanV7268
open KUOS.Architecture.QiC60KanV7267
open KUOS.Architecture.QiC60KanV7266
open KUOS.Architecture.QiC60KanV7265
open KUOS.Architecture.QiC60KanV7264
open KUOS.Architecture.QiC60KanV7263
open KUOS.Architecture.QiC60KanV7262
open KUOS.Architecture.QiC60KanV7261
open KUOS.Architecture.QiC60KanV7260
open KUOS.Architecture.QiC60KanV7259
open KUOS.Architecture.QiC60KanV7258
open KUOS.Architecture.QiC60KanV7257
open KUOS.Architecture.QiC60KanV7256
open KUOS.Architecture.QiC60KanV7255
open KUOS.Architecture.QiC60KanV7254
open KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7227
open CategoryTheory
set_option autoImplicit false
set_option maxHeartbeats 3200000
noncomputable section

open KUOS.Architecture.QiC60KanV7243 KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7238 KUOS.Architecture.QiC60KanV7230
local notation "U" => target231
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
variable {n : ℕ}


variable {m p q : ℕ} {k : ℤ}

open unitInterval

open KUOS.Architecture.QiC60KanV7239 KUOS.Architecture.QiC60KanV7223
open Homeomorph
local notation "J" => stdSimplexHomeomorphUnitInterval
local notation "M₀" => _root_.stdSimplex.map

open Topology

def tail274 (n : ℕ) (b : Labels252) : Labels252 := fun k => b (k+(n+1))

def set274 (n : ℕ) (b t : Labels252) : Labels252 :=
  fun i => if i ≤ n then b i else t (i-(n+1))

theorem selectedV7274Tail (n : ℕ) (b t : Labels252) :
    tail274 n (set274 n b t) = t := by
  funext k
  simp only [tail274,set274,if_neg (by omega : ¬ k+(n+1) ≤ n),Nat.add_sub_cancel]

theorem selectedV7274Skip (b : Labels252) (i : ℕ) (h : i < n+2) :
    tail274 n (b ∘ skip242 i) = tail274 (n+1) b := by
  funext k
  simp only [tail274,Function.comp_apply,skip242,if_neg (by omega : ¬ k+(n+1) < i)]
  rfl

theorem selectedV7274Set (b t : Labels252) (i : ℕ) (h : i < n+2) :
    set274 n (b ∘ skip242 i) t = set274 (n+1) b t ∘ skip242 i := by
  funext j
  simp only [set274,Function.comp_apply,skip242]
  split_ifs <;> first | rfl | omega | (congr 1; omega)

def reset274 (t : Labels252) (A : Mark262) : Mark262 :=
  fun n s g b => A n s g (set274 n b t)

def glue274 (F : Labels252 → Mark262) : Mark262 :=
  fun n s g b => F (tail274 n b) n s g b

theorem selectedV7274Reset (t : Labels252) (A : Mark262) :
    delta271 (reset274 t A) = reset274 t (delta271 A) := by
  funext j s g b
  cases j with
  | zero => rfl
  | succ j =>
    change diff262 (reset274 t A) s g b = diff262 A s g (set274 (j+1) b t)
    apply selectedV7242Eq
    intro i hi
    unfold reset274
    rw [selectedV7274Set b t i hi]

theorem selectedV7274Glue (F : Labels252 → Mark262) :
    delta271 (glue274 F) = glue274 (fun t => delta271 (F t)) := by
  funext j s g b
  cases j with
  | zero => rfl
  | succ j =>
    change diff262 (glue274 F) s g b = diff262 (F (tail274 (j+1) b)) s g b
    apply selectedV7242Eq
    intro i hi
    unfold glue274
    rw [selectedV7274Skip b i hi]

theorem selectedV7274Hidden (t : Labels252) (A : Mark262) (a : hidden272 A) :
    hidden272 (reset274 t A) := by
  rintro n s g b ⟨L,d,e⟩
  refine a _ _ _ _ ⟨L,d,?_⟩
  intro i
  rw [e,set274,if_pos (by omega : i.val ≤ n)]

theorem selectedV7274Defect (t : Labels252) (c : ℕ → ℤ) :
    reset274 t (defect273 c) = defect273 c := by
  funext n s g b
  unfold reset274 defect273 inflate273
  apply congrArg (form273 c)
  apply selectedV7251TraceEq
  intro i hi
  rw [code273,code273,set274,if_pos (by omega : i ≤ n)]

abbrev Family274 := Labels252 → ℕ → ℤ

def bar274 (c : Family274) := glue274 (fun t => defect273 (c t))

def coeff274 (A : Mark262) : Family274 := fun t => extract273 (reset274 t A)

theorem selectedV7274Read (t : Labels252) (c : Family274) :
    reset274 t (bar274 c) = defect273 (c t) := by
  funext n s g b
  unfold reset274 bar274 glue274
  rw [selectedV7274Tail]
  exact congrFun (congrFun (congrFun (congrFun (selectedV7274Defect t (c t)) n) s) g) b

theorem selectedV7274Left (c : Family274) (h : ∀ t, c t 0 = 0) :
    coeff274 (bar274 c) = c := by
  funext t
  rw [coeff274,selectedV7274Read,selectedV7273Left _ (h t)]

theorem selectedV7274Extend (c : Family274) (h : ∀ t, c t 0 = 0) :
    hidden272 (bar274 c) := by
  intro n s g b a
  exact selectedV7273Hidden _ (h (tail274 n b)) n s g b a

theorem selectedV7274Chain (c : Family274) :
    delta271 (bar274 c) = bar274 (fun t => next273 (c t)) := by
  simp only [bar274,selectedV7274Glue,selectedV7273Chain]

theorem selectedV7274Extract (A : Mark262) :
    coeff274 (delta271 A) = fun t => next273 (coeff274 A t) := by
  funext t
  rw [coeff274,← selectedV7274Reset,selectedV7273Extract]
  rfl

def project274 (A : Mark262) := bar274 (coeff274 A)

theorem selectedV7274Project (A : Mark262) :
    hidden272 (project274 A) ∧ project274 (project274 A) = project274 A ∧
    project274 (delta271 A) = delta271 (project274 A) ∧
    coeff274 (A - project274 A) = 0 := by
  have e := selectedV7274Left (coeff274 A) (fun _ => rfl)
  refine ⟨selectedV7274Extend (coeff274 A) (fun _ => rfl),?_,?_,?_⟩
  · unfold project274
    rw [e]
  · unfold project274
    rw [selectedV7274Extract,selectedV7274Chain]
  funext t
  change extract273 (reset274 t A - reset274 t (project274 A)) = (0 : ℕ → ℤ)
  rw [selectedV7273Subtract]
  change coeff274 A t - coeff274 (bar274 (coeff274 A)) t = _
  rw [e,sub_self]

def empty274 : Labels252 := fun _ => false

theorem selectedV7274Old (A : Mark262) : coeff274 A empty274 = extract273 A := by
  have e : sample273 (reset274 empty274 A) = sample273 A := by
    funext l
    cases l with
    | nil => rfl
    | cons a l =>
      have d : set274 l.length empty274 empty274 = empty274 := by
        funext i
        simp [set274,empty274]
      change A _ _ _ (set274 l.length empty274 empty274) = _
      rw [d]
      rfl
  funext n
  cases n with
  | zero => rfl
  | succ n => rw [coeff274,extract273,e]; rfl

def family274 (j : ℕ) (a : Labels252 → ℤ) :=
  bar274 (fun t => spike273 (2*j+2) (a t))

theorem selectedV7274Closed (j : ℕ) (a : Labels252 → ℤ) :
    hidden272 (family274 j a) ∧ delta271 (family274 j a) = 0 := by
  refine ⟨selectedV7274Extend _ (fun t => by simp [spike273]),?_⟩
  unfold family274 bar274
  rw [selectedV7274Glue]
  simp only [selectedV7273Closed]
  rfl

theorem selectedV7274Exact (j : ℕ) (a : Labels252 → ℤ) :
    (∃ A, delta271 A = family274 j a) ↔ ∀ t, 2 ∣ a t := by
  constructor
  · rintro ⟨A,e⟩ t
    have h := selectedV7273Necessary (reset274 t A) j
    rw [selectedV7274Reset,e,family274,selectedV7274Read,
      selectedV7273Detect _ (by simp [spike273])] at h
    exact ⟨norm248 (sample273 (reset274 t A)) (zig273 false (2*j+1)),by simpa [spike273] using h⟩
  intro h
  choose B _ e using fun t => (selectedV7273Order j (a t)).mpr (h t)
  refine ⟨glue274 B,?_⟩
  rw [selectedV7274Glue]
  simp only [e]
  rfl

theorem selectedV7274Residual (j : ℕ) :
    ∃ A, hidden272 A ∧ extract273 A = 0 ∧ delta271 A = 0 ∧
      (∀ n s g b, n ≠ 2*j+2 → A n s g b = 0) ∧ ¬ ∃ B, delta271 B = A := by
  let a : Labels252 → ℤ := fun t => if t 0 then 1 else 0
  obtain ⟨h,d⟩ := selectedV7274Closed j a
  refine ⟨family274 j a,h,?_,d,?_,?_⟩
  · rw [← selectedV7274Old,family274,selectedV7274Left _ (fun _ => by simp [spike273])]
    funext i
    simp [spike273,a,empty274]
  · intro n s g b e
    simp [family274,bar274,glue274,defect273,inflate273,form273,spike273,selectedV7250Trace,e]
  intro e
  have k := (selectedV7274Exact j a).mp e (fun _ => true)
  norm_num [a] at k

def prism274 (k : ℕ) (f : Fn248 Bool) := prism248 norm248 k f

theorem selectedV7274Invariant (k : ℕ) (f : Fn248 Bool) (h : invariant273 f) :
    invariant273 (prism274 k f) := by
  have a : intertwine249 Bool.not 1 f f := fun l => by rw [h,one_mul]
  intro l
  exact (selectedV7249Prism Bool.not 1 norm248 norm248 (selectedV7249Norm Bool.not 1)
    k f f a l).trans (one_mul _)

def hom274 (f : Fn248 Bool) : Mark262 :=
  fun n => inflate273 (prism274 n f) n

theorem selectedV7274Homotopy (f : Fn248 Bool) (h : invariant273 f) :
    hom274 (faces248 f) + delta271 (hom274 f) = inflate273 f - inflate273 (norm248 f) := by
  funext j s g b
  cases j with
  | zero =>
    change (0 : ℤ) + 0 = f (trace249 1 _) - norm248 f (trace249 1 _)
    simp [trace249,norm248,diff248]
  | succ j =>
    obtain ⟨L,p⟩ := selectedV7272Lift g
    have d : invariant273 (faces248 f) := by
      have a : intertwine249 Bool.not 1 f f := fun l => by rw [h,one_mul]
      intro l
      exact (selectedV7249Faces Bool.not 1 f f a l).trans (one_mul _)
    change inflate273 (prism274 (j+1) (faces248 f)) (j+1) s g b +
      diff262 (inflate273 (prism274 j f)) s g b =
      inflate273 f (j+1) s g b - inflate273 (norm248 f) (j+1) s g b
    rw [selectedV7273Lift _ (selectedV7274Invariant _ _ d) _ _ _ L p,
      selectedV7273Diff _ (selectedV7274Invariant _ _ h) _ _ _ L p,
      selectedV7273Lift _ h _ _ _ L p,selectedV7273Lift _ (selectedV7273Normalize _ h) _ _ _ L p]
    exact selectedV7248Normalize (j+1) f _ (selectedV7250Trace _ _)

local notation "Y₂" => Above272 U

def sub274 (f : Fin (m+1) → Fin (n+1)) (b : Labels252) :=
  set274 m (fun i => b (f (ix242 m i)).val) (tail274 n b)

theorem selectedV7274Sub (s : Sim231 Y₂ n) (t : Labels252) (f : Fin (m+1) → Fin (n+1)) :
    sub274 f (labels272 s t) =
      labels272 (s.comp ⟨M₀ f,_root_.stdSimplex.continuous_map _⟩) t := by
  have d : tail274 n (labels272 s t) = t :=
    selectedV7274Tail n (fun i => bit272 (s (_root_.stdSimplex.vertex (ix242 n i))).2) t
  funext i
  rw [sub274,d,set274]
  by_cases h : i ≤ m
  · rw [if_pos h,selectedV7272Label]
    conv_rhs => rw [labels272,if_pos h]
    change _ = bit272 (s (M₀ f (_root_.stdSimplex.vertex (ix242 m i)))).2
    rw [_root_.stdSimplex.map_vertex]
  rw [if_neg h,labels272,if_neg h]

def cup274 (p q : ℕ) (A B : Mark262) : Mark262 := fun j =>
  if e : j = p+q then e.symm ▸
    (fun (s : Sim231 U (p+q)) (g : C(D (p+q),Real252)) (b : Labels252) =>
      A p (s.comp (front269 p q)) (g.comp (front269 p q))
        (sub274 (fun i : Fin (p+1) => ix242 (p+q) i.val) b) *
      B q (s.comp (back269 p q)) (g.comp (back269 p q))
        (sub274 (fun i : Fin (q+1) => ix242 (p+q) (p+i.val)) b))
  else 0

theorem selectedV7274Cup (t : Labels252) (p q : ℕ) (A B : Mark262) :
    read272 t (cup274 p q A B) = aw273 p q (read272 t A) (read272 t B) := by
  funext j
  apply selectedV7231Ext
  intro s
  rw [selectedV7272ReadBasis]
  by_cases h : j = p+q
  · subst j
    rw [selectedV7273Product,selectedV7272ReadBasis,selectedV7272ReadBasis,cup274,dif_pos rfl]
    simp only [record272,selectedV7274Sub]
    rfl
  simp [cup274,aw273,h]

theorem selectedV7274Ideal (p q : ℕ) (A B : Mark262) (h : hidden272 A ∨ hidden272 B) :
    hidden272 (cup274 p q A B) := by
  rw [selectedV7272Kernel]
  intro t
  rw [selectedV7274Cup]
  funext j
  apply selectedV7231Ext
  intro s
  by_cases d : j = p+q
  · subst j
    rw [selectedV7273Product]
    rcases h with h|h <;> simp [(selectedV7272Kernel _).mp h t]
  simp [aw273,d]

theorem selectedV7274Filtered (i : ℤ) (p q : ℕ) (A B : Mark262)
    (h : markedRel262 i A ∨ markedRel262 i B) : markedRel262 i (cup274 p q A B) := by
  intro j s g b k hk d
  by_cases e : j = p+q
  · subst j
    rw [cup274,dif_pos rfl]
    change A p (s.comp (front269 p q)) (g.comp (front269 p q))
      (sub274 (fun i : Fin (p+1) => ix242 (p+q) i.val) b) *
      B q (s.comp (back269 p q)) (g.comp (back269 p q))
      (sub274 (fun i : Fin (q+1) => ix242 (p+q) (p+i.val)) b) = 0
    rcases h with h|h
    · rw [h p _ (g.comp (front269 p q)) _ k hk (fun _ ⟨z,hz⟩ => d ⟨front269 p q z,hz⟩),zero_mul]
    rw [h q _ (g.comp (back269 p q)) _ k hk (fun _ ⟨z,hz⟩ => d ⟨back269 p q z,hz⟩),mul_zero]
  rw [cup274,dif_neg e]
  rfl

attribute [local instance] group270 vertexGroup270 ring270 vertexRing270

def stable274 {R : Type} [Ring R] (act : Map259 → R →+* R) : Subring R where
  carrier := {x | ∀ f g : Map259, f.bot = g.bot → act f x = act g x}
  zero_mem' := by intro f g _; simp
  one_mem' := by intro f g _; simp
  add_mem' := by
    intro x y a b f g e
    rw [map_add,map_add,a f g e,b f g e]
  mul_mem' := by
    intro x y a b f g e
    rw [map_mul,map_mul,a f g e,b f g e]
  neg_mem' := by
    intro x a f g e
    rw [map_neg,map_neg,a f g e]

theorem selectedV7274Stable {R : Type} [Ring R] (act : Map259 → R →+* R)
    (comp : ∀ f g, act (compose259 f g) = (act g).comp (act f))
    (u : Map259) {x : R} (h : x ∈ stable274 act) : act u x ∈ stable274 act := by
  intro f g e
  have d := h (compose259 u f) (compose259 u g) (congrArg (fun v => u.bot.comp v) e)
  rw [comp,comp] at d
  exact d

theorem selectedV7274Transport (f : Map259) (x : Total270) :
    vertexAction270 f (comparison270 x) = comparison270 (action270 f x) :=
  selectedV7270Natural f x

theorem selectedV7274StableIff (x : Total270) :
    comparison270 x ∈ stable274 vertexAction270 ↔ x ∈ stable274 action270 := by
  constructor
  · intro h f g e
    apply comparison270.injective
    rw [← selectedV7274Transport,← selectedV7274Transport]
    exact h f g e
  intro h f g e
  rw [selectedV7274Transport,selectedV7274Transport,h f g e]

def iso274 : stable274 action270 ≃+* stable274 vertexAction270 where
  toFun x := ⟨comparison270 x.val,(selectedV7274StableIff _).mpr x.property⟩
  invFun y := ⟨comparison270.symm y.val,(selectedV7274StableIff _).mp (by
    rw [RingEquiv.apply_symm_apply]; exact y.property)⟩
  left_inv x := Subtype.ext (comparison270.symm_apply_apply x.val)
  right_inv y := Subtype.ext (comparison270.apply_symm_apply y.val)
  map_mul' x y := Subtype.ext (map_mul comparison270 x.val y.val)
  map_add' x y := Subtype.ext (map_add comparison270 x.val y.val)

theorem selectedV7274Natural (f g : Map259) (e : f.bot = g.bot) (x : stable274 action270) :
    iso274 ⟨action270 f x.val,selectedV7274Stable _ selectedV7271Compose f x.property⟩ =
    ⟨vertexAction270 g (iso274 x).val,
      selectedV7274Stable _ selectedV7271VertexComp g (iso274 x).property⟩ := by
  apply Subtype.ext
  change comparison270 (action270 f x.val) = vertexAction270 g (comparison270 x.val)
  rw [selectedV7274Transport,x.property f g e]

section Higher
variable {Z : Type} [TopologicalSpace Z]

inductive Blend274 (Z : Type) [TopologicalSpace Z] (ι : Type) where
  | leaf (i : ι)
  | node (t : C(Z,I)) (a b : Blend274 Z ι)

variable {ι : Type}

def blend274 (F : ι → C(Z,Metric248 n)) : Blend274 Z ι → C(Z,Metric248 n)
  | .leaf i => F i
  | .node t a b => (join272 (blend274 F a) (blend274 F b)).comp
      ⟨fun z => (z,t z),continuous_id.prodMk t.continuous⟩

theorem selectedV7274Blend (F : ι → C(Z,Metric248 n)) (z : Z) (v : Metric248 n)
    (e : ∀ i, F i z = v) (a : Blend274 Z ι) : blend274 F a z = v := by
  induction a with
  | leaf i => exact e i
  | node t a b l r =>
    exact ((selectedV7272Join _ _ z).2.2 (l.trans r.symm) (t z)).trans l

theorem selectedV7274Higher (F : ι → C(Z,Metric248 n)) (a b : Blend274 Z ι) :
    ∃ H : C(Z × I,Metric248 n),
      (∀ z, H (z,0) = blend274 F a z ∧ H (z,1) = blend274 F b z) ∧
      ∀ z v, (∀ i, F i z = v) → ∀ t, H (z,t) = v := by
  refine ⟨join272 (blend274 F a) (blend274 F b),fun z => ⟨(selectedV7272Join _ _ z).1,
    (selectedV7272Join _ _ z).2.1⟩,?_⟩
  intro z v e t
  have l := selectedV7274Blend F z v e a
  have r := selectedV7274Blend F z v e b
  exact ((selectedV7272Join _ _ z).2.2 (l.trans r.symm) t).trans l

theorem selectedV7274Trees (k : ℕ) (u : Tree254 (Rim248 m) n)
    (v : ι → Tree254 (Rim248 m) n) (a : ∀ i, Relation.ReflTransGen Sub262 u (v i))
    (F : ι → C(Metric248 m × Cube271 k,Metric248 n))
    (d : ∀ i (x : Rim248 m) z, F i (x.val,z) = eval254 (v i) x)
    (b : Blend274 (Metric248 m × Cube271 k) ι) (x : Rim248 m) (z : Cube271 k) :
    blend274 F b (x.val,z) = eval254 u x :=
  selectedV7274Blend F _ _ (fun i => (d i x z).trans
    (congrFun (selectedV7262Sub (a i)).symm x)) b
end Higher

def turn274 : Map259 := ⟨ContinuousMap.id _,deck233.hom,fun _ => rfl,fun _ => rfl⟩

theorem selectedV7274Deck (x : Total270) :
    x ∈ stable274 action270 ↔ action270 turn274 x = x := by
  constructor
  · intro a
    have d := a turn274 id259 rfl
    rw [selectedV7271Identity] at d
    exact d
  intro a f g e
  rcases selectedV7272Choices f g e with h|h
  · have d : f = g := by cases f; cases g; simp only [Map259.mk.injEq]; exact ⟨e,h⟩
    rw [d]
  have d : f = compose259 turn274 g := by
    cases f; cases g
    unfold compose259
    rw [Map259.mk.injEq]
    exact ⟨e,h⟩
  rw [d,selectedV7271Compose,RingHom.comp_apply,a]

theorem selectedV7274Ordinary (x : L266 false n) :
    put270 (false,n) x ∈ stable274 action270 := by
  intro f g e
  change pullTotal270 f (put270 (false,n) x) = pullTotal270 g (put270 (false,n) x)
  rw [selectedV7270Pull,selectedV7270Pull]
  exact congrArg (put270 (false,n)) (selectedV7272Ordinary f g e x)

theorem selectedV7274Signed (x : L266 true n) :
    put270 (true,n) x ∈ stable274 action270 ↔
      put270 (true,n) x + put270 (true,n) x = 0 := by
  rw [selectedV7274Deck]
  have e : pull266 turn274 x = -x :=
    (selectedV7272Signed turn274 id259 rfl x).trans (congrArg Neg.neg (selectedV7271Id x))
  change pullTotal270 turn274 (put270 (true,n) x) = _ ↔ _
  rw [selectedV7270Pull]
  have h := congrArg (put270 (true,n)) e
  rw [map_neg] at h
  exact (congrArg (fun y => y = put270 (true,n) x) h).to_iff.trans neg_eq_iff_add_eq_zero

theorem selectedV7274Difference (j : ℕ) (a b : Labels252 → ℤ) :
    family274 j a - family274 j b = family274 j (fun t => a t - b t) := by
  funext n s g l
  simp only [family274,bar274,glue274,defect273,inflate273,form273,spike273,Pi.sub_apply]
  split_ifs <;> first | rfl | exact (sub_self _).symm | exact sub_self _

theorem selectedV7274Parity (j : ℕ) (a b : Labels252 → ℤ) :
    (∃ B, hidden272 B ∧ delta271 B = family274 j a - family274 j b) ↔
      ∀ t, 2 ∣ a t - b t := by
  rw [selectedV7274Difference]
  constructor
  · rintro ⟨B,_,e⟩
    exact (selectedV7274Exact j (fun t => a t - b t)).mp ⟨B,e⟩
  intro h
  choose B d e using fun t => (selectedV7273Order j (a t - b t)).mpr (h t)
  refine ⟨glue274 B,fun n s g l u => d (tail274 n l) n s g l u,?_⟩
  rw [selectedV7274Glue]
  simp only [e]
  rfl

theorem selectedV7274Independent (j : ℕ) (a b : Labels252 → Bool) :
    (∃ B, hidden272 B ∧ delta271 B =
      family274 j (fun t => if a t then 1 else 0) -
      family274 j (fun t => if b t then 1 else 0)) ↔ a = b := by
  rw [selectedV7274Parity]
  constructor
  · intro h
    funext t
    specialize h t
    cases u : a t <;> cases v : b t <;> first | rfl | norm_num [u,v] at h
  rintro rfl t
  simp
#print axioms selectedV7274Tail
#print axioms selectedV7274Skip
#print axioms selectedV7274Set
#print axioms selectedV7274Reset
#print axioms selectedV7274Glue
#print axioms selectedV7274Hidden
#print axioms selectedV7274Defect
#print axioms selectedV7274Read
#print axioms selectedV7274Left
#print axioms selectedV7274Extend
#print axioms selectedV7274Chain
#print axioms selectedV7274Extract
#print axioms selectedV7274Project
#print axioms selectedV7274Old
#print axioms selectedV7274Closed
#print axioms selectedV7274Exact
#print axioms selectedV7274Residual
#print axioms selectedV7274Invariant
#print axioms selectedV7274Homotopy
#print axioms selectedV7274Sub
#print axioms selectedV7274Cup
#print axioms selectedV7274Ideal
#print axioms selectedV7274Filtered
#print axioms selectedV7274Stable
#print axioms selectedV7274Transport
#print axioms selectedV7274StableIff
#print axioms selectedV7274Natural
#print axioms selectedV7274Blend
#print axioms selectedV7274Higher
#print axioms selectedV7274Trees
#print axioms selectedV7274Deck
#print axioms selectedV7274Ordinary
#print axioms selectedV7274Signed
#print axioms selectedV7274Difference
#print axioms selectedV7274Parity
#print axioms selectedV7274Independent
end
end KUOS.Architecture.QiC60KanV7274
