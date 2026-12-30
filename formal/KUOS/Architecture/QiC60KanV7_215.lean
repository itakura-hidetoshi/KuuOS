import KUOS.Architecture.QiC60KanV7_214

/-! Oriented frame evaluation and split comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7215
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


local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "P₆" => selectedV7120Pull
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "N₆" => selectedV7120Nerve
local notation "Y₆" => TopCat.of (Subtype (Set.range selectedV7129Matrix))
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}


local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj
local notation "L₇" => selectedV7136Lift
local notation "c₇" => selectedV7136Color
local notation "U₇" => selectedV7136Transition
local notation "A₇" => selectedV7133Cell

local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "R₉" => selectedV7143Simplex
local notation "Y₉" => (SSet.toTop.obj bar207)
local notation "Z₉" => (SSet.toTop.obj K208)
local notation "p₉" => (SSet.toTop.map project207)
local notation "par₀" => selectedV7120Parity
local notation "p₀" => selectedV7128Parity
local notation "s₀" => selectedV7120Section
local notation "d₈" => selectedV7138Winding
local notation "a₀" => selectedV7128Integer
local notation "v₀" => selectedV7120Vector
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "base₀" => selectedV7124Base
open CategoryTheory.MonoidalCategory


variable {A : SSet.{0}} {f : A ⟶ bar207}
open CategoryTheory.Limits


local notation "T₅" => selectedV7136Phase
local notation "W₅" => selectedV7137Vector
local notation "K₅" => selectedV7136Face

def frame215 (q : D₆ n) (b : Bool) : Fr213 n :=
  ⟨L₇ q b,W₅ q b,selectedV7137CellMem q b⟩

theorem selectedV7215Project (q : D₆ n) (b : Bool) :
    proj213 (frame215 q b) = R₉ N₆ q := rfl

def side215 (q : D₆ n) (b : Bool) (f : J 1 →o J n) :=
  frame215 (P₆ f q) (c₇ q b (f 0))

def angle215 (q : D₆ n) (b : Bool) (f : J 1 →o J n) : C(S₆ 1,ℝ) :=
  (T₅ q b 0 (f 0)).comp ⟨M₆ f,_root_.stdSimplex.continuous_map _⟩

theorem selectedV7215Same (q : D₆ n) (b : Bool) (f : J 1 →o J n) :
    proj213 (side215 q b f) = proj213 (cut213 (frame215 q b) f) :=
  ContinuousMap.ext fun x => congrArg p₇ (selectedV7136LiftMap f q b x)

theorem selectedV7215Bit (q : D₆ n) (b : Bool) (f : J 1 →o J n) (x : S₆ 1) :
    bit213 (at213 (side215 q b f) x) (at213 (cut213 (frame215 q b) f) x) = false := by
  change xor (orient212 (over209 (L₇ (P₆ f q) (c₇ q b (f 0)) x)))
    (orient212 (over209 (L₇ q b (M₆ f x)))) = false
  rw [selectedV7136LiftMap,Bool.xor_self]

theorem selectedV7215Angle (q : D₆ n) (b : Bool) (f : J 1 →o J n) (x : S₆ 1) :
    π₃ (gap213 (side215 q b f) (cut213 (frame215 q b) f) x) = π₃ (angle215 q b f x) := by
  let s := side215 q b f
  let t := cut213 (frame215 q b) f
  have h := selectedV7215Same q b f
  have w := selectedV7213Rel (at213 s x) (at213 t x) (DFunLike.congr_fun h x)
  change rel213 (at213 (side215 q b f) x) (at213 (cut213 (frame215 q b) f) x)
    (bit213 (at213 (side215 q b f) x) (at213 (cut213 (frame215 q b) f) x)) _ at w
  rw [selectedV7215Bit] at w
  rw [selectedV7213GapMod _ _ h]
  apply selectedV7213Unique _ _ w
  change L₇ q b (M₆ f x) = L₇ (P₆ f q) (c₇ q b (f 0)) x ∧
    ∀ i, W₅ q b (M₆ f x) i = _
  exact ⟨(selectedV7136LiftMap f q b x).symm,fun i =>
    congrFun (selectedV7137Map f q b x) i⟩

