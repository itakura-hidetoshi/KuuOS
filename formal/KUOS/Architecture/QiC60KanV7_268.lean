import KUOS.Architecture.QiC60KanV7_267

/-! Cell attachment, restriction kernels, local products and coherent families.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7268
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

section Geometry
variable {b : Labels252} {S : Set Real252}

def top268 (b : Labels252) (n : ℕ) :=
  ¬ Set.range (chart252 (n+1) b) ⊆ layer252 n

theorem selectedV7268Boundary (a : top268 b n) (x : D (n+1)) :
    chart252 (n+1) b x ∈ layer252 n ↔ ∃ i, x.val i = 0 := by
  refine ⟨?_,selectedV7262Face b x⟩
  intro h
  by_contra e
  apply a
  apply (selectedV7252Level n (n+1) b).mpr
  have pos (i : ℕ) : 0 < x.val (ix242 (n+1) i) :=
    lt_of_le_of_ne (x.property.1 _) (fun v => e ⟨_,v.symm⟩)
  change skeleton248 n ((weighted251 (trace249 (n+1+1) b)
    (fun i => x.val (ix242 (n+1) i))).map Prod.fst) at h
  rwa [selectedV7251Support,selectedV7251Interior _ _ pos] at h

abbrev W268 (S : Set Real252) (n : ℕ) := ↥(S ∩ layer252 n : Set Real252)
abbrev T268 (S : Set Real252) (b : Labels252) (n : ℕ) := Tube267 b S (n+1)

def old268 (x : W268 S n) : W268 S (n+1) :=
  ⟨x.val,x.property.1,selectedV7261Mono (Nat.le_succ n) x.property.2⟩

def cell268 (x : T268 S b n) := chart252 (n+1) b x.val.val

def addHead268 (x : ℝ) (v : ℕ → ℝ) : ℕ → ℝ
  | 0 => x + v 0
  | i+1 => v (i+1)

def shift268 (v : ℕ → ℝ) : ℕ → ℝ
  | 0 => 0
  | i+1 => v i

def bins268 (a : Bool) : Word251 → ℕ → ℝ
  | [] => fun _ => 0
  | (b,x)::l =>
    let w := addHead268 x (bins268 b l)
    if a = b then w else shift268 w

theorem selectedV7268Join (l : Word251) (b : Bool) (x y : ℝ) (t : Word251) (a : Bool) :
    bins268 a (l ++ (b,x)::(b,y)::t) = bins268 a (l ++ (b,x+y)::t) := by
  induction l generalizing a with
  | nil =>
    have e : addHead268 x (addHead268 y (bins268 b t)) = addHead268 (x+y) (bins268 b t) := by
      funext i
      cases i <;> simp [addHead268,add_assoc]
    simp only [List.nil_append,bins268,if_true,e]
  | cons z l ih =>
    obtain ⟨c,r⟩ := z
    simp only [List.cons_append,bins268,ih c]

theorem selectedV7268Flip (l : Word251) (a : Bool) :
    bins268 (!a) (l.map (Prod.map Bool.not id)) = bins268 a l := by
  induction l generalizing a with
  | nil => rfl
  | cons z l ih =>
    obtain ⟨b,x⟩ := z
    simp [bins268,ih b]

def first268 : Word251 → Bool
  | [] => false
  | (a,_)::_ => a

def read268 : Bar251 → ℕ → ℝ :=
  Quot.lift (fun l => bins268 (first268 l) l) (by
    intro u v h
    cases h with
    | join l b x y t =>
      refine (selectedV7268Join l b x y t (first268 (l ++ (b,x)::(b,y)::t))).trans ?_
      cases l with
      | nil => rfl
      | cons z l => obtain ⟨c,r⟩ := z; rfl
    | flip =>
      cases v with
      | nil => rfl
      | cons z l =>
        obtain ⟨b,x⟩ := z
        exact selectedV7268Flip ((b,x)::l) b)

def alternating268 (b : Labels252) := ∀ i, b i ≠ b (i+1)

