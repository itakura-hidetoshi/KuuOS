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
      rw [selectedV7259Op,zero_add]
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
      have a := selectedV7249Natural (op259 V o c f x y.length) w θ (read249 b (b::y))
      rw [selectedV7251List,← selectedV7250MapTrace,selectedV7251List] at a
      exact a.symm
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
    rw [selectedV7248Cons,faces248,show table259 V o c f s (a::x) [] = 0 from rfl,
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
        rw [(compare251 k g).property.1 m s b d' e]
      intro m s b
      rw [stable m s,(compare251 k g).property.2]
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
end
end KUOS.Architecture.QiC60KanV7259
