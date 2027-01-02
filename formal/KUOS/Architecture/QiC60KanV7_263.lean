import KUOS.Architecture.QiC60KanV7_262

/-! Face comparison, reduced bars, coefficient transport and tree fillers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7263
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
section Faces
def skip263 (n i : ℕ) (j : Fin (n+1)) := ix242 (n+1) (skip242 i j.val)

theorem selectedV7263Skip (i : ℕ) (j : Fin (n+1)) :
    (skip263 n i j).val = skip242 i j.val := by
  simp only [skip263,ix242,skip242]
  split <;> omega

theorem selectedV7263Inject (n i : ℕ) : Function.Injective (skip263 n i) := by
  intro a b e
  have t := congrArg Fin.val e
  rw [selectedV7263Skip,selectedV7263Skip] at t
  apply Fin.ext
  unfold skip242 at t
  split_ifs at t <;> omega

theorem selectedV7263Coordinate (i : ℕ) (x : D n) (j : Fin (n+1)) :
    (face262 n i x).val (skip263 n i j) = x.val j := by
  change FunOnFinite.linearMap ℝ ℝ (skip263 n i) x.val (skip263 n i j) = _
  rw [FunOnFinite.linearMap_apply_apply]
  have e : Finset.univ.filter (fun k => skip263 n i k = skip263 n i j) = {j} := by
    ext k
    simp [(selectedV7263Inject n i).eq_iff]
  rw [e,Finset.sum_singleton]

theorem selectedV7263Zero (i : ℕ) (hi : i < n+2) (x : D n) :
    (face262 n i x).val (ix242 (n+1) i) = 0 := by
  change FunOnFinite.linearMap ℝ ℝ (skip263 n i) x.val (ix242 (n+1) i) = _
  rw [FunOnFinite.linearMap_apply_apply]
  have e : Finset.univ.filter (fun k => skip263 n i k = ix242 (n+1) i) = ∅ := by
    apply Finset.eq_empty_of_forall_notMem
    intro k h
    have t := congrArg Fin.val (Finset.mem_filter.mp h).2
    rw [selectedV7263Skip] at t
    simp only [ix242,skip242] at t
    split at t <;> omega
  rw [e,Finset.sum_empty]

theorem selectedV7263Weights (m : ℕ) (b : Labels252) (v w : ℕ → ℝ)
    (a : ∀ j, j < m → v j = w j) :
    weighted251 (trace249 m b) v = weighted251 (trace249 m b) w := by
  induction m generalizing b v w with
  | zero => rfl
  | succ m ih =>
    simp only [trace249,weighted251,a 0 (Nat.zero_lt_succ m)]
    rw [ih _ (fun j => v (j+1)) (fun j => w (j+1)) (fun j h => a _ (Nat.succ_lt_succ h))]

theorem selectedV7263Delete (i m : ℕ) (b : Labels252) (v : ℕ → ℝ)
    (hi : i ≤ m) (a : v i = 0) :
    weighted251 (trace249 (m+1) b) v =
      weighted251 (trace249 m (b ∘ skip242 i)) (v ∘ skip242 i) := by
  induction i generalizing m b v with
  | zero =>
    simp [trace249,weighted251,a,Function.comp_def,skip242]
  | succ i ih =>
    cases m with
    | zero => omega
    | succ m =>
      have e : (fun j => skip242 (i+1) (j+1)) = fun j => skip242 i j + 1 := by
        funext j
        simp only [skip242]; split_ifs <;> omega
      have d (j : ℕ) : skip242 (i+1) (j+1) = skip242 i j + 1 := congrFun e j
      have step (k : ℕ) (c : Labels252) (w : ℕ → ℝ) :
          weighted251 (trace249 (k+1) c) w =
          (if 0 < w 0 then [(c 0,w 0)] else []) ++
            weighted251 (trace249 k (fun j => c (j+1))) (fun j => w (j+1)) := by
        rw [trace249,weighted251]
        split <;> rfl
      rw [step (m+1),step m (b ∘ skip242 (i+1))]
      simp only [Function.comp_apply,d,show skip242 (i+1) 0 = 0 by simp [skip242]]
      exact congrArg (fun l => (if 0 < v 0 then [(b 0,v 0)] else []) ++ l)
        (ih m (fun j => b (j+1)) (fun j => v (j+1)) (by omega) a)

