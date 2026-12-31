import KUOS.Architecture.QiC60KanV7_220

/-! Based square presentation of the prism boundary and the integral obstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7221
open KUOS.Architecture.QiC60KanV7220
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7219
open KUOS.Architecture.QiC60KanV7218
open KUOS.Architecture.QiC60KanV7217Skeletal
open KUOS.Architecture.QiC60KanV7216
open KUOS.Architecture.QiC60KanV7215
open KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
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
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 1000000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "X₀" => SSet.toTop.obj N₆
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "R₉" => selectedV7143Simplex
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "Y₇" => sing211 N₆


local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "J₈" => stdSimplexHomeomorphUnitInterval


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "δ₆" => SimplexCategory.δ
local notation "par₆" => selectedV7120Parity
local notation "vec₆" => selectedV7120Vector
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "d₈" => selectedV7138Winding
local notation "w₀" => selectedV7130Sphere


local notation "D₀" => selectedV7128Face

local notation "T₈" => (I × I)
local notation "b₉" => selectedV7139Boundary

abbrev Vec221 := ℝ × ℝ × ℝ
def size221 (v : Vec221) := 2 * max |v.1| |v.2.1| + |v.2.2|
def times221 (t : ℝ) (v : Vec221) : Vec221 := (t*v.1,t*v.2.1,t*v.2.2)

theorem selectedV7221Scale (v : Vec221) {t : ℝ} (h : 0 ≤ t) :
    size221 (times221 t v) = t * size221 v := by
  simp only [size221,times221,abs_mul,abs_of_nonneg h,← mul_max_of_nonneg _ _ h]
  ring

def line221 (s : I) : ℝ := 2*s.val-1
def radius221 (p : T₈) := max |line221 p.1| |line221 p.2|
def factor221 (r : ℝ) := (1-r)/max r (1-r)
def dir221 (p : T₈) : Vec221 :=
  (factor221 (radius221 p)*line221 p.1,factor221 (radius221 p)*line221 p.2,1-2*radius221 p)

theorem selectedV7221Line (s : I) : |line221 s| ≤ 1 ∧
    (|line221 s| = 1 ↔ s = 0 ∨ s = 1) := by
  unfold line221
  refine ⟨abs_le.mpr ⟨by linarith [s.property.1],by linarith [s.property.2]⟩,?_⟩
  constructor
  · intro h
    rcases le_total 0 (2*s.val-1) with e|e
    · rw [abs_of_nonneg e] at h
      right
      exact Subtype.ext (show s.val = 1 by linarith)
    rw [abs_of_nonpos e] at h
    left
    exact Subtype.ext (show s.val = 0 by linarith)
  rintro (rfl|rfl) <;> norm_num

theorem selectedV7221Radius (p : T₈) :
    radius221 p ≤ 1 ∧ (radius221 p = 1 ↔ p ∈ b₉) := by
  have a := selectedV7221Line p.1
  have b := selectedV7221Line p.2
  unfold radius221
  refine ⟨max_le a.1 b.1,?_⟩
  change _ ↔ (p.1 = 0 ∨ p.1 = 1) ∨ (p.2 = 0 ∨ p.2 = 1)
  rw [← a.2,← b.2]
  constructor
  · intro h
    rcases max_choice |line221 p.1| |line221 p.2| with e|e
    · exact .inl (e.symm.trans h)
    exact .inr (e.symm.trans h)
  rintro (h|h)
  · rw [h,max_eq_left b.1]
  rw [h,max_eq_right a.1]

theorem selectedV7221Den (r : ℝ) : 0 < max r (1-r) := by
  rcases le_total r (1-r) with h|h
  · rw [max_eq_right h]; linarith
  rw [max_eq_left h]; linarith

theorem selectedV7221Factor (r : ℝ) :
    2 * (factor221 r * r) + abs (1-2*r) = 1 := by
  unfold factor221
  rcases le_total r (1-r) with a|a
  · rw [max_eq_right a,div_self (by linarith : 1-r ≠ 0),abs_of_nonneg (by linarith : 0 ≤ 1-2*r)]
    ring
  rw [max_eq_left a,div_mul_cancel₀ _ (by linarith : r ≠ 0),abs_of_nonpos (by linarith : 1-2*r ≤ 0)]
  ring

theorem selectedV7221Unit (p : T₈) : size221 (dir221 p) = 1 := by
  have h := (selectedV7221Radius p).1
  have a : 0 ≤ factor221 (radius221 p) :=
    div_nonneg (sub_nonneg.mpr h) (selectedV7221Den _).le
  simp only [size221,dir221,abs_mul,abs_of_nonneg a,← mul_max_of_nonneg _ _ a]
  exact selectedV7221Factor (radius221 p)