theorem selectedV7268Top (a : alternating268 b) : top268 b n := by
  have count (j : ℕ) (c : Labels252) (h : alternating268 c) (v : Bool) (e : v ≠ c 0) :
      variation248 v (trace249 j c) = j := by
    induction j generalizing c v with
    | zero => rfl
    | succ j ih =>
      rw [trace249,variation248,if_neg e,ih (fun i => c (i+1)) (fun i => h (i+1)) _ (h 0)]
      omega
  intro t
  obtain ⟨v,z⟩ := (selectedV7252Level n (n+1) b).mp t
  rw [trace249,variation248,count (n+1) (fun i => b (i+1)) (fun i => a (i+1)) _ (a 0)] at z
  omega

theorem selectedV7268Decode (j : ℕ) (b : Labels252) (a : alternating268 b)
    (w : ℕ → ℝ) (h : ∀ i, 0 < w i) :
    ∀ i, i < j → bins268 (b 0) (weighted251 (trace249 j b) w) i = w i := by
  induction j generalizing b w with
  | zero => intro i e; omega
  | succ j ih =>
    let c := fun i => b (i+1)
    let v := fun i => w (i+1)
    let l := weighted251 (trace249 j c) v
    have d : bins268 (b 0) l = shift268 (bins268 (c 0) l) := by
      unfold l
      cases j with
      | zero => funext i; cases i <;> rfl
      | succ j =>
        have ne : b 0 ≠ c 0 := a 0
        simp only [trace249,weighted251,if_pos (show 0 < v 0 from h 1),bins268,if_neg ne,if_true]
    intro i e
    rw [trace249,weighted251]
    change bins268 (b 0) (if 0 < w 0 then (b 0,w 0)::l else l) i = _
    simp only [if_pos (h 0),bins268,if_true,d]
    cases i with
    | zero => exact add_zero _
    | succ i => exact ih c (fun k => a (k+1)) v (fun k => h (k+1)) i (by omega)

theorem selectedV7268Read (a : alternating268 b) (x : D n) (h : ∀ i, 0 < x.val i)
    (i : Fin (n+1)) : read268 (baseMap251 n b x) i.val = x.val i := by
  let w := fun j => x.val (ix242 n j)
  have e : first268 (weighted251 (trace249 (n+1) b) w) = b 0 := by
    simp only [trace249,weighted251,if_pos (show 0 < w 0 from h _),first268]
  change bins268 (first268 (weighted251 (trace249 (n+1) b) w))
    (weighted251 (trace249 (n+1) b) w) i.val = _
  rw [e,selectedV7268Decode _ b a w (fun _ => h _) _ i.isLt]
  exact congrArg x.val (show ix242 n i.val = i from Fin.ext (min_eq_left (Nat.le_of_lt_succ i.isLt)))

theorem selectedV7268Unique (a : alternating268 b) (x y : T268 S b n)
    (u : cell268 x ∉ layer252 n) (e : cell268 x = cell268 y) : x = y := by
  have pos (z : T268 S b n) (d : cell268 z ∉ layer252 n) (i : Fin (n+1+1)) :
      0 < z.val.val.val i :=
    lt_of_le_of_ne (z.val.val.property.1 i)
      (fun h => d (selectedV7262Face b _ ⟨i,h.symm⟩))
  have v : cell268 y ∉ layer252 n := e ▸ u
  have eq : baseMap251 (n+1) b x.val.val = baseMap251 (n+1) b y.val.val :=
    congrArg (fun z : Real252 => z.val) e
  apply Subtype.ext
  apply Subtype.ext
  apply Subtype.ext
  funext i
  rw [← selectedV7268Read a _ (pos x u) i,← selectedV7268Read a _ (pos y v) i,eq]

