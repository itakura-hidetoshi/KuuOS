import KUOS.Architecture.QiC60KanV7_275

/-! Mixed shuffle obstruction in the finite residual complex.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7276
open KUOS.Architecture.QiC60KanV7275
open KUOS.Architecture.QiC60KanV7274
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



open KUOS.Architecture.QiC60KanV7240
local notation "B" => basis231 (X := U)
local notation "O" => base230

def probe276 (A : Mark262) (s : Sim231 U n) : Test248 Bool (Index249 n)
  | [] => 0
  | a::l => A l.length
      (pack242 s (fun i : Index249 l.length => (read249 a (a::l) i.val).2))
      (cell262 _ (fun i => (read249 a (a::l) i).1)) (fun _ => false)

theorem selectedV7276Probe (A : Mark262) (s : Sim231 U n) (r : ℕ)
    (v : ℕ → Bool × Index249 n) :
    probe276 A s (trace249 (r+1) v) =
    A r (pack242 s (fun i : Index249 r => (v i.val).2)) (cell262 _ (fun i => (v i).1))
      (fun _ => false) := by
  have d (l : List (Bool × Index249 n)) (e : l.length = r+1)
      (p : ∀ i, i < r+1 → read249 (l.headD (false,0)) l i = v i) :
      probe276 A s l = A r (pack242 s (fun i : Index249 r => (v i.val).2))
        (cell262 _ (fun i => (v i).1)) (fun _ => false) := by
    cases l with
    | nil => simp at e
    | cons a l =>
      have h : l.length = r := Nat.succ.inj e
      subst r
      have q (i) (hi : i < l.length+1) : read249 a (a::l) i = v i := p i hi
      have z : cell262 l.length (fun i => (read249 a (a::l) i).1) =
          cell262 l.length (fun i => (v i).1) := by
        apply ContinuousMap.ext
        intro y
        apply Subtype.ext
        change baseMap251 _ _ y = baseMap251 _ _ y
        unfold baseMap251
        rw [selectedV7251TraceEq (l.length+1) (fun i => (read249 a (a::l) i).1)
          (fun i => (v i).1) (fun i hi => congrArg Prod.fst (q i hi))]
      have w : (fun i : Index249 l.length => (read249 a (a::l) i.val).2) =
          (fun i : Index249 l.length => (v i.val).2) := funext fun i =>
        congrArg Prod.snd (q _ i.isLt)
      rw [probe276,w,z]
  exact d _ (selectedV7250Trace _ _) (selectedV7249Read _ _ _)

theorem selectedV7276Restrict (A : Mark262) (s : Sim231 U n) (θ : Index249 m → Index249 n) :
    intertwine249 (Prod.map id θ) 1 (probe276 A (pack242 s θ)) (probe276 A s) := by
  intro l
  rw [one_mul]
  cases l with
  | nil => rfl
  | cons a l =>
    let v := read249 a (a::l)
    rw [← show trace249 (l.length+1) v = a::l from selectedV7251List a (a::l),
      selectedV7250MapTrace,selectedV7276Probe,selectedV7276Probe]
    have e : pack242 (pack242 s θ) (fun i : Index249 l.length => (v i.val).2) =
        pack242 s (fun i : Index249 l.length => θ (v i.val).2) := by
      apply ContinuousMap.ext
      intro y
      change s (M₀ θ (M₀ (fun i : Index249 l.length => (v i.val).2) y)) = _
      rw [_root_.stdSimplex.map_comp_apply]
      rfl
    rw [e]
    rfl

theorem selectedV7276Flip (A : Mark262) (s : Sim231 U n) :
    intertwine249 (Prod.map Bool.not id) 1 (probe276 A s) (probe276 A s) := by
  intro l
  rw [one_mul]
  cases l with
  | nil => rfl
  | cons a l =>
    let v := read249 a (a::l)
    rw [← show trace249 (l.length+1) v = a::l from selectedV7251List a (a::l),
      selectedV7250MapTrace,selectedV7276Probe,selectedV7276Probe]
    have e : cell262 l.length (fun i => !(v i).1) = cell262 l.length (fun i => (v i).1) :=
      ContinuousMap.ext fun x => Subtype.ext (selectedV7252Deck _ (fun i => (v i).1) _)
    change A _ _ (cell262 l.length (fun i => !(v i).1)) _ = _
    rw [e]
    rfl