theorem selectedV7221Continuous : Continuous dir221 := by
  have l : Continuous line221 := (continuous_const.mul continuous_subtype_val).sub continuous_const
  have r : Continuous radius221 := (l.comp continuous_fst).abs.max (l.comp continuous_snd).abs
  have f : Continuous factor221 := (continuous_const.sub continuous_id).div
    (continuous_id.max (continuous_const.sub continuous_id)) (fun x => (selectedV7221Den x).ne')
  exact ((f.comp r).mul (l.comp continuous_fst)).prodMk
    (((f.comp r).mul (l.comp continuous_snd)).prodMk (continuous_const.sub (continuous_const.mul r)))

theorem selectedV7221Wall {p : T₈} (h : p ∈ b₉) : dir221 p = (0,0,-1) := by
  simp [dir221,(selectedV7221Radius p).2.mpr h,factor221]
  norm_num

theorem selectedV7221Fibres {p q : T₈} (h : dir221 p = dir221 q) :
    p = q ∨ (p ∈ b₉ ∧ q ∈ b₉) := by
  simp only [dir221,Prod.mk.injEq] at h
  have e : radius221 p = radius221 q := by linarith [h.2.2]
  by_cases a : radius221 p = 1
  · exact .inr ⟨(selectedV7221Radius p).2.mp a,(selectedV7221Radius q).2.mp (e.symm.trans a)⟩
  have f : 0 < factor221 (radius221 p) := div_pos
    (sub_pos.mpr (lt_of_le_of_ne (selectedV7221Radius p).1 a)) (selectedV7221Den _)
  rw [← e] at h
  have k : Function.Injective line221 := by
    intro s t w
    unfold line221 at w
    exact Subtype.ext (by linarith : s.val = t.val)
  exact .inl (Prod.ext (k (mul_left_cancel₀ f.ne' h.1)) (k (mul_left_cancel₀ f.ne' h.2.1)))

theorem selectedV7221Onto (v : Vec221) (h : size221 v = 1) : ∃ p, dir221 p = v := by
  let r := (1-v.2.2)/2
  have u : 1-2*r = v.2.2 := by unfold r; ring
  unfold size221 at h
  have hr : r ≤ 1 := by
    unfold r
    linarith [neg_le_abs v.2.2,abs_nonneg v.1,le_max_left |v.1| |v.2.1|]
  have m : max |v.1| |v.2.1| = factor221 r * r := by
    have k := selectedV7221Factor r
    rw [u] at k
    linarith
  rcases hr.eq_or_lt with e|e
  · have a : factor221 r = 0 := by simp [e,factor221]
    rw [a,zero_mul] at m
    have i := abs_eq_zero.mp (le_antisymm ((le_max_left _ _).trans m.le) (abs_nonneg v.1))
    have j := abs_eq_zero.mp (le_antisymm ((le_max_right _ _).trans m.le) (abs_nonneg v.2.1))
    refine ⟨(0,0),?_⟩
    rw [selectedV7221Wall (p := (0,0)) (.inl (.inl rfl))]
    exact Prod.ext i.symm (Prod.ext j.symm (by change (-1 : ℝ) = v.2.2; linarith))
  have f : 0 < factor221 r := div_pos (sub_pos.mpr e) (selectedV7221Den _)
  have get (a : ℝ) (ha : |a| ≤ factor221 r * r) : ∃ s, line221 s = a / factor221 r := by
    have k : |a / factor221 r| ≤ r := by rw [abs_div,abs_of_pos f,div_le_iff₀ f,mul_comm]; exact ha
    obtain ⟨b,c⟩ := abs_le.mp (k.trans hr)
    refine ⟨⟨(a / factor221 r+1)/2,by constructor <;> linarith⟩,?_⟩
    change 2*((a / factor221 r+1)/2)-1 = _
    ring
  obtain ⟨s,hs⟩ := get v.1 ((le_max_left _ _).trans m.le)
  obtain ⟨t,ht⟩ := get v.2.1 ((le_max_right _ _).trans m.le)
  have w : radius221 (s,t) = r := by
    change max |line221 s| |line221 t| = r
    rw [hs,ht,abs_div,abs_div,abs_of_pos f]
    apply le_antisymm
    · exact max_le ((div_le_iff₀ f).mpr (by rw [mul_comm,← m]; exact le_max_left _ _))
        ((div_le_iff₀ f).mpr (by rw [mul_comm,← m]; exact le_max_right _ _))
    rcases max_choice |v.1| |v.2.1| with k|k
    · exact le_max_of_le_left ((le_div_iff₀ f).mpr (by rw [mul_comm,← m,k]))
    exact le_max_of_le_right ((le_div_iff₀ f).mpr (by rw [mul_comm,← m,k]))
  refine ⟨(s,t),?_⟩
  simp only [dir221,w,hs,ht,u,mul_div_cancel₀ _ f.ne']

def raw221 (v : Vec221) : Index220 → ℝ :=
  Sum.elim ![-(v.1+v.2.2)-(v.2.1+v.2.2),v.1+v.2.2,v.2.1+v.2.2] ![-v.2.2,v.2.2]
def gain221 (v : Vec221) : ℝ :=
  max (max (-(raw221 v (.inl 0))) (-(raw221 v (.inl 1))))
    (max (-(raw221 v (.inl 2))) (max (-(raw221 v (.inr 0))) (-(raw221 v (.inr 1)))))

theorem selectedV7221Max (v : Vec221) :
    (∀ i, -raw221 v i ≤ gain221 v) ∧ ∃ i, -raw221 v i = gain221 v := by
  constructor
  · intro i
    unfold gain221
    cases i with
    | inl j =>
      fin_cases j
      · exact (le_max_left _ _).trans (le_max_left _ _)
      · exact (le_max_right _ _).trans (le_max_left _ _)
      exact (le_max_left _ _).trans (le_max_right _ _)
    | inr j =>
      fin_cases j
      · exact ((le_max_left _ _).trans (le_max_right _ _)).trans (le_max_right _ _)
      exact ((le_max_right _ _).trans (le_max_right _ _)).trans (le_max_right _ _)
  have pair {a b : ℝ} (ha : ∃ i, -raw221 v i = a) (hb : ∃ i, -raw221 v i = b) :
      ∃ i, -raw221 v i = max a b := by
    rcases max_choice a b with h|h
    · rw [h]; exact ha
    rw [h]; exact hb
  exact pair (pair ⟨.inl 0,rfl⟩ ⟨.inl 1,rfl⟩)
    (pair ⟨.inl 2,rfl⟩ (pair ⟨.inr 0,rfl⟩ ⟨.inr 1,rfl⟩))

theorem selectedV7221Pos (v : Vec221) (h : size221 v = 1) : 0 < gain221 v := by
  by_contra! e
  have k (i) : 0 ≤ raw221 v i := neg_nonpos.mp (((selectedV7221Max v).1 i).trans e)
  have a : 0 ≤ -(v.1+v.2.2)-(v.2.1+v.2.2) := k (.inl 0)
  have b : 0 ≤ v.1+v.2.2 := k (.inl 1)
  have c : 0 ≤ v.2.1+v.2.2 := k (.inl 2)
  have d : 0 ≤ -v.2.2 := k (.inr 0)
  have f : 0 ≤ v.2.2 := k (.inr 1)
  simp [size221,show v.1 = 0 by linarith,show v.2.1 = 0 by linarith,
    show v.2.2 = 0 by linarith] at h

def mass221 (p : T₈) (i : Index220) : ℝ := 1 + raw221 (dir221 p) i / gain221 (dir221 p)

theorem selectedV7221Mass (p : T₈) : (∀ i, 0 ≤ mass221 p i) ∧ ∃ i, mass221 p i = 0 := by
  obtain ⟨h,i,e⟩ := selectedV7221Max (dir221 p)
  have g := selectedV7221Pos _ (selectedV7221Unit p)
  unfold mass221
  constructor
  · intro j
    have k := (le_div_iff₀ g).mpr (show -1 * gain221 (dir221 p) ≤ raw221 (dir221 p) j by
      linarith [h j])
    linarith
  refine ⟨i,?_⟩
  rw [(div_eq_iff g.ne').mpr (show raw221 (dir221 p) i = -1 * gain221 (dir221 p) by linarith)]
  ring

def point221 (p : T₈) : Prism220 :=
  (⟨fun i => mass221 p (.inl i) / 3,fun _ => div_nonneg ((selectedV7221Mass p).1 _) (by norm_num),by
    rw [Fin.sum_univ_three]
    let v := dir221 p
    change (1+(-(v.1+v.2.2)-(v.2.1+v.2.2))/gain221 v)/3 +
      (1+(v.1+v.2.2)/gain221 v)/3 + (1+(v.2.1+v.2.2)/gain221 v)/3 = 1
    ring⟩,
   ⟨fun i => mass221 p (.inr i) / 2,fun _ => div_nonneg ((selectedV7221Mass p).1 _) (by norm_num),by
    rw [Fin.sum_univ_two]
    let v := dir221 p
    change (1+ -v.2.2/gain221 v)/2 + (1+v.2.2/gain221 v)/2 = 1
    ring⟩)

theorem selectedV7221Weight (p : T₈) (i : Index220) : weight220 (point221 p) i = mass221 p i := by
  cases i with
  | inl j => change 3*(mass221 p (.inl j)/3) = _; ring
  | inr j => change 2*(mass221 p (.inr j)/2) = _; ring

theorem selectedV7221MassContinuous (i : Index220) : Continuous (fun p => mass221 p i) := by
  have c (j : Index220) : Continuous (fun p => raw221 (dir221 p) j) := by
    have a := continuous_fst.comp selectedV7221Continuous
    have b := continuous_fst.comp (continuous_snd.comp selectedV7221Continuous)
    have d := continuous_snd.comp (continuous_snd.comp selectedV7221Continuous)
    cases j with
    | inl k =>
      fin_cases k
      · exact (a.add d).neg.sub (b.add d)
      · exact a.add d
      exact b.add d
    | inr k =>
      fin_cases k
      · exact d.neg
      exact d
  have g : Continuous (fun p => gain221 (dir221 p)) :=
    ((c (.inl 0)).neg.max (c (.inl 1)).neg).max
      ((c (.inl 2)).neg.max ((c (.inr 0)).neg.max (c (.inr 1)).neg))
  exact continuous_const.add ((c i).div g (fun p => (selectedV7221Pos _ (selectedV7221Unit p)).ne'))

def chart221 : C(T₈,Shell220) :=
  ⟨fun p => ⟨point221 p,by
    obtain ⟨i,e⟩ := (selectedV7221Mass p).2
    exact ⟨i,(selectedV7221Weight _ _).trans e⟩⟩,by
    apply Continuous.subtype_mk
    apply Continuous.prodMk
    · apply Continuous.subtype_mk
      exact continuous_pi (fun i => (selectedV7221MassContinuous (.inl i)).div_const 3)
    apply Continuous.subtype_mk
    exact continuous_pi (fun i => (selectedV7221MassContinuous (.inr i)).div_const 2)⟩

def read221 (q : Shell220) : Vec221 :=
  (weight220 q.val (.inl 1) - weight220 q.val (.inr 1),
   weight220 q.val (.inl 2) - weight220 q.val (.inr 1),
   weight220 q.val (.inr 1) - 1)

theorem selectedV7221Read (q : Shell220) (i : Index220) :
    raw221 (read221 q) i = weight220 q.val i - 1 := by
  have a := q.val.1.property.2
  have b := q.val.2.property.2
  rw [Fin.sum_univ_three] at a
  rw [Fin.sum_univ_two] at b
  cases i with
  | inl j =>
    fin_cases j
    · change -(3*q.val.1.val 1-2*q.val.2.val 1+(2*q.val.2.val 1-1))-
        (3*q.val.1.val 2-2*q.val.2.val 1+(2*q.val.2.val 1-1)) = 3*q.val.1.val 0-1
      linarith
    · change 3*q.val.1.val 1-2*q.val.2.val 1+(2*q.val.2.val 1-1) = 3*q.val.1.val 1-1
      ring
    change 3*q.val.1.val 2-2*q.val.2.val 1+(2*q.val.2.val 1-1) = 3*q.val.1.val 2-1
    ring
  | inr j =>
    fin_cases j
    · change -(2*q.val.2.val 1-1) = 2*q.val.2.val 0-1
      linarith
    rfl

theorem selectedV7221Nonzero (q : Shell220) : 0 < size221 (read221 q) := by
  obtain ⟨i,h⟩ := q.property
  have w := selectedV7221Read q i
  rw [h] at w
  generalize read221 q = v at *
  unfold size221
  by_contra! e
  have a := abs_nonneg v.1
  have b := abs_nonneg v.2.1
  have c := abs_nonneg v.2.2
  have u := le_max_left |v.1| |v.2.1|
  have t := le_max_right |v.1| |v.2.1|
  rw [show v = (0,0,0) from Prod.ext (abs_eq_zero.mp (by linarith : |v.1| = 0))
    (Prod.ext (abs_eq_zero.mp (by linarith : |v.2.1| = 0)) (abs_eq_zero.mp (by linarith : |v.2.2| = 0)))] at w
  cases i with
  | inl j => fin_cases j <;> norm_num [raw221] at w
  | inr j => fin_cases j <;> norm_num [raw221] at w

theorem selectedV7221Raw (t : ℝ) (v : Vec221) (i : Index220) :
    raw221 (times221 t v) i = t * raw221 v i := by
  cases i with
  | inl j => fin_cases j <;> norm_num [raw221,times221] <;> ring
  | inr j => fin_cases j <;> norm_num [raw221,times221]

theorem selectedV7221Hit (p : T₈) (q : Shell220) {t : ℝ} (ht : 0 < t)
    (e : dir221 p = times221 t (read221 q)) : chart221 p = q := by
  have a (i) : raw221 (dir221 p) i = t * (weight220 q.val i - 1) := by
    rw [e,selectedV7221Raw,selectedV7221Read]
  obtain ⟨h,j,w⟩ := selectedV7221Max (dir221 p)
  obtain ⟨i,b⟩ := q.property
  have g : gain221 (dir221 p) = t := by
    have k := h i
    rw [a,b] at k
    rw [a] at w
    linarith [mul_nonneg ht.le (selectedV7220Positive q.val j)]
  apply Subtype.ext
  apply selectedV7220Point
  intro l
  change weight220 (point221 p) l = _
  rw [selectedV7221Weight,mass221,g,a,mul_div_cancel_left₀ _ ht.ne']
  ring

theorem selectedV7221Surj : Function.Surjective chart221 := by
  intro q
  have h := selectedV7221Nonzero q
  have a := inv_pos.mpr h
  obtain ⟨p,e⟩ := selectedV7221Onto (times221 (size221 (read221 q))⁻¹ (read221 q))
    (by rw [selectedV7221Scale _ a.le,inv_mul_cancel₀ h.ne'])
  exact ⟨p,selectedV7221Hit p q a e⟩

theorem selectedV7221Pole {p : T₈} (h : p ∈ b₉) : chart221 p = pole220 := by
  apply selectedV7221Hit p pole220 (show (0 : ℝ) < 1 by norm_num)
  rw [selectedV7221Wall h]
  have v (n : ℕ) (j : Fin (n+1)) (e : j ≠ 0) : (V₆ 0 : S₆ n).val j = 0 :=
    Pi.single_eq_of_ne e _
  change ((0 : ℝ),0,-1) = (1*(3*(V₆ 0 : S₆ 2).val 1 - 2*(V₆ 0 : S₆ 1).val 1),
    1*(3*(V₆ 0 : S₆ 2).val 2 - 2*(V₆ 0 : S₆ 1).val 1),1*(2*(V₆ 0 : S₆ 1).val 1-1))
  rw [v 2 1 (by decide),v 2 2 (by decide),v 1 1 (by decide)]
  norm_num

theorem selectedV7221Recover (p : T₈) :
    times221 (gain221 (dir221 p)) (read221 (chart221 p)) = dir221 p := by
  have g := (selectedV7221Pos _ (selectedV7221Unit p)).ne'
  have a (i) : weight220 (chart221 p).val i = 1 + raw221 (dir221 p) i / gain221 (dir221 p) :=
    selectedV7221Weight p i
  unfold times221 read221
  rw [a,a,a]
  let v := dir221 p
  change (gain221 v * ((1+(v.1+v.2.2)/gain221 v) - (1+v.2.2/gain221 v)),
    gain221 v * ((1+(v.2.1+v.2.2)/gain221 v) - (1+v.2.2/gain221 v)),
    gain221 v * (1+v.2.2/gain221 v-1)) = v
  have k : gain221 v ≠ 0 := g
  refine Prod.ext ?_ (Prod.ext ?_ ?_) <;> dsimp only <;> field_simp <;> ring

theorem selectedV7221Kernel {p q : T₈} (h : chart221 p = chart221 q) :
    p = q ∨ (p ∈ b₉ ∧ q ∈ b₉) := by
  have a (u : T₈) : gain221 (dir221 u) * size221 (read221 (chart221 u)) = 1 := by
    rw [← selectedV7221Scale _ (selectedV7221Pos _ (selectedV7221Unit u)).le,
      selectedV7221Recover,selectedV7221Unit]
  have b := a p
  rw [h] at b
  have c := mul_right_cancel₀ (selectedV7221Nonzero (chart221 q)).ne' (b.trans (a q).symm)
  apply selectedV7221Fibres
  exact (selectedV7221Recover p).symm.trans (by rw [h,c,selectedV7221Recover])

local instance : CompactSpace Shell220 := isCompact_iff_compactSpace.mp
  selectedV7220Closed.isCompact

def cylinder221 : C(I × T₈,I × Shell220) :=
  ⟨fun u => (u.1,chart221 u.2),continuous_fst.prodMk (chart221.continuous.comp continuous_snd)⟩

theorem selectedV7221Cylinder : Function.Surjective cylinder221 := by
  rintro ⟨t,q⟩
  obtain ⟨p,rfl⟩ := selectedV7221Surj q
  exact ⟨(t,p),rfl⟩

theorem selectedV7221Based (g : C(Shell220,X₀)) :
    based220 g ↔ (ContinuousMap.const T₈ o₀).HomotopicRel (g.comp chart221) b₉ := by
  constructor
  · rintro ⟨H,a,b,c⟩
    refine ⟨{ toFun := H.comp cylinder221
              continuous_toFun := (H.comp cylinder221).continuous
              map_zero_left := fun p => a (chart221 p)
              map_one_left := fun p => b (chart221 p)
              prop' := ?_ }⟩
    intro t p hp
    change H (t,chart221 p) = o₀
    rw [selectedV7221Pole hp,c]
  rintro ⟨H⟩
  let U : C(I × T₈,X₀) := ⟨H,H.continuous⟩
  have wall (t : I) (p : T₈) (h : p ∈ b₉) : U (t,p) = o₀ := H.eq_fst t h
  have k (a b : I × T₈) (h : cylinder221 a = cylinder221 b) : U a = U b := by
    obtain ⟨t,p⟩ := a
    obtain ⟨s,q⟩ := b
    change (t,chart221 p) = (s,chart221 q) at h
    obtain ⟨rfl,w⟩ := Prod.mk.inj h
    rcases selectedV7221Kernel w with rfl|⟨l,r⟩
    · rfl
    exact (wall t p l).trans (wall t q r).symm
  obtain ⟨F,f⟩ := selectedV7220Descend cylinder221 selectedV7221Cylinder U k
  refine ⟨F,?_,?_,?_⟩
  · intro q
    obtain ⟨p,rfl⟩ := selectedV7221Surj q
    exact (f (0,p)).trans (H.apply_zero p)
  · intro q
    obtain ⟨p,rfl⟩ := selectedV7221Surj q
    exact (f (1,p)).trans (H.apply_one p)
  intro t
  have h : ((0,0) : T₈) ∈ b₉ := .inl (.inl rfl)
  rw [← selectedV7221Pole h]
  exact (f (t,(0,0))).trans (wall t _ h)

variable (L : Layer219) (x : Y₇ _⦋2⦌) (z : ℤ)

def square221 := (boundary220 L x z).comp chart221

theorem selectedV7221Rim : rim207 o₀ (square221 L x z) := by
  intro p h
  change boundary220 L x z (chart221 p) = _
  rw [selectedV7221Pole h,selectedV7220Pole]

def loop221 : Loop207 o₀ := (selectedV7207Represent _ (selectedV7221Rim L x z)).choose

theorem selectedV7221Eval : eval207 (loop221 L x z) = square221 L x z :=
  (selectedV7207Represent _ (selectedV7221Rim L x z)).choose_spec

def defect221 : M₂ := class207 (loop221 L x z)
def wind221 : ℤ := d₈ (defect221 L x z)

theorem selectedV7221Class (γ : Loop207 o₀) :
    defect221 L x z = class207 γ ↔ (square221 L x z).HomotopicRel (eval207 γ) b₉ := by
  rw [defect221,selectedV7207Class,selectedV7221Eval]

theorem selectedV7221Constant : class207 (y := o₀) (Path.refl GenLoop.const) = 0 := by
  have h : selectedV7128Class (Path.refl (GenLoop.const : GenLoop
      {i : Fin 2 // i ≠ Classical.arbitrary (Fin 2)} X₀ o₀)) = 1 := inv_one
  unfold class207
  rw [h,map_one]
  rfl

theorem selectedV7221Exact : film219 L x z ↔ defect221 L x z = 0 := by
  rw [selectedV7220Based,selectedV7221Based,
    ← selectedV7221Constant,selectedV7221Class]
  exact ⟨fun h => h.symm,fun h => h.symm⟩

theorem selectedV7221Zero : film219 L x z ↔ wind221 L x z = 0 := by
  rw [selectedV7221Exact,wind221,← map_zero d₈,selectedV7205Winding.1.eq_iff]

theorem selectedV7221Sphere :
    (square221 L x z).HomotopicRel (eval207 (w₀ (wind221 L x z))) b₉ :=
  (selectedV7221Class L x z _).mp (selectedV7207Value _).symm

theorem selectedV7221Criterion : faces217 scheme217 1 ↔
    ∀ (M : Layer219) (q : (Y₇).nonDegenerate 2), ∃ n, wind221 M q.val n = 0 := by
  simp only [selectedV7219Criterion,selectedV7221Zero]

def jump221 := (loop221 L x z).symm.trans (loop221 L x (z+1))

theorem selectedV7221Jump :
    class207 (jump221 L x z) = defect221 L x (z+1) - defect221 L x z := by
  have a := (selectedV7207Class _ _).mpr
    ((selectedV7207Relative _ _).mp (Path.Homotopic.trans_symm (loop221 L x z)))
  rw [selectedV7207Sum,selectedV7221Constant] at a
  rw [jump221,selectedV7207Sum,eq_neg_of_add_eq_zero_right a]
  unfold defect221
  abel

theorem selectedV7221Increment :
    wind221 L x (z+1) = wind221 L x z + d₈ (class207 (jump221 L x z)) := by
  rw [selectedV7221Jump,map_sub]
  unfold wind221
  abel

def generator221 (n : ℤ) :=
  (eval207 (jump221 L x n)).HomotopicRel (eval207 (w₀ 1)) b₉

theorem selectedV7221Step : generator221 L x z ↔ wind221 L x (z+1) = wind221 L x z + 1 := by
  obtain ⟨a,h⟩ := selectedV7205Winding.2 1
  rw [generator221,← selectedV7207Class,selectedV7221Increment,add_right_inj,
    ← h,selectedV7207Value,selectedV7205Winding.1.eq_iff]

theorem selectedV7221Correction (step : ∀ n, generator221 L x n) :
    film219 L x z ↔ z = -wind221 L x 0 := by
  have a : wind221 L x z = wind221 L x 0 + z :=
    selectedV7219Affine (defect221 L x) (fun n => (selectedV7221Step L x n).mp (step n)) z
  rw [selectedV7221Zero,a]
  omega

def unit221 := ∀ (M : Layer219) (q : (Y₇).nonDegenerate 2) (n : ℤ), generator221 M q.val n
def tail221 := ∀ n, faces217 scheme217 (n+2)

theorem selectedV7221Faces (h : unit221) : faces217 scheme217 1 := by
  apply selectedV7219Criterion.mpr
  exact fun M q => ⟨_,(selectedV7221Correction M q.val _ (h M q)).mpr rfl⟩

theorem selectedV7221Next (h : unit221) (M : Layer219) :
    ∃ P : Layer217 scheme217 3, ∀ {m} (u : Y₇ _⦋m⦌) (a : rank217 u < 2),
      P.val u (Nat.lt_succ_of_lt a) = M.val u a :=
  selectedV7217Step scheme217 M (selectedV7217Faces scheme217 (selectedV7221Faces h))

theorem selectedV7221Higher (h : unit221) (t : tail221) : higher218 := by
  intro n
  cases n with
  | zero => exact selectedV7221Faces h
  | succ n => exact t n

theorem selectedV7221Right (h : unit221) (t : tail221) : right214 decoder215 :=
  selectedV7218Right (selectedV7221Higher h t)

theorem selectedV7221Classification (h : unit221) (t : tail221)
    {A : SSet.{0}} {f : A ⟶ bar207} (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7218Classification (selectedV7221Higher h t) s

/-- The two-step test rules out local reversals without selecting an orientation. -/
def straight221 (f : ℤ → ℤ) : Prop :=
  ∀ n, (f (n+1) = f n + 1 ∨ f (n+1) = f n - 1) ∧ f (n+2) ≠ f n

theorem selectedV7221NoFold (f : ℤ → ℤ) (h : straight221 f) (n : ℤ) :
    f (n+1) - f n = f 1 - f 0 := by
  have step (k : ℤ) : f (k+1+1) - f (k+1) = f (k+1) - f k := by
    have a := h k
    have b := (h (k+1)).1
    rw [add_assoc] at b ⊢
    norm_num at b ⊢
    omega
  induction n using Int.induction_on with
  | zero => simp
  | succ m ih => exact (step _).trans ih
  | pred m ih =>
    refine (step _).symm.trans ?_
    rw [sub_add_cancel]
    exact ih

theorem selectedV7221Signed (f : ℤ → ℤ) (h : straight221 f) (n : ℤ) :
    f n = f 0 + (f 1-f 0)*n := by
  induction n using Int.induction_on with
  | zero => simp
  | succ m ih =>
    rw [mul_add,mul_one]
    have a := selectedV7221NoFold f h m
    omega
  | pred m ih =>
    have a := selectedV7221NoFold f h (-(m : ℤ)-1)
    rw [sub_add_cancel] at a
    rw [mul_sub,mul_one]
    omega

theorem selectedV7221Oriented (h : straight221 (wind221 L x)) :
    film219 L x z ↔ z = -(wind221 L x 1 - wind221 L x 0)*wind221 L x 0 := by
  rw [selectedV7221Zero,selectedV7221Signed _ h z]
  have a := (h 0).1
  norm_num at a
  rcases a with e|e <;> rw [e] <;> ring_nf <;> omega

theorem selectedV7221Fold :
    ∃ f : ℤ → ℤ, (∀ n, f (n+1) = f n + 1 ∨ f (n+1) = f n - 1) ∧
      (∀ n, f n ≠ 0) ∧ ¬ straight221 f := by
  refine ⟨fun n => |n|+1,?_,?_,?_⟩
  · intro n
    change abs (n+1) + 1 = abs n + 1 + 1 ∨ abs (n+1) + 1 = abs n + 1 - 1
    by_cases a : 0 ≤ n
    · left
      rw [abs_of_nonneg a,abs_of_nonneg (by omega : 0 ≤ n+1)]
    right
    rw [abs_of_nonpos (by omega : n ≤ 0),abs_of_nonpos (by omega : n+1 ≤ 0)]
    omega
  · intro n
    change abs n + 1 ≠ 0
    linarith [abs_nonneg n]
  intro h
  exact (h (-1)).2 (by norm_num)

def local221 := ∀ (M : Layer219) (q : (Y₇).nonDegenerate 2), straight221 (wind221 M q.val)

theorem selectedV7221Local (h : local221) : faces217 scheme217 1 := by
  apply selectedV7219Criterion.mpr
  exact fun M q => ⟨_,(selectedV7221Oriented M q.val _ (h M q)).mpr rfl⟩

theorem selectedV7221LocalRight (h : local221) (t : tail221) : right214 decoder215 := by
  apply selectedV7218Right
  intro n
  cases n with
  | zero => exact selectedV7221Local h
  | succ n => exact t n

/-- Coordinates in face order 012,023,123,013 for a tetrahedron with edge 01 zero. -/
def tetra221 (g h i : ℤ) (a b c d : ℤ × ℤ) : Prop :=
  ∃ q : D₆ 3, q.val.1 0 1 = 0 ∧ q.val.1 0 2 = g ∧ q.val.1 0 3 = i ∧
    q.val.1 1 2 = g ∧ q.val.1 1 3 = i ∧ q.val.1 2 3 = h ∧
    q.val.2 0 1 2 = a ∧ q.val.2 0 2 3 = b ∧ q.val.2 1 2 3 = c ∧ q.val.2 0 1 3 = d

theorem selectedV7221Tetra (g h i : ℤ) (a b c d : ℤ × ℤ)
    (u : SelectedV7120Triangle 0 g g a) (v : SelectedV7120Triangle g h i b)
    (w : SelectedV7120Triangle g h i c) (y : SelectedV7120Triangle 0 i i d)
    (r : a + b = c + d) : tetra221 g h i a b c d := by
  let E : Fin 4 → Fin 4 → ℤ := fun j k => if k = 1 then 0 else if k = 2 then g
    else if j = 2 then h else i
  let F : Fin 4 → Fin 4 → Fin 4 → ℤ × ℤ := fun j k l =>
    if l = 2 then a else if k = 1 then d else if j = 1 then c else b
  obtain ⟨q,e,f⟩ := selectedV7123Normalize (n := 3) E F (by
    intro j k l hj hk
    have p : ∀ j k l : Fin 4, j < k → k < l →
        (j = 0 ∧ k = 1 ∧ l = 2) ∨ (j = 0 ∧ k = 1 ∧ l = 3) ∨
        (j = 0 ∧ k = 2 ∧ l = 3) ∨ (j = 1 ∧ k = 2 ∧ l = 3) := by decide
    rcases p j k l hj hk with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩
    · exact u
    · exact y
    · exact v
    exact w) (by
    intro j k l m hj hk hl
    have p : ∀ j k l m : Fin 4, j < k → k < l → l < m →
        j = 0 ∧ k = 1 ∧ l = 2 ∧ m = 3 := by decide
    obtain ⟨rfl,rfl,rfl,rfl⟩ := p j k l m hj hk hl
    change SelectedV7120Tetra 0 a b c d
    unfold SelectedV7120Tetra
    rw [(selectedV7120Action 0 0 c 0).1,r])
  exact ⟨q,e 0 1 (by decide),e 0 2 (by decide),e 0 3 (by decide),e 1 2 (by decide),
    e 1 3 (by decide),e 2 3 (by decide),f 0 1 2 (by decide) (by decide),
    f 0 2 3 (by decide) (by decide),f 1 2 3 (by decide) (by decide),
    f 0 1 3 (by decide) (by decide)⟩

theorem selectedV7221Strip (g n : ℤ) : SelectedV7120Triangle 0 g g (vec₆ n) := by
  have a : selectedV7120D (vec₆ n) = 0 := (selectedV7120Kernel _).mpr rfl
  unfold SelectedV7120Triangle
  rw [a,zero_add,add_zero]

/-- The two tetrahedra share the strip with label -t. Their oriented difference
    cancels that strip and leaves the old and new tiles and the sphere of label t
    up to degenerate faces. This statement only asserts the simplicial data. -/
theorem selectedV7221Pair (t : ℤ) :
    tetra221 (rimInt219 L x 2) (rimInt219 L x 0) (rimInt219 L x 1)
      (vec₆ (-t)) (val219 (tile219 L x (z+t))) (val219 (tile219 L x z)) 0 ∧
    tetra221 0 (rimInt219 L x 2) (rimInt219 L x 2) (vec₆ t) (vec₆ (-t)) 0 0 := by
  have thin (g : ℤ) : SelectedV7120Triangle 0 g g 0 := by
    unfold SelectedV7120Triangle
    rw [zero_add,map_zero,add_zero]
  have law (n : ℤ) := selectedV7219Law L x ((tiles219 L x).symm n).property
  have neg : vec₆ (-t) = -vec₆ t := by
    change (-(-t),-t) = (-(-t),-t)
    rfl
  constructor
  · apply selectedV7221Tetra _ _ _ _ _ _ _ (selectedV7221Strip _ _) (law (z+t)) (law z) (thin _)
    change vec₆ (-t) + val219 (tile219 L x (z+t)) = val219 (tile219 L x z) + 0
    rw [selectedV7219Delta,neg]
    abel
  apply selectedV7221Tetra _ _ _ _ _ _ _ (selectedV7221Strip _ _) (selectedV7221Strip _ _)
    (thin _) (thin _)
  rw [neg,add_neg_cancel,add_zero]

#print axioms selectedV7221Scale
#print axioms selectedV7221Line
#print axioms selectedV7221Radius
#print axioms selectedV7221Den
#print axioms selectedV7221Factor
#print axioms selectedV7221Unit
#print axioms selectedV7221Continuous
#print axioms selectedV7221Wall
#print axioms selectedV7221Fibres
#print axioms selectedV7221Onto
#print axioms selectedV7221Max
#print axioms selectedV7221Pos
#print axioms selectedV7221Mass
#print axioms selectedV7221Weight
#print axioms selectedV7221MassContinuous
#print axioms selectedV7221Read
#print axioms selectedV7221Nonzero
#print axioms selectedV7221Raw
#print axioms selectedV7221Hit
#print axioms selectedV7221Surj
#print axioms selectedV7221Pole
#print axioms selectedV7221Recover
#print axioms selectedV7221Kernel
#print axioms selectedV7221Cylinder
#print axioms selectedV7221Based
#print axioms selectedV7221Rim
#print axioms selectedV7221Eval
#print axioms selectedV7221Class
#print axioms selectedV7221Constant
#print axioms selectedV7221Exact
#print axioms selectedV7221Zero
#print axioms selectedV7221Sphere
#print axioms selectedV7221Criterion
#print axioms selectedV7221Jump
#print axioms selectedV7221Increment
#print axioms selectedV7221Step
#print axioms selectedV7221Correction
#print axioms selectedV7221Faces
#print axioms selectedV7221Next
#print axioms selectedV7221Higher
#print axioms selectedV7221Right
#print axioms selectedV7221Classification
#print axioms selectedV7221NoFold
#print axioms selectedV7221Signed
#print axioms selectedV7221Oriented
#print axioms selectedV7221Fold
#print axioms selectedV7221Local
#print axioms selectedV7221LocalRight
#print axioms selectedV7221Tetra
#print axioms selectedV7221Strip
#print axioms selectedV7221Pair
end
end KUOS.Architecture.QiC60KanV7221
