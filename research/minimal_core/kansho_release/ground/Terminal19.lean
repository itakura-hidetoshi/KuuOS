import Region18

/-! Homogeneous terminal comparison for the original gate. Copyright Hidetoshi Itakura. -/
namespace Terminal19
open Region18 Boundary15 DHScale Close16 R85DF
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 8000000
set_option maxRecDepth 8000

def total (v : V) := v.a+v.b+v.c
def numP (v : V) := (v.a+2*v.b+3*v.c)/4
def cross (p q : ℝ) := q*Real.log (2*p)+(1-q)*Real.log (2*(1-p))
def plane (p : ℝ) (v : V) :=
  (numP v-3/5*total v+(v.a+v.c)*(1-entropy (1/4)))*Real.log 2 -
    (numP v*Real.log (2*p)+(total v-numP v)*Real.log (2*(1-p)))
def energy (v : V) := total v*((score (prob v) (Region18.ratio v)-3/5)*Real.log 2)

theorem planeNorm (p : ℝ) (v : V) (m : 0 < total v) :
    plane p v = total v*((prob v-3/5+Region18.ratio v*(1-entropy (1/4)))*Real.log 2 -
      cross p (prob v)) := by
  have a : total v * prob v = numP v := by
    unfold prob numP
    change total v * (_ / (4*total v)) = _
    field_simp
  have b : total v * Region18.ratio v = v.a+v.c := mul_div_cancel₀ _ m.ne'
  unfold plane cross
  linear_combination (Real.log 2 - Real.log (2*p) + Real.log (2*(1-p))) * (-1) * a -
    (1-entropy (1/4))*Real.log 2*b

theorem expandCross (p q : ℝ) (a : 0 < p) (b : p < 1) :
    cross p q = Real.log 2 + q*Real.log p+(1-q)*Real.log (1-p) := by
  unfold cross
  rw [Real.log_mul (by norm_num) a.ne',Real.log_mul (by norm_num) (sub_pos.mpr b).ne']
  ring

theorem touch (v : V) (m : 0 < total v) (a : 0 < prob v) (b : prob v < 1) :
    energy v = plane (prob v) v := by
  rw [planeNorm _ _ m,expandCross _ _ a b]
  unfold energy score
  have e : entropy (prob v)*Real.log 2 =
      -(prob v*Real.log (prob v)+(1-prob v)*Real.log (1-prob v)) :=
    div_mul_cancel₀ _ (Real.log_pos (by norm_num : (1:ℝ) < 2)).ne'
  linear_combination total v * e

theorem support (p : ℝ) (v : V) (m : 0 < total v) (a : 0 < prob v) (b : prob v < 1)
    (c : 0 < p) (d : p < 1) : energy v ≤ plane p v := by
  by_cases h : prob v = p
  · subst p
    exact (touch v m a b).le
  rw [planeNorm _ _ m,expandCross _ _ c d]
  unfold energy score
  apply mul_le_mul_of_nonneg_left _ m.le
  linarith only [entropySupport (prob v) p a b c d h]

theorem positiveCross (p q : ℝ) (a : 0 < p) (b : p < 1/2) (h : q < p) :
    0 < cross p q := by
  have l := logSupport (2*p) 1 (by linarith) (by norm_num) (by linarith)
  have r := logSupport (2*(1-p)) 1 (by linarith) (by norm_num) (by linarith)
  rw [Real.log_one] at l r
  have t := Real.log_lt_log (by linarith : 0 < 2*p) (by linarith : 2*p < 2*(1-p))
  unfold cross
  linarith only [l,r,mul_pos (sub_pos.mpr h) (sub_pos.mpr t)]

theorem upperCross (p q : ℝ) (a : 481/1000 < p) (b : p < 487/1000)
    (c : 483/1000 < q) (d : q < 1/2) : cross p q < 13/10000 := by
  have l := Real.log_le_sub_one_of_pos (by linarith : 0 < 2*p)
  have r := Real.log_le_sub_one_of_pos (by linarith : 0 < 2*(1-p))
  have e := mul_lt_mul_of_pos_right (show 1-2*q < 34/1000 by linarith)
    (show 0 < 1-2*p by linarith)
  unfold cross
  linarith only [mul_le_mul_of_nonneg_left l (show 0 ≤ q by linarith),
    mul_le_mul_of_nonneg_left r (show 0 ≤ 1-q by linarith),e,a]

def X : V := run test ⟨1,0,0⟩
def Z : V := run test ⟨10,0,3⟩

theorem negativeX (p : ℝ) (a : 481/1000 < p) (b : p < 487/1000) : plane p X < 0 := by
  have data : 0 < total X ∧ 0 < Region18.ratio X ∧ prob X < 481/1000 ∧
      prob X-3/5+Region18.ratio X*(11/58) < 0 := by
    norm_num [X,total,Region18.ratio,prob,run,test,List.foldl,move]
  obtain ⟨m,r,q,t⟩ := data
  rw [planeNorm _ _ m]
  apply mul_neg_of_pos_of_neg m
  have u : prob X-3/5+Region18.ratio X*(1-entropy (1/4)) < 0 := by
    linarith [mul_lt_mul_of_pos_left upperQuarter r]
  exact sub_neg.mpr ((mul_neg_of_neg_of_pos u (Real.log_pos (by norm_num))).trans
    (positiveCross _ _ (by linarith) (by linarith) (q.trans a)))

theorem positiveZ (p : ℝ) (a : 481/1000 < p) (b : p < 487/1000) : 0 < plane p Z := by
  have data : 0 < total Z ∧ 0 < Region18.ratio Z ∧ 483/1000 < prob Z ∧ prob Z < 1/2 ∧
      49/10000 < prob Z-3/5+Region18.ratio Z*(3/16) := by
    norm_num [Z,total,Region18.ratio,prob,run,test,List.foldl,move]
  obtain ⟨m,r,q,h,t⟩ := data
  have u : 49/10000 < prob Z-3/5+Region18.ratio Z*(1-entropy (1/4)) := by
    linarith [mul_lt_mul_of_pos_left gapQuarter r]
  have c := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 1/2)
  rw [Real.log_div (by norm_num) (by norm_num),Real.log_one] at c
  rw [planeNorm _ _ m]
  apply mul_pos m
  linarith only [upperCross _ _ a b q h,
    mul_lt_mul_of_pos_right u (Real.log_pos (by norm_num : (1:ℝ) < 2)),c]

def W (x : ℝ × ℝ) := run test (liftP x)
def ord (x y : ℝ × ℝ) := x.2 < y.2 ∧ 3*(y.1-x.1) < 10*(y.2-x.2)

def joinV (r s : ℝ) (v w u : V) : V :=
  ⟨r*v.a+w.a+s*u.a,r*v.b+w.b+s*u.b,r*v.c+w.c+s*u.c⟩