theorem selectedV7276Diff (A : Mark262) (s : Sim231 U n) :
    probe276 (delta271 A) s = faces248 (probe276 A s) := by
  funext l
  match l with
  | [] => rfl
  | [_] => rfl
  | a::b::l =>
    let v := read249 a (a::b::l)
    rw [← show trace249 (l.length+2) v = a::b::l from selectedV7251List a (a::b::l),
      selectedV7276Probe,selectedV7249Alt]
    unfold delta271 diff262
    apply selectedV7242Eq
    intro i hi
    rw [selectedV7276Probe,selectedV7263Face (fun j => (v j).1) i hi]
    have e : pack242 (pack242 s (fun j : Index249 (l.length+1) => (v j.val).2))
        (skip263 l.length i) =
        pack242 s (fun j : Index249 l.length => (v (skip242 i j.val)).2) := by
      apply ContinuousMap.ext
      intro y
      change s (M₀ (fun j : Index249 (l.length+1) => (v j.val).2)
        (M₀ (skip263 l.length i) y)) = _
      rw [_root_.stdSimplex.map_comp_apply]
      have k : (fun j : Index249 (l.length+1) => (v j.val).2) ∘ skip263 l.length i =
          (fun j : Index249 l.length => (v (skip242 i j.val)).2) := by
        funext j
        rw [Function.comp_apply,selectedV7263Skip]
      rw [k]
      rfl
    exact congrArg (fun w => A l.length w (cell262 _ ((fun j => (v j).1) ∘ skip242 i))
      (fun _ => false)) e

def pair276 (A : Mark262) (x : List Bool) (r : ℕ) : Co242 r :=
  extend231 (X := U) fun s => grid248 x (trace249 (r+1) (ix242 r)) (probe276 A s)

theorem selectedV7276Trace (f : Mark262) (x : List Bool) (s : Sim231 U n)
    (r : ℕ) (v : ℕ → Index249 n) :
    win242 (pair276 f x r) s v = grid248 x (trace249 (r+1) v) (probe276 f s) := by
  let θ : Index249 r → Index249 n := fun j => v j.val
  have e := selectedV7249Grid id θ 1 _ _ (selectedV7276Restrict f s θ) x
    (trace249 (r+1) (ix242 r))
  have a : trace249 (r+1) (θ ∘ ix242 r) = trace249 (r+1) v := by
    apply selectedV7251TraceEq
    intro i h
    simp [θ,ix242,min_eq_left (by omega : i ≤ r)]
  rw [List.map_id,selectedV7250MapTrace,a,one_mul] at e
  rw [win242,pair276,selectedV7231Basis]
  exact e.symm

theorem selectedV7276Eval (f : Mark262) (x : List Bool) (s : Sim231 U n)
    (y : List (Index249 n)) (a : y.length = m+1) :
    local249 (pair276 f x m) s y = grid248 x y (probe276 f s) := by
  have t : trace249 (m+1) (read249 0 y) = y := by rw [← a,selectedV7251List]
  unfold local249
  rw [selectedV7276Trace,t]