theorem selectedV7215Raw (q : D₆ n) (b : Bool) (f : J 1 →o J n) :
    raw213 (cut213 (frame215 q b) f) = raw213 (side215 q b f) -
      (T₅ q b 0 (f 0) (V₆ (f 1)) - T₅ q b 0 (f 0) (V₆ (f 0))) := by
  let s := side215 q b f
  let t := cut213 (frame215 q b) f
  let d := fun x => gap213 s t x - angle215 q b f x
  have e (x) : π₃ (d x) = 0 := by
    unfold d s t
    rw [AddCircle.coe_sub,selectedV7215Angle,sub_self]
  have h := selectedV7213Const d ((gap213 s t).continuous.sub (angle215 q b f).continuous)
    0 e (V₆ 0) (V₆ 1)
  have k (i : J 1) : angle215 q b f (V₆ i) = T₅ q b 0 (f 0) (V₆ (f i)) := by
    change T₅ q b 0 (f 0) (M₆ f (V₆ i)) = _
    rw [_root_.stdSimplex.map_vertex]
  unfold d at h
  rw [k,k] at h
  have w := selectedV7213Raw _ _ (selectedV7215Same q b f)
  rw [bitAt213,selectedV7215Bit] at w
  change raw213 s = gap213 s t (V₆ 1) - gap213 s t (V₆ 0) + raw213 t at w
  change raw213 t = raw213 s - _
  linarith

theorem selectedV7215Vertex (q : D₆ n) (b : Bool) (i j : J n) (h : i ≤ j) :
    T₅ q b 0 i (V₆ j) = (K₅ q b 0 i j : ℝ) := by
  change ∑ l, (V₆ j : S₆ n).val l * (selectedV7136Insert q b 0 i l : ℝ) = _
  rw [Finset.sum_eq_single j]
  · rw [selectedV7136Insert,selectedV7136Thin q b j 0 i (.inl (Fin.zero_le _)),
      selectedV7136Thin q b 0 j i (.inr h)]
    simp
  · intro k _ hne
    simp [hne]
  simp

def charge215 (x y : Bool) := raw213 (frame215 (vertexLift207 (n := 1)
  (fun i => if i = 0 then false else y) |> normal207) x)

theorem selectedV7215One (q : D₆ 1) (h : small207 q) (b : Bool) :
    raw213 (frame215 q b) = charge215 b ((base207 q).val 0 1) := by
  unfold charge215
  let y := (base207 q).val 0 1
  let r := vertexLift207 (n := 1) (fun i => if i = 0 then false else y)
  have a : (base207 (normal207 r)).val 0 1 = y := by
    rw [normal207,selectedV7208Move]
    unfold r
    cases y <;> rfl
  have k : q = normal207 r := by
    apply Subtype.ext
    apply Prod.ext
    · funext i j
      change q.val.1 i j = (normal207 r).val.1 i j
      by_cases w : j ≤ i
      · rw [q.property.1 _ _ w,(normal207 r).property.1 _ _ w]
      have m : ∀ i j : Fin 2, ¬ j ≤ i → i = 0 ∧ j = 1 := by decide
      obtain ⟨e,d⟩ := m i j w
      subst i j
      exact (h 0 1).trans ((congrArg s₀ a.symm).trans (selectedV7207Small r 0 1).symm)
    funext i j k
    have w : j ≤ i ∨ k ≤ j := by omega
    exact (q.property.2.1 _ _ _ w).trans ((normal207 r).property.2.1 _ _ _ w).symm
  exact congrArg (fun z => raw213 (frame215 z b)) k

theorem selectedV7215Edge (q : D₆ n) (h : small207 q) (b : Bool)
    (i j : J n) (a : i ≤ j) :
    edge213 (frame215 q b) i j a =
      charge215 (c₇ q b i) ((base207 q).val i j) - charge215 (c₇ q b i) false -
        (K₅ q b 0 i j : ℝ) := by
  have w (k : J n) (l : i ≤ k) :
      raw213 (side215 q b (seg208 i k l)) = charge215 (c₇ q b i) ((base207 q).val i k) :=
    selectedV7215One (P₆ (seg208 i k l) q) (fun u v => h _ _) _
  rw [edge213,selectedV7215Raw,selectedV7215Raw,w,w]
  change charge215 (c₇ q b i) ((base207 q).val i j) -
      (T₅ q b 0 i (V₆ j) - T₅ q b 0 i (V₆ i)) -
      (charge215 (c₇ q b i) ((base207 q).val i i) -
        (T₅ q b 0 i (V₆ i) - T₅ q b 0 i (V₆ i))) = _
  rw [selectedV7215Vertex q b i j a,selectedV7215Vertex q b i i le_rfl,
    selectedV7136Thin q b 0 i i (.inr le_rfl),(base207 q).property.1 i i le_rfl]
  simp only [Int.cast_zero]
  abel

