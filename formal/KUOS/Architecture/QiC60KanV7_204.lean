import Std
import KUOS.Architecture.QiC60KanV7_203

/-!
Integral part of the cumulative interval cone for the parity crossed module.
The integer lemmas use explicit operations and were also checked with Std. It does not assume a nullhomotopy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.QiC60KanV7204.Cone

set_option autoImplicit false
set_option warningAsError true
set_option maxHeartbeats 2000000

abbrev Flag := Int × Int
def zeroFlag : Flag := (0, 0)
def add (x y : Flag) : Flag := (x.1 + y.1, x.2 + y.2)
def sub (x y : Flag) : Flag := (x.1 - y.1, x.2 - y.2)
def bd (a : Flag) := 2 * (a.1 + a.2)
def act (g : Int) (a : Flag) : Flag := if g % 2 = 0 then a else a.swap
def tri (g h u : Int) (a : Flag) : Prop := g + h = u + bd a
def tet (g : Int) (a b c d : Flag) : Prop := add a b = add (act g c) d

structure Data (n : Nat) where
  e : Fin (n+1) → Fin (n+1) → Int
  a : Fin (n+1) → Fin (n+1) → Fin (n+1) → Flag

variable {n m l : Nat}

structure Valid (q : Data n) : Prop where
  edge : ∀ i j, j ≤ i → q.e i j = 0
  face : ∀ i j k, j ≤ i ∨ k ≤ j → q.a i j k = zeroFlag
  triangle : ∀ i j k, i ≤ j → j ≤ k → tri (q.e i j) (q.e j k) (q.e i k) (q.a i j k)
  tetra : ∀ i j k r, i ≤ j → j ≤ k → k ≤ r →
    tet (q.e i j) (q.a i j k) (q.a i k r) (q.a j k r) (q.a i j r)

def pull (q : Data n) (f : Fin (m+1) → Fin (n+1)) : Data m :=
  ⟨fun i j => q.e (f i) (f j), fun i j k => q.a (f i) (f j) (f k)⟩

def Inc (f : Fin (m+1) → Fin (n+1)) : Prop := ∀ ⦃i j⦄, i ≤ j → f i ≤ f j

theorem pull_valid {q : Data n} (v : Valid q) {f : Fin (m+1) → Fin (n+1)}
    (hf : Inc f) : Valid (pull q f) :=
  ⟨fun _ _ h => v.edge _ _ (hf h), fun _ _ _ h => v.face _ _ _ (h.imp (fun x => hf x) (fun x => hf x)),
   fun _ _ _ h k => v.triangle _ _ _ (hf h) (hf k),
   fun _ _ _ _ h k r => v.tetra _ _ _ _ (hf h) (hf k) (hf r)⟩

def color (q : Data n) (b : Int) (i : Fin (n+1)) := (b + q.e 0 i) % 2
def z (q : Data n) (b : Int) (i j k : Fin (n+1)) :=
  (act (color q b i) (q.a i j k)).2

variable {q : Data n} (v : Valid q)
include v

theorem step (b : Int) (i j : Fin (n+1)) (h : i ≤ j) :
    (color q b i + q.e i j - color q b j) % 2 = 0 := by
  have r := v.triangle 0 i j (Fin.zero_le _) h
  unfold tri bd at r
  unfold color
  omega

theorem cocycle (b : Int) (i j k r : Fin (n+1)) (h : i ≤ j) (s : j ≤ k) (t : k ≤ r) :
    z q b i j k + z q b i k r = z q b j k r + z q b i j r := by
  have e := step v b i j h
  have d := v.tetra i j k r h s t
  have d₁ := congrArg Prod.fst d
  have d₂ := congrArg Prod.snd d
  simp only [add] at d₁ d₂
  unfold z act at *
  by_cases u : color q b i % 2 = 0 <;> by_cases w : color q b j % 2 = 0 <;>
    by_cases y : q.e i j % 2 = 0 <;> simp [u,w,y] at d₁ d₂ ⊢ <;> omega

theorem diag (b : Int) (i : Fin (n+1)) : z q b 0 i i = 0 := by
  unfold z
  rw [v.face _ _ _ (Or.inr (Fin.le_refl _))]
  unfold act
  split <;> rfl

omit v in
def second (q : Data n) (b : Int) (i j : Fin (n+1)) (k r : Int) :=
  z q b 0 i j + r - k

omit v in
def cap (q : Data n) (b : Int) (i j : Fin (n+1)) (k r : Int) : Flag :=
  let y := second q b i j k r
  ((color q b i + q.e i j - color q b j) / 2 - y, y)

theorem cap_diag (b : Int) (i : Fin (n+1)) (k : Int) : cap q b i i k k = zeroFlag := by
  unfold cap second
  rw [diag v, v.edge i i (Fin.le_refl _)]
  apply Prod.ext <;> simp [zeroFlag]

theorem cap_edge (b : Int) (i j : Fin (n+1)) (h : i ≤ j) (k r : Int) :
    tri (color q b i) (q.e i j) (color q b j) (cap q b i j k r) := by
  have e := step v b i j h
  simp only [tri, bd, cap]
  omega

theorem cap_face (b : Int) (i j k : Fin (n+1)) (h : i ≤ j) (s : j ≤ k)
    (u w y : Int) : tet (color q b i) (cap q b i j u w) (cap q b j k w y)
      (q.a i j k) (cap q b i k u y) := by
  have e := cap_edge v b i j h u w
  have f := cap_edge v b j k s w y
  have g := cap_edge v b i k (Fin.le_trans h s) u y
  have a := v.triangle i j k h s
  have d := cocycle v b 0 i j k (Fin.zero_le _) h s
  have snd : (cap q b i j u w).2 + (cap q b j k w y).2 =
      (act (color q b i) (q.a i j k)).2 + (cap q b i k u y).2 := by
    change second q b i j u w + second q b j k w y = z q b i j k + second q b i k u y
    unfold second
    omega
  have p : bd (act (color q b i) (q.a i j k)) = bd (q.a i j k) := by
    unfold act
    split
    · rfl
    simp [bd, Int.add_comm]
  unfold tri bd at a e f g
  unfold bd at p
  exact Prod.ext (show (cap q b i j u w).1 + (cap q b j k w y).1 =
      (act (color q b i) (q.a i j k)).1 + (cap q b i k u y).1 by omega) snd


omit v in
def cone (q : Data n) (b : Int) (f : Fin (m+1) → Fin (n+1))
    (k : Fin (m+1) → Int) : Data (m+1) where
  e := Fin.cases (Fin.cases 0 (fun i => color q b (f i)))
    (fun i => Fin.cases 0 (fun j => q.e (f i) (f j)))
  a := Fin.cases (Fin.cases (fun _ => zeroFlag)
      (fun i => Fin.cases zeroFlag (fun j => if i ≤ j then cap q b (f i) (f j) (k i) (k j) else zeroFlag)))
    (fun i => Fin.cases (fun _ => zeroFlag)
      (fun j => Fin.cases zeroFlag (fun r => q.a (f i) (f j) (f r))))