theorem selectedV7276Tensor (f : Mark262) (a : Bool) (x : List Bool) (r : ℕ) :
    pair276 (delta271 f) (a::x) (r+1) =
      horizontal259 (a::x) (fun l => pair276 f l (r+1)) +
      sign259 (a::x) • del242 (pair276 f (a::x) r) := by
  apply selectedV7231Ext
  intro s
  let y := trace249 (r+2) (ix242 (r+1))
  have u : y.length = r+2 := selectedV7250Trace _ _
  have e := selectedV7259Vertical s y u (fun l => grid248 (a::x) l (probe276 f s))
    (pair276 f (a::x) r) (fun z h => (selectedV7276Eval f _ s z h).symm)
  unfold local249 at e
  have j : win242 (del242 (pair276 f (a::x) r)) s (read249 0 y) =
      del242 (pair276 f (a::x) r) (B s) := by
    rw [← selectedV7242Id]
    exact selectedV7242Win _ _ fun i h => selectedV7249Read _ _ _ i (by omega)
  rw [j] at e
  have t : grid248 (a::x) y (faces248 (probe276 f s)) =
      faces248 (fun l => grid248 l y (probe276 f s)) (a::x) +
      (-1:ℤ)^x.length * faces248 (fun l => grid248 (a::x) l (probe276 f s)) y := by
    exact selectedV7248Boundary _ _ _ _ _ (.inr rfl)
  rw [e] at t
  rw [AddMonoidHom.add_apply,AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
  change pair276 _ _ _ (B s) = faces248 (fun l => pair276 f l (r+1) (B s)) (a::x) + _
  simp only [pair276,selectedV7231Basis,selectedV7276Diff]
  exact t


def cycle276 := B (tile238 1).val - B (tile238 0).val

theorem selectedV7276Cycle : boundary236 U 1 cycle276 = 0 := by
  unfold cycle276
  rw [selectedV7242D2,map_sub,dTwo231,selectedV7231Basis,selectedV7231Basis]
  have u (k : ℤ) (i : Fin 3) : face231 (tile238 k).val i = ContinuousMap.const _ O :=
    (tile238 k).property i
  simp only [u,sub_self]

def check276 (A : Mark262) (x : List Bool) := pair276 A x 2 cycle276

theorem selectedV7276Invariant (A : Mark262) : invariant273 (check276 A) := by
  intro l
  have e : pair276 A (l.map Bool.not) 2 = pair276 A l 2 := by
    apply selectedV7231Ext
    intro s
    have h := selectedV7249Grid Bool.not id 1 _ _ (selectedV7276Flip A s) l
      (trace249 3 (ix242 2))
    rw [List.map_id,one_mul] at h
    rw [pair276,pair276,selectedV7231Basis,selectedV7231Basis]
    exact h
  unfold check276
  rw [e]

theorem selectedV7276Boundary (A : Mark262) (a : Bool) (l : List Bool) :
    check276 (delta271 A) (a::l) = faces248 (check276 A) (a::l) := by
  unfold check276
  rw [selectedV7276Tensor A a l 1,AddMonoidHom.add_apply,AddMonoidHom.smul_apply,
    del242,AddMonoidHom.comp_apply,selectedV7276Cycle,map_zero,smul_zero,add_zero]
  rfl

def detect276 (A : Mark262) := check276 A [false,true,false] + check276 A [false,false,false]

theorem selectedV7276Even (A : Mark262) : detect276 (delta271 A) = 2 * check276 A [false,true] := by
  have e : check276 A [true,false] = check276 A [false,true] :=
    selectedV7276Invariant A [false,true]
  rw [detect276,selectedV7276Boundary,selectedV7276Boundary]
  simp only [faces248,e]
  ring

local notation "V₃" => _root_.stdSimplex.vertex

theorem selectedV7276Lift (m : ℕ) (f : Fn248 Bool) (h : invariant273 f)
    (g : C(D n,Real252)) (b : Labels252) (L : C(D n,Up272))
    (p : ∀ z, down272 (L z) = g z) :
    f (trace249 m (code273 (selectedV7272Lift g).choose b)) = f (trace249 m (code273 L b)) := by
  let A := (selectedV7272Lift g).choose
  have q (z) : down272 (A z) = down272 (L z) :=
    ((selectedV7272Lift g).choose_spec z).trans (p z).symm
  let o := center251 n
  change f (trace249 m (code273 A b)) = _
  rcases (selectedV7272Fibers _ _).mp (q o) with e|e
  · have r : ⇑A = ⇑L := selectedV7272Double.eq_of_comp_eq A.continuous L.continuous (funext q) o e
    rw [show A = L from DFunLike.coe_injective r]
  have v (z) : down272 (A z) = down272 (flip272 (L z)) :=
    (q z).trans ((selectedV7272Fibers _ _).mpr (Or.inr (selectedV7272Involutive _).symm))
  have r : ⇑A = flip272 ∘ L := selectedV7272Double.eq_of_comp_eq A.continuous
    (selectedV7272Turn.comp L.continuous) (funext v) o e
  have d : code273 A b = Bool.not ∘ code273 L b := by
    funext i
    unfold code273
    rw [r]
    simp only [Function.comp_apply,selectedV7272Bit]
    cases b i <;> cases bit272 (L (V₃ (ix242 n i))) <;> rfl
  rw [d,← selectedV7250MapTrace,h]


def gen276 : Co242 2 := (unit242 2 1).val

theorem selectedV7276Value : gen276 cycle276 = 1 := by
  rw [gen276,selectedV7242TagForm,one_zsmul,cycle276,map_sub,selectedV7231Basis,
    selectedV7231Basis,selectedV7240Tile,selectedV7240Tile,sub_zero]

theorem selectedV7276Base : gen276 (B (const264 2)) = 0 := by
  rw [gen276,selectedV7242TagForm,one_zsmul,selectedV7231Basis]
  change tag238 (zeroRed231 (X := U) O).val = 0
  rw [tag238,selectedV7231Fix,num238, KUOS.Architecture.QiC60KanV7232.selectedV7232Zero,map_zero]

def mix276 (c : ℕ → ℤ) : Mark262
  | 0,_,_,_ => 0
  | 1,_,_,_ => 0
  | p+2,s,g,b => form273 c (trace249 (p+1) (code273 (selectedV7272Lift g).choose b)) *
      win242 gen276 s (adv242 p (ix242 (p+2)))

theorem selectedV7276Rule (p : ℕ) (c : ℕ → ℤ) (s : Sim231 U n) (b : Labels252)
    (x : ℕ → Index249 n) :
    alt242 (p+4) (fun i => form273 c (trace249 (p+1) (b ∘ skip242 i)) *
      win242 gen276 s (adv242 p (x ∘ skip242 i))) =
    form273 (next273 c) (trace249 (p+2) b) * win242 gen276 s (adv242 (p+1) x) := by
  let H := gen276
  let f (i : ℕ) := form273 c (trace249 (p+1) (b ∘ skip242 i))
  let g (i : ℕ) := win242 H s (adv242 p x ∘ skip242 i)
  let A := form273 c (trace249 (p+1) b)
  let C := win242 H s (adv242 (p+1) x)
  let t (i : ℕ) := f i * win242 H s (adv242 p (x ∘ skip242 i))
  have a : alt242 (p+1) t = alt242 (p+1) f * C := by
    rw [alt242,alt242,Finset.sum_mul]
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 i.val) = adv242 (p+1) x := by
      funext j; apply congrArg x; unfold skip242; split <;> omega
    unfold t f C
    rw [e,zsmul_eq_mul,zsmul_eq_mul,mul_assoc]
  have part : alt242 (2+1) (fun i => t (p+1+i)) = A * alt242 (2+1) (fun i => g (i+1)) := by
    rw [alt242,alt242,Finset.mul_sum]
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 (p+1+i.val)) = adv242 p x ∘ skip242 (i.val+1) := by
      funext j
      change x (skip242 _ _) = x (p+skip242 _ _)
      apply congrArg x; unfold skip242; split_ifs <;> omega
    have l : f (p+1+i.val) = A := by
      apply congrArg (form273 c); apply selectedV7251TraceEq; intro j h
      change b (skip242 _ _) = b j
      rw [skip242,if_pos (by omega)]
    unfold t g
    rw [l,e,zsmul_eq_mul,zsmul_eq_mul]; ring
  have r : f (p+1) = A := by
    apply congrArg (form273 c); apply selectedV7251TraceEq; intro j h
    change b (skip242 _ _) = b j
    rw [skip242,if_pos (by omega)]
  have m : g 0 = C := by
    have e : adv242 p x ∘ skip242 0 = adv242 (p+1) x := by
      funext i; change x (p+skip242 _ _) = x _
      apply congrArg x; unfold skip242; split <;> omega
    unfold g C; rw [e]
  have z : alt242 4 g = 0 := by
    change alt242 4 (fun i => win242 H s (adv242 p x ∘ skip242 i)) = 0
    rw [← selectedV7242Del]
    exact (unit242 2 1).property _
  rw [← selectedV7273Differential c _ (by rw [selectedV7250Trace]; omega),selectedV7249Alt]
  change alt242 (p+4) t = alt242 (p+2) f * C
  have e : alt242 (p+4) t = alt242 (p+2) f * C + (-1:ℤ)^p * (A * alt242 4 g) := by
    rw [show p+4=p+1+3 by omega,selectedV7242Split,a,part,selectedV7242Split (p+1) 1,
      selectedV7242Next 3,m]
    simp only [show ∀ h : ℕ → ℤ, alt242 1 h = h 0 by simp [alt242],add_zero,r,zsmul_eq_mul,
      Int.cast_id,pow_succ]
    ring
  rw [e,z,mul_zero,mul_zero,add_zero]