theorem selectedV7263Face (b : Labels252) (i : ℕ) (hi : i < n+2) :
    (cell262 (n+1) b).comp (face262 n i) = cell262 n (b ∘ skip242 i) := by
  apply ContinuousMap.ext
  intro x
  apply Subtype.ext
  change baseMap251 (n+1) b (face262 n i x) = baseMap251 n (b ∘ skip242 i) x
  unfold baseMap251
  apply congrArg point251
  rw [selectedV7263Delete i _ _ _ (by omega) (selectedV7263Zero i hi x)]
  apply selectedV7263Weights
  intro j h
  have e : ix242 n j = (⟨j,h⟩ : Fin (n+1)) := Fin.ext (min_eq_left (by omega))
  rw [e]
  exact selectedV7263Coordinate i x ⟨j,h⟩

theorem selectedV7263Differential (A : Mark262) (F : sections251 k)
    (h : sample262 A = F.val) (s : Sim231 U (n+1)) (b : Labels252) :
    ((tower252 k).delta F).val (n+1) s b = diff262 A s (cell262 (n+1) b) b :=
  selectedV7262Compare A F h s b (selectedV7263Face b)

theorem selectedV7263Kernel (A : Mark262) (h : sample262 A = 0)
    (s : Sim231 U (n+1)) (b : Labels252) :
    diff262 A s (cell262 (n+1) b) b = 0 := by
  rw [← selectedV7263Differential A (0 : sections251 1) h,map_zero]
  rfl

theorem selectedV7263Split (A : Mark262) :
    sample262 (A - lift262 (sample262 A)) = 0 := by
  funext m s b
  change sample262 A m s b - sample262 (lift262 (sample262 A)) m s b = 0
  rw [selectedV7262Lift,sub_self]
end Faces

section Bars
def attach263 (a : Bool) (x : ℝ) : Word251 → Word251
  | [] => [(a,x)]
  | (b,y)::l => if a = b then (a,x+y)::l else (a,x)::(b,y)::l
def reduce263 : Word251 → Word251
  | [] => []
  | (a,x)::l => attach263 a x (reduce263 l)
def neg263 (l : Word251) := l.map (Prod.map Bool.not id)

theorem selectedV7263Join (a : Bool) (x y : ℝ) (l : Word251) :
    attach263 a x (attach263 a y l) = attach263 a (x+y) l := by
  cases l with
  | nil => simp [attach263]
  | cons z l =>
    obtain ⟨b,t⟩ := z
    by_cases e : a = b
    · subst b
      simp [attach263,add_assoc]
    simp [attach263,e]

theorem selectedV7263Prefix (l : Word251) (a : Bool) (x y : ℝ) (t : Word251) :
    reduce263 (l ++ (a,x)::(a,y)::t) = reduce263 (l ++ (a,x+y)::t) := by
  induction l with
  | nil => exact selectedV7263Join _ _ _ _
  | cons z l ih => cases z; simp only [List.cons_append,reduce263,ih]

theorem selectedV7263Flip (l : Word251) :
    reduce263 (neg263 l) = neg263 (reduce263 l) := by
  induction l with
  | nil => rfl
  | cons z l ih =>
    obtain ⟨a,x⟩ := z
    change attach263 (!a) x (reduce263 (neg263 l)) = neg263 (attach263 a x (reduce263 l))
    rw [ih]
    cases reduce263 l with
    | nil => rfl
    | cons z t =>
      obtain ⟨b,y⟩ := z
      cases a <;> cases b <;> rfl

theorem selectedV7263Neg (l : Word251) : neg263 (neg263 l) = l := by
  induction l with
  | nil => rfl
  | cons z l ih =>
    obtain ⟨a,x⟩ := z
    change (!(!a),x)::neg263 (neg263 l) = _
    rw [ih,Bool.not_not]