def oriented215 (x : (sing211 N₆) _⦋2⦌) :=
  sign213 (orient212 anchor209) (form213 x)

theorem selectedV7215Rot (i j : Bool) : -rot210 i j = rot210 i j := by
  cases i <;> cases j
  · simp [rot210,real210]
  · simp [rot210,real210]
  · simp [rot210,real210]
  calc
    -rot210 true true = half209 := by
      change -π₃ (-(1/2)) = π₃ (1/2)
      rw [← AddCircle.coe_neg,neg_neg]
    _ = _ := selectedV7210Half.symm

theorem selectedV7215Test : realTest210 parity212 oriented215 := by
  have w {n : ℕ} (x : (sing211 N₆) _⦋n⦌) (i j k : J n) :
      value210 oriented215 x i j k =
        sign213 (orient212 anchor209) (value210 form213 x i j k) := by
    unfold value210
    split
    · rfl
    simp [sign213]
  refine ⟨fun x => ?_,fun n x i j k h => ?_,fun x => ?_⟩
  · rw [oriented215,selectedV7213Sign,selectedV7213Reduction]
    cases orient212 anchor209
    · rfl
    exact selectedV7215Rot _ _
  · rw [w,selectedV7213Test.2.1 n x i j k h]
    simp [sign213]
  have h := selectedV7213Test.2.2 x
  simp only [w]
  cases orient212 anchor209 <;> cases k : (at209 parity212 x).val 0 1 <;>
    simp [sign213,k] at h ⊢ <;> linarith

theorem selectedV7215Decoder :
    ∃ d : Decoder214, shifted210 parity212 (face209 d.val) = oriented215 := by
  have a (x : (sing211 N₆) _⦋2⦌) : ∃ v : M₂, oriented215 x =
      real210 ((at209 parity212 x).val 0 1) ((at209 parity212 x).val 1 2) + (d₈ v : ℝ) := by
    have w : π₃ (oriented215 x - real210 ((at209 parity212 x).val 0 1)
        ((at209 parity212 x).val 1 2)) = 0 := by
      rw [AddCircle.coe_sub,selectedV7215Test.1,rot210,sub_self]
    obtain ⟨n,l⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp w
    rw [zsmul_eq_mul,mul_one] at l
    obtain ⟨v,rfl⟩ := selectedV7205Winding.2 n
    exact ⟨v,by linarith⟩
  choose c hc using a
  have e : shifted210 parity212 c = oriented215 := (funext hc).symm
  have t : test209 parity212 c := (selectedV7210RealIff _ _).mp (e.symm ▸ selectedV7215Test)
  refine ⟨⟨lift209 _ _ t,selectedV7209Lift _ _ t⟩,?_⟩
  change shifted210 parity212 (face209 (lift209 _ _ t)) = _
  rw [selectedV7210Face,e]

def decoder215 := Classical.choose selectedV7215Decoder
def end215 : Lift210 project207 := restore214 decoder215 (realize214 id214)

theorem selectedV7215Unit : end215.val = unit211 N₆ ≫ decoder215.val := by
  change (unit211 N₆ ≫ TopCat.toSSet.map (SSet.toTop.map (𝟙 N₆))) ≫ decoder215.val = _
  rw [SSet.toTop.map_id,TopCat.toSSet.map_id,Category.comp_id]

set_option maxHeartbeats 3000000 in
theorem selectedV7215Area (q : D₆ 2) :
    shifted210 project207 (face209 end215.val) q =
      area213 (frame215 q false) 0 1 2 (by decide) (by decide) := by
  let x := (unit211 N₆).app (op ⦋2⦌) q
  have p : at209 parity212 x = base207 q := by
    have w : unit211 N₆ ≫ parity212 = project207 := by
      rw [parity212,← selectedV7212Square,selectedV7212Back,Category.comp_id]
    exact congrArg (fun g : N₆ ⟶ bar207 => at209 g (n := 2) q) w
  have a : shifted210 project207 (face209 end215.val) q = oriented215 x := by
    rw [← Classical.choose_spec selectedV7215Decoder,shifted210,shifted210,p,selectedV7215Unit]
    rfl
  let s := pick213 (R₉ N₆ q)
  let t := frame215 q false
  have k : proj213 s = proj213 t := (selectedV7213Pick _).1.trans (selectedV7215Project q false).symm
  have w : over209 (L₇ q false (V₆ 0)) = chart209 (base207 q) false (V₆ 0) :=
    Subtype.ext (Prod.ext (selectedV7214Map project207 q (V₆ 0)) rfl)
  have b : bitAt213 s t = orient212 anchor209 := by
    have r := selectedV7212Chart (base207 q) 0
    rw [(base207 q).property.1 0 0 le_rfl,Bool.xor_false] at r
    change xor (col213 (pick213 (R₉ N₆ q)) 0) (orient212 (over209 (L₇ q false (V₆ 0)))) = _
    rw [(selectedV7213Pick _).2,Bool.false_xor,w]
    exact r
  rw [a]
  change sign213 (orient212 anchor209) (area213 s 0 1 2 (by decide) (by decide)) = _
  rw [selectedV7213Area s t k,b]
  cases orient212 anchor209 <;> simp [sign213,t]