theorem selectedV7276Chain (c : ℕ → ℤ) :
    delta271 (mix276 c) = mix276 (next273 c) := by
  funext j s g b
  match j with
  | 0 => rfl
  | 1 => simp [delta271,diff262,alt242,mix276]
  | 2 =>
    rw [delta271,mix276]
    have h : form273 (next273 c) (trace249 1 (code273 (selectedV7272Lift g).choose b)) = 0 := by
      unfold form273
      split <;> rfl
    rw [h,zero_mul]
    simp [diff262,alt242,mix276]
  | p+3 =>
    obtain ⟨L,d⟩ := selectedV7272Lift g
    rw [delta271,mix276,selectedV7276Lift _ _ (selectedV7273Invariant _) _ _ L d,
      ← selectedV7276Rule]
    apply selectedV7242Eq
    intro i _
    rw [mix276,selectedV7276Lift _ _ (selectedV7273Invariant _) _ _ (L.comp (face262 _ i))
      (fun z => d _)]
    apply congrArg₂ (· * ·)
    · apply congrArg (form273 c)
      apply selectedV7251TraceEq
      intro j hj
      have e : ix242 (p+2) j = ⟨j,by omega⟩ := Fin.ext (min_eq_left (by omega))
      change (bit272 (L (M₀ (skip263 (p+2) i) (V₃ (ix242 (p+2) j)))) ^^ b (skip242 i j)) =
        (bit272 (L (V₃ (ix242 (p+3) (skip242 i j)))) ^^ b (skip242 i j))
      rw [e,_root_.stdSimplex.map_vertex]
      rfl
    unfold win242
    apply congrArg gen276
    apply congrArg (basis231 (X := U))
    apply ContinuousMap.ext
    intro z
    change s (M₀ (skip263 (p+2) i)
      (M₀ (fun j : Fin 3 => ix242 (p+2) (p+j.val)) z)) = _
    rw [_root_.stdSimplex.map_comp_apply]
    have e : skip263 (p+2) i ∘ (fun j : Fin 3 => ix242 (p+2) (p+j.val)) =
        (fun j : Fin 3 => ix242 (p+3) (skip242 i (p+j.val))) := by
      funext j
      rw [Function.comp_apply,show ix242 (p+2) (p+j.val) = ⟨p+j.val,by omega⟩ from
        Fin.ext (min_eq_left (by omega))]
      rfl
    rw [e]
    rfl