theorem distribute (l : List Bool) (r s : ℝ) (v w u : V) :
    run l (joinV r s v w u) = joinV r s (run l v) (run l w) (run l u) := by
  induction l generalizing v w u with
  | nil => rfl
  | cons i l ih =>
    have e : move i (joinV r s v w u) = joinV r s (move i v) (move i w) (move i u) := by
      cases i <;> simp [move,joinV] <;> (repeat' apply And.intro) <;> ring
    change run l (move i (joinV r s v w u)) = _
    rw [e,ih]
    rfl

theorem formula (x : ℝ × ℝ) :
    W x = ⟨x.1*131381970382708830+712202689186541478+x.2*1838690268332270517,
      x.1*128974004010423027+1456332609134366532+x.2*1789221302633046033,
      x.1*67288656258536679+377811235860030198+x.2*1622319984879562818⟩ := by
  have e : liftP x = joinV x.1 x.2 ⟨1,0,0⟩ ⟨0,1,0⟩ ⟨0,0,1⟩ := by simp [liftP,joinV]
  unfold W
  rw [e,distribute]
  norm_num [joinV,run,test,List.foldl,move]

theorem bounds (x : ℝ × ℝ) (h : x ∈ box) :
    0 < total (W x) ∧ 481/1000 < prob (W x) ∧ prob (W x) < 487/1000 := by
  change (42/100 ≤ x.1 ∧ 99/100 ≤ x.2) ∧ (x.1 ≤ 85/100 ∧ x.2 ≤ 31/10) at h
  obtain ⟨⟨a,b⟩,c,d⟩ := h
  have m : 0 < total (W x) := by rw [formula]; unfold total; dsimp; linarith
  have k : 0 < 4*((W x).a+(W x).b+(W x).c) := mul_pos (by norm_num) m
  refine ⟨m,(lt_div_iff₀ k).2 ?_,(div_lt_iff₀ k).2 ?_⟩ <;>
    rw [formula] <;> dsimp <;> linarith only [a,b,c,d]

theorem diff (p : ℝ) (x y : ℝ × ℝ) :
    plane p (W y) - plane p (W x) =
      (10*(y.2-x.2)/3-(y.1-x.1))*(-plane p X) + (y.2-x.2)/3*plane p Z := by
  have ex : X = ⟨131381970382708830,128974004010423027,67288656258536679⟩ := by
    norm_num [X,run,test,List.foldl,move]
  have ez : Z = ⟨6829890508823899851,6657403948003368369,5539846517224055244⟩ := by
    norm_num [Z,run,test,List.foldl,move]
  rw [formula,formula,ex,ez]
  simp only [plane,numP,total]
  ring

theorem increasing (x y : ℝ × ℝ) (hx : x ∈ box) (hy : y ∈ box) (o : ord x y) :
    energy (W x) < energy (W y) := by
  obtain ⟨m,a,b⟩ := bounds x hx
  obtain ⟨n,c,d⟩ := bounds y hy
  have l := negativeX _ c d
  have r := positiveZ _ c d
  obtain ⟨u,v⟩ := o
  rw [touch _ n (by linarith) (by linarith)]
  apply lt_of_le_of_lt (support (prob (W y)) _ m (by linarith) (by linarith) (by linarith) (by linarith))
  apply sub_pos.mp
  rw [diff]
  exact add_pos (mul_pos (by linarith) (neg_pos.mpr l)) (mul_pos (by linarith) r)

abbrev P := ↥region
def low : P := ⟨_,anchors.1⟩
def high : P := ⟨_,anchors.2⟩
def value (x : P) := energy (W x.val)
def before (x y : P) := ord x.val y.val
def rep (s : State) (x : P) := s.k = 0 ∧ 0 < s.b ∧ proj (Region18.raw s) = x.val

theorem crosses : value low < 0 ∧ 0 < value high := by
  have l := (bounds low.val low.property.1).1
  have u := (bounds high.val high.property.1).1
  have p := Real.log_pos (by norm_num : (1:ℝ) < 2)
  exact ⟨mul_neg_of_pos_of_neg l (mul_neg_of_neg_of_pos (sub_neg.mpr lowEndpoint) p),
    mul_pos u (mul_pos (sub_pos.mpr highEndpoint) p)⟩

theorem regular : Continuous value := by
  have ca : Continuous (fun x : P => (W x.val).a) := by simp only [formula]; fun_prop
  have cb : Continuous (fun x : P => (W x.val).b) := by simp only [formula]; fun_prop
  have cc : Continuous (fun x : P => (W x.val).c) := by simp only [formula]; fun_prop
  have cm : Continuous (fun x : P => total (W x.val)) := (ca.add cb).add cc
  have m (x : P) := (bounds x.val x.property.1).1
  have cp : Continuous (fun x : P => prob (W x.val)) := by
    unfold prob
    exact ((ca.add (continuous_const.mul cb)).add (continuous_const.mul cc)).div
      (continuous_const.mul cm) (fun x => (mul_pos (by norm_num : (0:ℝ) < 4) (m x)).ne')
  have cr : Continuous (fun x : P => Region18.ratio (W x.val)) :=
    (ca.add cc).div cm (fun x => (m x).ne')
  have cl := cp.log (fun x => (show 0 < prob (W x.val) by
    linarith [(bounds x.val x.property.1).2.1]).ne')
  have cq := (continuous_const.sub cp : Continuous (fun x : P => 1-prob (W x.val))).log
    (fun x => (show 0 < 1-prob (W x.val) by linarith [(bounds x.val x.property.1).2.2]).ne')
  have ce : Continuous (fun x : P => entropy (prob (W x.val))) := by
    unfold entropy
    exact ((cp.mul cl).add ((continuous_const.sub cp).mul cq)).neg.div_const _
  unfold value energy score
  fun_prop

theorem scaleProb (v : V) (r : ℝ) (hr : 0 < r) :
    prob (scale r v) = prob v ∧ Region18.ratio (scale r v) = Region18.ratio v := by
  simp only [prob,Region18.ratio,scale]
  rw [show r*v.a+2*(r*v.b)+3*(r*v.c) = r*(v.a+2*v.b+3*v.c) by ring,
    show r*v.a+r*v.b+r*v.c = r*(v.a+v.b+v.c) by ring,
    show r*v.a+r*v.c = r*(v.a+v.c) by ring,mul_left_comm (4:ℝ) r,
    mul_div_mul_left _ _ hr.ne',mul_div_mul_left _ _ hr.ne']
  exact ⟨rfl,rfl⟩

theorem recover (v : V) (h : 0 < v.b) : v = scale v.b (liftP (proj v)) := by
  cases v with
  | mk a b c =>
    change 0 < b at h
    simp only [scale,liftP,proj,mul_one,mul_div_cancel₀ _ h.ne']

theorem finishGate (x : P) (t : State) (r : ℝ) (hb : 0 < r) (kt : t.k = 0)
    (eq : Region18.raw t = scale r (W x.val)) :
    0 ≤ energy (W x.val) ↔ gate t = true := by
  have p : pr t = prob (Region18.raw t) := by simp [pr,num,den,mass,prob,Region18.raw]
  have q : mix t = Region18.ratio (Region18.raw t) := by simp [mix,side,mass,Region18.ratio,Region18.raw]
  rw [eq,(scaleProb _ _ hb).1] at p
  rw [eq,(scaleProb _ _ hb).2] at q
  have m := (bounds x.val x.property.1).1
  simp only [gate,kt,if_true,decide_eq_true_eq,p,q,energy,
    mul_nonneg_iff_of_pos_left m,mul_nonneg_iff_of_pos_right (Real.log_pos (by norm_num : (1:ℝ) < 2)),
    sub_nonneg]

theorem observeWord (w : List Bool) (s : State) (x : P) (h : rep s x)
    (pass : passes s w) (endEq : run w (liftP x.val) = W x.val) :
    0 ≤ value x ↔ obs (step gate) gate s w = true := by
  obtain ⟨k,b,e⟩ := h
  have hb : 0 < (Region18.raw s).b := by change (0:ℝ) < s.b; exact_mod_cast b
  obtain ⟨eq,kt⟩ := simulate w s k pass
  rw [recover _ hb,e,homogeneous,endEq] at eq
  exact finishGate x (w.foldl (step gate) s) (Region18.raw s).b hb kt eq

theorem observe (s : State) (x : P) (h : rep s x) :
    0 ≤ value x ↔ obs (step gate) gate s test = true :=
  observeWord test s x h (realTest s ⟨h.1,h.2.1,by rw [h.2.2]; exact x.property.1⟩) rfl

abbrev Digit := {n : ℕ // 2 ≤ n ∧ n ≤ 7}
abbrev Letter := Digit × Digit
def single (i : Digit) := action i.val i.property.1 i.property.2
def pair (i : Letter) (x : P) := single i.2 (single i.1 x)
def bits (i : Letter) := word i.1.val ++ word i.2.val

theorem oneStep (i : Digit) (s : State) (x : P) (h : rep s x) :
    rep ((word i.val).foldl (step gate) s) (single i x) := by
  obtain ⟨k,b,e⟩ := h
  obtain ⟨k',b',g,_⟩ := actualBlock s k b (by rw [e]; exact x.property.1)
    i.val i.property.1 i.property.2
  rw [e] at g
  exact ⟨k',b',g⟩

theorem twoSteps (i : Letter) (s : State) (x : P) (h : rep s x) :
    rep ((bits i).foldl (step gate) s) (pair i x) := by
  rw [bits,List.foldl_append]
  exact oneStep i.2 _ _ (oneStep i.1 _ _ h)

theorem diameter (x y : P) : dist x y ≤ 4 := by
  have a := x.property.1
  have b := y.property.1
  change (42/100 ≤ x.val.1 ∧ 99/100 ≤ x.val.2) ∧ (x.val.1 ≤ 85/100 ∧ x.val.2 ≤ 31/10) at a
  change (42/100 ≤ y.val.1 ∧ 99/100 ≤ y.val.2) ∧ (y.val.1 ≤ 85/100 ∧ y.val.2 ≤ 31/10) at b
  change max (dist x.val.1 y.val.1) (dist x.val.2 y.val.2) ≤ _
  rw [max_le_iff,Real.dist_eq,Real.dist_eq,abs_le,abs_le]
  constructor <;> constructor <;> linarith

def seed (n : ℕ) := (word n).foldl (step gate) root

theorem seedInfo (n : ℕ) : (seed n).k = 0 ∧ 0 < (seed n).b ∧
    proj (Region18.raw (seed n)) = proj (block n (1,1)) := by
  have h := simulate (word n) root rfl (initialWords n)
  have b : ∀ w : List Bool, ∀ s : State, 0 < s.b → 0 < (w.foldl (step gate) s).b := by
    intro w
    induction w with
    | nil => exact fun _ a => a
    | cons i w ih =>
      intro s hs
      apply ih
      cases i <;> cases g : gate s <;> simp [step,g,update] <;> omega
  refine ⟨h.2,b _ _ (by decide),?_⟩
  unfold seed
  rw [h.1]
  have e : Region18.raw root = liftP (1,1) := by norm_num [Region18.raw,root,liftP]
  rw [e]
  rfl

open R85DA R85DB R85DC R85DD R85DE R85DG R85DH
theorem access : ∃ x y s t, rep s x ∧ rep t y ∧ Here (step gate) root s ∧
    Here (step gate) root t ∧ before x low ∧ before high y ∧ dist x y ≤ 4 := by
  have a : proj (block 3 (1,1)) ∈ region := by
    apply inside <;> norm_num [block,word,run,liftP,List.replicate_succ,List.foldl,move]
  have b : proj (block 10 (1,1)) ∈ region := by
    apply inside <;> norm_num [block,word,run,liftP,List.replicate_succ,List.foldl,move]
  refine ⟨⟨_,a⟩,⟨_,b⟩,seed 3,seed 10,seedInfo 3,seedInfo 10,⟨word 3,rfl⟩,
    ⟨word 10,rfl⟩,?_,?_,diameter _ _⟩ <;>
    norm_num [before,ord,low,high,proj,block,word,run,liftP,List.replicate_succ,List.foldl,move]

def slope (x y : P) := (y.val.2-x.val.2)/(y.val.1-x.val.1)

theorem strictOrder (x y : P) (o : before x y) : value x < value y :=
  increasing _ _ x.property.1 y.property.1 o

theorem secant (x y : P) (e : value x = value y) (h : x.val.1 < y.val.1) :
    Build17.band (slope x y) := by
  have n : ¬before x y := fun t => (strictOrder x y t).ne e
  have m : ¬before y x := fun t => (strictOrder y x t).ne e.symm
  unfold before ord at n m
  unfold Build17.band slope
  have p := sub_pos.mpr h
  constructor
  · apply div_nonneg _ p.le
    by_contra! d
    exact m ⟨by linarith,by linarith⟩
  · apply (div_le_iff₀ p).2
    by_contra! d
    exact n ⟨by linarith,by linarith⟩

theorem base (x y : P) (_ne : x ≠ y) (a : value x = 0) (b : value y = 0) :
    Build17.band (slope x y) := by
  rcases lt_trichotomy x.val.1 y.val.1 with h|h|h
  · exact secant x y (a.trans b.symm) h
  · unfold slope Build17.band
    rw [h,sub_self,div_zero]
    norm_num
  · have t := secant y x (b.trans a.symm) h
    have s : slope x y = slope y x := by
      unfold slope
      rw [← neg_div_neg_eq (x.val.2-y.val.2) (x.val.1-y.val.1),neg_sub,neg_sub]
    rw [s]
    exact t

theorem moveInj (i : Bool) : Function.Injective (move i) := by
  rintro ⟨a,b,c⟩ ⟨d,e,f⟩ h
  cases i <;> simp [move] at h <;> simp only [V.mk.injEq] <;>
    constructor <;> first | linarith | constructor <;> linarith

theorem runInj (l : List Bool) : Function.Injective (run l) := by
  induction l with
  | nil => exact fun _ _ h => h
  | cons i l ih => exact fun _ _ h => moveInj i (ih h)

theorem normalize (u v : V) (a : 0 < total u) (b : 0 < total v)
    (p : prob u = prob v) (r : Region18.ratio u = Region18.ratio v) :
    scale (total v) u = scale (total u) v := by
  have e := (div_eq_div_iff (mul_pos (by norm_num : (0:ℝ) < 4) a).ne'
    (mul_pos (by norm_num : (0:ℝ) < 4) b).ne').mp p
  have f := (div_eq_div_iff a.ne' b.ne').mp r
  have g : total v * (u.a+u.b+u.c) = total u * (v.a+v.b+v.c) := mul_comm _ _
  simp only [scale,V.mk.injEq]
  constructor
  · linarith only [e,f,g]
  constructor <;> linarith only [e,f,g]

theorem uniqueZero (x y : P) (a : value x = 0) (b : value y = 0)
    (h : prob (W x.val) = prob (W y.val)) : x = y := by
  have m := (bounds x.val x.property.1).1
  have n := (bounds y.val y.property.1).1
  have l := (Real.log_pos (by norm_num : (1:ℝ) < 2)).ne'
  unfold value energy at a b
  have c := (mul_eq_zero.mp ((mul_eq_zero.mp a).resolve_left m.ne')).resolve_right l
  have d := (mul_eq_zero.mp ((mul_eq_zero.mp b).resolve_left n.ne')).resolve_right l
  rw [h] at c
  unfold score at c d
  have r : Region18.ratio (W x.val) = Region18.ratio (W y.val) := by
    apply sub_eq_zero.mp
    apply (mul_eq_zero.mp (show (Region18.ratio (W x.val)-Region18.ratio (W y.val)) *
      (1-entropy (1/4)) = 0 by linarith only [c,d])).resolve_right
    linarith [gapQuarter]
  have e := normalize _ _ m n h r
  let u := total (W x.val)
  let v := total (W y.val)
  change scale v (run test (liftP x.val)) = scale u (run test (liftP y.val)) at e
  rw [← homogeneous,← homogeneous] at e
  have k := runInj test e
  simp only [scale,liftP,V.mk.injEq,mul_one] at k
  obtain ⟨i,j,t⟩ := k
  rw [j] at i t
  exact Subtype.ext (Prod.ext (mul_left_cancel₀ m.ne' i) (mul_left_cancel₀ m.ne' t))

def line (x y : P) := plane (prob (W x.val)) (W y.val)

theorem diagonal (x : P) : line x x = value x := by
  obtain ⟨m,a,b⟩ := bounds x.val x.property.1
  exact (touch _ m (by linarith) (by linarith)).symm

theorem off (x y : P) (a : value x = 0) (b : value y = 0) (h : x ≠ y) :
    0 < line x y := by
  obtain ⟨_,c,d⟩ := bounds x.val x.property.1
  obtain ⟨m,e,f⟩ := bounds y.val y.property.1
  have k := entropySupport (prob (W y.val)) (prob (W x.val))
    (by linarith) (by linarith) (by linarith) (by linarith)
    (fun q => h (uniqueZero x y a b q.symm))
  rw [← b]
  unfold value energy line
  rw [planeNorm _ _ m,expandCross _ _ (by linarith) (by linarith)]
  apply mul_lt_mul_of_pos_left _ m
  unfold score
  linarith only [k]

theorem distinctFirst (x y : P) (a : value x = 0) (b : value y = 0) (h : x ≠ y) :
    x.val.1 ≠ y.val.1 := by
  intro e
  rcases lt_trichotomy x.val.2 y.val.2 with t|t|t
  · exact (strictOrder x y ⟨t,by linarith⟩).ne (a.trans b.symm)
  · exact h (Subtype.ext (Prod.ext e t))
  · exact (strictOrder y x ⟨t,by linarith⟩).ne (b.trans a.symm)

theorem affineLine (x y z : P) (t : ℝ)
    (i : z.val.1-x.val.1 = t*(y.val.1-x.val.1))
    (j : z.val.2-x.val.2 = t*(y.val.2-x.val.2)) (w : P) :
    line w z = (1-t)*line w x+t*line w y := by
  have u : z.val.1 = x.val.1+t*(y.val.1-x.val.1) := by linarith
  have v : z.val.2 = x.val.2+t*(y.val.2-x.val.2) := by linarith
  unfold line
  generalize prob (W w.val) = p
  simp only [formula,plane,numP,total,u,v]
  ring

theorem curved (x y z : P) (xy : x ≠ y) (xz : x ≠ z) (yz : y ≠ z)
    (a : value x = 0) (b : value y = 0) (c : value z = 0) : slope x y ≠ slope x z := by
  intro h
  have e := sub_ne_zero.mpr (distinctFirst x y a b xy).symm
  have f := sub_ne_zero.mpr (distinctFirst x z a c xz).symm
  let t := (z.val.1-x.val.1)/(y.val.1-x.val.1)
  have i : z.val.1-x.val.1 = t*(y.val.1-x.val.1) := (div_mul_cancel₀ _ e).symm
  have j : z.val.2-x.val.2 = t*(y.val.2-x.val.2) := by
    have k := (div_eq_div_iff e f).mp h
    unfold t
    rw [div_mul_eq_mul_div,eq_div_iff e]
    linarith only [k]
  have l := affineLine x y z t i j x
  have r := affineLine x y z t i j y
  have s := affineLine x y z t i j z
  rw [diagonal,a,mul_zero,zero_add] at l
  rw [diagonal,b,mul_zero,add_zero] at r
  rw [diagonal,c] at s
  have tp : 0 < t := by
    by_contra! d
    exact (off x z a c xz).not_ge (l.trans_le (mul_nonpos_of_nonpos_of_nonneg d (off x y a b xy).le))
  have up : 0 < 1-t := by
    by_contra! d
    exact (off y z b c yz).not_ge (r.trans_le (mul_nonpos_of_nonpos_of_nonneg d (off y x b a xy.symm).le))
  exact (add_pos (mul_pos up (off z x c a xz.symm)) (mul_pos tp (off z y c b yz.symm))).ne s

theorem multiples (u v : V) (hu : 0 < u.b) (hv : 0 < v.b) (e : proj u = proj v) :
    scale v.b u = scale u.b v := by
  have i := (div_eq_div_iff hu.ne' hv.ne').mp (congrArg Prod.fst e)
  have j := (div_eq_div_iff hu.ne' hv.ne').mp (congrArg Prod.snd e)
  simp only [scale,V.mk.injEq]
  exact ⟨by linarith, mul_comm _ _,by linarith⟩

theorem decompose (i n : ℕ) (x : ℝ × ℝ) :
    block (i+n) x = run (word i) (rights n x) := by
  unfold block word rights run
  rw [Nat.add_comm i n,List.replicate_add,List.append_assoc,List.foldl_append]

theorem outside (n : ℕ) (lo : 1 ≤ n) (hi : n ≤ 5) (y : P) :
    100*(rights n y.val).a < 22*(rights n y.val).b+15*(rights n y.val).c := by
  have a := y.property.1
  change (42/100 ≤ y.val.1 ∧ 99/100 ≤ y.val.2) ∧ (y.val.1 ≤ 85/100 ∧ y.val.2 ≤ 31/10) at a
  have b : y.val.1-3/20*y.val.2 ≤ 45/100 := y.property.2.2
  interval_cases n <;> (first | rw [r1] | rw [r2] | rw [r3] | rw [r4] | rw [r5]) <;>
    dsimp <;> linarith

theorem cancelBlock (i j : Digit) (x y : P) (le : i.val ≤ j.val)
    (e : single i x = single j y) :
    scale (block j.val y.val).b (liftP x.val) =
      scale (block i.val x.val).b (rights (j.val-i.val) y.val) := by
  have m := (invariant _ i.property.1 i.property.2 _ x.property.1).1
  have n := (invariant _ j.property.1 j.property.2 _ y.property.1).1
  have a := multiples _ _ m n (congrArg Subtype.val e)
  have d : block j.val y.val = run (word i.val) (rights (j.val-i.val) y.val) := by
    rw [← decompose,Nat.add_sub_of_le le]
  apply runInj (word i.val)
  rw [homogeneous,homogeneous,← d]
  exact a

theorem oneInj (i : Digit) : Function.Injective (single i) := by
  intro x y e
  have h := cancelBlock i i x y le_rfl e
  rw [Nat.sub_self] at h
  change scale (block i.val y.val).b (liftP x.val) =
    scale (block i.val x.val).b (liftP y.val) at h
  simp only [scale,liftP,V.mk.injEq,mul_one] at h
  obtain ⟨a,b,c⟩ := h
  rw [b] at a c
  have m := (invariant _ i.property.1 i.property.2 _ x.property.1).1
  exact Subtype.ext (Prod.ext (mul_left_cancel₀ m.ne' a) (mul_left_cancel₀ m.ne' c))

theorem disjoint (i j : Digit) (lt : i.val < j.val) (x y : P) : single i x ≠ single j y := by
  intro h
  have e := cancelBlock i j x y lt.le h
  have m := (invariant _ i.property.1 i.property.2 _ x.property.1).1
  have n := (invariant _ j.property.1 j.property.2 _ y.property.1).1
  have l : 22/100 ≤ x.val.1-3/20*x.val.2 := x.property.2.1
  have r := outside (j.val-i.val) (by omega)
    (by have := i.property; have := j.property; omega) y
  simp only [scale,liftP,V.mk.injEq,mul_one] at e
  obtain ⟨u,v,w⟩ := e
  linarith only [u,v,w,mul_lt_mul_of_pos_left r m,mul_le_mul_of_nonneg_left l n.le]

theorem decodeDigit (i j : Digit) (x y : P) (e : single i x = single j y) : i = j ∧ x = y := by
  rcases lt_trichotomy i.val j.val with h|h|h
  · exact (disjoint i j h x y e).elim
  · have t : i = j := Subtype.ext h
    subst j
    exact ⟨rfl,oneInj i e⟩
  · exact (disjoint j i h y x e.symm).elim

theorem pairInj (i : Letter) : Function.Injective (pair i) :=
  (oneInj i.2).comp (oneInj i.1)

theorem separate (i j : Letter) (h : i ≠ j) (x y : P) : pair i x ≠ pair j y := by
  intro e
  obtain ⟨b,t⟩ := decodeDigit i.2 j.2 (single i.1 x) (single j.1 y) e
  exact h (Prod.ext (decodeDigit i.1 j.1 x y t).1 b)

def d2 : Digit := ⟨2,by decide⟩
def d3 : Digit := ⟨3,by decide⟩
def d4 : Digit := ⟨4,by decide⟩
def d5 : Digit := ⟨5,by decide⟩
def d6 : Digit := ⟨6,by decide⟩
def d7 : Digit := ⟨7,by decide⟩
def leftLetters : List Letter := [(d3,d2),(d2,d3),(d2,d4),(d2,d5),(d2,d6),(d2,d7),(d4,d7)]
def rightLetters : List Letter := [(d2,d2),(d4,d2),(d3,d3),(d5,d3),(d4,d4),(d3,d5),(d3,d6),(d3,d7),(d5,d7)]

theorem apart : ∀ i ∈ leftLetters, ∀ j ∈ rightLetters, i ≠ j := by
  decide

theorem left : Build17.chain pair before low high low leftLetters := by
  simp only [leftLetters,Build17.chain,pair,single,action,d2,d3,d4,d5,d6,d7,before,ord,low,high]
  norm_num [proj,finish,r2,r3,r4,r5,r6,r7,move]

theorem right : Build17.chain pair before low high low rightLetters := by
  simp only [rightLetters,Build17.chain,pair,single,action,d2,d3,d4,d5,d6,d7,before,ord,low,high]
  norm_num [proj,finish,r2,r3,r4,r5,r6,r7,move]

structure Coeff where
  l : ℝ
  m : ℝ
  n : ℝ
  r : ℝ
  s : ℝ
  t : ℝ
  D : ℝ
  H : ℝ

def coeff : ℕ → Coeff
  | 2 => ⟨32502,4593,3585,22851,19827,97506,10772979/100,7934256971046/1000⟩
  | 3 => ⟨751113,207045,185562,1645326,1580877,6473709,549243513/100,22882239400242726/1000⟩
  | 4 => ⟨18862110,9976275,11162439,112921749,116480241,429640578,29205927009/100,66252465647177166630/1000⟩
  | 5 => ⟨563142159,508512087,715212882,7615183734,8235286119,28509761403,1621178839035/100,192185275909204065218598/1000⟩
  | 6 => ⟨21819054510,27267832089,46885991265,509735782755,568590260283,1891714530618,93703676603355/100,557995756914460363891962150/1000⟩
  | 7 => ⟨1085960337993,1531162485117,3097884331170,33996634893414,38696800431573,125517850972749,5610255328629441/100,1620813161908317725448571253286/1000⟩
  | _ => ⟨0,0,0,0,0,0,0,0⟩

def vec (i : Digit) (x : P) := block i.val x.val
def deno (i : Digit) (x : P) := (vec i x).b
def A (i : Digit) (x : P) := deno i x*(coeff i.val).l-(vec i x).a*(coeff i.val).m
def B (i : Digit) (x : P) := deno i x*(coeff i.val).r-(vec i x).a*(coeff i.val).s
def C (i : Digit) (x : P) := deno i x*(coeff i.val).n-(vec i x).c*(coeff i.val).m
def E (i : Digit) (x : P) := deno i x*(coeff i.val).t-(vec i x).c*(coeff i.val).s
def tr (i : Digit) (x : P) := phi (A i x) (B i x) (C i x) (E i x)

structure Cert (a b c e d m h : ℝ) : Prop where
  pos : 0 < m
  den : m ≤ d
  posH : 0 < h
  h0 : h ≤ e
  h1 : h ≤ e-3/10*b
  l0 : 0 < -c
  l1 : 0 < 3/10*a-c
  u0 : -c < 3/10*e
  u1 : 3/10*a-c < 3/10*(e-3/10*b)
  det : 0 < a*e-b*c
  cap : a*e-b*c ≤ 62/100*h^2
  row1 : |a|+|b| ≤ 94/100*m^2
  row2 : |c|+|e| ≤ 94/100*m^2

theorem row (a b k : ℝ) (u : a+b ≤ k) (v : a-b ≤ k) (w : -a+b ≤ k) (t : -a-b ≤ k) :
    |a|+|b| ≤ k := by
  rcases le_total 0 a with ha|ha <;> rcases le_total 0 b with hb|hb <;>
    (first | rw [abs_of_nonneg ha] | rw [abs_of_nonpos ha]) <;> (first | rw [abs_of_nonneg hb] | rw [abs_of_nonpos hb]) <;> linarith

set_option maxHeartbeats 24000000 in
theorem certificate (i : Digit) (x : P) : Cert (A i x) (B i x) (C i x) (E i x)
    (deno i x) (coeff i.val).D (coeff i.val).H := by
  have hx := x.property.1
  change (42/100 ≤ x.val.1 ∧ 99/100 ≤ x.val.2) ∧ (x.val.1 ≤ 85/100 ∧ x.val.2 ≤ 31/10) at hx
  obtain ⟨⟨a,b⟩,c,d⟩ := hx
  rcases i with ⟨i,lo,hi⟩
  simp only [A,B,C,E,deno,vec,finish]
  interval_cases i <;> simp only [r2,r3,r4,r5,r6,r7,coeff,move,if_false,Bool.false_eq_true] <;>
    constructor <;> (try apply row) <;> norm_num <;> linarith only [a,b,c,d]

theorem displacement (i : Digit) (x y : P) :
    (vec i y).a-(vec i x).a = (coeff i.val).l*(y.val.1-x.val.1)+(coeff i.val).r*(y.val.2-x.val.2) ∧
    (vec i y).b-(vec i x).b = (coeff i.val).m*(y.val.1-x.val.1)+(coeff i.val).s*(y.val.2-x.val.2) ∧
    (vec i y).c-(vec i x).c = (coeff i.val).n*(y.val.1-x.val.1)+(coeff i.val).t*(y.val.2-x.val.2) := by
  rcases i with ⟨i,lo,hi⟩
  simp only [vec,finish]
  interval_cases i <;> simp only [r2,r3,r4,r5,r6,r7,coeff,move,if_false,Bool.false_eq_true] <;>
    (repeat' apply And.intro) <;> ring

theorem denPos (i : Digit) (x : P) : 0 < deno i x :=
  (certificate i x).pos.trans_le (certificate i x).den

theorem affinePos (a b t : ℝ) (h : Build17.band t) (u : 0 < b) (v : 0 < 3/10*a+b) :
    0 < t*a+b := by
  rcases le_total 0 a with ha|ha
  · exact add_pos_of_nonneg_of_pos (mul_nonneg h.1 ha) u
  · linarith only [mul_le_mul_of_nonpos_right h.2 ha,v]

theorem lower (i : Digit) (x : P) (t : ℝ) (h : Build17.band t) :
    (coeff i.val).H ≤ E i x-t*B i x := by
  rcases le_total 0 (B i x) with ha|ha
  · linarith only [mul_le_mul_of_nonneg_right h.2 ha,(certificate i x).h1]
  · linarith only [mul_nonpos_of_nonneg_of_nonpos h.1 ha,(certificate i x).h0]

theorem cone (i : Digit) (x : P) (t : ℝ) (h : Build17.band t) :
    0 < tr i x t ∧ tr i x t < 3/10 := by
  have k := certificate i x
  have p := k.posH.trans_le (lower i x t h)
  unfold tr phi
  constructor
  · apply div_pos _ p
    linarith only [affinePos (A i x) (-C i x) t h k.l0 (by linarith only [k.l1])]
  · apply (div_lt_iff₀ p).2
    linarith only [affinePos (-A i x-3/10*B i x) (3/10*E i x+C i x) t h
      (by linarith only [k.u0]) (by linarith only [k.u1])]

theorem contracts (i : Digit) (x : P) (t u : ℝ) (a : Build17.band t) (b : Build17.band u) :
    (t ≠ u → tr i x t ≠ tr i x u) ∧ |tr i x t-tr i x u| ≤ 62/100*|t-u| :=
  slopeBounds _ _ _ _ _ _ _ (certificate i x).posH (lower i x t a) (lower i x u b)
    (certificate i x).det (certificate i x).cap

def dx (x y : P) := y.val.1-x.val.1
def dy (x y : P) := y.val.2-x.val.2

theorem fraction (a b d f u v : ℝ) (m : 0 < d) (n : 0 < f)
    (e : b-a = u) (g : f-d = v) :
    d*f*(b/f-a/d) = d*u-a*v := by
  rw [← e,← g]
  field_simp
  ring

theorem offsets (i : Digit) (x y : P) :
    deno i x*deno i y*dx (single i x) (single i y) = A i x*dx x y+B i x*dy x y ∧
    deno i x*deno i y*dy (single i x) (single i y) = C i x*dx x y+E i x*dy x y := by
  obtain ⟨a,b,c⟩ := displacement i x y
  have u := fraction _ _ _ _ _ _ (denPos i x) (denPos i y) a b
  have v := fraction _ _ _ _ _ _ (denPos i x) (denPos i y) c b
  change deno i x*deno i y*((vec i y).a/deno i y-(vec i x).a/deno i x) = _ ∧
    deno i x*deno i y*((vec i y).c/deno i y-(vec i x).c/deno i x) = _
  rw [u,v]
  unfold A B C E dx dy
  constructor <;> ring

theorem rowBound (a b k x y r : ℝ) (h : |a|+|b| ≤ k) (u : |x| ≤ r) (v : |y| ≤ r) :
    |a*x+b*y| ≤ k*r := by
  calc
    _ ≤ |a*x|+|b*y| := abs_add_le _ _
    _ ≤ (|a|+|b|)*r := by
      rw [abs_mul,abs_mul,add_mul]
      exact add_le_add (mul_le_mul_of_nonneg_left u (abs_nonneg _))
        (mul_le_mul_of_nonneg_left v (abs_nonneg _))
    _ ≤ _ := mul_le_mul_of_nonneg_right h ((abs_nonneg _).trans u)

theorem metric (x y : P) : dist x y = max |dx x y| |dy x y| := by
  rw [dist_comm]
  change max (dist y.val.1 x.val.1) (dist y.val.2 x.val.2) = _
  rw [Real.dist_eq,Real.dist_eq]
  rfl

theorem shrink (i : Digit) (x y : P) :
    dist (single i x) (single i y) ≤ 94/100*dist x y := by
  have h := certificate i x
  have t := certificate i y
  have g : (coeff i.val).D^2 ≤ deno i x*deno i y := by
    rw [sq]
    exact mul_le_mul h.den t.den t.pos.le (denPos i x).le
  have u : |dx x y| ≤ dist x y := by rw [metric]; exact le_max_left _ _
  have v : |dy x y| ≤ dist x y := by rw [metric]; exact le_max_right _ _
  have bound (a b z : ℝ) (r : |a|+|b| ≤ 94/100*(coeff i.val).D^2)
      (e : deno i x*deno i y*z = a*dx x y+b*dy x y) : |z| ≤ 94/100*dist x y := by
    have p := mul_pos (denPos i x) (denPos i y)
    apply le_of_mul_le_mul_left _ p
    rw [← abs_of_pos p,← abs_mul,e,abs_of_pos p]
    apply (rowBound _ _ _ _ _ _ r u v).trans
    linarith only [mul_le_mul_of_nonneg_right g (show 0 ≤ dist x y from dist_nonneg)]
  rw [metric,max_le_iff]
  exact ⟨bound _ _ _ h.row1 (offsets i x y).1,bound _ _ _ h.row2 (offsets i x y).2⟩

theorem pull (i : Digit) (x y : P) (t : ℝ) (h : Build17.band t) :
    deno i x*deno i y*(dy (single i x) (single i y)-t*dx (single i x) (single i y)) =
      (E i x-t*B i x)*(dy x y-tr i x t*dx x y) := by
  obtain ⟨a,b⟩ := offsets i x y
  have p := (certificate i x).posH.trans_le (lower i x t h)
  have q : (E i x-t*B i x)*tr i x t = t*A i x-C i x := mul_div_cancel₀ _ p.ne'
  linear_combination b - t*a + dx x y*q

theorem direct (i : Digit) (x y : P) (o : before x y) : before (single i x) (single i y) := by
  have h (t : ℝ) (a : Build17.band t) :
      0 < dy (single i x) (single i y) - t*dx (single i x) (single i y) := by
    apply pos_of_mul_pos_right _ (mul_pos (denPos i x) (denPos i y)).le
    rw [pull i x y t a]
    apply mul_pos ((certificate i x).posH.trans_le (lower i x t a))
    have k := cone i x t a
    have od : 0 < dy x y ∧ 3*dx x y < 10*dy x y := ⟨sub_pos.mpr o.1,o.2⟩
    rcases le_total 0 (dx x y) with l|l
    · linarith only [od.2,mul_le_mul_of_nonneg_right k.2.le l]
    · linarith only [od.1,mul_nonpos_of_nonneg_of_nonpos k.1.le l]
  have p := h 0 (by unfold Build17.band; norm_num)
  have q := h (3/10) (by unfold Build17.band; norm_num)
  unfold dx dy at p q
  exact ⟨by linarith,by linarith⟩

def tilt (x y : P) := if dx x y = 0 then (1:ℝ) else slope x y

theorem zeroTilt (x y : P) (ne : x ≠ y) (a : value x = 0) (b : value y = 0) :
    tilt x y = slope x y := if_neg (sub_ne_zero.mpr (distinctFirst x y a b ne).symm)

theorem transport (i : Digit) (x y : P) (ne : x ≠ y)
    (h : Build17.band (tilt (single i x) (single i y))) :
    tilt x y = tr i x (tilt (single i x) (single i y)) := by
  let t := tilt (single i x) (single i y)
  have a : dx (single i x) (single i y) ≠ 0 := by
    intro e
    norm_num [Build17.band,tilt,e] at h
  have b : dy (single i x) (single i y) - t*dx (single i x) (single i y) = 0 := by
    unfold t tilt
    rw [if_neg a]
    exact sub_eq_zero.mpr (div_mul_cancel₀ _ a).symm
  have k := pull i x y t h
  rw [b,mul_zero] at k
  have m := (certificate i x).posH.trans_le (lower i x t h)
  have u := sub_eq_zero.mp ((mul_eq_zero.mp k.symm).resolve_left m.ne')
  have g : dx x y ≠ 0 := by
    intro l
    rw [l,mul_zero] at u
    exact ne (Subtype.ext (Prod.ext (sub_eq_zero.mp l).symm (sub_eq_zero.mp u).symm))
  rw [tilt,if_neg g]
  exact (div_eq_iff g).mpr u

def pullPair (i : Letter) (x : P) (t : ℝ) := tr i.1 x (tr i.2 (single i.1 x) t)

theorem bandTr (i : Digit) (x : P) (t : ℝ) (h : Build17.band t) :
    Build17.band (tr i x t) := ⟨(cone i x t h).1.le,(cone i x t h).2.le⟩

theorem pairShrink (i : Letter) (x y : P) : dist (pair i x) (pair i y) ≤ 19/20*dist x y := by
  unfold pair
  linarith only [shrink i.2 (single i.1 x) (single i.1 y),shrink i.1 x y,
    show 0 ≤ dist x y from dist_nonneg]

def data : Build17.Data P Letter where
  f := pair
  inj := pairInj
  separate := separate
  shrink := pairShrink
  cont := by
    intro i
    apply Metric.continuous_iff.mpr
    intro x ε e
    refine ⟨ε,e,?_⟩
    intro y h
    have a := pairShrink i y x
    linarith
  ord := before
  direct := fun i x y h => direct i.2 _ _ (direct i.1 x y h)
  l := low
  u := high
  first := leftLetters
  second := rightLetters
  left := left
  right := right
  apart := apart
  score := value
  regular := regular
  increasing := strictOrder
  crosses := crosses
  slope := tilt
  base := by
    intro x y h a b
    rw [zeroTilt x y h a b]
    exact base x y h a b
  curved := by
    intro x y z h k m a b c
    rw [zeroTilt x y h a b,zeroTilt x z k a c]
    exact curved x y z h k m a b c
  transform := pullPair
  transport := by
    intro i x y h a
    unfold pair at a
    have e := transport i.2 (single i.1 x) (single i.1 y) ((oneInj i.1).ne h) a
    have k := bandTr i.2 (single i.1 x) _ a
    rw [← e] at k
    exact (transport i.1 x y h k).trans (congrArg (tr i.1 x) e)
  cone := fun i x t h => bandTr i.1 x _ (bandTr i.2 (single i.1 x) t h)
  strict := by
    intro i x a b u v h
    exact (contracts i.1 x _ _ (bandTr i.2 (single i.1 x) a u)
      (bandTr i.2 (single i.1 x) b v)).1 ((contracts i.2 (single i.1 x) a b u v).1 h)
  contract := by
    intro i x a b u v
    have p := (contracts i.2 (single i.1 x) a b u v).2
    have q := (contracts i.1 x _ _ (bandTr i.2 (single i.1 x) a u)
      (bandTr i.2 (single i.1 x) b v)).2
    unfold pullPair
    linarith only [p,q,abs_nonneg (a-b)]
  represents := rep
  block := bits
  test := test
  access := access
  simulate := twoSteps
  observe := observe

theorem original : live (step gate) gate root [] ∧
    ¬ finiteResponses (step gate) gate (Here (step gate) root) :=
  Build17.original data

theorem finiteMemory {T : Type} (xs : List T) (decode : T → Query → Bool) :
    ∃ s, Here (step gate) root s ∧ ∀ a ∈ xs, ∃ q, decode a q ≠ obs (step gate) gate s q :=
  Region18.memory data xs decode

end
#print axioms planeNorm
#print axioms expandCross
#print axioms touch
#print axioms support
#print axioms positiveCross
#print axioms upperCross
#print axioms negativeX
#print axioms positiveZ
#print axioms distribute
#print axioms formula
#print axioms bounds
#print axioms diff
#print axioms increasing
#print axioms crosses
#print axioms regular
#print axioms scaleProb
#print axioms recover
#print axioms finishGate
#print axioms observeWord
#print axioms observe
#print axioms oneStep
#print axioms twoSteps
#print axioms diameter
#print axioms seedInfo
#print axioms access
#print axioms strictOrder
#print axioms secant
#print axioms base
#print axioms moveInj
#print axioms runInj
#print axioms normalize
#print axioms uniqueZero
#print axioms diagonal
#print axioms off
#print axioms distinctFirst
#print axioms affineLine
#print axioms curved
#print axioms multiples
#print axioms decompose
#print axioms outside
#print axioms cancelBlock
#print axioms oneInj
#print axioms disjoint
#print axioms decodeDigit
#print axioms pairInj
#print axioms separate
#print axioms apart
#print axioms left
#print axioms right
#print axioms row
#print axioms certificate
#print axioms displacement
#print axioms denPos
#print axioms affinePos
#print axioms lower
#print axioms cone
#print axioms contracts
#print axioms fraction
#print axioms offsets
#print axioms rowBound
#print axioms metric
#print axioms shrink
#print axioms pull
#print axioms direct
#print axioms zeroTilt
#print axioms transport
#print axioms bandTr
#print axioms pairShrink
#print axioms original
#print axioms finiteMemory
end Terminal19
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Terminal19.planeNorm, ``Terminal19.expandCross, ``Terminal19.touch, ``Terminal19.support, ``Terminal19.positiveCross, ``Terminal19.upperCross, ``Terminal19.negativeX, ``Terminal19.positiveZ, ``Terminal19.distribute, ``Terminal19.formula, ``Terminal19.bounds, ``Terminal19.diff, ``Terminal19.increasing, ``Terminal19.crosses, ``Terminal19.regular, ``Terminal19.scaleProb, ``Terminal19.recover, ``Terminal19.finishGate, ``Terminal19.observeWord, ``Terminal19.observe, ``Terminal19.oneStep, ``Terminal19.twoSteps, ``Terminal19.diameter, ``Terminal19.seedInfo, ``Terminal19.access, ``Terminal19.strictOrder, ``Terminal19.secant, ``Terminal19.base, ``Terminal19.moveInj, ``Terminal19.runInj, ``Terminal19.normalize, ``Terminal19.uniqueZero, ``Terminal19.diagonal, ``Terminal19.off, ``Terminal19.distinctFirst, ``Terminal19.affineLine, ``Terminal19.curved, ``Terminal19.multiples, ``Terminal19.decompose, ``Terminal19.outside, ``Terminal19.cancelBlock, ``Terminal19.oneInj, ``Terminal19.disjoint, ``Terminal19.decodeDigit, ``Terminal19.pairInj, ``Terminal19.separate, ``Terminal19.apart, ``Terminal19.left, ``Terminal19.right, ``Terminal19.row, ``Terminal19.certificate, ``Terminal19.displacement, ``Terminal19.denPos, ``Terminal19.affinePos, ``Terminal19.lower, ``Terminal19.cone, ``Terminal19.contracts, ``Terminal19.fraction, ``Terminal19.offsets, ``Terminal19.rowBound, ``Terminal19.metric, ``Terminal19.shrink, ``Terminal19.pull, ``Terminal19.direct, ``Terminal19.zeroTilt, ``Terminal19.transport, ``Terminal19.bandTr, ``Terminal19.pairShrink, ``Terminal19.original, ``Terminal19.finiteMemory]
  let mut hits : Array String := #[]
  let mut rows : Array String := #[]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "missing constant {n}"
    let m := match env.getModuleIdxFor? n with
      | some idx => env.header.moduleNames[idx.toNat]!.toString
      | none => "local"
    let label := m ++ " " ++ n.toString
    rows := rows.push label
    if label.contains "GrayGrade" || label.contains "GradedThreeCell" ||
        m.contains "DependentOriginationGray" || label.contains "sorryAx" then
      hits := hits.push label
    todo := todo ++ ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then
      todo := todo ++ v.getUsedConstants
    match ci with
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | _ => pure ()
  Lean.Elab.Command.liftIO do
    IO.FS.writeFile "dcg-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"
