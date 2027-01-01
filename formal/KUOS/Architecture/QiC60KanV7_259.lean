import KUOS.Architecture.QiC60KanV7_258

/-! Filtered excision for the labelled bar complex and descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7259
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


local notation "B" => basis231 (X := U)
local notation "d" => boundary236 U
variable {m p q : ℕ} {k : ℤ}
section Tensor

def fibre259 (f : charts250 k) (x : List Bool) (r : ℕ) : Co242 r :=
  extend231 (X := U) fun s => grid248 x (trace249 (r+1) (ix242 r)) (f.val r s)

theorem selectedV7259Trace (f : charts250 k) (x : List Bool) (s : Sim231 U n)
    (r : ℕ) (v : ℕ → Index249 n) :
    win242 (fibre259 f x r) s v = grid248 x (trace249 (r+1) v) (f.val n s) := by
  let θ : Index249 r → Index249 n := fun j => v j.val
  have e := selectedV7249Grid id θ 1 _ _ (f.property.1 (.restrict s θ)) x
    (trace249 (r+1) (ix242 r))
  have a : trace249 (r+1) (θ ∘ ix242 r) = trace249 (r+1) v := by
    apply selectedV7251TraceEq
    intro i h
    simp [θ,ix242,min_eq_left (by omega : i ≤ r)]
  rw [List.map_id,selectedV7250MapTrace,a,one_mul] at e
  rw [win242,fibre259,selectedV7231Basis]
  exact e.symm

theorem selectedV7259Eval (f : charts250 k) (x : List Bool) (s : Sim231 U n)
    (y : List (Index249 n)) (a : y.length = m+1) :
    local249 (fibre259 f x m) s y = grid248 x y (f.val n s) := by
  have t : trace249 (m+1) (read249 0 y) = y := by rw [← a,selectedV7251List]
  unfold local249
  rw [selectedV7259Trace,t]

theorem selectedV7259Vertical (s : Sim231 U n) (y : List (Index249 n))
    (a : y.length = m+2) (G : List (Index249 n) → ℤ) (F : Co242 m)
    (e : ∀ z : List (Index249 n), z.length = m+1 → G z = local249 F s z) :
    faces248 G y = local249 (del242 F) s y := by
  have b : faces248 (local249 F s) y = faces248 G y := by
    have t := selectedV7248Map id y (local249 F s) G (by
      intro z h
      rw [List.map_id,e z (by omega)])
    rwa [List.map_id] at t
  have t := selectedV7249Differential F s (read249 0 y)
  rw [← a,selectedV7251List] at t
  exact b.symm.trans t

def horizontal259 (x : List Bool) (F : List Bool → Co242 m) : Co242 m where
  toFun c := faces248 (fun t => F t c) x
  map_zero' := by
    have h (l : List Bool) : faces248 (fun _ : List Bool => (0:ℤ)) l = 0 := by
      induction l with
      | nil => rfl
      | cons b l ih => rw [faces248,ih,sub_zero]
    simp only [map_zero]
    exact h x
  map_add' a b := by
    simpa only [one_mul] using selectedV7248Faces x (fun t => F t (a+b))
      (fun t => F t a) (fun t => F t b) 1 (by intro t _; simp only [map_add,one_mul])