theorem selectedV7276Cell (c : ℕ → ℤ) (s : Sim231 U 4) (b : Labels252) :
    mix276 c 4 s (cell262 4 b) (fun _ => false) =
      form273 c (trace249 3 b) * win242 gen276 s (adv242 2 (ix242 4)) := by
  have h := selectedV7273Invariant c
  let L : C(D 4,Up272) := ⟨chart272 4 b,selectedV7272Continuous 4 b⟩
  rw [mix276,selectedV7276Lift 3 _ h _ _ L (selectedV7272Chart 4 b)]
  have e : trace249 3 (code273 L (fun _ => false)) =
      trace249 3 (fun i => bit272 (point273 false) ^^ b i) := by
    apply selectedV7251TraceEq
    intro i hi
    change (bit272 (chart272 4 b (V₃ (ix242 4 i))) ^^ false) = _
    rw [Bool.xor_false,selectedV7273Vertex,selectedV7273Bit,
      show (ix242 4 i).val = i from min_eq_left (by omega)]
  rw [e]
  cases bit272 (point273 false) with
  | false => simp
  | true =>
    have k : (fun i => true ^^ b i) = Bool.not ∘ b := by
      funext i; cases e : b i <;> simp [e]
    rw [k,← selectedV7250MapTrace,h]