def orbit263 (l : Word251) : Set Word251 := {w | w = reduce263 l ∨ w = neg263 (reduce263 l)}
def normal263 : Bar251 → Set Word251 := Quot.lift orbit263 (by
  intro x y h
  cases h with
  | join l a r s t => unfold orbit263; rw [selectedV7263Prefix]
  | flip =>
    change orbit263 (neg263 y) = orbit263 y
    ext w
    change (w = reduce263 (neg263 y) ∨ w = neg263 (reduce263 (neg263 y))) ↔
      (w = reduce263 y ∨ w = neg263 (reduce263 y))
    rw [selectedV7263Flip,selectedV7263Neg]
    exact or_comm)

theorem selectedV7263Reduce (l : Word251) : point251 l = point251 (reduce263 l) := by
  have aux (u v : Word251) : point251 (u ++ v) = point251 (u ++ reduce263 v) := by
    induction v generalizing u with
    | nil => rfl
    | cons z l ih =>
      obtain ⟨a,x⟩ := z
      have e := ih (u ++ [(a,x)])
      simp only [List.append_assoc,List.cons_append,List.nil_append] at e
      rw [e,reduce263]
      cases reduce263 l with
      | nil => rfl
      | cons z t =>
        obtain ⟨b,y⟩ := z
        by_cases d : a = b
        · subst b
          rw [attach263,if_pos rfl]
          exact Quot.sound (.join u a x y t)
        rw [attach263,if_neg d]
  exact aux [] l

theorem selectedV7263Classify (l t : Word251) :
    point251 l = point251 t ↔ reduce263 l = reduce263 t ∨ reduce263 l = neg263 (reduce263 t) := by
  constructor
  · intro e
    have h : reduce263 l ∈ normal263 (point251 l) := Or.inl rfl
    rw [e] at h
    exact h
  intro h
  rw [selectedV7263Reduce l,selectedV7263Reduce t]
  rcases h with e|e
  · rw [e]
  rw [e]
  exact Quot.sound (.flip _)
theorem selectedV7263Length (l : Word251) : (reduce263 l).length ≤ l.length := by
  induction l with
  | nil => exact le_rfl
  | cons z l ih =>
    obtain ⟨a,x⟩ := z
    rw [reduce263,List.length_cons]
    have e (t : Word251) : (attach263 a x t).length ≤ t.length+1 := by
      cases t with
      | nil => exact le_rfl
      | cons w t =>
        obtain ⟨b,y⟩ := w
        simp only [attach263]
        split <;> simp
    exact (e _).trans (Nat.succ_le_succ ih)

theorem selectedV7263Minimal (l t : Word251) (h : point251 l = point251 t) :
    (reduce263 l).length ≤ t.length := by
  rcases (selectedV7263Classify l t).mp h with e|e
  · rw [e]; exact selectedV7263Length t
  rw [e,neg263,List.length_map]
  exact selectedV7263Length t

theorem selectedV7263Skeleton (l : Word251) :
    skeletal251 p (point251 l) ↔ (reduce263 l).length ≤ p+1 := by
  rw [selectedV7251Short]
  constructor
  · rintro ⟨w,h,e⟩
    exact (selectedV7263Minimal l w e.symm).trans h
  exact fun h => ⟨_,h,(selectedV7263Reduce l).symm⟩

theorem selectedV7263Idempotent (l : Word251) :
    reduce263 (reduce263 l) = reduce263 l := by
  have a (b : Bool) (x : ℝ) (t : Word251) (e : reduce263 t = t) :
      reduce263 (attach263 b x t) = attach263 b x t := by
    cases t with
    | nil => rfl
    | cons z t =>
      obtain ⟨c,y⟩ := z
      by_cases h : b = c
      · subst c
        rw [attach263,if_pos rfl,reduce263]
        rw [reduce263] at e
        cases v : reduce263 t with
        | nil =>
          rw [v] at e
          change [(b,y)] = (b,y)::t at e
          have u : [] = t := (List.cons.inj e).2
          exact congrArg (fun w => (b,x+y)::w) u
        | cons z w =>
          obtain ⟨d,z⟩ := z
          rw [v,attach263] at e
          split at e
          · have u : w = t := (List.cons.inj e).2
            have j := selectedV7263Length t
            rw [v,List.length_cons,u] at j
            omega
          rename_i r
          have u : (d,z)::w = t := (List.cons.inj e).2
          rw [attach263,if_neg r,u]
      rw [attach263,if_neg h,reduce263,e,attach263,if_neg h]
  induction l with
  | nil => rfl
  | cons z l ih =>
    obtain ⟨b,x⟩ := z
    rw [reduce263]
    exact a _ _ _ ih