omit v in
theorem base (q : Data n) (b : Int) (f : Fin (m+1) → Fin (n+1)) (k : Fin (m+1) → Int) :
    pull (cone q b f k) Fin.succ = pull q f := by rfl

theorem cone_valid (b : Int) {f : Fin (m+1) → Fin (n+1)} (hf : Inc f)
    (k : Fin (m+1) → Int) : Valid (cone q b f k) := by
  constructor
  · intro i j h
    cases i using Fin.cases <;> cases j using Fin.cases
    · rfl
    · exact False.elim (Nat.not_succ_le_zero _ h)
    · rfl
    · exact v.edge _ _ (hf (Fin.succ_le_succ_iff.mp h))
  · intro i j r h
    cases i using Fin.cases <;> cases j using Fin.cases <;> cases r using Fin.cases
    all_goals try rfl
    · rename_i j r
      have e : r ≤ j := Fin.succ_le_succ_iff.mp (h.resolve_left (Nat.not_succ_le_zero _))
      change (if j ≤ r then cap q b (f j) (f r) (k j) (k r) else zeroFlag) = zeroFlag
      split
      · have a : j = r := by omega
        subst r
        exact cap_diag v b (f j) (k j)
      · rfl
    · rename_i i j r
      exact v.face (f i) (f j) (f r) (h.imp
        (fun e => hf (Fin.succ_le_succ_iff.mp e))
        (fun e => hf (Fin.succ_le_succ_iff.mp e)))
  · intro i j r h s
    cases i using Fin.cases <;> cases j using Fin.cases <;> cases r using Fin.cases
    all_goals try exact False.elim (Nat.not_succ_le_zero _ h)
    all_goals try exact False.elim (Nat.not_succ_le_zero _ s)
    · rfl
    · rename_i i
      change tri 0 (color q b (f i)) (color q b (f i)) zeroFlag
      simp [tri,bd,zeroFlag]
    · rename_i i j
      have l := Fin.succ_le_succ_iff.mp s
      simp only [cone, Fin.cases_zero, Fin.cases_succ, if_pos l]
      exact cap_edge v b _ _ (hf l) _ _
    · exact v.triangle _ _ _ (hf (Fin.succ_le_succ_iff.mp h)) (hf (Fin.succ_le_succ_iff.mp s))
  · intro i j r t h s w
    cases i using Fin.cases <;> cases j using Fin.cases <;> cases r using Fin.cases <;>
      cases t using Fin.cases
    all_goals try exact False.elim (Nat.not_succ_le_zero _ h)
    all_goals try exact False.elim (Nat.not_succ_le_zero _ s)
    all_goals try exact False.elim (Nat.not_succ_le_zero _ w)
    all_goals try rfl
    · rename_i i j
      simp [cone,tet,add,zeroFlag,act]
    · rename_i i j r
      have a := Fin.succ_le_succ_iff.mp s
      have c := Fin.succ_le_succ_iff.mp w
      simp only [cone, Fin.cases_zero, Fin.cases_succ, if_pos a, if_pos c, if_pos (Fin.le_trans a c)]
      exact cap_face v b _ _ _ (hf a) (hf c) _ _ _
    · exact v.tetra _ _ _ _ (hf (Fin.succ_le_succ_iff.mp h))
        (hf (Fin.succ_le_succ_iff.mp s)) (hf (Fin.succ_le_succ_iff.mp w))


theorem color_pull (b : Int) {f : Fin (m+1) → Fin (n+1)} (hf : Inc f) (i : Fin (m+1)) :
    color (pull q f) (color q b (f 0)) i = color q b (f i) := by
  have h := step v b (f 0) (f i) (hf (Fin.zero_le _))
  change (color q b (f 0) + q.e (f 0) (f i)) % 2 = _
  unfold color at *
  omega

theorem z_pull (b : Int) {f : Fin (m+1) → Fin (n+1)} (hf : Inc f) (i j k : Fin (m+1)) :
    z (pull q f) (color q b (f 0)) i j k = z q b (f i) (f j) (f k) := by
  unfold z
  rw [color_pull v b hf i]
  rfl

omit v in
def shift (q : Data n) (b : Int) (f : Fin (m+1) → Fin (n+1)) (N : Int) (i : Fin (m+1)) :=
  N + z q b 0 (f 0) (f i)

theorem cap_pull (b : Int) {f : Fin (m+1) → Fin (n+1)} (hf : Inc f)
    (i j : Fin (m+1)) (h : i ≤ j) (N k r : Int) :
    cap (pull q f) (color q b (f 0)) i j (k + shift q b f N i) (r + shift q b f N j) =
      cap q b (f i) (f j) k r := by
  have c := cocycle v b 0 (f 0) (f i) (f j) (Fin.zero_le _) (hf (Fin.zero_le _)) (hf h)
  have y : second (pull q f) (color q b (f 0)) i j
      (k + shift q b f N i) (r + shift q b f N j) = second q b (f i) (f j) k r := by
    unfold second shift
    rw [z_pull v b hf]
    omega
  unfold cap
  rw [y, color_pull v b hf i, color_pull v b hf j]
  rfl

theorem shift_comp (b : Int) {f : Fin (m+1) → Fin (n+1)} (hf : Inc f)
    {r : Fin (l+1) → Fin (m+1)} (hr : Inc r) (N M : Int) (i : Fin (l+1)) :
    shift q b f N (r i) + shift (pull q f) (color q b (f 0)) r M i =
      shift q b (fun j => f (r j)) (N + M + z q b 0 (f 0) (f (r 0))) i := by
  have c := cocycle v b 0 (f 0) (f (r 0)) (f (r i)) (Fin.zero_le _)
    (hf (Fin.zero_le _)) (hf (hr (Fin.zero_le _)))
  dsimp only [shift]
  rw [z_pull v b hf]
  omega

omit v in
def apexMap (p : Fin (l+1) → Fin (m+1)) : Fin (l+2) → Fin (m+2) :=
  Fin.cases 0 (fun i => (p i).succ)