theorem selectedV7276Five (c : ℕ → ℤ) (s : Sim231 U 2)
    (a b d e f : Bool × Index249 2) :
    probe276 (mix276 c) s [a,b,d,e,f] =
      form273 c [a.1,b.1,d.1] * gen276 (B (pack242 s (m := 2) ![d.2,e.2,f.2])) := by
  rw [probe276,selectedV7276Cell]
  apply congrArg (fun z => form273 c [a.1,b.1,d.1] * gen276 (B z))
  apply ContinuousMap.ext
  intro z
  let v := fun i : Fin 5 => (read249 a [a,b,d,e,f] i.val).2
  let w := fun j : Fin 3 => ix242 4 (2+j.val)
  change s (M₀ v (M₀ w z)) = _
  rw [_root_.stdSimplex.map_comp_apply,show v ∘ w = ![d.2,e.2,f.2] by funext i; fin_cases i <;> rfl]
  rfl

theorem selectedV7276Grid (c : ℕ → ℤ) (s : Sim231 U 2) (a b d : Bool) :
    pair276 (mix276 c) [a,b,d] 2 (B s) = form273 c [a,b,d] * gen276 (B s) := by
  have e : pack242 s (m := 2) ![0,1,2] = s := by
    apply ContinuousMap.ext
    intro z
    change s (M₀ (![0,1,2] : Fin 3 → Fin 3) z) = _
    rw [show (![0,1,2] : Fin 3 → Fin 3) = id by funext i; fin_cases i <;> rfl,
      _root_.stdSimplex.map_id_apply]
  have u : form273 c [a,a,a] = 0 := selectedV7273Reduced c [] a [a]
  have v : form273 c [a,a,b] = 0 := selectedV7273Reduced c [] a [b]
  have w : form273 c [a,b,b] = 0 := selectedV7273Reduced c [a] b []
  rw [pair276,selectedV7231Basis,show trace249 3 (ix242 2) = [0,1,2] from rfl]
  simp only [grid248,List.length_cons,List.length_nil,shuffle247,List.replicate_succ,
    List.replicate_zero,route248,List.headD_cons,List.tail_cons,selectedV7276Five]
  simp [e,u,v,w]

theorem selectedV7276Detect (c : ℕ → ℤ) : detect276 (mix276 c) = c 2 := by
  have h : form273 c [false,false,false] = 0 := selectedV7273Reduced c [] false [false]
  have k : form273 c [false,true,false] = c 2 := selectedV7273Form c false 2
  have w := selectedV7276Value
  rw [cycle276,map_sub] at w
  simp only [detect276,check276,cycle276,map_sub,selectedV7276Grid,h,k,zero_mul,sub_zero,add_zero]
  rw [← mul_sub,w,mul_one]

theorem selectedV7276Hidden (c : ℕ → ℤ) (h : c 0 = 0) : hidden272 (mix276 c) := by
  rintro j s g b ⟨L,d,e⟩
  match j with
  | 0 => rfl
  | 1 => rfl
  | p+2 =>
    rw [mix276,selectedV7276Lift _ _ (selectedV7273Invariant _) _ _ L d]
    have a : trace249 (p+1) (code273 L b) = trace249 (p+1) (fun _ => false) := by
      apply selectedV7251TraceEq
      intro i hi
      unfold code273
      rw [e,show (ix242 (p+2) i).val = i from min_eq_left (by omega)]
      cases b i <;> rfl
    rw [a]
    have z : form273 c (trace249 (p+1) (fun _ => false)) = 0 := by
      cases p with
      | zero => exact (selectedV7273Form c false 0).trans h
      | succ j => exact selectedV7273Reduced c [] false _
    rw [z,zero_mul]