end Bars

section Global
def word263 (m : ℕ) (b : Labels252) (x : D m) :=
  weighted251 (trace249 (m+1) b) (fun i => x.val (ix242 m i))

theorem selectedV7263Overlap (b c : Labels252) (x : D m) (y : D n) :
    chart252 m b x = chart252 n c y ↔
      reduce263 (word263 m b x) = reduce263 (word263 n c y) ∨
      reduce263 (word263 m b x) = neg263 (reduce263 (word263 n c y)) := by
  rw [← selectedV7263Classify]
  exact Subtype.ext_iff

theorem selectedV7263Global {S : Set Real252} (o : IsOpen S)
    (L : ∀ m b, C(Patch262 S m b,C(I,S)))
    (P : Word251 → I → Bar251)
    (flip : ∀ w t, P (neg263 w) t = P w t)
    (rep : ∀ m b (x : Patch262 S m b) t,
      (L m b x t).val.val = P (reduce263 (word263 m b x.val)) t)
    (ends : ∀ m b (x : Patch262 S m b), L m b x 0 = at262 x ∧ (L m b x 1).val ∈ layer252 p)
    (fix : ∀ m b (x : Patch262 S m b), (at262 x).val ∈ layer252 p → ∀ t, L m b x t = at262 x) :
    ∃ H : C(S × I,S), (∀ z : S, H (z,0) = z ∧ (H (z,1)).val ∈ layer252 p) ∧
      ∀ z : S, z.val ∈ layer252 p → ∀ t, H (z,t) = z := by
  refine selectedV7262Glue o L ?_ ends fix
  intro m b x n c y e
  apply ContinuousMap.ext
  intro t
  apply Subtype.ext
  apply Subtype.ext
  rw [rep,rep]
  rcases (selectedV7263Overlap b c x.val y.val).mp (congrArg Subtype.val e) with a|a
  · rw [a]
  rw [a,flip]
end Global