theorem naturality {d : Nat} (b : Int) {f : Fin (m+1) → Fin (n+1)} (hf : Inc f)
    {r : Fin (l+1) → Fin (m+1)} (hr : Inc r)
    {s : Fin (d+1) → Fin (n+1)} (hs : Inc s)
    {p : Fin (l+1) → Fin (d+1)} (hp : Inc p)
    (N : Int) (k : Fin (d+1) → Int) (w : Fin (l+1) → Int)
    (pos : ∀ i, s (p i) = f (r i))
    (lab : ∀ i, w i = k (p i) + shift q b f N (r i)) :
    cone (pull q f) (color q b (f 0)) r w =
      pull (cone q b s k) (apexMap p) := by
  have top := cone_valid v b hs k
  have bot := cone_valid (pull_valid v hf) (color q b (f 0)) hr w
  have plus : Inc (apexMap p) := by
    intro i j h
    cases i using Fin.cases <;> cases j using Fin.cases
    · exact Fin.zero_le _
    · exact Fin.zero_le _
    · exact False.elim (Nat.not_succ_le_zero _ h)
    · exact Fin.succ_le_succ_iff.mpr (hp (Fin.succ_le_succ_iff.mp h))
  have target := pull_valid top plus
  apply Data.mk.injEq _ _ _ _ |>.mpr
  constructor
  · funext i j
    cases i using Fin.cases <;> cases j using Fin.cases
    · rfl
    · rename_i j
      change color (pull q f) (color q b (f 0)) (r j) = color q b (s (p j))
      rw [color_pull v b hf, pos]
    · rfl
    · rename_i i j
      change q.e (f (r i)) (f (r j)) = q.e (s (p i)) (s (p j))
      rw [pos,pos]
  funext i j t
  cases i using Fin.cases <;> cases j using Fin.cases <;> cases t using Fin.cases
  all_goals try rfl
  · rename_i j t
    rcases Fin.le_total j t with h | h
    · simp only [pull, cone, apexMap, Fin.cases_zero, Fin.cases_succ, if_pos h,
        if_pos (hp h), pos, lab]
      exact cap_pull v b hf _ _ (hr h) N _ _
    exact (bot.face 0 _ _ (Or.inr (Fin.succ_le_succ_iff.mpr h))).trans
      (target.face 0 _ _ (Or.inr (Fin.succ_le_succ_iff.mpr h))).symm
  · rename_i i j t
    change q.a (f (r i)) (f (r j)) (f (r t)) = q.a (s (p i)) (s (p j)) (s (p t))
    rw [pos,pos,pos]

omit v
/-! The comparison with arbitrary length and its degeneracies. -/

def fan (u : Fin (n+1) → Int) (A : Fin (n+1) → Flag) : Data (n+1) where
  e := Fin.cases (Fin.cases 0 (fun i => u i - bd (A i)))
    (fun i => Fin.cases 0 (fun j => if i ≤ j then u j - u i else 0))
  a := Fin.cases (Fin.cases (fun _ => zeroFlag)
      (fun i => Fin.cases zeroFlag (fun j => if i ≤ j then sub (A j) (A i) else zeroFlag)))
    (fun _ _ _ => zeroFlag)

theorem fan_valid (u : Fin (n+1) → Int) (A : Fin (n+1) → Flag) :
    Valid (fan u A) := by
  constructor
  · intro i j h
    cases i using Fin.cases <;> cases j using Fin.cases
    all_goals try rfl
    · exact False.elim (Nat.not_succ_le_zero _ h)
    rename_i i j
    change (if i ≤ j then u j - u i else 0) = 0
    have e := Fin.succ_le_succ_iff.mp h
    split
    · rw [show i = j by omega,Int.sub_self]
    · rfl
  · intro i j k h
    cases i using Fin.cases <;> cases j using Fin.cases <;> cases k using Fin.cases
    all_goals try rfl
    rename_i j k
    have e : k ≤ j := Fin.succ_le_succ_iff.mp (h.resolve_left (Nat.not_succ_le_zero _))
    change (if j ≤ k then sub (A k) (A j) else zeroFlag) = zeroFlag
    split
    · rw [show j = k by omega]
      simp [sub,zeroFlag]
    · rfl
  · intro i j k h s
    cases i using Fin.cases <;> cases j using Fin.cases <;> cases k using Fin.cases
    all_goals try exact False.elim (Nat.not_succ_le_zero _ h)
    all_goals try exact False.elim (Nat.not_succ_le_zero _ s)
    · rfl
    · simp [tri,fan,bd,zeroFlag]
    · have d := Fin.succ_le_succ_iff.mp s
      simp only [fan, Fin.cases_zero, Fin.cases_succ, if_pos d, tri, bd, sub]
      omega
    · have d := Fin.succ_le_succ_iff.mp s
      have e := Fin.succ_le_succ_iff.mp h
      simp only [fan, Fin.cases_succ, if_pos d, if_pos e, if_pos (Fin.le_trans e d), tri, bd, zeroFlag]
      omega
  · intro i j k r h s t
    cases i using Fin.cases <;> cases j using Fin.cases <;> cases k using Fin.cases <;>
      cases r using Fin.cases
    all_goals try exact False.elim (Nat.not_succ_le_zero _ h)
    all_goals try exact False.elim (Nat.not_succ_le_zero _ s)
    all_goals try exact False.elim (Nat.not_succ_le_zero _ t)
    all_goals try rfl
    · simp [fan,tet,add,zeroFlag,act]
    · have a := Fin.succ_le_succ_iff.mp s
      have c := Fin.succ_le_succ_iff.mp t
      simp only [fan,Fin.cases_zero,Fin.cases_succ,if_pos a,if_pos c,if_pos (Fin.le_trans a c),
        tet,add,sub,act,zeroFlag]
      split <;> apply Prod.ext <;> simp only [Prod.fst_swap,Prod.snd_swap] <;> omega
    · simp only [fan,Fin.cases_succ,tet,act,if_pos (Fin.succ_le_succ_iff.mp h)]
      split <;> rfl

theorem fan_pull (u : Fin (n+1) → Int) (A : Fin (n+1) → Flag)
    {p : Fin (m+1) → Fin (n+1)} (hp : Inc p) :
    fan (fun i => u (p i)) (fun i => A (p i)) = pull (fan u A) (apexMap p) := by
  apply Data.mk.injEq _ _ _ _ |>.mpr
  constructor
  · funext i j
    cases i using Fin.cases <;> cases j using Fin.cases
    all_goals try rfl
    rename_i i j
    by_cases h : i ≤ j
    · simp only [fan, apexMap, Fin.cases_succ, if_pos h, if_pos (hp h)]
    have a : p j ≤ p i := hp ((Fin.le_total i j).resolve_left h)
    simp only [fan, apexMap, Fin.cases_succ, if_neg h]
    split
    · rw [show p i = p j by omega,Int.sub_self]
    · rfl
  funext i j k
  cases i using Fin.cases <;> cases j using Fin.cases <;> cases k using Fin.cases
  all_goals try rfl
  rename_i j k
  by_cases h : j ≤ k
  · simp only [fan, apexMap, Fin.cases_zero, Fin.cases_succ, if_pos h, if_pos (hp h)]
  have a : p k ≤ p j := hp ((Fin.le_total j k).resolve_left h)
  simp only [fan, apexMap,Fin.cases_zero,Fin.cases_succ,if_neg h]
  split
  · rw [show p j = p k by omega]
    simp [sub,zeroFlag]
  · rfl

def comparison (g h : Int) (A : Fin (n+1) → Flag) : Data (n+2) :=
  fan (Fin.cases g (fun _ => g+h)) (Fin.cases zeroFlag A)

theorem comparison_valid (g h : Int) (A : Fin (n+1) → Flag) :
    Valid (comparison g h A) := fan_valid _ _

