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
def energy (v : V) := total v*((score (prob v) (ratio v)-3/5)*Real.log 2)

theorem planeNorm (p : ℝ) (v : V) (m : 0 < total v) :
    plane p v = total v*((prob v-3/5+ratio v*(1-entropy (1/4)))*Real.log 2 -
      cross p (prob v)) := by
  have a : total v * prob v = numP v := by
    unfold prob numP
    change total v * (_ / (4*total v)) = _
    field_simp <;> ring
  have b : total v * ratio v = v.a+v.c := mul_div_cancel₀ _ m.ne'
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
  have data : 0 < total X ∧ 0 < ratio X ∧ prob X < 481/1000 ∧
      prob X-3/5+ratio X*(11/58) < 0 := by
    norm_num [X,total,ratio,prob,run,test,List.foldl,move]
  obtain ⟨m,r,q,t⟩ := data
  rw [planeNorm _ _ m]
  apply mul_neg_of_pos_of_neg m
  have u : prob X-3/5+ratio X*(1-entropy (1/4)) < 0 := by
    linarith [mul_lt_mul_of_pos_left upperQuarter r]
  exact sub_neg.mpr ((mul_neg_of_neg_of_pos u (Real.log_pos (by norm_num))).trans
    (positiveCross _ _ (by linarith) (by linarith) (q.trans a)))

theorem positiveZ (p : ℝ) (a : 481/1000 < p) (b : p < 487/1000) : 0 < plane p Z := by
  have data : 0 < total Z ∧ 0 < ratio Z ∧ 483/1000 < prob Z ∧ prob Z < 1/2 ∧
      49/10000 < prob Z-3/5+ratio Z*(3/16) := by
    norm_num [Z,total,ratio,prob,run,test,List.foldl,move]
  obtain ⟨m,r,q,h,t⟩ := data
  have u : 49/10000 < prob Z-3/5+ratio Z*(1-entropy (1/4)) := by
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
end Terminal19
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Terminal19.planeNorm, ``Terminal19.expandCross, ``Terminal19.touch, ``Terminal19.support, ``Terminal19.positiveCross, ``Terminal19.upperCross, ``Terminal19.negativeX, ``Terminal19.positiveZ, ``Terminal19.distribute, ``Terminal19.formula, ``Terminal19.bounds, ``Terminal19.diff, ``Terminal19.increasing]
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