def err215 (i j : Bool) : ℝ :=
  charge215 false (xor i j) - charge215 false i - (charge215 i j - charge215 i false) +
    ((selectedV7120Carry i j).2 : ℝ) - real210 i j

theorem selectedV7215Thin (i : Bool) : err215 false i = 0 ∧ err215 i false = 0 := by
  cases i <;> constructor <;> simp [err215,real210,selectedV7120Carry]

theorem selectedV7215Error (q : D₆ 2) (h : small207 q) :
    (d₈ ((gap210 id214 end215).val q) : ℝ) =
      err215 ((base207 q).val 0 1) ((base207 q).val 1 2) := by
  have a := selectedV7215Area q
  have z : c₇ q false 0 = false := by
    change xor false (par₀ (q.val.1 0 0)) = false
    rw [q.property.1 _ _ le_rfl]
    rfl
  have l : c₇ q false 1 = (base207 q).val 0 1 := Bool.false_xor _
  have k : K₅ q false 0 1 2 =
      (selectedV7120Carry ((base207 q).val 0 1) ((base207 q).val 1 2)).2 +
        d₈ (face209 id214.val q) := by
    have m : normal207 q = q := selectedV7207Stationary _ _ (.inr h)
    unfold selectedV7136Face
    rw [z,← selectedV7207Face q h 0 1 2 (by decide) (by decide)]
    change (selectedV7120Carry ((base207 q).val 0 1) ((base207 q).val 1 2)).2 + d₈ (value207 q 0 1 2) = _ + d₈ (value207 (normal207 q) 0 1 2)
    rw [m]
  rw [area213,selectedV7215Edge q h,selectedV7215Edge q h,selectedV7215Edge q h,
    z,l,selectedV7136Thin q false 0 0 2 (.inl le_rfl),
    selectedV7136Thin q false 0 0 1 (.inl le_rfl),k,
    (base207 q).property.2 0 1 2 (by decide) (by decide)] at a
  change real210 ((base207 q).val 0 1) ((base207 q).val 1 2) +
    (d₈ (face209 end215.val q) : ℝ) = _ at a
  change (d₈ (face209 end215.val q - face209 id214.val q) : ℝ) = _
  rw [map_sub,Int.cast_sub,err215]
  rw [Int.cast_add,Int.cast_zero] at a
  linarith

theorem selectedV7215ErrorFace (q : D₆ n) (h : small207 q) (i j k : J n)
    (a : i ≤ j) (b : j ≤ k) :
    (d₈ (co209 (gap210 id214 end215).val (A := N₆) q i j k) : ℝ) =
      err215 ((base207 q).val i j) ((base207 q).val j k) := by
  rw [co209,dif_pos ⟨a,b⟩]
  exact selectedV7215Error (P₆ (tri209 i j k a b) q) (fun _ _ => h _ _)