theorem comparison_pull (g h : Int) (A : Fin (n+1) → Flag)
    {p : Fin (m+1) → Fin (n+1)} (hp : Inc p) :
    comparison g h (fun i => A (p i)) =
      pull (comparison g h A) (apexMap (apexMap p)) := by
  have hq : Inc (apexMap p) := by
    intro i j l
    cases i using Fin.cases <;> cases j using Fin.cases
    · exact Fin.zero_le _
    · exact Fin.zero_le _
    · exact False.elim (Nat.not_succ_le_zero _ l)
    · exact Fin.succ_le_succ_iff.mpr (hp (Fin.succ_le_succ_iff.mp l))
  unfold comparison
  rw [← fan_pull _ _ hq]
  congr 1 <;> funext i <;> cases i using Fin.cases <;> rfl

def four (g h : Int) (a b c : Flag) : Data 4 :=
  comparison (n := 2) g h (Fin.cases a (Fin.cases b (fun _ => c)))

theorem four_faces (g h : Int) (a b c : Flag) :
    let Q := four g h a b c
    Valid Q ∧ Q.e 0 1 = g ∧ Q.e 1 2 = h ∧ Q.e 1 3 = h ∧ Q.e 1 4 = h ∧
    Q.a 0 1 2 = a ∧ Q.a 0 1 3 = b ∧ Q.a 0 1 4 = c ∧
    Q.a 0 2 3 = sub b a ∧ Q.a 0 3 4 = sub c b ∧ Q.a 0 2 4 = sub c a ∧
    Q.a 1 2 3 = zeroFlag ∧ Q.a 1 2 4 = zeroFlag ∧ Q.a 1 3 4 = zeroFlag ∧
    Q.a 2 3 4 = zeroFlag := by
  refine ⟨comparison_valid _ _ _, ?_, ?_, ?_, ?_, ?_, ?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · change g - bd zeroFlag = g
    simp [bd,zeroFlag]
  all_goals first
    | change g + h - g = h
      omega
    | change sub _ zeroFlag = _
      simp [sub,zeroFlag]
      rfl

/-! Ordered positive support. No global choice of a continuous argument is needed. -/

section Intervals
variable {R : Type} [LE R] [LT R] [Std.IsLinearOrder R] [Std.LawfulOrderLT R]

def slot (u w : R) (c : Int → R) (k : Int) : Prop :=
  ∃ t, u ≤ t ∧ t < w ∧ c k ≤ t ∧ t < c (k+1)

theorem slot_order {u v₁ u' v' : R} {c : Int → R} (mc : ∀ i j, i ≤ j → c i ≤ c j)
    {a b : Int} (h : v₁ ≤ u') (ha : slot u v₁ c a) (hb : slot u' v' c b) : a ≤ b := by
  obtain ⟨s,_,hs,as₁,_⟩ := ha
  obtain ⟨t,ht,_,_,tb⟩ := hb
  have st := Std.le_trans (Std.lt_of_lt_of_le hs h |> Std.le_of_lt) ht
  apply Int.le_of_not_gt
  intro ba
  have bad := Std.le_trans (mc (b+1) a (by omega)) (Std.le_trans as₁ st)
  exact Std.not_lt_of_ge bad tb

theorem slot_union {u w y : R} (a : u ≤ w) (b : w ≤ y) (c : Int → R) (k : Int) :
    slot u y c k ↔ slot u w c k ∨ slot w y c k := by
  constructor
  · rintro ⟨s,l,r,b₁,b₂⟩
    by_cases h : s < w
    · exact Or.inl ⟨s,l,h,b₁,b₂⟩
    · exact Or.inr ⟨s,Classical.byContradiction (fun z => h (Std.not_le.mp z)),r,b₁,b₂⟩
  rintro (⟨s,l,r,d,e⟩|⟨s,l,r,d,e⟩)
  · exact ⟨s,l,Std.lt_of_lt_of_le r b,d,e⟩
  · exact ⟨s,Std.le_trans a l,r,d,e⟩

omit [Std.IsLinearOrder R] [Std.LawfulOrderLT R] in
theorem slot_shift (u w : R) (c : Int → R) (N k : Int) :
    slot u w (fun i => c (i-N)) k ↔ slot u w c (k-N) := by
  dsimp only [slot]
  rw [show k+1-N = k-N+1 by omega]

/-- The old row and the transported label determine the index in a sorted support. -/
def sorted (s : Fin (n+1) → Fin (m+1)) (k : Fin (n+1) → Int) : Prop :=
  ∀ i j, s i < s j ∨ (s i = s j ∧ k i ≤ k j) → i ≤ j

theorem reindex {d : Nat} {f : Fin (m+1) → Fin (n+1)} (hf : Inc f)
    {r : Fin (l+1) → Fin (m+1)} (hr : Inc r)
    {s : Fin (d+1) → Fin (n+1)} {k : Fin (d+1) → Int} (hs : sorted s k)
    (p : Fin (l+1) → Fin (d+1)) (pos : ∀ i, s (p i) = f (r i))
    (lo hi : Fin (m+1) → R)
    (ord : ∀ i j, i < j → hi i ≤ lo j)
    (cuts : Fin (n+1) → Int → R)
    (mc : ∀ j a b, a ≤ b → cuts j a ≤ cuts j b)
    (mem : ∀ i, slot (lo (r i)) (hi (r i)) (cuts (f (r i))) (k (p i)))
    (tie : ∀ i j, i ≤ j → r i = r j → k (p i) ≤ k (p j)) : Inc p := by
  intro i j h
  apply hs
  rw [pos,pos]
  have a := hr h
  have b := hf a
  by_cases m₁ : f (r i) = f (r j)
  · refine Or.inr ⟨m₁,?_⟩
    by_cases e : r i = r j
    · exact tie i j h e
    have t := mem i
    rw [m₁] at t
    exact slot_order (mc _) (ord _ _ (by omega)) t (mem j)
  exact Or.inl (by omega)

end Intervals

/-! For a fixed cell of the cut grid use F(t) = max(left, min(t,right)).
The next two results telescope its increments on any finite subdivision. -/
section Mass
variable {R : Type} [Add R] [Sub R]

def increments (F : R → R) (x : Nat → R) : Nat → R
  | 0 => F (x 0) - F (x 0)
  | j+1 => increments F x j + (F (x (j+1)) - F (x j))

theorem telescope (law : ∀ a b c : R, (b-a)+(c-b) = c-a)
    (F : R → R) (x : Nat → R) (j : Nat) :
    increments F x j = F (x j) - F (x 0) := by
  induction j with
  | zero => rfl
  | succ j ih => rw [increments,ih,law]

theorem coalescence (law : ∀ a b c : R, (b-a)+(c-b) = c-a) (F : R → R)
    (x y : Nat → R) (i j : Nat) (l : x 0 = y 0) (r : x i = y j) :
    increments F x i = increments F y j := by
  rw [telescope law,telescope law,l,r]

end Mass

end KUOS.Architecture.QiC60KanV7204.Cone

/-!
Bridge candidate. The Std module supplies the integer labels and their pullbacks.
Atlas204 remains an explicit input. It is the continuous chart construction
to be discharged using the cumulative interval formula.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/

namespace KUOS.Architecture.QiC60KanV7204
open KUOS.Architecture.QiC60KanV7203
open KUOS.Architecture.QiC60KanV7202
open KUOS.Architecture.QiC60KanV7201
open KUOS.Architecture.QiC60KanV7200
open KUOS.Architecture.QiC60KanV7198
open KUOS.Architecture.QiC60KanV7195
open KUOS.Architecture.QiC60KanV7193
open KUOS.Architecture.QiC60KanV7181
open KUOS.Architecture.QiC60KanV7178
open KUOS.Architecture.QiC60KanV7177
open KUOS.Architecture.QiC60KanV7176
open KUOS.Architecture.QiC60KanV7173
open KUOS.Architecture.QiC60KanV7172
open KUOS.Architecture.QiC60KanV7167
open KUOS.Architecture.QiC60KanV7166
open KUOS.Architecture.QiC60KanV7159
open KUOS.Architecture.QiC60KanV7147
open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
open scoped Classical Filter
open Filter
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)
local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}
local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "Γ₈" => Path z₀ z₀
local notation "e₈" => selectedV7138Eval
local notation "d₈" => selectedV7138Winding
local notation "b₉" => selectedV7139Boundary
local notation "z₉" => selectedV7139Base
local notation "q₉" => selectedV7139Proj
local notation "N₂" => selectedV7120Nerve
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "M₂" => _root_.stdSimplex.map
local notation "L₇" => selectedV7133Line
local notation "R₇" => selectedV7143Simplex
local notation "V₅" => _root_.stdSimplex.vertex
local notation "α₈" => (⟨1/3,by constructor <;> norm_num⟩ : I)
local notation "β₈" => (⟨2/3,by constructor <;> norm_num⟩ : I)
local notation "S₆" => (fun A : SSet.{0} => TopCat.toSSet.obj (SSet.toTop.obj A))
local notation "lift₄" => selectedV7136Lift
local notation "vec₄" => selectedV7137Vector
local notation "phase₄" => selectedV7137Phase
local notation "pull₄" => selectedV7120Pull
local notation "color₄" => selectedV7136Color
local notation "pt₄" => SSet.PtSimplex (S₆ N₂) 2 base177
local notation "val₄" => selectedV7128Two (X := X₀) (x := base177)
variable {m n : ℕ}