section Fibres
open KUOS.Architecture.QiC60SharedEdgeV7120 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7209
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
abbrev Sheet263 (s : Sim231 X₀ n) := {u : Sim231 U n // down230.comp u = s}
def turn263 {s : Sim231 X₀ n} (u : Sheet263 s) : Sheet263 s :=
  ⟨deck233.hom.comp u.val,u.property⟩

theorem selectedV7263Free {s : Sim231 X₀ n} (u : Sheet263 s) : turn263 u ≠ u := by
  have a : (code230 (deck233.hom.comp u.val)).2 = !(code230 u.val).2 :=
    selectedV7212Flip (over209 (u.val (_root_.stdSimplex.vertex 0)))
  intro h
  have e : deck233.hom.comp u.val = u.val := congrArg Subtype.val h
  rw [e] at a
  revert a
  cases (code230 u.val).2 <;> decide

theorem selectedV7263Two {s : Sim231 X₀ n} (u v : Sheet263 s) : v = u ∨ v = turn263 u := by
  rcases selectedV7238Sheet v.val u.val (v.property.trans u.property.symm) with h|h
  · exact Or.inl (Subtype.ext h)
  exact Or.inr (Subtype.ext h)

theorem selectedV7263Involution {s : Sim231 X₀ n} (u : Sheet263 s) : turn263 (turn263 u) = u :=
  (selectedV7263Two u (turn263 (turn263 u))).resolve_right (selectedV7263Free _)

def act263 (b : Bool) (z : ℤ) : ℤ := if b then -z else z
abbrev Fibre263 (b : Bool) (s : Sim231 X₀ n) :=
  {F : Sheet263 s → ℤ // ∀ u, F (turn263 u) = act263 b (F u)}
variable {s : Sim231 X₀ n} {t : Sim231 X₀ m} {b : Bool}

theorem selectedV7263Eval (u : Sheet263 s) :
    Function.Bijective (fun F : Fibre263 b s => F.val u) := by
  constructor
  · intro F G e
    change F.val u = G.val u at e
    apply Subtype.ext
    funext v
    rcases selectedV7263Two u v with rfl|rfl
    · exact e
    rw [F.property,G.property,e]
  intro z
  classical
  let F (v : Sheet263 s) := if v = u then z else act263 b z
  have a : ∀ v, F (turn263 v) = act263 b (F v) := by
    intro v
    rcases selectedV7263Two u v with e|e
    · rw [e]
      simp [F,selectedV7263Free]
    rw [e,selectedV7263Involution]
    simp [F,selectedV7263Free,act263]
    <;> cases b <;> simp
  exact ⟨⟨F,a⟩,show F u = z by simp [F]⟩

def coord263 (b : Bool) (u : Sheet263 s) : Fibre263 b s ≃ ℤ :=
  Equiv.ofBijective _ (selectedV7263Eval u)
def transport263 (b : Bool) (u : Sheet263 s) (v : Sheet263 t) :
    Fibre263 b s ≃ Fibre263 b t := (coord263 b u).trans (coord263 b v).symm

theorem selectedV7263Value (u : Sheet263 s) (v : Sheet263 t) (F : Fibre263 b s) :
    (transport263 b u v F).val v = F.val u :=
  (coord263 b v).apply_symm_apply _

theorem selectedV7263Parallel (u : Sheet263 s) (v : Sheet263 t) :
    transport263 b (turn263 u) (turn263 v) = transport263 b u v := by
  apply Equiv.ext
  intro F
  apply (selectedV7263Eval (b := b) (turn263 v)).injective
  change (transport263 b (turn263 u) (turn263 v) F).val (turn263 v) =
    (transport263 b u v F).val (turn263 v)
  rw [selectedV7263Value,F.property,(transport263 b u v F).property,selectedV7263Value]

theorem selectedV7263Trans {r : Sim231 X₀ p} (u : Sheet263 s) (v : Sheet263 t)
    (w : Sheet263 r) (F : Fibre263 b s) :
    transport263 b v w (transport263 b u v F) = transport263 b u w F := by
  apply (selectedV7263Eval (b := b) w).injective
  exact (selectedV7263Value _ _ _).trans ((selectedV7263Value u v F).trans
    (selectedV7263Value u w F).symm)

def value263 (s : Sim231 X₀ n) (x : ℕ → Index249 n) (a : Atom251) :
    Fibre263 (parity251 a) s :=
  ⟨fun u => eval251 u.val x a,fun u => selectedV7262Character u.val x a⟩

theorem selectedV7263AW (u : Sheet263 s) (x : ℕ → Index249 n) (a c : Atom251) :
    (value263 s x (mul251 a c)).val u =
      (value263 s x a).val u * (value263 s (adv242 (deg251 a) x) c).val u :=
  selectedV7251AW _ _ _ _

def map263 (f : Map259) (u : Sheet263 s) : Sheet263 (f.bot.comp s) :=
  ⟨f.top.comp u.val,by
    exact (show down230.comp (f.top.comp u.val) = f.bot.comp (down230.comp u.val) from
      ContinuousMap.ext fun z => f.down (u.val z)).trans (congrArg (fun w : Sim231 X₀ n => f.bot.comp w) u.property)⟩

theorem selectedV7263Naturality (f : Map259) (u : Sheet263 s) (x : ℕ → Index249 n)
    (a : Atom251) :
    (value263 s x (atom259 f a)).val u =
      (value263 (f.bot.comp s) x a).val (map263 f u) := selectedV7259EvalPull _ _ _ _

theorem selectedV7263Separate (a c : Atom251) (d : deg251 a = deg251 c)
    (h : parity251 a = parity251 c)
    (e : ∀ j (r : Sim231 X₀ j) (x : ℕ → Index249 j),
      (value263 r x a).val = (value263 r x c).val) : a = c := by
  apply selectedV7251Ext _ _ d h
  intro m u x
  exact congrFun (e m (down230.comp u) x) ⟨u,rfl⟩
abbrev Raw263 (b : Bool) (n : ℕ) :=
  {F : Sim231 U n → ℤ // ∀ u, F (deck233.hom.comp u) = act263 b (F u)}

def local263 (b : Bool) (n : ℕ) :
    Raw263 b n ≃ ((s : Sim231 X₀ n) → Fibre263 b s) where
  toFun F _ := ⟨fun u => F.val u.val,fun u => F.property u.val⟩
  invFun G := ⟨fun u => (G (down230.comp u)).val ⟨u,rfl⟩,
    fun u => (G (down230.comp u)).property ⟨u,rfl⟩⟩
  left_inv _ := rfl
  right_inv G := by
    funext r
    apply Subtype.ext
    funext v
    obtain ⟨u,rfl⟩ := v
    rfl

def restrict263 (u : Sheet263 s) (g : C(D m,D n)) : Sheet263 (s.comp g) :=
  ⟨u.val.comp g,congrArg (fun w : Sim231 X₀ n => w.comp g) u.property⟩

def along263 (b : Bool) (s : Sim231 X₀ n) (g : C(D m,D n)) :
    Fibre263 b (s.comp g) ≃ Fibre263 b s :=
  let u : Sheet263 s := ⟨pick238 s,selectedV7238Pick s⟩
  transport263 b (restrict263 u g) u

theorem selectedV7263Along (u : Sheet263 s) (g : C(D m,D n)) :
    along263 b s g = transport263 b (restrict263 u g) u := by
  let v : Sheet263 s := ⟨pick238 s,selectedV7238Pick s⟩
  rcases selectedV7263Two v u with e|e
  · rw [e]; rfl
  rw [e]
  exact (selectedV7263Parallel (b := b) (restrict263 v g) v).symm

theorem selectedV7263Compose (g : C(D m,D n)) (h : C(D p,D m))
    (F : Fibre263 b ((s.comp g).comp h)) :
    along263 b s g (along263 b (s.comp g) h F) = along263 b s (g.comp h) F := by
  let v : Sheet263 s := ⟨pick238 s,selectedV7238Pick s⟩
  rw [selectedV7263Along v g,selectedV7263Along (restrict263 v g) h,
    selectedV7263Along v (g.comp h)]
  exact selectedV7263Trans (restrict263 (restrict263 v g) h) (restrict263 v g) v F

theorem selectedV7263Identity (F : Fibre263 b s) :
    along263 b s (ContinuousMap.id _) F = F := by
  let u : Sheet263 s := ⟨pick238 s,selectedV7238Pick s⟩
  rw [selectedV7263Along u]
  exact (selectedV7263Eval (b := b) u).injective
    (selectedV7263Value (restrict263 u (ContinuousMap.id _)) u F)

theorem selectedV7263Coboundary (F : Raw263 b n) (r : Sim231 X₀ (n+1)) (u : Sheet263 r) :
    alt242 (n+2) (fun i =>
      (along263 b r (face262 n i) (local263 b n F (r.comp (face262 n i)))).val u) =
    alt242 (n+2) (fun i => F.val (u.val.comp (face262 n i))) := by
  apply selectedV7242Eq
  intro i _
  rw [selectedV7263Along u]
  exact selectedV7263Value (restrict263 u (face262 n i)) u _

def pull263 (f : Map259) (F : Fibre263 b (f.bot.comp s)) : Fibre263 b s :=
  ⟨fun u => F.val (map263 f u),fun u => by
    have e : map263 f (turn263 u) = turn263 (map263 f u) :=
      Subtype.ext (ContinuousMap.ext fun z => f.equiv (u.val z))
    exact (congrArg F.val e).trans (F.property _)⟩

theorem selectedV7263Square (f : Map259) (g : C(D m,D n))
    (F : Fibre263 b ((f.bot.comp s).comp g)) :
    pull263 (s := s) f (along263 b (f.bot.comp s) g F) =
    along263 b s g (pull263 (s := s.comp g) f F) := by
  let u : Sheet263 s := ⟨pick238 s,selectedV7238Pick s⟩
  rw [selectedV7263Along (map263 f u),selectedV7263Along u]
  apply (selectedV7263Eval (b := b) u).injective
  exact (selectedV7263Value (restrict263 (map263 f u) g) (map263 f u) F).trans
    (selectedV7263Value (restrict263 u g) u (pull263 (s := s.comp g) f F)).symm
/- Transport the front and back values separately before taking their product. -/
def times263 {c : Bool} (F : Fibre263 b s) (G : Fibre263 c s) :
    Fibre263 (b ^^ c) s := by
  refine ⟨fun u => F.val u * G.val u,fun u => ?_⟩
  change F.val (turn263 u) * G.val (turn263 u) = act263 (b ^^ c) (F.val u * G.val u)
  rw [F.property,G.property]
  cases b <;> cases c <;> simp [act263]

def cup263 {c : Bool} (F : ∀ r : Sim231 X₀ p, Fibre263 b r)
    (G : ∀ r : Sim231 X₀ q, Fibre263 c r) (r : Sim231 X₀ (p+q)) :
    Fibre263 (b ^^ c) r :=
  let front : C(D p,D (p+q)) :=
    ⟨_root_.stdSimplex.map (fun i : Index249 p => ix242 (p+q) i.val),
      _root_.stdSimplex.continuous_map _⟩
  let back : C(D q,D (p+q)) :=
    ⟨_root_.stdSimplex.map (fun i : Index249 q => ix242 (p+q) (p+i.val)),
      _root_.stdSimplex.continuous_map _⟩
  times263 (along263 b r front (F _)) (along263 c r back (G _))

theorem selectedV7263Cup {c : Bool} (F : Raw263 b p) (G : Raw263 c q)
    (r : Sim231 X₀ (p+q)) (u : Sheet263 r) :
    (cup263 (local263 b p F) (local263 c q G) r).val u =
      F.val (pack242 u.val (fun i : Index249 p => ix242 (p+q) i.val)) *
      G.val (pack242 u.val (fun i : Index249 q => ix242 (p+q) (p+i.val))) := by
  have ev {j : ℕ} {a : Bool} (g : C(D j,D (p+q))) (W : Fibre263 a (r.comp g)) :
      (along263 a r g W).val u = W.val (restrict263 u g) := by
    rw [selectedV7263Along u]
    exact selectedV7263Value _ _ _
  simp only [cup263,times263,ev]
  rfl

theorem selectedV7263PullCup {c : Bool} (f : Map259)
    (F : ∀ r : Sim231 X₀ p, Fibre263 b r) (G : ∀ r : Sim231 X₀ q, Fibre263 c r)
    (r : Sim231 X₀ (p+q)) :
    pull263 (s := r) f (cup263 F G (f.bot.comp r)) =
      cup263 (p := p) (q := q) (fun a => pull263 (s := a) f (F (f.bot.comp a)))
        (fun a => pull263 (s := a) f (G (f.bot.comp a))) r := by
  have d {v w : Bool} (P : Fibre263 v (f.bot.comp r)) (Q : Fibre263 w (f.bot.comp r)) :
      pull263 (s := r) f (times263 P Q) =
        times263 (pull263 (s := r) f P) (pull263 (s := r) f Q) := rfl
  simp only [cup263,d,selectedV7263Square]
  rfl

theorem selectedV7263Unit (r : Sim231 X₀ n) (x : ℕ → Index249 n) (u : Sheet263 r) :
    (value263 r x u251).val u = 1 := selectedV7251One _ _

theorem selectedV7263Unique (f : Map259) (T : Atom251 → Atom251)
    (d : ∀ a, deg251 (T a) = deg251 a)
    (h : ∀ a, parity251 (T a) = parity251 a)
    (e : ∀ a j (r : Sim231 X₀ j) (x : ℕ → Index249 j) (u : Sheet263 r),
      (value263 r x (T a)).val u = (value263 (f.bot.comp r) x a).val (map263 f u))
    (H : Mixed258 →+* Mixed258) (w : ∀ a, H (read258 a) = read258 (T a)) :
    H = mixed259 f := by
  have z (a : Atom251) : T a = atom259 f a := by
    apply selectedV7263Separate
    · rw [d]; cases a <;> rfl
    · rw [h]; cases a <;> rfl
    intro j r x
    funext u
    exact (e a j r x u).trans (selectedV7263Naturality f u x a).symm
  apply selectedV7261Unique f
  · intro j F
    rw [w,z]
    rfl
  intro j F
  rw [w,z,selectedV7261Atom]
end Fibres

section Trees
def cone263 (f : C(Rim248 m,Metric248 n)) : C(Ball248 m,Metric248 n) := by
  let g : I × Rim248 m → Metric248 n := fun z => radial248 z.1 (f z.2)
  have h : ∀ x y, join248 m x y → g x = g y := by
    intro x y e
    cases e
    exact (selectedV7248Radial n).2.2 _ _
  exact ⟨Quot.lift g h,continuous_quot_lift h ((selectedV7248Radial n).1.comp
    (continuous_fst.prodMk (f.continuous.comp continuous_snd)))⟩

theorem selectedV7263Fill (h : 2 ≤ m) (f : C(Rim248 m,Metric248 n)) :
    ∃ g : C(Metric248 m,Metric248 n), ∀ x : Rim248 m, g x.val = f x := by
  let e := realize248 m h
  refine ⟨(cone263 f).comp ⟨e.symm,e.symm.continuous⟩,?_⟩
  intro x
  have a : e (Quot.mk (join248 m) (1,x)) = x.val := (selectedV7248Radial m).2.1 _
  change cone263 f (e.symm x.val) = f x
  rw [← a,e.symm_apply_apply]
  exact (selectedV7248Radial n).2.1 _

theorem selectedV7263Trees {ι : Type} (h : 2 ≤ m) (u : Tree254 (Rim248 m) n)
    (t : ι → Tree254 (Rim248 m) n) (d : ∀ i, Relation.ReflTransGen Sub262 u (t i)) :
    ∃ g : C(Metric248 m,Metric248 n), ∀ i (x : Rim248 m), g x.val = eval254 (t i) x := by
  obtain ⟨g,e⟩ := selectedV7263Fill h (⟨eval254 u,selectedV7254Continuous u⟩ :
    C(Rim248 m,Metric248 n))
  exact ⟨g,fun i x => (e x).trans (congrFun (selectedV7262Sub (d i)) x)⟩
end Trees

#print axioms selectedV7263Skip
#print axioms selectedV7263Inject
#print axioms selectedV7263Coordinate
#print axioms selectedV7263Zero
#print axioms selectedV7263Weights
#print axioms selectedV7263Delete
#print axioms selectedV7263Face
#print axioms selectedV7263Differential
#print axioms selectedV7263Kernel
#print axioms selectedV7263Split
#print axioms selectedV7263Join
#print axioms selectedV7263Prefix
#print axioms selectedV7263Flip
#print axioms selectedV7263Neg
#print axioms selectedV7263Reduce
#print axioms selectedV7263Classify
#print axioms selectedV7263Length
#print axioms selectedV7263Minimal
#print axioms selectedV7263Skeleton
#print axioms selectedV7263Idempotent
#print axioms selectedV7263Overlap
#print axioms selectedV7263Global
#print axioms selectedV7263Free
#print axioms selectedV7263Two
#print axioms selectedV7263Involution
#print axioms selectedV7263Eval
#print axioms selectedV7263Value
#print axioms selectedV7263Parallel
#print axioms selectedV7263Trans
#print axioms selectedV7263AW
#print axioms selectedV7263Naturality
#print axioms selectedV7263Separate
#print axioms selectedV7263Along
#print axioms selectedV7263Compose
#print axioms selectedV7263Identity
#print axioms selectedV7263Coboundary
#print axioms selectedV7263Square
#print axioms selectedV7263Cup
#print axioms selectedV7263PullCup
#print axioms selectedV7263Unit
#print axioms selectedV7263Unique
#print axioms selectedV7263Fill
#print axioms selectedV7263Trees
end
end KUOS.Architecture.QiC60KanV7263
