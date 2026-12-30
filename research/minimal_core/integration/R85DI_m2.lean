import DITest
import DILocal
open DHScale R85DH R85DD R85DG R85DA
namespace R85DI
noncomputable section
set_option maxHeartbeats 3000000
def gate (x : State) : Bool :=
  if x.k = 0 then decide (0 < test x.a x.b x.c) else decide (x.k = 3)
def score (u : ℝ × ℝ × ℝ) := test u.1 u.2.1 u.2.2

theorem homogeneous (x y z r : ℝ) (hr : 0 < r) :
    test (r*x) (r*y) (r*z) = r*test x y z := by
  have div (a b : ℝ) : r*a/(r*b) = a/b := mul_div_mul_left _ _ hr.ne'
  have f : r*x+2*(r*y)+3*(r*z) = r*(x+2*y+3*z) := by ring
  have g : 3*(r*x)+2*(r*y)+r*z = r*(3*x+2*y+z) := by ring
  have k : 4*(r*x+r*y+r*z) = r*(4*(x+y+z)) := by ring
  unfold test
  dsimp only
  rw [f,g,k,div,div]
  ring

theorem coord (a b s t i : ℕ) (d : ℝ) (hs : 0 < s) (hd : 0 < d)
    (large : (a:ℝ) < i*d) (p : i*s*a ≤ (i+1)*t*b) (q : i*t*b ≤ (i+1)*s*a) :
    dist ((t:ℝ)/s*b) (a:ℝ) < d := by
  have ps : (0:ℝ) < s := by exact_mod_cast hs
  have pi : (0:ℝ) < i := pos_of_mul_pos_left (lt_of_le_of_lt (Nat.cast_nonneg a) large) hd.le
  have u : (i:ℝ)*s*a ≤ (i+1)*(t:ℝ)*b := by exact_mod_cast p
  have v : (i:ℝ)*t*b ≤ (i+1)*(s:ℝ)*a := by exact_mod_cast q
  rw [Real.dist_eq,abs_lt,div_mul_eq_mul_div]
  have m := mul_lt_mul_of_pos_left large ps
  constructor
  · rw [lt_sub_iff_add_lt,lt_div_iff₀ ps]
    apply lt_of_mul_lt_mul_left _ (by positivity : 0 ≤ (i:ℝ)+1)
    linarith only [u,m,mul_pos ps hd]
  · rw [sub_lt_iff_lt_add,div_lt_iff₀ ps]
    apply lt_of_mul_lt_mul_left _ pi.le
    linarith only [v,m]

theorem actualMargin (x : State) (hx : good x) : margin gate x := by
  by_cases k : x.k = 0
  · have pa : 0 < x.a := by unfold good mass at hx; omega
    have pb : 0 < x.b := by unfold good mass at hx; omega
    have pc : 0 < x.c := by unfold good mass at hx; omega
    let u : ℝ × ℝ × ℝ := (x.a,x.b,x.c)
    have nz : score u ≠ 0 := strictGate _ _ _ pa pb pc
    have ct : ContinuousAt score u := by
      unfold score test
      dsimp only [u]
      fun_prop (disch := positivity)
    obtain ⟨d,hd,h⟩ := (Metric.continuousAt_iff.mp ct) _ (abs_pos.mpr nz)
    obtain ⟨n,hn⟩ := exists_nat_gt (((x.a:ℝ)+x.b+x.c)/d)
    refine ⟨n,?_⟩
    intro i hi y r
    obtain ⟨ky,s,t,hs,ht,⟨p,q,z⟩,⟨l,m,w⟩⟩ := r
    have big := (div_lt_iff₀ hd).mp (lt_of_lt_of_le hn (Nat.cast_le.mpr hi))
    let a := (t:ℝ)/s
    have ha : 0 < a := by unfold a; positivity
    have dist' : dist (a*y.a,a*y.b,a*y.c) u < d := by
      rw [Prod.dist_eq,max_lt_iff,Prod.dist_eq,max_lt_iff]
      exact ⟨coord _ _ _ _ _ d hs hd (by linarith) p l,
        coord _ _ _ _ _ d hs hd (by linarith) q m,coord _ _ _ _ _ d hs hd (by linarith) z w⟩
    have gap := h dist'
    rw [Real.dist_eq] at gap
    change |test (a*y.a) (a*y.b) (a*y.c) - test x.a x.b x.c| < |test x.a x.b x.c| at gap
    rw [homogeneous _ _ _ _ ha,abs_lt] at gap
    have sy : y.k = 0 := ky.symm.trans k
    have iff' : 0 < test x.a x.b x.c ↔ 0 < a*test y.a y.b y.c := by
      rcases lt_or_gt_of_ne (strictGate _ _ _ pa pb pc) with neg|pos
      · rw [abs_of_neg neg] at gap
        constructor <;> intro <;> linarith
      · rw [abs_of_pos pos] at gap
        constructor <;> intro <;> linarith
    simp only [gate,k,sy,if_true,iff',mul_pos_iff_of_pos_left ha]
  · refine ⟨0,?_⟩
    intro i hi y h
    simp only [gate,← h.1,k,if_false]

theorem reachableMargin (x : State) (p : Here (step gate) root x) (w : List Bool) :
    margin gate (w.foldl (step gate) x) := by
  apply actualMargin
  apply goodReach gate (by intro y h; simp [gate,h])
  obtain ⟨v,rfl⟩ := p
  exact ⟨v++w,by simp [List.foldl_append]⟩

theorem actualLive (x : State) (p : Here (step gate) root x) (h : accum gate x) :
    live (step gate) gate root [] ∧ ¬ finiteResponses (step gate) gate (Here (step gate) root) := by
  have l := fromAccum gate x (reachableMargin x p) h
  exact ⟨l,(nonfinite _ _ _).mp l⟩
end
end R85DI

#print axioms R85DI.homogeneous
#print axioms R85DI.coord
#print axioms R85DI.actualMargin
#print axioms R85DI.reachableMargin
#print axioms R85DI.actualLive
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DI.homogeneous, ``R85DI.coord, ``R85DI.actualMargin, ``R85DI.reachableMargin, ``R85DI.actualLive]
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
    IO.FS.writeFile "../da-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"