theorem selectedV7215Balance : err215 true true = 0 := by
  let r := vertexLift207 (n := 3) (fun i => if i = 0 then false else if i = 1 then true
    else if i = 2 then false else true)
  let q := normal207 r
  have h := selectedV7207Small r
  let z := gap210 id214 end215
  let v := co209 (A := N₆) z.val q
  have a := (z.property 3 q).2 0 1 2 3 (by decide) (by decide) (by decide)
  change v 0 1 2 + v 0 2 3 = action206 (p₀ ((base207 q).val 0 1)) (v 1 2 3) + v 0 1 3 + 0 at a
  have b := congrArg (fun u : M₂ => (d₈ u : ℝ)) a
  simp only [map_add,map_zero,selectedV7207Action,Int.cast_add,Int.cast_zero] at b
  have e : base207 q = base207 r := selectedV7208Move r (fun _ => 1)
  have p : (base207 q).val 0 1 = true := by rw [e]; unfold r; decide
  have t : (base207 q).val 1 2 = true := by rw [e]; unfold r; decide
  have u : (base207 q).val 2 3 = true := by rw [e]; unfold r; decide
  have l : (base207 q).val 0 2 = false := by rw [e]; unfold r; decide
  have m : (base207 q).val 1 3 = false := by rw [e]; unfold r; decide
  rw [p] at b
  change (d₈ (v 0 1 2) : ℝ) + (d₈ (v 0 2 3) : ℝ) =
    ((-d₈ (v 1 2 3) : ℤ) : ℝ) + (d₈ (v 0 1 3) : ℝ) + 0 at b
  unfold v z at b
  rw [Int.cast_neg,selectedV7215ErrorFace q h 0 1 2 (by decide) (by decide),
    selectedV7215ErrorFace q h 0 2 3 (by decide) (by decide),
    selectedV7215ErrorFace q h 1 2 3 (by decide) (by decide),
    selectedV7215ErrorFace q h 0 1 3 (by decide) (by decide),p,t,u,l,m,
    (selectedV7215Thin true).1,(selectedV7215Thin true).2] at b
  linarith

theorem selectedV7215Core (q : D₆ 2) (h : small207 q) :
    face209 end215.val q = face209 id214.val q := by
  have z : ∀ i j, err215 i j = 0 := by
    intro i j
    cases i
    · exact (selectedV7215Thin _).1
    cases j
    · exact (selectedV7215Thin _).2
    exact selectedV7215Balance
  have a := (selectedV7215Error q h).trans (z _ _)
  have b : d₈ ((gap210 id214 end215).val q) = 0 := by exact_mod_cast a
  apply sub_eq_zero.mp
  exact selectedV7205Winding.1 (b.trans (map_zero d₈).symm)

theorem selectedV7215Left : left214 decoder215 := by
  let s := norm210 id214
  let t := pullSim214 s.val s.property end215
  have e : gap210 s t = 0 := by
    apply Subtype.ext
    funext x
    change face209 end215.val (normal207 x) - face209 id214.val (normal207 x) = 0
    exact sub_eq_zero.mpr (selectedV7215Core _ (selectedV7207Small x))
  have k : class210 s s = class210 s t :=
    (selectedV7210Equal s s t).mpr (by rw [e]; exact (bounds210 _).zero_mem)
  have w : Quot.mk rel210 s = Quot.mk rel210 t := (classify210 s).injective k
  have a : rel210 end215 t := by
    obtain ⟨H,l,r⟩ := selectedV7210Norm id214
    refine ⟨⟨H.val ≫ end215.val,by rw [Category.assoc,end215.property,H.property]⟩,?_,?_⟩
    · change SSet.ι₀ ≫ H.val ≫ end215.val = _
      rw [← Category.assoc,l]
      exact Category.id_comp _
    change SSet.ι₁ ≫ H.val ≫ end215.val = _
    rw [← Category.assoc,r]
    rfl
  exact (Quot.sound a).trans (w.symm.trans (Quot.sound (selectedV7210Norm id214)).symm)

theorem selectedV7215Injective (f : A ⟶ bar207) : Function.Injective (compare214 f) :=
  ((selectedV7214Left _).mp selectedV7215Left A f).injective

/- The left inverse separates realized classes. The remaining condition
concerns a single fibre of the invariant, not every pair of maps. -/
theorem selectedV7215Reflect (s t : Lift210 f) :
    hom214 (realize214 s) (realize214 t) ↔ Relation.EqvGen rel210 s t := by
  rw [← selectedV7214Actual,← selectedV7210Relative s]
  change compare214 f (Quot.mk rel210 s) = compare214 f (Quot.mk rel210 t) ↔ _
  rw [(selectedV7215Injective f).eq_iff]
  exact ((classify210 s).injective.eq_iff (a := Quot.mk rel210 s) (b := Quot.mk rel210 t)).symm

def embed215 (s : Lift210 f) (z : H210 f) : topClass214 f :=
  compare214 f ((classify210 s).symm z)