/- Direct conversion, with no new quotient or change to the ordered labels. -/

def read204 (q : D₂ n) : Cone.Data n := ⟨q.val.1,q.val.2⟩

theorem selectedV7204Read (q : D₂ n) : Cone.Valid (read204 q) :=
  ⟨q.property.1,q.property.2.1,q.property.2.2.1,q.property.2.2.2⟩

def emit204 (q : Cone.Data n) (v : Cone.Valid q) : D₂ n :=
  ⟨(q.e,q.a),v.edge,v.face,v.triangle,v.tetra⟩

theorem selectedV7204Identity (q : D₂ n) : emit204 (read204 q) (selectedV7204Read q) = q := rfl

def cone204 (q : D₂ n) (b : ℤ) (f : Fin (m+1) →o Fin (n+1)) (k : Fin (m+1) → ℤ) :
    D₂ (m+1) :=
  emit204 (Cone.cone (read204 q) b f k)
    (Cone.cone_valid (selectedV7204Read q) b (fun _ _ h => f.monotone h) k)

theorem selectedV7204Base (q : D₂ n) (b : ℤ) (f : Fin (m+1) →o Fin (n+1))
    (k : Fin (m+1) → ℤ) :
    (N₂).map (shift193 m).op (cone204 q b f k) = pull₄ f q := rfl

theorem selectedV7204Four (g h : ℤ) (a b c : ℤ × ℤ) :
    ∃ Q : D₂ 4, Q.val.1 0 1 = g ∧ Q.val.1 1 2 = h ∧ Q.val.1 1 3 = h ∧ Q.val.1 1 4 = h ∧
      Q.val.2 0 1 2 = a ∧ Q.val.2 0 1 3 = b ∧ Q.val.2 0 1 4 = c ∧
      Q.val.2 0 2 3 = b-a ∧ Q.val.2 0 3 4 = c-b ∧ Q.val.2 0 2 4 = c-a ∧
      Q.val.2 1 2 3 = 0 ∧ Q.val.2 1 2 4 = 0 ∧ Q.val.2 1 3 4 = 0 ∧ Q.val.2 2 3 4 = 0 := by
  have z := Cone.four_faces g h a b c
  exact ⟨emit204 (Cone.four g h a b c) z.1,z.2⟩

/- The circle parameter is compact. A chart formula on real heights must
descend through the endpoints of the height interval to produce H. -/

structure Atlas204 where
  H : ∀ n, D₂ n → Bool → C(I × S₂ n × Circle,X₀)
  start : ∀ n q b x a, H n q b (0,x,a) = R₇ N₂ q x
  finish : ∀ n q b x a, H n q b (1,x,a) = o₀
  anchor : ∀ t, H 0 (selectedV7124Base 0) false (t,V₅ 0,1) = o₀
  move : ∀ {i j : ℕ} (f : Fin (i+1) →o Fin (j+1)) (q : D₂ j) (b : Bool)
      (x : S₂ i) (a : Circle) (t : I),
    H i (pull₄ f q) (color₄ q b (f 0)) (t,x,a * phase₄ q b (M₂ f x) (f 0)) =
      H j q b (t,M₂ f x,a)

def chart204 (q : D₂ n) (b : Bool) (x : S₂ n) (a : Circle) : Z₉ :=
  ⟨(lift₄ q b x,s₇ a (vec₄ q b x)),by
    change s₇ a (vec₄ q b x) ∈ D₇ (lift₄ q b x)
    rw [selectedV7137Cell]
    exact ⟨a,rfl⟩⟩

theorem selectedV7204Present (z : Z₉) (q : D₂ n) (x : S₂ n)
    (e : R₇ N₂ q x = q₉ z) : ∃ b a, chart204 q b x a = z := by
  obtain ⟨b,h⟩ := selectedV7137Fiber q x z.val.1 e.symm
  have v : z.val.2 ∈ D₇ (lift₄ q b x) := by rw [h]; exact z.property
  rw [selectedV7137Cell] at v
  obtain ⟨a,ha⟩ := v
  exact ⟨b,a,Subtype.ext (Prod.ext h ha)⟩

def graph204 (A : Atlas204) (n : ℕ) (q : D₂ n) (b : Bool) (x : S₂ n)
    (v : Y₈) (t : I) (z : X₀) : Prop :=
  ∃ a : Circle, s₇ a (vec₄ q b x) = v ∧ A.H n q b (t,x,a) = z