structure Attach268 (S : Set Real252) (n : ℕ) where
  label : Labels252
  alternating : alternating268 label
  inside : ∀ x : T268 S label n, cell268 x ∈ S
  cover : ∀ z : W268 S (n+1), z.val ∉ layer252 n →
    ∃ x : T268 S label n, cell268 x = z.val
  finalOpen : ∀ V : Set (W268 S (n+1)), IsOpen (old268 ⁻¹' V) →
    IsOpen ((fun x : T268 S label n =>
      (⟨cell268 x,inside x,selectedV7261Bound _ _ _⟩ : W268 S (n+1))) ⁻¹' V) → IsOpen V

variable (A : Attach268 S n)

def enter268 (x : T268 S A.label n) : W268 S (n+1) :=
  ⟨cell268 x,A.inside x,selectedV7261Bound _ _ _⟩

def arc268 : C(T268 S A.label n × I,W268 S (n+1)) :=
  ⟨fun z => enter268 A (slide267 z),by
    apply Continuous.subtype_mk
    exact (selectedV7252Continuous _ _).comp (continuous_subtype_val.comp
      (continuous_subtype_val.comp (selectedV7267Slide A.label S (n+1))))⟩

theorem selectedV7268Fixed (x : T268 S A.label n) (h : cell268 x ∈ layer252 n) (t : I) :
    arc268 A (x,t) = enter268 A x :=
  congrArg (enter268 A) (selectedV7267Seam x ((selectedV7268Boundary (selectedV7268Top A.alternating) _).mp h) t)

abbrev Chart268 := W268 S n ⊕ T268 S A.label n

def project268 : Chart268 A → W268 S (n+1) := Sum.elim old268 (enter268 A)

theorem selectedV7268Onto : Function.Surjective (project268 A) := by
  intro z
  by_cases e : z.val ∈ layer252 n
  · exact ⟨.inl ⟨z.val,z.property.1,e⟩,Subtype.ext rfl⟩
  obtain ⟨x,h⟩ := A.cover z e
  exact ⟨.inr x,Subtype.ext h⟩

def paths268 : C(Chart268 A,C(I,W268 S (n+1))) :=
  ⟨Sum.elim (fun x => ContinuousMap.const I (old268 x)) (arc268 A).curry,by
    have c : Continuous (old268 (S := S) (n := n)) :=
      continuous_subtype_val.subtype_mk _
    let f : C(W268 S n × I,W268 S (n+1)) := ⟨fun z => old268 z.1,c.comp continuous_fst⟩
    exact f.curry.continuous.sumElim (arc268 A).curry.continuous⟩

theorem selectedV7268Fix (x : Chart268 A) (h : (project268 A x).val ∈ layer252 n) (t : I) :
    paths268 A x t = project268 A x := by
  cases x with
  | inl => rfl
  | inr x => exact selectedV7268Fixed A x h t

theorem selectedV7268Overlap (x y : Chart268 A) (e : project268 A x = project268 A y) (t : I) :
    paths268 A x t = paths268 A y t := by
  by_cases h : (project268 A x).val ∈ layer252 n
  · rw [selectedV7268Fix A x h,selectedV7268Fix A y (e ▸ h),e]
  cases x with
  | inl x => exact False.elim (h x.property.2)
  | inr x =>
    cases y with
    | inl y => exact False.elim (h (by rw [e]; exact y.property.2))
    | inr y =>
      have d := selectedV7268Unique A.alternating x y h (congrArg Subtype.val e)
      rw [d]

def atlas268 (p j : ℕ) (B : Attach268 S (p+j)) : Atlas267 S p j where
  X := Chart268 B
  q := project268 B
  onto := selectedV7268Onto B
  finalOpen := by
    intro V h
    exact B.finalOpen V (h.preimage continuous_inl) (h.preimage continuous_inr)
  path := (paths268 B).uncurry
  overlap := selectedV7268Overlap B
  start := by
    rintro (x|x)
    · rfl
    exact congrArg (enter268 B) (selectedV7267Tube x).1
  stop := by
    rintro (x|x)
    · exact x.property.2
    exact (selectedV7267Tube x).2.1.2
  fixed := selectedV7268Fix B

theorem selectedV7268Global (o : IsOpen S) (h : layer252 p ⊆ S)
    (B : ∀ j, Attach268 S (p+j)) :
    ∃ K : C(↥S × I,↥S), (∀ z, K (z,0) = z ∧ (K (z,1)).val ∈ layer252 p) ∧
      ∀ z : S, z.val ∈ layer252 p → ∀ t, K (z,t) = z :=
  selectedV7267Descent o h (fun j => atlas268 p j (B j))
end Geometry

section Restriction
open Classical

def keep268 (A : Mark262) : Mark262 :=
  fun j s g b => if tight266 g b then A j s g b else 0

def invisible268 (A : Mark262) := ∀ j s (g : C(D j,Real252)) b,
  tight266 g b → A j s g b = 0

theorem selectedV7268Keep (A : Mark262) (s : Sim231 U n) {g : C(D n,Real252)}
    {b : Labels252} (h : tight266 g b) : keep268 A n s g b = A n s g b :=
  if_pos h

theorem selectedV7268Sample (A : Mark262) : sample262 (keep268 A) = sample262 A := by
  funext n s b
  exact selectedV7268Keep A s ⟨selectedV7264Chart n b,selectedV7266Reverse n b⟩

theorem selectedV7268Project (A : Mark262) : keep268 (keep268 A) = keep268 A := by
  funext n s g b
  by_cases h : tight266 g b <;> simp [keep268,h]

theorem selectedV7268Diff (A : Mark262) (s : Sim231 U (n+1))
    {g : C(D (n+1),Real252)} {b : Labels252} (h : tight266 g b) :
    diff262 (keep268 A) s g b = diff262 A s g b := by
  apply selectedV7242Eq
  intro i a
  exact selectedV7268Keep A _ (selectedV7267TightFace h i a)

theorem selectedV7268Split (K : Mark262) (e : sample262 K = 0) :
    ∃! P : Mark262, keep268 P = P ∧ sample262 P = 0 ∧ invisible268 (K-P) := by
  refine ⟨keep268 K,⟨selectedV7268Project K,(selectedV7268Sample K).trans e,?_⟩,?_⟩
  · intro j s g b h
    exact sub_eq_zero.mpr (selectedV7268Keep K s h).symm
  intro P a
  funext j s g b
  by_cases h : tight266 g b
  · exact (sub_eq_zero.mp (show K j s g b - P j s g b = 0 from a.2.2 j s g b h)).symm.trans
      (selectedV7268Keep K s h).symm
  rw [← a.1]
  simp [keep268,h]

theorem selectedV7268Invisible (A : Mark262) (h : invisible268 A)
    (s : Sim231 U (n+1)) {g : C(D (n+1),Real252)} {b : Labels252} (a : tight266 g b) :
    diff262 A s g b = 0 := by
  rw [← selectedV7268Diff A s a]
  have e : keep268 A = 0 := by
    funext j u v c
    change (if tight266 v c then A j u v c else 0) = 0
    split
    · exact h _ _ _ _ (by assumption)
    rfl
  rw [e]
  simp [diff262,alt242]

theorem selectedV7268Loss :
    ∃ A : Mark262, sample262 A = 0 ∧ invisible268 A ∧ A ≠ 0 := by
  let F : Mark262 := fun _ _ _ _ => 1
  refine ⟨F - keep268 F,?_,?_,?_⟩
  · change sample262 F - sample262 (keep268 F) = 0
    rw [selectedV7268Sample,sub_self]
  · intro j s g b h
    exact sub_eq_zero.mpr (selectedV7268Keep F s h).symm
  obtain ⟨g,_,d⟩ := selectedV7267Missing
  let b : Labels252 := fun _ => false
  have u : ¬ tight266 g b := fun h => d ⟨b,h⟩
  intro a
  have z : F 0 (const264 0) g b - keep268 F 0 (const264 0) g b = 0 :=
    congrArg (fun K : Mark262 => K 0 (const264 0) g b) a
  simp [keep268,F,u] at z

theorem selectedV7268Primitive (K : Mark262) (h : sample262 K = 0) (i : ℤ) :
    (∃ A, tightRel267 i A ∧ exact267 A K) ↔
    ∃ A, markedRel262 i A ∧ sample262 A = 0 ∧ keep268 A = A ∧ exact267 A K := by
  constructor
  · intro a
    obtain ⟨A,f,z,d⟩ := (selectedV7267Tight K h i).mp a
    refine ⟨keep268 A,?_,(selectedV7268Sample A).trans z,selectedV7268Project A,?_⟩
    · intro j s g b p e r
      unfold keep268
      split
      · exact f j s g b (by assumption) p e r
      rfl
    intro j s g b u
    exact (selectedV7268Diff A s u).trans (d j s g b u)
  · rintro ⟨A,f,_,_,d⟩
    exact ⟨A,fun j s g b _ => f j s g b,d⟩
end Restriction

section Ring
open KUOS.Architecture.QiC60SharedEdgeV7120
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
variable {b c d : Bool}

theorem selectedV7268Route (f : Map259) (s : Sim231 X₀ n) (g : C(D m,D n))
    (h : C(D p,D n)) (F : Fibre263 b ((f.bot.comp s).comp g)) :
    pull263 (s := s.comp h) f (route267 b (f.bot.comp s) g h F) =
      route267 b s g h (pull263 (s := s.comp g) f F) := by
  apply (along263 b s h).injective
  rw [← selectedV7263Square f h]
  simp only [route267,Equiv.trans_apply,Equiv.apply_symm_apply]
  exact selectedV7263Square f g F

def cls268 (F : ZR264 b n) : L266 b n := iso266 b n (Quot.mk _ F)

theorem selectedV7268Ext (F : ZR264 b n) (G : ZR264 c m)
    (e : b = c) (a : n = m)
    (h : ∀ l (s : Sim231 U l) x, win242 (co265 F.val) s x = win242 (co265 G.val) s x) :
    HEq (cls268 F) (cls268 G) := by
  subst c
  subst m
  have z : F = G := by
    apply Subtype.ext
    apply Subtype.ext
    funext u
    exact (selectedV7265At F.val u).trans ((h _ u _).trans (selectedV7265At G.val u).symm)
  rw [z]

theorem selectedV7268Rep (x : L266 b n) : ∃ F : ZR264 b n, cls268 F = x := by
  obtain ⟨a,rfl⟩ := (iso266 b n).surjective x
  refine Quot.inductionOn a ?_
  exact fun F => ⟨F,rfl⟩

theorem selectedV7268Cup (F : ZR264 b p) (G : ZR264 c q) :
    localTimes266 (cls268 F) (cls268 G) = cls268 (cupZ265 F G) := by
  unfold cls268 localTimes266
  rw [Equiv.symm_apply_apply,Equiv.symm_apply_apply]
  rfl

theorem selectedV7268Window (F : ZR264 b p) (G : ZR264 c q)
    (s : Sim231 U n) (x : ℕ → Index249 n) :
    win242 (co265 (cupZ265 F G).val) s x =
      win242 (co265 F.val) s x * win242 (co265 G.val) s (adv242 p x) := by
  change win242 (co265 (product265 F.val G.val)) s x = _
  rw [selectedV7265Product,selectedV7242AW]

theorem selectedV7268Assoc (x : L266 b p) (y : L266 c q) (z : L266 d m) :
    HEq (localTimes266 (localTimes266 x y) z) (localTimes266 x (localTimes266 y z)) := by
  obtain ⟨F,rfl⟩ := selectedV7268Rep x
  obtain ⟨G,rfl⟩ := selectedV7268Rep y
  obtain ⟨H,rfl⟩ := selectedV7268Rep z
  simp only [selectedV7268Cup]
  apply selectedV7268Ext _ _ (by cases b <;> cases c <;> cases d <;> rfl) (Nat.add_assoc p q m)
  intro l s v
  have e : adv242 q (adv242 p v) = adv242 (p+q) v := by
    funext i
    simp only [adv242,Nat.add_assoc]
  simp only [selectedV7268Window,e,mul_assoc]

theorem selectedV7268One (s : Sim231 U n) (x : ℕ → Index249 n) :
    win242 (co265 one265.val) s x = 1 := by
  rw [win242,co265,selectedV7231Basis]
  rfl

theorem selectedV7268Unit (x : L266 b p) :
    HEq (localTimes266 (cls268 one265) x) x ∧ HEq (localTimes266 x (cls268 one265)) x := by
  obtain ⟨F,rfl⟩ := selectedV7268Rep x
  rw [selectedV7268Cup,selectedV7268Cup]
  constructor
  · apply selectedV7268Ext _ _ (by cases b <;> rfl) (Nat.zero_add p)
    intro l s v
    have e : adv242 0 v = v := by funext i; simp [adv242]
    rw [selectedV7268Window,selectedV7268One,one_mul,e]
  apply selectedV7268Ext _ _ (by cases b <;> rfl) rfl
  intro l s v
  rw [selectedV7268Window,selectedV7268One,mul_one]

theorem selectedV7268NaturalUnit (f : Map259) :
    pull266 f (cls268 one265) = cls268 one265 :=
  congrArg (Quot.mk (locRel266 false 0)) (selectedV7265One f)
end Ring

section Families
variable {Z : Type} [TopologicalSpace Z]

theorem selectedV7268Family {ι : Type} (f g : ι → C(Z,Metric248 n)) :
    ∃ H : ι → C(Z × I,Metric248 n),
      (∀ i z, H i (z,0) = f i z ∧ H i (z,1) = g i z) ∧
      (∀ i z, f i z = g i z → ∀ t, H i (z,t) = f i z) ∧
      ∀ i j x y, f i x = f j y → g i x = g j y → ∀ t, H i (x,t) = H j (y,t) := by
  obtain ⟨B,e,k⟩ := selectedV7265Bridge
    (⟨Prod.fst,continuous_fst⟩ : C(Metric248 n × Metric248 n,Metric248 n))
    ⟨Prod.snd,continuous_snd⟩
  let H (i : ι) : C(Z × I,Metric248 n) :=
    ⟨fun z => B ((f i z.1,g i z.1),z.2),B.continuous.comp
      ((((f i).continuous.comp continuous_fst).prodMk
      ((g i).continuous.comp continuous_fst)).prodMk continuous_snd)⟩
  refine ⟨H,fun i z => e (f i z,g i z),fun i z a => k (f i z,g i z) a,?_⟩
  intro i j x y a d t
  change B ((f i x,g i x),t) = B ((f j y,g j y),t)
  rw [a,d]

theorem selectedV7268Trees {ι : Type} (h : 2 ≤ m)
    (u v : ι → Tree254 (Rim248 m) n)
    (a : ∀ i, Relation.ReflTransGen Sub262 (u i) (v i)) :
    let f := fun i => eval254 (extendTree264 h (u i))
    let g := fun i => eval254 (extendTree264 h (v i))
    ∃ H : ι → C(Metric248 m × I,Metric248 n),
      (∀ i z, H i (z,0) = f i z ∧ H i (z,1) = g i z) ∧
      (∀ i (z : Rim248 m) t, H i (z.val,t) = eval254 (u i) z) ∧
      ∀ i j x y, f i x = f j y → g i x = g j y → ∀ t, H i (x,t) = H j (y,t) := by
  intro f g
  obtain ⟨H,e,k,w⟩ := selectedV7268Family
    (fun i => (⟨f i,selectedV7254Continuous _⟩ : C(Metric248 m,Metric248 n)))
    (fun i => ⟨g i,selectedV7254Continuous _⟩)
  refine ⟨H,e,?_,w⟩
  intro i z t
  have l := selectedV7264Tree h (u i) z
  have r := selectedV7264Tree h (v i) z
  exact (k i z.val (l.trans ((congrFun (selectedV7262Sub (a i)) z).trans r.symm)) t).trans l
end Families

#print axioms selectedV7268Boundary
#print axioms selectedV7268Join
#print axioms selectedV7268Flip
#print axioms selectedV7268Top
#print axioms selectedV7268Decode
#print axioms selectedV7268Read
#print axioms selectedV7268Unique
#print axioms selectedV7268Fixed
#print axioms selectedV7268Onto
#print axioms selectedV7268Fix
#print axioms selectedV7268Overlap
#print axioms selectedV7268Global
#print axioms selectedV7268Keep
#print axioms selectedV7268Sample
#print axioms selectedV7268Project
#print axioms selectedV7268Diff
#print axioms selectedV7268Split
#print axioms selectedV7268Invisible
#print axioms selectedV7268Loss
#print axioms selectedV7268Primitive
#print axioms selectedV7268Route
#print axioms selectedV7268Ext
#print axioms selectedV7268Rep
#print axioms selectedV7268Cup
#print axioms selectedV7268Window
#print axioms selectedV7268Assoc
#print axioms selectedV7268One
#print axioms selectedV7268Unit
#print axioms selectedV7268NaturalUnit
#print axioms selectedV7268Family
#print axioms selectedV7268Trees
end
end KUOS.Architecture.QiC60KanV7268