theorem selectedV7276Residual (c : ℕ → ℤ) (h : c 0 = 0) : kernel275 (mix276 c) := by
  refine ⟨selectedV7276Hidden c h,?_⟩
  funext t
  have e : sample273 (reset274 t (mix276 c)) = sample273 0 := by
    funext l
    cases l with
    | nil => rfl
    | cons a l =>
      have w (j : ℕ) (g : C(D j,Real252)) (b : Labels252) : mix276 c j (const264 j) g b = 0 := by
        match j with
        | 0 => rfl
        | 1 => rfl
        | p+2 =>
          rw [mix276,show win242 gen276 (const264 (p+2)) (adv242 p (ix242 (p+2))) = 0 from
            selectedV7276Base,mul_zero]
      exact w _ _ _
  have z : extract273 (0 : Mark262) = 0 := by
    have k := selectedV7273Subtract 0 0
    rwa [sub_self,sub_self] at k
  change extract273 (reset274 t (mix276 c)) = 0
  rw [← z]
  funext i
  cases i with
  | zero => rfl
  | succ j => rw [extract273,extract273,e]

theorem selectedV7276Closed (a : ℤ) : delta271 (mix276 (spike273 2 a)) = 0 := by
  rw [selectedV7276Chain,selectedV7273Spike,show a + (-1 : ℤ)^(2+1)*a = 0 by ring]
  funext n s g b
  match n with
  | 0 => rfl
  | 1 => rfl
  | p+2 => simp [mix276,form273,spike273]

theorem selectedV7276Order (a : ℤ) :
    (∃ A, kernel275 A ∧ delta271 A = mix276 (spike273 2 a)) ↔ 2 ∣ a := by
  constructor
  · rintro ⟨A,_,e⟩
    have h := selectedV7276Even A
    rw [e,selectedV7276Detect] at h
    exact ⟨check276 A [false,true],by simpa [spike273] using h⟩
  rintro ⟨b,rfl⟩
  refine ⟨mix276 (spike273 1 b),selectedV7276Residual _ (by simp [spike273]),?_⟩
  rw [selectedV7276Chain,selectedV7273Spike,show b + (-1 : ℤ)^(1+1)*b = 2*b by ring]

theorem selectedV7276NoGo :
    ¬ (∀ C, residual275 C → d275 C = 0 → ∃ E, residual275 E ∧ d275 E = C) := by
  intro h
  have k := selectedV7275Acyclic.mpr h (mix276 (spike273 2 1))
    (selectedV7276Residual _ (by simp [spike273])) (selectedV7276Closed 1)
  have u := (selectedV7276Order 1).mp k
  norm_num at u
#print axioms selectedV7276Probe
#print axioms selectedV7276Restrict
#print axioms selectedV7276Flip
#print axioms selectedV7276Diff
#print axioms selectedV7276Trace
#print axioms selectedV7276Eval
#print axioms selectedV7276Tensor
#print axioms selectedV7276Cycle
#print axioms selectedV7276Invariant
#print axioms selectedV7276Boundary
#print axioms selectedV7276Even
#print axioms selectedV7276Lift
#print axioms selectedV7276Value
#print axioms selectedV7276Base
#print axioms selectedV7276Rule
#print axioms selectedV7276Chain
#print axioms selectedV7276Cell
#print axioms selectedV7276Five
#print axioms selectedV7276Grid
#print axioms selectedV7276Detect
#print axioms selectedV7276Hidden
#print axioms selectedV7276Residual
#print axioms selectedV7276Closed
#print axioms selectedV7276Order
#print axioms selectedV7276NoGo
end
end KUOS.Architecture.QiC60KanV7276