theorem selectedV7204Descend (A : Atlas204) :
    ∃ H : Z₉ → I → X₀, ∀ n (q : D₂ n) b x a t,
      H (chart204 q b x a) t = A.H n q b (t,x,a) := by
  have coh : ∀ {i j : ℕ} (f : Fin (i+1) →o Fin (j+1)) (q : D₂ j) (b : Bool) (x : S₂ i),
      graph204 A i (pull₄ f q) (color₄ q b (f 0)) x = graph204 A j q b (M₂ f x) := by
    intro i j f q b x
    funext v t z
    apply propext
    let r := phase₄ q b (M₂ f x) (f 0)
    constructor
    · rintro ⟨a,e,h⟩
      refine ⟨a / r,?_,?_⟩
      · rw [selectedV7137Map,selectedV7137Mul]
        change s₇ (a / r * r) _ = _
        rwa [div_mul_cancel]
      rw [← A.move f q b x (a / r) t]
      change A.H _ _ _ (t,x,a / r * r) = z
      rwa [div_mul_cancel]
    rintro ⟨a,e,h⟩
    refine ⟨a * r,?_,(A.move f q b x a t).trans h⟩
    rw [selectedV7137Map,selectedV7137Mul] at e
    exact e
  obtain ⟨D,h⟩ := selectedV7137Descend (graph204 A) coh
  have ex (z : Z₉) (t : I) : ∃ w, D z.val.1 z.val.2 t w := by
    obtain ⟨n,q,x,e⟩ := selectedV7143Present (K := N₂) (q₉ z)
    obtain ⟨b,a,rfl⟩ := selectedV7204Present z q x e
    refine ⟨A.H n q b (t,x,a),?_⟩
    change D (lift₄ q b x) (s₇ a (vec₄ q b x)) t _
    rw [h]
    exact ⟨a,rfl,rfl⟩
  choose H g using ex
  refine ⟨H,?_⟩
  intro n q b x a t
  have d := g (chart204 q b x a) t
  change D (lift₄ q b x) (s₇ a (vec₄ q b x)) t _ at d
  rw [h] at d
  obtain ⟨c,r,j⟩ := d
  obtain ⟨s,hs⟩ := selectedV7137Nonzero (phase₄ q b x) x
  have e : c = a := Subtype.ext (mul_right_cancel₀ hs (congrFun r s))
  subst c
  exact j.symm

local notation "Y₄" => (I × T₈)
local notation "W₄" => (fun n => Y₄ × S₂ n × Circle)

/- A closed chart of the input uses the graph theorem for the X-coordinate.
   The remaining coordinates live in Hausdorff spaces. -/
def patch204 (U : C(T₈,Z₉)) (q : D₂ n) (b : Bool) : Set (W₄ n) :=
  {w | chart204 q b w.2.1 w.2.2 = U w.1.2}

theorem selectedV7204Closed (U : C(T₈,Z₉)) (q : D₂ n) (b : Bool) :
    IsClosed (patch204 U q b) := by
  let L := fun w : W₄ n => (lift₄ q b w.2.1).val.2
  let R := fun w : W₄ n => (U w.1.2).val.1.val.2
  let V := fun w : W₄ n => s₇ w.2.2 (vec₄ q b w.2.1)
  let W := fun w : W₄ n => (U w.1.2).val.2
  have cL : Continuous L := continuous_snd.comp (continuous_subtype_val.comp
    ((lift₄ q b).continuous.comp continuous_snd.fst))
  have cU : Continuous (fun w : W₄ n => (U w.1.2).val) :=
    continuous_subtype_val.comp (U.continuous.comp continuous_fst.snd)
  have cR : Continuous R := continuous_snd.comp (continuous_subtype_val.comp cU.fst)
  have cV : Continuous V := by
    apply continuous_pi
    intro t
    exact (continuous_subtype_val.comp continuous_snd.snd).mul
      ((continuous_apply t).comp ((vec₄ q b).continuous.comp continuous_snd.fst))
  have cW : Continuous W := cU.snd
  have cX := (selectedV7167Graph (K := N₂) ((q₉).comp U) q).preimage
    (show Continuous (fun w : W₄ n => (w.1.2,w.2.1)) from
      continuous_fst.snd.prodMk continuous_snd.fst)
  have e : patch204 U q b =
      (setOf fun w : W₄ n => R₇ N₂ q w.2.1 = q₉ (U w.1.2)) ∩
      ({w | L w = R w} ∩ {w | V w = W w}) := by
    ext w
    constructor
    · intro h
      change chart204 q b w.2.1 w.2.2 = U w.1.2 at h
      exact ⟨congrArg q₉ h,congrArg (fun z : Z₉ => z.val.1.val.2) h,
        congrArg (fun z : Z₉ => z.val.2) h⟩
    rintro ⟨a,l,r⟩
    exact Subtype.ext (Prod.ext (Subtype.ext (Prod.ext a l)) r)
  rw [e]
  exact cX.inter ((isClosed_eq cL cR).inter (isClosed_eq cV cW))