theorem selectedV7215Split (s : Lift210 f) :
    Function.LeftInverse (invariant214 decoder215 s) (embed215 s) := by
  intro z
  change classify210 s (read214 decoder215 f (compare214 f ((classify210 s).symm z))) = z
  rw [(selectedV7214Left _).mp selectedV7215Left A f,(classify210 s).apply_symm_apply]

theorem selectedV7215Onto (s : Lift210 f) : Function.Surjective (invariant214 decoder215 s) :=
  (selectedV7215Split s).surjective

theorem selectedV7215Origin (s t : Lift210 f) (u : topClass214 f) :
    invariant214 decoder215 s u = class210 s t + invariant214 decoder215 t u :=
  selectedV7210Origin s t _

def project215 (f : A ⟶ bar207) (x : topClass214 f) :=
  compare214 f (read214 decoder215 f x)

theorem selectedV7215ProjectClass (s : Lift210 f) (x : topClass214 f) :
    embed215 s (invariant214 decoder215 s x) = project215 f x := by
  unfold embed215 invariant214 project215
  rw [Function.comp_apply,(classify210 s).symm_apply_apply]

theorem selectedV7215Fix (x : Quot (rel210 (f := f))) :
    project215 f (compare214 f x) = compare214 f x :=
  congrArg (compare214 f) ((selectedV7214Left _).mp selectedV7215Left A f x)

theorem selectedV7215Idempotent (x : topClass214 f) :
    project215 f (project215 f x) = project215 f x := selectedV7215Fix _

theorem selectedV7215Image (x : topClass214 f) :
    project215 f x = x ↔ x ∈ Set.range (compare214 f) := by
  constructor
  · exact fun h => ⟨_,h⟩
  rintro ⟨y,rfl⟩
  exact selectedV7215Fix y

theorem selectedV7215Unique (u : TopLift214 f) :
    (∃ s : Lift210 f, hom214 (realize214 s) u) ↔
      hom214 (realize214 (restore214 decoder215 u)) u := by
  constructor
  · rintro ⟨s,h⟩
    apply (selectedV7214Actual _ _).mp
    exact (selectedV7215Image (Quot.mk path214 u)).mpr
      ⟨Quot.mk rel210 s,(selectedV7214Actual _ _).mpr h⟩
  exact fun h => ⟨_,h⟩

theorem selectedV7215Recovery (u : TopLift214 f) (s t : Lift210 f)
    (h : hom214 (realize214 s) u) (k : hom214 (realize214 t) u) :
    Relation.EqvGen rel210 s t :=
  (selectedV7215Reflect s t).mp ((selectedV7214Actual _ _).mp
    (((selectedV7214Actual _ _).mpr h).trans ((selectedV7214Actual _ _).mpr k).symm))

theorem selectedV7215Right :
    right214 decoder215 ↔
      (∀ (K : SSet.{0}) (p : K ⟶ bar207), Function.Bijective (compare214 p)) := by
  constructor
  · exact fun h => selectedV7214Full.mpr ⟨decoder215,selectedV7215Left,h⟩
  intro h
  have a := selectedV7214Surj.mp (fun K p => (h K p).2)
  apply (selectedV7214Actual _ _).mpr
  apply (selectedV7215Unique univ214).mp
  obtain ⟨s,e⟩ := a
  exact ⟨s,(selectedV7214Actual _ _).mp e⟩