def sign259 (x : List Bool) := (-1:ℤ)^(x.length-1)
theorem selectedV7259Tensor (f : charts250 k) (a : Bool) (x : List Bool) (r : ℕ) :
    fibre259 ((tower250 k).delta f) (a::x) (r+1) =
      horizontal259 (a::x) (fun l => fibre259 f l (r+1)) +
      sign259 (a::x) • del242 (fibre259 f (a::x) r) := by
  apply selectedV7231Ext
  intro s
  let y := trace249 (r+2) (ix242 (r+1))
  have u : y.length = r+2 := selectedV7250Trace _ _
  have e := selectedV7259Vertical s y u (fun l => grid248 (a::x) l (f.val _ s))
    (fibre259 f (a::x) r) (fun z h => (selectedV7259Eval f _ s z h).symm)
  unfold local249 at e
  have j : win242 (del242 (fibre259 f (a::x) r)) s (read249 0 y) =
      del242 (fibre259 f (a::x) r) (B s) := by
    rw [← selectedV7242Id]
    exact selectedV7242Win _ _ fun i h => selectedV7249Read _ _ _ i (by omega)
  rw [j] at e
  have t : grid248 (a::x) y (faces248 (f.val _ s)) =
      faces248 (fun l => grid248 l y (f.val _ s)) (a::x) +
      (-1:ℤ)^x.length * faces248 (fun l => grid248 (a::x) l (f.val _ s)) y := by
    exact selectedV7248Boundary _ _ _ _ _ (.inr (f.property.2 _ _))
  rw [e] at t
  rw [AddMonoidHom.add_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
  change fibre259 _ _ _ (B s) = faces248 (fun l => fibre259 f l (r+1) (B s)) (a::x) + _
  simp only [fibre259,selectedV7231Basis]
  exact t

theorem selectedV7259Deck (f : charts250 k) (x : List Bool) (z : C233 n) :
    fibre259 f (x.map Bool.not) n (swap233 n z) = k * fibre259 f x n z := by
  have h : turn243 (fibre259 f (x.map Bool.not) n) = k • fibre259 f x n := by
    apply selectedV7231Ext
    intro s
    have t := selectedV7249Grid Bool.not id k _ _ (f.property.1 (.deck s)) x
      (trace249 (n+1) (ix242 n))
    rw [List.map_id] at t
    simp only [turn243,AddMonoidHom.comp_apply,swap233,selectedV7231Basis,fibre259,
      AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
    exact t
  simpa only [turn243,AddMonoidHom.comp_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,
    Int.cast_id] using DFunLike.congr_fun h z

theorem selectedV7259Empty (f : charts250 k) (n : ℕ) : fibre259 f [] n = 0 := by
  apply selectedV7231Ext
  intro s
  rw [fibre259,selectedV7231Basis]
  rfl

theorem selectedV7259Level (f : charts250 k) {i : ℤ} (h : f ∈ (tower250 k).level i)
    (r : ℕ) (u : (r:ℤ) < i) (x : List Bool) (a : skeleton248 r x) (m : ℕ) :
    fibre259 f x m = 0 := by
  apply selectedV7231Ext
  intro s
  rw [fibre259,selectedV7231Basis]
  exact selectedV7248Grid _ (selectedV7248Skeleton r) _ (h m s r u) _ _ a
end Tensor

section Carrier
variable {J : Type} (V : J → Set U) (o : ∀ j, IsOpen (V j)) (c : ∀ z, ∃ j, z ∈ V j)

def null259 (f : charts250 k) := ∀ m (s : Sim231 U m), fits256 V s → f.val m s = 0

theorem selectedV7259Null (f : charts250 k) (h : null259 V f) (x : List Bool) (r : ℕ) :
    smallCh256 V r ≤ (fibre259 f x r).ker := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,a,rfl⟩
  change fibre259 f x r (B s) = 0
  rw [fibre259,selectedV7231Basis,h _ s a]
  exact selectedV7248Grid (fun _ => True) (fun _ _ => trivial) _
    (fun _ _ => rfl) _ _ trivial

theorem selectedV7259NullD (f : charts250 k) (h : null259 V f) :
    null259 V ((tower250 k).delta f) := by
  intro r s a
  change faces248 (f.val r s) = 0
  rw [h _ _ a]
  simpa using selectedV7248Minus (0 : Test248 Bool (Index249 r)) 0

def op259 (f : charts250 k) (x : List Bool) (r : ℕ) : Co242 r :=
  sign259 x • (fibre259 f x (r+1)).comp (K256 V o c r)

theorem selectedV7259Op (f : charts250 k) (x : List Bool) (z : C233 n) :
    op259 V o c f x n z = sign259 x * fibre259 f x (n+1) (K256 V o c n z) := by
  rw [op259,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id,AddMonoidHom.comp_apply]

theorem selectedV7259Sign (f : charts250 k) (h : null259 V f) (x : List Bool) (r : ℕ) :
    turn243 (op259 V o c f (x.map Bool.not) r) = k • op259 V o c f x r := by
  apply selectedV7231Ext
  intro s
  let u := deck233.hom.comp s
  let t := max (depth256 V o c s) (depth256 V o c u)
  rw [turn243,AddMonoidHom.comp_apply,swap233,selectedV7231Basis,
    AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id,selectedV7259Op,selectedV7259Op]
  rw [← selectedV7256StableValue V o c _ (selectedV7259Null V f h (x.map Bool.not) _) u t
      (le_max_right _ _),
    ← selectedV7256StableValue V o c _ (selectedV7259Null V f h x _) s t (le_max_left _ _)]
  have e : track256 u t = swap233 (r+1) (track256 s t) := by
    unfold u track256
    rw [← selectedV7256Natural]
    rfl
  rw [e,selectedV7259Deck,sign259,List.length_map,sign259,mul_left_comm]

theorem selectedV7259Horizontal (f : charts250 k) (a : Bool) (x : List Bool)
    (z : C233 n) :
    faces248 (fun l => op259 V o c f l n z) (a::x) =
      -sign259 (a::x) * horizontal259 (a::x) (fun l => fibre259 f l (n+1))
        (K256 V o c n z) := by
  let G := fun l => fibre259 f l (n+1) (K256 V o c n z)
  have t := selectedV7248Faces (a::x) (fun l => op259 V o c f l n z)
    (fun _ => (0:ℤ)) G (-sign259 (a::x)) (by
      intro l e
      simp only [selectedV7259Op,zero_add]
      cases l with
      | nil => simp [G,selectedV7259Empty]
      | cons b l =>
        have r : x.length = l.length+1 := by simp only [List.length_cons] at e; omega
        simp only [G,sign259,List.length_cons,Nat.add_sub_cancel,r,pow_succ,mul_neg_one,neg_neg])
  have zero : faces248 (fun _ : List Bool => (0:ℤ)) (a::x) = 0 := by
    have q := congrFun (selectedV7248Minus (0 : Fn248 Bool) 0) (a::x)
    simpa using q
  rw [zero,zero_add] at t
  exact t

theorem selectedV7259Cancel (f : charts250 k) (h : null259 V f) (a : Bool)
    (x : List Bool) (z : C233 (n+1)) :
    op259 V o c ((tower250 k).delta f) (a::x) (n+1) z +
      (faces248 (fun l => op259 V o c f l (n+1) z) (a::x) +
        sign259 (a::x) * op259 V o c f (a::x) n (d n z)) =
      fibre259 f (a::x) (n+1) z := by
  have b := congrArg (fibre259 f (a::x) (n+1)) (selectedV7256RelativeHom V o c z)
  have j := AddMonoidHom.mem_ker.mp (selectedV7259Null V f h (a::x) _
    (selectedV7256Projection V o c z))
  rw [map_sub,j,sub_zero,map_add] at b
  rw [selectedV7259Horizontal,selectedV7259Op,selectedV7259Op,selectedV7259Tensor,
    AddMonoidHom.add_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id,
    del242,AddMonoidHom.comp_apply,b]
  have sq : sign259 (a::x) ^ 2 = 1 := by
    rw [sign259,← pow_mul,mul_comm _ 2,pow_mul,neg_one_sq,one_pow]
  linear_combination
    (fibre259 f (a::x) (n+1) (d (n+1) (K256 V o c (n+1) z)) +
      fibre259 f (a::x) (n+1) (K256 V o c n (d n z))) * sq

theorem selectedV7259Bottom (f : charts250 k) (h : null259 V f) (a : Bool)
    (x : List Bool) (z : C233 0) :
    op259 V o c ((tower250 k).delta f) (a::x) 0 z +
      faces248 (fun l => op259 V o c f l 0 z) (a::x) = fibre259 f (a::x) 0 z := by
  have e := AddMonoidHom.mem_ker.mp (selectedV7256FixedK V o c (selectedV7256Points V c z))
  have j := AddMonoidHom.mem_ker.mp (selectedV7259Null V f h (a::x) _ (selectedV7256Points V c z))
  rw [selectedV7259Horizontal,selectedV7259Op,e,map_zero,map_zero,mul_zero,mul_zero,zero_add,j]

def table259 (f : charts250 k) (s : Sim231 U n) : Bi248 Bool (Index249 n) :=
  fun x y => if y = [] then 0 else local249 (op259 V o c f x (y.length-1)) s y

theorem selectedV7259Table (f : charts250 k) (s : Sim231 U n) (x : List Bool)
    (y : List (Index249 n)) (e : y.length = m+1) :
    table259 V o c f s x y = local249 (op259 V o c f x m) s y := by
  have h : y ≠ [] := by intro j; simp [j] at e
  rw [table259,if_neg h,e,Nat.add_sub_cancel]

theorem selectedV7259List (F : Co242 p) (t : Sim231 U n) (v : Index249 m → Index249 n)
    (b : Index249 m) (y : List (Index249 m)) (e : y.length = p := by rfl) :
    local249 F t ((b::y).map v) = local249 F (pack242 t v) (b::y) := by
  subst p
  have a := selectedV7249Natural F t v (read249 b (b::y))
  have r : trace249 (y.length+1) (read249 b (b::y)) = b::y := selectedV7251List b (b::y)
  rw [r,← selectedV7250MapTrace,r] at a
  exact a.symm

theorem selectedV7259Glue (f : charts250 k) (h : null259 V f)
    {s : Sim231 U m} {t : Sim231 U n} {u v j} (e : arrow250 k s t u v j)
    (x : List Bool) (y : List (Index249 m)) :
    table259 V o c f t (x.map u) (y.map v) = j * table259 V o c f s x y := by
  cases y with
  | nil => simp [table259]
  | cons b y =>
    rw [selectedV7259Table _ _ _ _ _ _ _ (show ((b::y).map v).length = y.length+1 by rw [List.length_map,List.length_cons]),
      selectedV7259Table _ _ _ _ _ _ _ (show (b::y).length = y.length+1 from rfl)]
    cases e with
    | restrict w θ =>
      rw [List.map_id,one_mul]
      exact selectedV7259List _ _ _ b y
    | deck w =>
      rw [List.map_id,local249,local249,← selectedV7243Window,selectedV7259Sign V o c f h,
        win242,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
      rfl

def lift259 (f : charts250 k) (h : null259 V f) : charts250 k :=
  ⟨fun _ s => cut248 (table259 V o c f s),by
    refine ⟨?_,fun _ _ => rfl⟩
    intro m n s t u v j e
    exact selectedV7249Cut u v j _ _ (selectedV7259Glue V o c f h e)⟩

theorem selectedV7259Sum (f : charts250 k) (h : null259 V f) (s : Sim231 U n)
    (a : Bool) (x : List Bool) (b : Index249 n) (y : List (Index249 n)) :
    table259 V o c ((tower250 k).delta f) s (a::x) (b::y) +
      tensor248 (table259 V o c f s) (a::x) (b::y) =
      grid248 (a::x) (b::y) (f.val n s) := by
  have e (g : charts250 k) (l : List Bool) :
      table259 V o c g s l (b::y) = local249 (op259 V o c g l y.length) s (b::y) :=
    selectedV7259Table _ _ _ _ _ _ _ rfl
  rw [tensor248,← selectedV7259Eval f _ s _ (show (b::y).length = y.length+1 from rfl)]
  simp only [e]
  cases y with
  | nil =>
    rw [selectedV7248Cons (table259 V o c f s (a::x)),faces248,show table259 V o c f s (a::x) [] = 0 from rfl,
      sub_zero,mul_zero,add_zero]
    exact selectedV7259Bottom V o c f h a x _
  | cons j y =>
    rw [selectedV7259Vertical s _ (show (b::j::y).length = y.length+2 from rfl)
      (table259 V o c f s (a::x)) (op259 V o c f (a::x) y.length)
      (fun z t => selectedV7259Table _ _ _ _ _ _ _ t)]
    exact selectedV7259Cancel V o c f h a x _

theorem selectedV7259Round (f : charts250 k) (h : null259 V f) :
    lift259 V o c ((tower250 k).delta f) (selectedV7259NullD V f h) +
      (tower250 k).delta (lift259 V o c f h) = round250 k f := by
  apply Subtype.ext
  funext n s l
  change cut248 (table259 V o c ((tower250 k).delta f) s) l +
    faces248 (cut248 (table259 V o c f s)) l = round248 (f.val n s) l
  cases l with
  | nil => rfl
  | cons z l =>
    have a := selectedV7248Cuts (table259 V o c ((tower250 k).delta f) s)
      (fun x y => grid248 x y (f.val n s)) (tensor248 (table259 V o c f s)) (z::l)
      (fun i x j y => eq_sub_of_add_eq (selectedV7259Sum V o c f h s i x j y))
    have b : table259 V o c f s [] (z.2::l.map Prod.snd) = 0 := by
      rw [selectedV7259Table V o c f s [] _ (show (z.2::l.map Prod.snd).length =
        (l.map Prod.snd).length+1 from rfl),local249,win242,selectedV7259Op,
        selectedV7259Empty,AddMonoidHom.zero_apply,mul_zero]
    rw [selectedV7248CutChain _ (fun _ => rfl) _ _,b,add_zero] at a
    exact eq_sub_iff_add_eq.mp a

def H259 (f : charts250 k) (h : null259 V f) := prism250 k f + lift259 V o c f h

theorem selectedV7259Hom (f : charts250 k) (h : null259 V f) :
    H259 V o c ((tower250 k).delta f) (selectedV7259NullD V f h) +
      (tower250 k).delta (H259 V o c f h) = f := by
  have a := selectedV7250Shuffle k f f.property.2
  have b := selectedV7259Round V o c f h
  unfold H259
  rw [map_add,add_add_add_comm,a,b,sub_add_cancel]

theorem selectedV7259Keep (f : charts250 k) (h : null259 V f) (i : ℤ)
    (e : f ∈ (tower250 k).level i) : H259 V o c f h ∈ (tower250 k).level i := by
  refine ((tower250 k).level i).add_mem (selectedV7250PrismLevel k i f e) ?_
  intro n s p a
  apply selectedV7248Cut _ (selectedV7248Skeleton p)
  intro x y g
  change table259 V o c f s x y = 0
  rw [table259]
  split
  · rfl
  rw [local249,win242,selectedV7259Op,selectedV7259Level f e p a x g,
    AddMonoidHom.zero_apply,mul_zero]

theorem selectedV7259Vanish (f : charts250 k) (h : null259 V f) :
    null259 V (H259 V o c f h) := by
  intro n s a
  funext l
  have u : inside248 (fun _ => True) (f.val n s) := by rw [h _ _ a]; intro _ _; rfl
  have v : inside248 (fun _ => True) (cut248 (table259 V o c f s)) := by
    apply selectedV7248Cut _ (fun _ _ => trivial)
    intro x y _
    cases y with
    | nil => rfl
    | cons b y =>
      rw [selectedV7259Table V o c f s x _ (show (b::y).length = y.length+1 from rfl),
        local249,win242,selectedV7259Op]
      have r := selectedV7258Pack V (m := y.length) (n := n) ⟨s,a⟩
        (fun i => read249 0 (b::y) i.val)
      have t := AddMonoidHom.mem_ker.mp (selectedV7256FixedK V o c
        (AddSubgroup.subset_closure ⟨_,r,rfl⟩))
      rw [t,map_zero,mul_zero]
  exact (congrArg₂ (· + ·) (selectedV7248PrismSupport (l.length-1) _ (fun _ _ => trivial)
    _ u l trivial) (v l trivial)).trans (zero_add _)

theorem selectedV7259Res (f : charts250 k) :
    res258 V k f = 0 ↔ null259 V f := by
  constructor
  · intro e n s a
    exact congrArg (fun g : Small258 V k => g.val n ⟨s,a⟩) e
  intro h
  exact Subtype.ext (funext fun n => funext fun s => h n s.val s.property)

variable (stable : ∀ m (s : Sim231 U m), fits256 V (deck233.hom.comp s) ↔ fits256 V s)
include stable in
theorem selectedV7259Extend (i : ℤ) (y : Small258 V k) (hy : y ∈ (tower258 V k).level i) :
    ∃ f ∈ (tower250 k).level i, res258 V k f = y := by
  classical
  let g := rep258 V k y
  let F : sections251 k := ⟨fun m s b =>
    if fits256 V s then (compare251 k g).val m s b else 0,by
      constructor
      · intro m s b d' e
        simp only [(compare251 k g).property.1 m s b d' e]
      intro m s b
      simp only [stable m s,(compare251 k g).property.2]
      split <;> simp⟩
  refine ⟨(compare251 k).symm F,(selectedV7251Relative k i F).mp ?_,?_⟩
  · intro m s b p a t
    change (if fits256 V s then singular251 k g m s b else 0) = 0
    split
    · rename_i r
      have e : res258 V k g ∈ (tower258 V k).level i := by
        unfold g; rwa [selectedV7258Rep]
      apply e m ⟨s,r⟩ p a
      rw [sample250,selectedV7250MapTrace]
      exact (selectedV7251Cell _ _ _).mp t
    rfl
  apply selectedV7258Inject V k
  funext b m
  apply selectedV7258Ext
  intro s
  rw [selectedV7258Sample,selectedV7258Sample]
  change (compare251 k ((compare251 k).symm F)).val m s.val b = _
  rw [AddEquiv.apply_symm_apply]
  change (if fits256 V s.val then (compare251 k g).val m s.val b else 0) = _
  rw [if_pos s.property]
  exact congrArg (fun z : Small258 V k => z.val m s (sample250 m b)) (selectedV7258Rep V k y)

include o c stable in
theorem selectedV7259Fill (i : ℤ) : fill253 (restrict258 V k) i := by
  intro f a b t
  obtain ⟨g,u,e⟩ := selectedV7259Extend V stable (i+1) (res258 V k f) t
  have j := (selectedV7259Res V (f-g)).mp (by rw [map_sub,e,sub_self])
  have r := ((tower250 k).level i).sub_mem a ((tower250 k).lower (by omega : i ≤ i+1) u)
  have z : (tower250 k).delta (f-g) ∈ (tower250 k).level (i+1) := by
    rw [map_sub]
    exact ((tower250 k).level _).sub_mem b ((tower250 k).preserves _ _ u)
  refine ⟨_,selectedV7259Keep V o c _ j i r,?_,?_⟩
  · have m := ((tower250 k).level (i+1)).add_mem
      (selectedV7259Keep V o c _ (selectedV7259NullD V _ j) (i+1) z) u
    rw [eq_sub_of_add_eq (selectedV7259Hom V o c _ j)] at m
    convert m using 1
    abel
  change res258 V k _ ∈ _
  rw [(selectedV7259Res V _).mpr (selectedV7259Vanish V o c (f-g) j)]
  exact AddSubgroup.zero_mem _

def direct259 (k : ℤ) :
    FilterMap245 (image250 (double250 k)) (image250 (normalize258 V k)) where
  f := ((res258 V k).comp (double250 k).f.range.subtype).codRestrict _ (by
    rintro ⟨_,y,rfl⟩
    exact ⟨res258 V k y,selectedV7258Commute V k y⟩)
  levels := fun i x a => (restrict258 V k).levels i x.val a
  chain := fun _ => rfl

theorem selectedV7259Fixed (x : (double250 k).f.range) :
    (double250 k).f x.val = x.val := by
  obtain ⟨u,e⟩ := x.property
  rw [← e,selectedV7250DoubleIdem]

include stable in
theorem selectedV7259Lift (i : ℤ) (y : (normalize258 V k).f.range)
    (hy : y ∈ (image250 (normalize258 V k)).level i) :
    ∃ x ∈ (image250 (double250 k)).level i, (direct259 V k).f x = y := by
  obtain ⟨f,a,e⟩ := selectedV7259Extend V stable i y.val hy
  refine ⟨_,(project250 (double250 k)).levels _ _ a,Subtype.ext ?_⟩
  change res258 V k ((double250 k).f f) = y.val
  rw [← selectedV7258Commute,e]
  exact congrArg Subtype.val (selectedV7258Lift V k y)

include o c stable in
theorem selectedV7259Kernel (i : ℤ) : fill253 (direct259 V k) i := by
  intro x a b t
  obtain ⟨w,u,e,j⟩ := selectedV7259Fill V o c stable (k := k) i x.val a b t
  refine ⟨_,(project250 (double250 k)).levels _ _ u,?_,?_⟩
  · have z := (double250 k).levels _ _ e
    rw [map_sub,selectedV7259Fixed,(double250 k).chain] at z
    exact z
  change res258 V k ((double250 k).f w) ∈ (tower258 V k).level (i+1)
  rw [← selectedV7258Commute]
  exact (normalize258 V k).levels _ _ j

include o c stable in
theorem selectedV7259Serre (k : ℤ) (r : ℕ) :
    ∃ e : ∀ i, Page245 (image250 (double250 k)) r i ≃+
      Page245 (image250 (normalize258 V k)) r i,
      (∀ i x, e i x = pageMap245 (direct259 V k) r i x) ∧
      ∀ i x, pageD245 (image250 (normalize258 V k)) r i (e i x) =
        e (i+r+1) (pageD245 (image250 (double250 k)) r i x) := by
  apply selectedV7253Pages
  intro i
  apply selectedV7253Local
  · intro y a
    obtain ⟨x,b,t⟩ := selectedV7259Lift V stable i y a
    exact ⟨x,b,by rw [t,sub_self]; exact AddSubgroup.zero_mem _⟩
  exact selectedV7259Kernel V o c stable i
end Carrier

section Local
open KUOS.Architecture.QiC60SharedEdgeV7120 KUOS.Architecture.QiC60KanV7240
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
structure Map259 where
  bot : C(X₀,X₀)
  top : C(U,U)
  down : ∀ t, down230 (top t) = bot (down230 t)
  equiv : ∀ t, top (deck233.hom t) = deck233.hom (top t)

def id259 : Map259 := ⟨ContinuousMap.id _,ContinuousMap.id _,fun _ => rfl,fun _ => rfl⟩
def compose259 (f g : Map259) : Map259 :=
  ⟨f.bot.comp g.bot,f.top.comp g.top,fun t => (f.down _).trans (congrArg f.bot (g.down t)),
    fun t => (congrArg f.top (g.equiv t)).trans (f.equiv _)⟩

variable (f : Map259)
def base259 (F : coc244 n) : coc244 n :=
  ⟨F.val.comp (push236 (X := X₀) (Y := X₀) f.bot n),fun x => by
    rw [AddMonoidHom.comp_apply,← selectedV7240Push]
    exact F.property _⟩
def minus259 (A : minus247 n) : minus247 n :=
  ⟨A.val.comp (push236 (X := U) (Y := U) f.top n),by
    have e : (push236 (X := U) (Y := U) f.top n).comp (swap233 n) =
        (swap233 n).comp (push236 (X := U) (Y := U) f.top n) := by
      apply selectedV7231Ext
      intro s
      simp only [AddMonoidHom.comp_apply,push236,swap233,selectedV7231Basis]
      exact congrArg (basis231 (X := U)) (ContinuousMap.ext fun t => f.equiv (s t))
    intro x
    change A.val (push236 (X := U) (Y := U) f.top n (x + swap233 n x)) = 0
    rw [map_add,show push236 (X := U) (Y := U) f.top n (swap233 n x) =
      swap233 n (push236 (X := U) (Y := U) f.top n x) from DFunLike.congr_fun e x]
    exact A.property _⟩

def signPull259 (A : signed247 n) : signed247 n :=
  ⟨(minus259 f (n := n) ⟨A.val,A.property.2⟩).val,by
    intro x
    change A.val (push236 (X := U) (Y := U) f.top n (d n x)) = 0
    rw [← selectedV7240Push]
    exact A.property.1 _,(minus259 f (n := n) ⟨A.val,A.property.2⟩).property⟩

def atom259 : Atom251 → Atom251
  | .base F => .base (base259 f F)
  | .twist A => .twist (signPull259 f A)

theorem selectedV7259EvalPull (a : Atom251) (s : Sim231 U n) (x : ℕ → Index249 n) :
    eval251 s x (atom259 f a) = eval251 (f.top.comp s) x a := by
  cases a with
  | base F =>
    rw [atom259,eval251,eval251,selectedV7251Down,selectedV7251Down]
    have e : down230.comp (f.top.comp s) = f.bot.comp (down230.comp s) :=
      ContinuousMap.ext fun t => f.down (s t)
    rw [e,win245,base259,AddMonoidHom.comp_apply,push236,selectedV7231Basis]
    rfl
  | @twist p A =>
    change A.val (push236 (X := U) (Y := U) f.top p
      (B (pack242 s (fun j : Fin (p+1) => x j.val)))) = win242 A.val (f.top.comp s) x
    rw [push236,selectedV7231Basis]
    rfl

theorem selectedV7259Degree (a : Atom251) : deg251 (atom259 f a) = deg251 a := by
  cases a <;> rfl

theorem selectedV7259Multiply (a b : Atom251) :
    atom259 f (mul251 a b) = mul251 (atom259 f a) (atom259 f b) := by
  apply selectedV7251Ext
  · simp only [selectedV7259Degree,selectedV7251Deg]
  · cases a <;> cases b <;> rfl
  intro m s x
  rw [selectedV7259EvalPull,selectedV7251AW,selectedV7251AW,
    selectedV7259EvalPull,selectedV7259EvalPull,selectedV7259Degree]

theorem selectedV7259Respect {a b : Atom251} (e : same251 a b) :
    same251 (atom259 f a) (atom259 f b) := by
  cases e with
  | @baseEq m F G h =>
    apply same251.baseEq
    rw [← sub_eq_zero,← map_sub] at h ⊢
    change QuotientAddGroup.mk (F-G) = (0 : H245 m) at h
    rw [QuotientAddGroup.eq_zero_iff] at h
    obtain ⟨Q,r⟩ := h
    change dprev245 m Q = F.val - G.val at r
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    refine ⟨Q.comp (push236 (X := X₀) (Y := X₀) f.bot (m-1)),?_⟩
    apply AddMonoidHom.ext
    intro x
    have u := (DFunLike.congr_fun r (push236 (X := X₀) (Y := X₀) f.bot m x))
    change dprev245 m _ x = (F.val-G.val) (push236 (X := X₀) (Y := X₀) f.bot m x)
    rw [← u]
    cases m with
    | zero => rfl
    | succ m =>
      change Q (push236 (X := X₀) (Y := X₀) f.bot m (boundary236 X₀ m x)) =
        Q (boundary236 X₀ m (push236 (X := X₀) (Y := X₀) f.bot (m+1) x))
      rw [selectedV7240Push]
  | @twistEq m A C' h =>
    apply same251.twistEq
    cases m with
    | zero => rfl
    | succ m =>
      change cls247 m A = cls247 m C' at h
      change cls247 m (signPull259 f A) = cls247 m (signPull259 f C')
      rw [← sub_eq_zero,← map_sub,selectedV7247Exact] at h ⊢
      obtain ⟨Q,r⟩ := h
      refine ⟨minus259 f Q,?_⟩
      intro x
      change (A-C').val (push236 (X := U) (Y := U) f.top (m+1) x) =
        Q.val (push236 (X := U) (Y := U) f.top m (d m x))
      rw [r,selectedV7240Push]

def action259 : Read256 Geo257 where
  val a := read257 (atom259 f a)
  respect := fun _ _ e => geometric257.respect _ _ (selectedV7259Respect f e)
  scale := by
    intro m a
    have h : atom259 f (scale251 m a) = scale251 m (atom259 f a) := by cases a <;> rfl
    rw [h]
    exact geometric257.scale m _
  unit := by
    have e : atom259 f u251 = u251 := by
      apply selectedV7251Ext (atom259 f u251) u251 rfl rfl
      intro n s x
      rw [selectedV7259EvalPull,selectedV7251One,selectedV7251One]
    rw [e]
    rfl
  prod := by
    intro a b
    rw [selectedV7259Multiply]
    exact geometric257.prod _ _

def form259 : Geo257 →+* Form248 where
  toFun := norm257
  map_add' := map_add norm257
  map_zero' := map_zero norm257
  map_one' := (selectedV7257Read u251).trans selectedV7251U
  map_mul' := selectedV7257Product

def geo259 : Geo257 →+* Geo257 :=
  (selectedV7256Factor (action259 f)).exists.choose.comp form259
def mixed259 : Mixed258 →+* Mixed258 :=
  ring258.symm.toRingHom.comp ((geo259 f).comp ring258.toRingHom)

theorem selectedV7259Geo (a : Atom251) : geo259 f (read257 a) = read257 (atom259 f a) := by
  change (selectedV7256Factor (action259 f)).exists.choose (norm257 (read257 a)) = _
  rw [selectedV7257Read]
  exact (selectedV7256Factor (action259 f)).exists.choose_spec a

theorem selectedV7259Natural (x : Mixed258) :
    ring258 (mixed259 f x) = geo259 f (ring258 x) := ring258.apply_symm_apply _

theorem selectedV7259Mixed (a : Atom251) : mixed259 f (read258 a) = read258 (atom259 f a) := by
  apply ring258.injective
  rw [selectedV7259Natural,read258,read258,RingEquiv.apply_symm_apply,
    RingEquiv.apply_symm_apply,selectedV7259Geo]

theorem selectedV7259Ext (g h : Geo257 →+* Geo257)
    (e : ∀ a, g (read257 a) = h (read257 a)) : g = h := by
  apply RingHom.ext
  intro x
  obtain ⟨l,rfl⟩ := selectedV7257Span x
  induction l with
  | nil => exact (map_zero g).trans (map_zero h).symm
  | cons a l ih =>
    change g (read257 a + value257 l) = h (read257 a + value257 l)
    rw [map_add,map_add,ih,e]

theorem selectedV7259Identity : geo259 id259 = RingHom.id Geo257 := by
  apply selectedV7259Ext
  intro a
  have e : atom259 id259 a = a := by
    apply selectedV7251Ext _ _ (selectedV7259Degree _ _) (by cases a <;> rfl)
    intro m s x
    rw [selectedV7259EvalPull]
    rfl
  rw [selectedV7259Geo,e]
  rfl

theorem selectedV7259Compose (g : Map259) :
    geo259 (compose259 f g) = (geo259 g).comp (geo259 f) := by
  apply selectedV7259Ext
  intro a
  have e : atom259 (compose259 f g) a = atom259 g (atom259 f a) := by
    apply selectedV7251Ext
    · simp only [selectedV7259Degree]
    · cases a <;> rfl
    intro m s x
    rw [selectedV7259EvalPull,selectedV7259EvalPull,selectedV7259EvalPull]
    rfl
  rw [RingHom.comp_apply,selectedV7259Geo,selectedV7259Geo,selectedV7259Geo,e]

theorem selectedV7259Functor (g : Map259) (x : Mixed258) :
    mixed259 (compose259 f g) x = mixed259 g (mixed259 f x) := by
  apply ring258.injective
  rw [selectedV7259Natural,selectedV7259Natural,selectedV7259Natural,selectedV7259Compose]
  rfl
end Local

section Topology
open unitInterval
abbrev Region259 := ∀ m : ℕ, Labels252 → Set (D m)
def union259 (W : Region259) : Set Real252 :=
  {z | ∃ m b t, t ∈ W m b ∧ chart252 m b t = z}
def compatible259 (W : Region259) :=
  ∀ m b t n e u, chart252 m b t = chart252 n e u → t ∈ W m b → u ∈ W n e

theorem selectedV7259Preimage (W : Region259) (h : compatible259 W) (m : ℕ) (b : Labels252) :
    chart252 m b ⁻¹' union259 W = W m b := by
  ext t
  constructor
  · rintro ⟨n,e,u,a,r⟩
    exact h n e u m b t r a
  exact fun a => ⟨m,b,t,a,rfl⟩

theorem selectedV7259Open (W : Region259) (h : compatible259 W)
    (o : ∀ m b, IsOpen (W m b)) : IsOpen (union259 W) := by
  intro m b
  rw [selectedV7259Preimage W h]
  exact o m b

theorem selectedV7259Neighborhood (W : Region259) (h : compatible259 W)
    (o : ∀ m b, IsOpen (W m b)) (p : ℕ) :
    layer252 p ⊆ union259 W ↔ ∀ m b, ∃ ε : ℝ, 0 < ε ∧ tube258 p m b ε ⊆ W m b := by
  constructor
  · intro a m b
    apply selectedV7258Cofinal _ _ _ _ (o m b)
    rw [← selectedV7259Preimage W h]
    exact Set.preimage_mono a
  intro a z e
  obtain ⟨m,b,t,rfl⟩ := selectedV7252Coverage z
  obtain ⟨ε,u,v⟩ := a m (path252 b)
  exact ⟨m,path252 b,t,v ((selectedV7258Tube _ _ _ u).2 e),rfl⟩

theorem selectedV7259Unique (W : Region259) (S : Set Real252)
    (e : ∀ m b, chart252 m b ⁻¹' S = W m b) : S = union259 W := by
  ext z
  constructor
  · intro a
    obtain ⟨m,b,t,rfl⟩ := selectedV7252Coverage z
    exact ⟨m,path252 b,t,by rw [← e]; exact a,rfl⟩
  rintro ⟨m,b,t,a,rfl⟩
  rw [← e] at a
  exact a

theorem selectedV7259Star (t : D n) (r : I) (x : D n) (a : x ∈ star258 t) :
    mix252 r x t ∈ star258 t := by
  apply Set.mem_iInter.mpr
  intro i
  change 0 < t.val i → 0 < (1-r.val)*x.val i + r.val*t.val i
  intro e
  have u : 0 < x.val i := Set.mem_iInter.mp a i e
  rcases lt_or_eq_of_le r.property.1 with h|h
  · exact add_pos_of_nonneg_of_pos (mul_nonneg (sub_nonneg.mpr r.property.2) u.le)
      (mul_pos h e)
  rw [← h]
  simpa using u

theorem selectedV7259Core (p : ℕ) (t x : D n) (b : Labels252) (r : I)
    (a : x ∈ star258 t) (e : x ∈ core258 p n b) : mix252 r x t ∈ core258 p n b := by
  rw [selectedV7258Core] at e ⊢
  apply selectedV7248Skeleton p _ e
  apply selectedV7258Face
  intro i _ u
  by_contra v
  let j := ix242 n i
  have c : x.val j = 0 := le_antisymm (le_of_not_gt v) (x.property.1 _)
  have g : t.val j = 0 := le_antisymm (le_of_not_gt (fun s => v (Set.mem_iInter.mp a j s)))
    (t.property.1 _)
  exact (ne_of_gt u) (selectedV7252Face r x t j c g)

theorem selectedV7259Contraction (t : D n) :
    ∃ H : C(I × D n,D n), (∀ x, H (0,x) = x) ∧ (∀ x, H (1,x) = t) ∧
      (∀ r, H (r,t) = t) ∧ ∀ r x, x ∈ star258 t → H (r,x) ∈ star258 t ∧
        ∀ p b, x ∈ core258 p n b → H (r,x) ∈ core258 p n b := by
  have c : Continuous (fun z : I × D n => mix252 z.1 z.2 t) := by
    unfold mix252
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    have ct : Continuous (fun z : I × D n => z.1.val) := continuous_subtype_val.comp continuous_fst
    have cu : Continuous (fun z : I × D n => z.2.val i) :=
      (continuous_apply i).comp (continuous_subtype_val.comp continuous_snd)
    exact ((continuous_const.sub ct).mul cu).add (ct.mul continuous_const)
  exact ⟨⟨_,c⟩,fun x => selectedV7252Start x t,fun x => selectedV7252End x t,
    fun r => selectedV7252Fixed r t,fun r x a => ⟨selectedV7259Star t r x a,
      fun p b e => selectedV7259Core p t x b r a e⟩⟩
end Topology

section Trees
variable {Z : Type} [TopologicalSpace Z]
theorem selectedV7259Path {x y : Tree254 Z n} :
    Relation.EqvGen Step255 x y ↔ eval254 x = eval254 y := by
  constructor
  · intro h
    induction h with
    | rel _ _ e => exact selectedV7255Eval e
    | refl => rfl
    | symm _ _ _ e => exact e.symm
    | trans _ _ _ _ _ e g => exact e.trans g
  intro h
  have lift {u v : Tree254 Z n} (a : Relation.ReflTransGen Step255 u v) :
      Relation.EqvGen Step255 u v := by
    induction a with
    | refl => exact .refl _
    | tail _ e ih => exact .trans _ _ _ ih (.rel _ _ e)
  have e : flat255 x = flat255 y := by
    unfold flat255
    congr 1
    exact ContinuousMap.ext (congrFun h)
  have l := lift (selectedV7255Normal x)
  rw [e] at l
  exact .trans _ _ _ l (.symm _ _ (lift (selectedV7255Normal y)))

theorem selectedV7259Seam (a : Fin (q+1)) (hp : 0 < p) (hq : 0 < q)
    (x : Tree254 Z p) (y : Tree254 Z q) (u : Tree254 Z (p+q))
    (h : Relation.EqvGen Step255 (.insertAt a x y) u) (z : Z) :
    seamMark253 a.val p ∈ graph253 (eval254 u z) := by
  rw [← selectedV7259Path.mp h]
  change seamMark253 a.val p ∈ graph253 (graft253 a (eval254 x z) (eval254 y z))
  rw [selectedV7253Graft,if_pos hp,if_pos hq]
  exact Set.mem_insert _ _

theorem selectedV7259Cone {ι : Type} (t : ι → Tree254 Z n) (u : Tree254 Z n)
    (h : ∀ i, Relation.EqvGen Step255 u (t i)) :
    ∃ w, ∀ i, Relation.ReflTransGen Step255 (t i) w := by
  refine ⟨flat255 u,fun i => ?_⟩
  have e : flat255 u = flat255 (t i) := by
    unfold flat255
    congr 1
    exact ContinuousMap.ext (congrFun (selectedV7259Path.mp (h i)))
  rw [e]
  exact selectedV7255Normal _
end Trees

section Global
open KUOS.Architecture.QiC60SharedEdgeV7120
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
variable {J : Type} (V : J → Set X₀)
def cover259 (j : J) : Set U := down230 ⁻¹' V j

theorem selectedV7259Global (o : ∀ j, IsOpen (V j)) (c : ∀ z, ∃ j, z ∈ V j)
    (k : ℤ) (r : ℕ) :
    ∃ e : ∀ i, Page245 (tower258 (cover259 V) k) r i ≃+
      Page245 (image250 (double250 k)) r i,
      ∀ i x, pageD245 (image250 (double250 k)) r i (e i x) =
        e (i+r+1) (pageD245 (tower258 (cover259 V) k) r i x) := by
  obtain ⟨a,_,da⟩ := selectedV7258Pages (cover259 V) k r
  obtain ⟨b,_,db⟩ := selectedV7259Serre (cover259 V)
    (fun j => (o j).preimage down230.continuous) (fun z => c (down230 z))
    (selectedV7258Stable V) k r
  refine ⟨fun i => (a i).trans (b i).symm,?_⟩
  intro i x
  apply (b (i+r+1)).injective
  simp only [AddEquiv.trans_apply,← db,AddEquiv.apply_symm_apply,da]

theorem selectedV7259Coinvariants (f : Map259) (m : ℕ) :
    ∃ P : Tw233 m →+ Tw233 m, ∀ F : Co258 m,
      dual258 m (F.comp P) = minus259 f (dual258 m F) := by
  obtain ⟨P,e,_⟩ := selectedV7258Pull m f.top f.equiv
  refine ⟨P,fun F => Subtype.ext (AddMonoidHom.ext fun x => ?_)⟩
  exact congrArg F (e x)

theorem selectedV7259MixedId (x : Mixed258) : mixed259 id259 x = x := by
  apply ring258.injective
  rw [selectedV7259Natural,selectedV7259Identity]
  rfl
end Global

section Descent
open unitInterval
theorem selectedV7259Surjective : Function.Surjective read256 := by
  intro z
  obtain ⟨m,e,t,rfl⟩ := selectedV7252Coverage z
  exact ⟨⟨m,fun i => e i.val,t⟩,congrFun (selectedV7256Pad m e) t⟩

theorem selectedV7259Final (S : Set Real252) :
    IsOpen S ↔ ∀ m (e : Fin m → Bool), IsOpen (chart256 e ⁻¹' S) := by
  constructor
  · intro h m e
    exact h m (path252 (pad256 e))
  intro h m b
  have t := h m (fun i => edge252 b i.val)
  rwa [selectedV7256Pad,selectedV7252Normalize] at t

theorem selectedV7259Partial {Y : Type} [TopologicalSpace Y]
    (S : Set Real252) (g : Cell256 → Y)
    (same : ∀ x y, read256 x ∈ S → path257 (word256 x) (word256 y) → g x = g y)
    (cont : ∀ m (e : Fin m → Bool) (T : Set Y), IsOpen T →
      IsOpen {t : D m | chart256 e t ∈ S ∧ g ⟨m,e,t⟩ ∈ T}) :
    ∃! F : C(S,Y), ∀ x (h : read256 x ∈ S), F ⟨read256 x,h⟩ = g x := by
  let L (z : Real252) := (selectedV7259Surjective z).choose
  have r (z) : read256 (L z) = z := (selectedV7259Surjective z).choose_spec
  have a (x) (h : read256 x ∈ S) : g (L (read256 x)) = g x :=
    (same x _ h ((selectedV7257Nerve _ _).mpr (r _).symm)).symm
  have c : Continuous (fun z : S => g (L z.val)) := by
    apply continuous_def.mpr
    intro T h
    have e : IsOpen {z : Real252 | z ∈ S ∧ g (L z) ∈ T} := by
      rw [selectedV7259Final]
      intro m b
      convert cont m b T h using 1
      ext t
      change (read256 ⟨m,b,t⟩ ∈ S ∧ g (L (read256 ⟨m,b,t⟩)) ∈ T) ↔ _
      exact and_congr_right fun u => by rw [a _ u]
    convert e.preimage (continuous_subtype_val : Continuous (Subtype.val : S → Real252)) using 1
    ext z
    exact ⟨fun u => ⟨z.property,u⟩,fun u => u.2⟩
  refine ⟨⟨_,c⟩,a,?_⟩
  intro F h
  apply ContinuousMap.ext
  rintro ⟨z,hz⟩
  obtain ⟨x,rfl⟩ := selectedV7259Surjective z
  exact (h x hz).trans (a x hz).symm

theorem selectedV7259Retract (S : Set Real252) (p : ℕ) (A : layer252 p ⊆ S)
    (g : Cell256 → C(I,Real252))
    (same : ∀ x y, read256 x ∈ S → path257 (word256 x) (word256 y) → g x = g y)
    (cont : ∀ m (e : Fin m → Bool) (T : Set C(I,Real252)), IsOpen T →
      IsOpen {t : D m | chart256 e t ∈ S ∧ g ⟨m,e,t⟩ ∈ T})
    (laws : ∀ x, read256 x ∈ S → g x 0 = read256 x ∧ g x 1 ∈ layer252 p ∧
      (∀ t, g x t ∈ S) ∧ (read256 x ∈ layer252 p → ∀ t, g x t = read256 x)) :
    ∃ H : C(S × I,Real252), (∀ z : S, H (z,0) = z.val ∧ H (z,1) ∈ layer252 p ∧
      ∀ t, H (z,t) ∈ S) ∧ ∀ z (h : z ∈ layer252 p) t, H (⟨z,A h⟩,t) = z := by
  obtain ⟨F,e,_⟩ := selectedV7259Partial S g same cont
  refine ⟨F.uncurry,?_,?_⟩
  · rintro ⟨z,hz⟩
    obtain ⟨x,rfl⟩ := selectedV7259Surjective z
    change F ⟨read256 x,hz⟩ 0 = _ ∧ F ⟨read256 x,hz⟩ 1 ∈ _ ∧ ∀ t, F ⟨read256 x,hz⟩ t ∈ S
    rw [e]
    exact ⟨(laws x hz).1,(laws x hz).2.1,(laws x hz).2.2.1⟩
  intro z h t
  obtain ⟨x,rfl⟩ := selectedV7259Surjective z
  exact (congrArg (fun u : C(I,Real252) => u t) (e x (A h))).trans ((laws x (A h)).2.2.2 h t)
end Descent

#print axioms selectedV7259Trace
#print axioms selectedV7259Eval
#print axioms selectedV7259Vertical
#print axioms selectedV7259Tensor
#print axioms selectedV7259Deck
#print axioms selectedV7259Empty
#print axioms selectedV7259Level
#print axioms selectedV7259Null
#print axioms selectedV7259NullD
#print axioms selectedV7259Op
#print axioms selectedV7259Sign
#print axioms selectedV7259Horizontal
#print axioms selectedV7259Cancel
#print axioms selectedV7259Bottom
#print axioms selectedV7259Table
#print axioms selectedV7259List
#print axioms selectedV7259Glue
#print axioms selectedV7259Sum
#print axioms selectedV7259Round
#print axioms selectedV7259Hom
#print axioms selectedV7259Keep
#print axioms selectedV7259Vanish
#print axioms selectedV7259Res
#print axioms selectedV7259Extend
#print axioms selectedV7259Fill
#print axioms selectedV7259Fixed
#print axioms selectedV7259Lift
#print axioms selectedV7259Kernel
#print axioms selectedV7259Serre
#print axioms selectedV7259EvalPull
#print axioms selectedV7259Degree
#print axioms selectedV7259Multiply
#print axioms selectedV7259Respect
#print axioms selectedV7259Geo
#print axioms selectedV7259Natural
#print axioms selectedV7259Mixed
#print axioms selectedV7259Ext
#print axioms selectedV7259Identity
#print axioms selectedV7259Compose
#print axioms selectedV7259Functor
#print axioms selectedV7259Preimage
#print axioms selectedV7259Open
#print axioms selectedV7259Neighborhood
#print axioms selectedV7259Unique
#print axioms selectedV7259Star
#print axioms selectedV7259Core
#print axioms selectedV7259Contraction
#print axioms selectedV7259Path
#print axioms selectedV7259Seam
#print axioms selectedV7259Cone
#print axioms selectedV7259Global
#print axioms selectedV7259Coinvariants
#print axioms selectedV7259MixedId
#print axioms selectedV7259Surjective
#print axioms selectedV7259Final
#print axioms selectedV7259Partial
#print axioms selectedV7259Retract
end
end KUOS.Architecture.QiC60KanV7259