theorem selectedV7204Along (A : Atlas204) (U : C(T₈,Z₉)) (H : Z₉ → I → X₀)
    (h : ∀ n (q : D₂ n) b x a t, H (chart204 q b x a) t = A.H n q b (t,x,a)) :
    Continuous (fun w : Y₄ => H (U w.2) w.1) := by
  obtain ⟨S,cov⟩ := selectedV7166Finite N₂ (Set.range ((q₉).comp U))
    (isCompact_range ((q₉).comp U).continuous)
  let J := ↥S × Bool
  let d := fun j : J => j.1.val.1
  let q := fun j : J => j.1.val.2
  rw [continuous_iff_isClosed]
  intro D c
  let P := fun j : J => patch204 U (q j) j.2 ∩
    ((fun w : W₄ (d j) => A.H (d j) (q j) j.2 (w.1.1,w.2)) ⁻¹' D)
  have cl (j : J) : IsClosed (P j) := (selectedV7204Closed U (q j) j.2).inter
    (c.preimage ((A.H (d j) (q j) j.2).continuous.comp
      (continuous_fst.fst.prodMk continuous_snd)))
  have e : (fun w : Y₄ => H (U w.2) w.1) ⁻¹' D = ⋃ j : J, Prod.fst '' P j := by
    ext w
    constructor
    · intro k
      obtain ⟨i,x,_,r⟩ := cov (q₉ (U w.2)) ⟨w.2,rfl⟩
      obtain ⟨b,a,l⟩ := selectedV7204Present (U w.2) i.val.2 x r
      refine Set.mem_iUnion.mpr ⟨(i,b),(w,x,a),⟨l,?_⟩,rfl⟩
      change A.H _ i.val.2 b (w.1,x,a) ∈ D
      rw [← h,l]
      exact k
    intro k
    obtain ⟨j,⟨y,x,a⟩,⟨l,r⟩,e⟩ := Set.mem_iUnion.mp k
    change y = w at e
    subst y
    change chart204 (q j) j.2 x a = U w.2 at l
    change H (U w.2) w.1 ∈ D
    rw [← l,h]
    exact r
  rw [e]
  exact isClosed_iUnion_of_finite (fun j => ((cl j).isCompact.image continuous_fst).isClosed)

theorem selectedV7204Relative (A : Atlas204) (γ : Γ₈) (k : SelectedV7139Closed γ) :
    γ.Homotopic (Path.refl z₀) := by
  obtain ⟨U,bd,e⟩ := k
  obtain ⟨H,h⟩ := selectedV7204Descend A
  have ep (x) : q₉ (U x) = e₈ γ x := congrArg (fun f : C(T₈,X₀) => f x) e
  have start (x : T₈) : H (U x) 0 = e₈ γ x := by
    obtain ⟨n,q,u,r⟩ := selectedV7143Present (K := N₂) (q₉ (U x))
    obtain ⟨b,a,l⟩ := selectedV7204Present (U x) q u r
    rw [← l,h,A.start,r,ep]
  have stop (x : T₈) : H (U x) 1 = o₀ := by
    obtain ⟨n,q,u,r⟩ := selectedV7143Present (K := N₂) (q₉ (U x))
    obtain ⟨b,a,l⟩ := selectedV7204Present (U x) q u r
    rw [← l,h,A.finish]
  have an : chart204 (selectedV7124Base 0) false (V₅ 0) 1 = z₉ := by
    apply Subtype.ext
    apply Prod.ext
    · rfl
    change s₇ 1 selectedV7137Anchor = selectedV7137Anchor
    funext t
    simp [selectedV7137Scale]
  apply (selectedV7139Null γ).mpr
  refine ⟨{ toFun := fun p => H (U p.2) p.1
            continuous_toFun := selectedV7204Along A U H h
            map_zero_left := start
            map_one_left := stop
            prop' := ?_ }⟩
  intro t x hx
  change H (U x) t = e₈ γ x
  rw [bd x hx,← an,h,A.anchor,selectedV7146Rim γ x hx]

theorem selectedV7204Kernel (A : Atlas204) : ∀ y, d₈ y = 0 → y = 0 :=
  selectedV7138Complete.mp (selectedV7139Projection.mpr (selectedV7204Relative A))

theorem selectedV7204Both (A : Atlas204) : both203 :=
  selectedV7203Kernel.mpr (selectedV7204Kernel A)

theorem selectedV7204Double (A : Atlas204) (γ : Γ₈) (k : SelectedV7139Closed γ) :
    clear203 (sq172 γ) := (selectedV7204Both A γ k).1

theorem selectedV7204Triple (A : Atlas204) (γ : Γ₈) (k : SelectedV7139Closed γ) :
    clear203 (cube172 γ) := (selectedV7204Both A γ k).2

theorem selectedV7204Integer (A : Atlas204) : Nonempty (ℤ ≃+ G₀) :=
  selectedV7203Integer (selectedV7204Both A)

theorem selectedV7204Milnor (A : Atlas204) :
    ∀ y : G₀, ∃! f : pt₄, val₄ f = y ∧ ∀ s, test176 N₂ f.map s :=
  selectedV7202Milnor.mp (selectedV7203Both.mp (selectedV7204Both A))

/-! Fixed-pair extraction. The cap on an observation radius is not a lower
bound on the separation of the sequence. We use true minimum distances. -/
abbrev Tr204 (q : Cell200) := S₂ q.1 × S₂ q.1 × S₂ q.1
abbrev PairSpace204 (c : Pair203) := Tr204 c.1 × Tr204 c.2

def line204 (q : Cell200) (b : Bool) (t : I) (u : Tr204 q) : S₂ q.1 :=
  L₇ (if b then u.1 else u.2.1) u.2.2 t

def eq204 (c : Pair203) (b : Bool) (t : I) : Set (PairSpace204 c) :=
  {w | R₇ N₂ c.1.2 (line204 c.1 b t w.1) = R₇ N₂ c.2.2 (line204 c.2 b t w.2)}

theorem selectedV7204Vertex (q : D₂ n) : R₇ N₂ q (V₅ 0) = o₀ := by
  let f : ⦋0⦌ ⟶ ⦋n⦌ := SimplexCategory.Hom.mk (OrderHom.const _ (0 : Fin (n+1)))
  have e := selectedV7143Unit N₂ f q (V₅ 0)
  rw [_root_.stdSimplex.map_vertex, selectedV7198Vertex ((N₂).map f.op q) (selectedV7124Base 0)] at e
  exact e.symm.trans (selectedV7166Base 0 _)

theorem selectedV7204Equalizer (c : Pair203) (b : Bool) (t : I) :
    IsClosed (eq204 c b t) ∧ (eq204 c b t).Nonempty := by
  have cont (q : Cell200) : Continuous (line204 q b t) := by
    cases b <;> apply Continuous.subtype_mk
    · change Continuous (fun u : Tr204 q => (1-t.val) • u.2.1.val + t.val • u.2.2.val)
      fun_prop
    change Continuous (fun u : Tr204 q => (1-t.val) • u.1.val + t.val • u.2.2.val)
    fun_prop
  refine ⟨(selectedV7167Relation (K := N₂) c.1.2 c.2.2).preimage
    (((cont c.1).comp continuous_fst).prodMk ((cont c.2).comp continuous_snd)),?_⟩
  refine ⟨((V₅ 0,V₅ 0,V₅ 0),(V₅ 0,V₅ 0,V₅ 0)),?_⟩
  cases b <;> change R₇ N₂ c.1.2 (L₇ (V₅ 0) (V₅ 0) t) =
    R₇ N₂ c.2.2 (L₇ (V₅ 0) (V₅ 0) t)
  all_goals
    rw [selectedV7147Fixed,selectedV7147Fixed]
    exact (selectedV7204Vertex c.1.2).trans (selectedV7204Vertex c.2.2).symm

def ends204 (δ ε : Γ₈) (q : Cell200) (x : T₈) (u : Tr204 q) : Prop :=
  R₇ N₂ q.2 u.1 = e₈ δ x ∧ R₇ N₂ q.2 u.2.1 = e₈ ε x

def clock204 (k : Fin 2) : I := if k = 0 then α₈ else β₈

theorem selectedV7204Transport {δ ε : Γ₈} (P : Plan178 δ ε) (x : T₈)
    (c : Pair203) (a : clash203 P c x) :
    ∃ (b : Bool) (k : Fin 2) (w : PairSpace204 c),
      ends204 δ ε c.1 x w.1 ∧ ends204 δ ε c.2 x w.2 ∧ w ∉ eq204 c b (clock204 k) := by
  obtain ⟨i,j,u,v,rfl,l,r,b,t,h,d,g,z⟩ := a
  have ne : out195 P i b t u ≠ out195 P j b t v := by
    intro e
    have le := z ((x,u),(x,v)) e
    rw [dist_self] at le
    exact (not_lt_of_ge le) g
  obtain ⟨k,rfl⟩ : ∃ k : Fin 2, clock204 k = t := by
    rcases Set.mem_insert_iff.mp h with h|h
    · exact ⟨0,h.symm⟩
    exact ⟨1,(Set.mem_singleton_iff.mp h).symm⟩
  exact ⟨b,k,(u,v),selectedV7181Ends P Set.univ i x u l,
    selectedV7181Ends P Set.univ j x v r,ne⟩

theorem selectedV7204Ends (δ ε : Γ₈) (q : Cell200) (p : ℕ → T₈) (x : T₈)
    (u : ℕ → Tr204 q) (a : Tr204 q) (l : Tendsto p atTop (𝓝 x)) (r : Tendsto u atTop (𝓝 a))
    (h : ∀ j, ends204 δ ε q (p j) (u j)) : ends204 δ ε q x a :=
  ⟨(selectedV7167Graph (K := N₂) (e₈ δ) q.2).mem_of_tendsto
    (l.prodMk_nhds ((continuous_fst.tendsto a).comp r)) (Eventually.of_forall fun j => (h j).1),
   (selectedV7167Graph (K := N₂) (e₈ ε) q.2).mem_of_tendsto
    (l.prodMk_nhds ((continuous_snd.fst.tendsto a).comp r)) (Eventually.of_forall fun j => (h j).2)⟩

theorem selectedV7204Extract {δ ε : Γ₈} (P : ℕ → Plan178 δ ε) (c : Pair203)
    (p : ℕ → T₈) (x : T₈) (l : Tendsto p atTop (𝓝 x)) (h : ∀ j, clash203 (P j) c (p j)) :
    ∃ (φ : ℕ → ℕ) (b : Bool) (k : Fin 2) (u : ℕ → PairSpace204 c) (a : PairSpace204 c),
      StrictMono φ ∧ Tendsto u atTop (𝓝 a) ∧
      (∀ j, ends204 δ ε c.1 (p (φ j)) (u j).1 ∧ ends204 δ ε c.2 (p (φ j)) (u j).2) ∧
      (∀ᶠ j in atTop, u j ∉ eq204 c b (clock204 k)) ∧
      ends204 δ ε c.1 x a.1 ∧ ends204 δ ε c.2 x a.2 := by
  choose b k w hw using fun j => selectedV7204Transport (P j) (p j) c (h j)
  let tag : ℕ → Fin 2 × Fin 2 := fun j => (if b j then 1 else 0,k j)
  obtain ⟨z,_,φ,m,t⟩ := isCompact_univ.tendsto_subseq
    (show ∀ j : ℕ, (tag j,w j) ∈ Set.univ from fun _ => Set.mem_univ _)
  have tags : Tendsto (fun j => tag (φ j)) atTop (𝓝 z.1) :=
    (continuous_fst.tendsto z).comp t
  have coords : Tendsto (w ∘ φ) atTop (𝓝 z.2) := (continuous_snd.tendsto z).comp t
  have d : ∀ᶠ j in atTop, tag (φ j) = z.1 := by
    have e : ({z.1} : Set (Fin 2 × Fin 2)) ∈ 𝓝 z.1 :=
      (isOpen_discrete _).mem_nhds (Set.mem_singleton _)
    exact tags e
  have y : Tendsto (p ∘ φ) atTop (𝓝 x) := l.comp m.tendsto_atTop
  refine ⟨φ,decide (z.1.1 = 1),z.1.2,w ∘ φ,z.2,m,coords,fun j =>
    ⟨(hw (φ j)).1,(hw (φ j)).2.1⟩,?_,
    selectedV7204Ends δ ε c.1 (p ∘ φ) x (fun j => (w (φ j)).1) z.2.1 y
      ((continuous_fst.tendsto z.2).comp coords) (fun j => (hw (φ j)).1),
    selectedV7204Ends δ ε c.2 (p ∘ φ) x (fun j => (w (φ j)).2) z.2.2 y
      ((continuous_snd.tendsto z.2).comp coords) (fun j => (hw (φ j)).2.1)⟩
  filter_upwards [d] with j r
  rw [← r]
  cases e : b (φ j) <;> simpa [tag,e] using (hw (φ j)).2.2

theorem selectedV7204Distance (c : Pair203) (b : Bool) (t : I)
    (u : ℕ → PairSpace204 c) (a : PairSpace204 c) (l : Tendsto u atTop (𝓝 a)) :
    ∃ v : ℕ → PairSpace204 c,
      (∀ i, v i ∈ eq204 c b t ∧ ∀ y ∈ eq204 c b t, dist (u i) (v i) ≤ dist (u i) y) ∧
      ((a ∈ eq204 c b t ∧ Tendsto (fun i => dist (u i) (v i)) atTop (𝓝 0)) ∨
       (a ∉ eq204 c b t ∧ ∃ r : ℝ, 0 < r ∧ ∀ᶠ i in atTop, r ≤ dist (u i) (v i))) := by
  obtain ⟨cl,ne⟩ := selectedV7204Equalizer c b t
  have h (i) : ∃ x ∈ eq204 c b t, ∀ y ∈ eq204 c b t, dist (u i) x ≤ dist (u i) y :=
    cl.isCompact.exists_isMinOn ne (continuous_const.dist continuous_id).continuousOn
  choose v p q using h
  refine ⟨v,fun i => ⟨p i,q i⟩,?_⟩
  by_cases e : a ∈ eq204 c b t
  · left
    refine ⟨e,Metric.tendsto_nhds.mpr ?_⟩
    intro r hr
    filter_upwards [Metric.tendsto_nhds.mp l r hr] with i z
    rw [Real.dist_eq,sub_zero,abs_of_nonneg dist_nonneg]
    exact lt_of_le_of_lt (q i a e) z
  right
  obtain ⟨r,hr,g⟩ := Metric.isOpen_iff.mp cl.isOpen_compl a e
  refine ⟨e,r/2,half_pos hr,?_⟩
  filter_upwards [Metric.tendsto_nhds.mp l _ (half_pos hr)] with i z
  apply le_of_not_gt
  intro k
  have d := dist_triangle (v i) (u i) a
  rw [dist_comm (v i) (u i)] at d
  exact g (Metric.mem_ball.mpr (show dist (v i) a < r by linarith)) (p i)

#print axioms Cone.pull_valid
#print axioms Cone.step
#print axioms Cone.cocycle
#print axioms Cone.diag
#print axioms Cone.cap_diag
#print axioms Cone.cap_edge
#print axioms Cone.cap_face
#print axioms Cone.base
#print axioms Cone.cone_valid
#print axioms Cone.color_pull
#print axioms Cone.z_pull
#print axioms Cone.cap_pull
#print axioms Cone.shift_comp
#print axioms Cone.naturality
#print axioms Cone.fan_valid
#print axioms Cone.fan_pull
#print axioms Cone.comparison_valid
#print axioms Cone.comparison_pull
#print axioms Cone.four_faces
#print axioms Cone.slot_order
#print axioms Cone.slot_union
#print axioms Cone.slot_shift
#print axioms Cone.reindex
#print axioms Cone.telescope
#print axioms Cone.coalescence
#print axioms selectedV7204Read
#print axioms selectedV7204Identity
#print axioms selectedV7204Base
#print axioms selectedV7204Four
#print axioms selectedV7204Present
#print axioms selectedV7204Descend
#print axioms selectedV7204Closed
#print axioms selectedV7204Along
#print axioms selectedV7204Relative
#print axioms selectedV7204Kernel
#print axioms selectedV7204Both
#print axioms selectedV7204Double
#print axioms selectedV7204Triple
#print axioms selectedV7204Integer
#print axioms selectedV7204Milnor
#print axioms selectedV7204Vertex
#print axioms selectedV7204Equalizer
#print axioms selectedV7204Transport
#print axioms selectedV7204Ends
#print axioms selectedV7204Extract
#print axioms selectedV7204Distance
end
end KUOS.Architecture.QiC60KanV7204