def model215 := restore214 decoder215 univ214
def zeroFibre215 := {x : topClass214 f211 // invariant214 decoder215 model215 x = 0}

theorem selectedV7215Vanishing (s : Lift210 f) : class210 s s = 0 := by
  have h := selectedV7210Origin s s (Quot.mk rel210 s)
  exact add_right_cancel (h.symm.trans (zero_add _).symm)

theorem selectedV7215Kernel :
    right214 decoder215 ↔ Subsingleton zeroFibre215 := by
  constructor
  · intro h
    have k := (selectedV7214Classification decoder215 selectedV7215Left h model215).1
    exact ⟨fun x y => Subtype.ext (k (x.property.trans y.property.symm))⟩
  intro h
  have w : invariant214 decoder215 model215 (Quot.mk path214 univ214) = 0 :=
    selectedV7215Vanishing model215
  have k : invariant214 decoder215 model215 (Quot.mk path214 (realize214 model215)) = 0 := by
    change classify210 model215 (read214 decoder215 f211
      (compare214 f211 (Quot.mk rel210 model215))) = 0
    rw [(selectedV7214Left _).mp selectedV7215Left U211 f211]
    exact selectedV7215Vanishing model215
  exact congrArg (fun z : zeroFibre215 => z.val) (h.elim ⟨_,k⟩ ⟨_,w⟩)

theorem selectedV7215Nonempty : Nonempty zeroFibre215 :=
  ⟨⟨Quot.mk path214 univ214,selectedV7215Vanishing model215⟩⟩

theorem selectedV7215Alternative (h : ¬ right214 decoder215) :
    ∃ x y : zeroFibre215, x.val ≠ y.val ∧ project215 f211 x.val = project215 f211 y.val := by
  have k : ¬ Subsingleton zeroFibre215 := mt selectedV7215Kernel.mpr h
  letI : Nontrivial zeroFibre215 := not_subsingleton_iff_nontrivial.mp k
  obtain ⟨x,y,e⟩ := exists_pair_ne zeroFibre215
  refine ⟨x,y,fun a => e (Subtype.ext a),?_⟩
  rw [← selectedV7215ProjectClass model215,← selectedV7215ProjectClass model215,x.property,y.property]

/- An entirely simplicial cylinder criterion, relative to the given base. -/
def cylinder215 (f : A ⟶ bar207) (a b : A ⟶ sing211 N₆) : Prop :=
  ∃ R : A ⊗ T₁ ⟶ sing211 N₆, SSet.ι₀ ≫ R = a ∧ SSet.ι₁ ≫ R = b ∧
    R ≫ TopCat.toSSet.map p₉ = wide210 f ≫ unit211 bar207

theorem selectedV7215Adj {K : SSet.{0}} (a : A ⟶ K) (u : Z₁₄ K ⟶ X₀) :
    adj211 (SSet.toTop.map a ≫ u) = a ≫ adj211 u := by
  have h : a ≫ unit211 K = unit211 A ≫ TopCat.toSSet.map (SSet.toTop.map a) :=
    sSetTopAdj.unit.naturality a
  rw [adj211,adj211,TopCat.toSSet.map_comp,← Category.assoc,← h,Category.assoc]

theorem selectedV7215Cylinder (s t : TopLift214 f) :
    cylinder215 f (adj211 s.val) (adj211 t.val) ↔ hom214 s t := by
  rw [← selectedV7214Hom]
  refine ⟨?_,selectedV7214Trace s t⟩
  rintro ⟨R,l,r,b⟩
  let H := (sSetTopAdj.homEquiv (A ⊗ T₁) X₀).symm R
  have h : adj211 H = R := (sSetTopAdj.homEquiv _ X₀).apply_symm_apply R
  have k (a : A ⟶ A ⊗ T₁) (u : Z₁₄ A ⟶ X₀) (e : a ≫ R = adj211 u) :
      SSet.toTop.map a ≫ H = u := by
    apply (sSetTopAdj.homEquiv A X₀).injective
    change adj211 (SSet.toTop.map a ≫ H) = adj211 u
    rw [selectedV7215Adj,h,e]
  have w : H ≫ p₉ = SSet.toTop.map (wide210 f) := by
    apply (sSetTopAdj.homEquiv (A ⊗ T₁) Y₉).injective
    change unit211 (A ⊗ T₁) ≫ TopCat.toSSet.map (H ≫ p₉) =
      unit211 (A ⊗ T₁) ≫ TopCat.toSSet.map (SSet.toTop.map (wide210 f))
    unfold adj211 at h
    rw [TopCat.toSSet.map_comp,← Category.assoc,h,b]
    exact sSetTopAdj.unit.naturality (wide210 f)
  refine ⟨H.hom.comp (cyl214 A),fun p => ?_,fun p => ?_,fun p y => ?_⟩
  · change H (cyl214 A (p,V₆ 0)) = _
    rw [(selectedV7214Ends p).1]
    exact ConcreteCategory.congr_hom (k SSet.ι₀ s.val l) p
  · change H (cyl214 A (p,V₆ 1)) = _
    rw [(selectedV7214Ends p).2]
    exact ConcreteCategory.congr_hom (k SSet.ι₁ t.val r) p
  change (H ≫ p₉) (cyl214 A (p,y)) = _
  rw [w,selectedV7214Base]

theorem selectedV7215RightCylinder :
    right214 decoder215 ↔ cylinder215 f211 (model215.val ≫ unit211 N₆) u211 := by
  change Quot.mk path214 (realize214 model215) = Quot.mk path214 univ214 ↔ _
  have e : adj211 univ214.val = u211 := (sSetTopAdj.homEquiv U211 X₀).apply_symm_apply _
  have w : adj211 (realize214 model215).val = model215.val ≫ unit211 N₆ :=
    (sSetTopAdj.unit.naturality model215.val).symm
  rw [selectedV7214Actual,← selectedV7215Cylinder,e,w]

theorem selectedV7215OnImage (s : Lift210 f) :
    cylinder215 f ((restore214 decoder215 (realize214 s)).val ≫ unit211 N₆)
      (s.val ≫ unit211 N₆) := by
  have w (t : Lift210 f) : adj211 (realize214 t).val = t.val ≫ unit211 N₆ :=
    (sSetTopAdj.unit.naturality t.val).symm
  rw [← w,← w,selectedV7215Cylinder,← selectedV7214Actual]
  exact selectedV7215Fix (Quot.mk rel210 s)

theorem selectedV7215PullCylinder {K : SSet.{0}} (g : K ⟶ bar207)
    (a b : K ⟶ sing211 N₆) (h : cylinder215 g a b) (w : A ⟶ K) :
    cylinder215 (w ≫ g) (w ≫ a) (w ≫ b) := by
  obtain ⟨R,l,r,k⟩ := h
  refine ⟨(w ▷ T₁) ≫ R,?_,?_,?_⟩
  · rw [← l]
    apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro q
    rfl
  · rw [← r]
    apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro q
    rfl
  rw [Category.assoc,k,← Category.assoc]
  have e : (w ▷ T₁) ≫ wide210 g = wide210 (w ≫ g) := by
    apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro q
    rfl
  rw [e]

theorem selectedV7215Singular :
    right214 decoder215 ↔ cylinder215 parity212
      (rect212 ≫ decoder215.val ≫ unit211 N₆) rect212 := by
  have a : restrict212 ≫ f211 = parity212 := pullback.lift_fst ..
  have b : restrict212 ≫ u211 = rect212 := pullback.lift_snd ..
  have c : model215.val = u211 ≫ decoder215.val := by
    have h : adj211 univ214.val = u211 := (sSetTopAdj.homEquiv U211 X₀).apply_symm_apply _
    exact congrArg (fun w => w ≫ decoder215.val) h
  rw [selectedV7215RightCylinder,c,Category.assoc]
  constructor
  · intro h
    have w := selectedV7215PullCylinder _ _ _ h restrict212
    rwa [a,← Category.assoc,b] at w
  intro h
  have w := selectedV7215PullCylinder _ _ _ h u211
  have k : u211 ≫ parity212 = f211 := by rw [← a,← Category.assoc,selectedV7212Retract,Category.id_comp]
  have l : u211 ≫ rect212 = u211 := by rw [← b,← Category.assoc,selectedV7212Retract,Category.id_comp]
  rwa [k,← Category.assoc,l] at w

#print axioms selectedV7215Project
#print axioms selectedV7215Same
#print axioms selectedV7215Bit
#print axioms selectedV7215Angle
#print axioms selectedV7215Raw
#print axioms selectedV7215Vertex
#print axioms selectedV7215One
#print axioms selectedV7215Edge
#print axioms selectedV7215Rot
#print axioms selectedV7215Test
#print axioms selectedV7215Decoder
#print axioms selectedV7215Unit
#print axioms selectedV7215Area
#print axioms selectedV7215Thin
#print axioms selectedV7215Error
#print axioms selectedV7215ErrorFace
#print axioms selectedV7215Balance
#print axioms selectedV7215Core
#print axioms selectedV7215Left
#print axioms selectedV7215Injective
#print axioms selectedV7215Reflect
#print axioms selectedV7215Split
#print axioms selectedV7215Onto
#print axioms selectedV7215Origin
#print axioms selectedV7215ProjectClass
#print axioms selectedV7215Fix
#print axioms selectedV7215Idempotent
#print axioms selectedV7215Image
#print axioms selectedV7215Unique
#print axioms selectedV7215Recovery
#print axioms selectedV7215Right
#print axioms selectedV7215Vanishing
#print axioms selectedV7215Kernel
#print axioms selectedV7215Nonempty
#print axioms selectedV7215Alternative
#print axioms selectedV7215Adj
#print axioms selectedV7215Cylinder
#print axioms selectedV7215RightCylinder
#print axioms selectedV7215OnImage
#print axioms selectedV7215PullCylinder
#print axioms selectedV7215Singular
end
end KUOS.Architecture.QiC60KanV7215
