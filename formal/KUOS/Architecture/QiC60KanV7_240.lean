import KUOS.Architecture.QiC60KanV7_239

/-! Naturality, fourfold coherence and integral degree four.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 2400000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex
section Comparison
variable (n : ℕ)
theorem selectedV7240Class (c : Cy236 X (n+1)) :
    (out236 (n+1) X).hom (comparison236 (n+1) X (QuotientAddGroup.mk c)) =
      class236 (n+1) X c := by
  have e (B : AddSubgroup (Cy236 X (n+1))) (h : (class236 (n+1) X).ker = B) :
      quotient236 (n+1) X B h (QuotientAddGroup.mk c) = class236 (n+1) X c := by
    subst B
    rfl
  exact (ModuleCat.hom_inv_apply (out236 (n+1) X) _).trans
    (e _ (selectedV7236BoundaryKernel (n+1) X))

def push240 (f : X ⟶ Y) (s : reduced236 o (n+1)) : reduced236 (f o) (n+1) :=
  ⟨f.hom.comp s.val,fun i => ContinuousMap.ext fun p => congrArg f (DFunLike.congr_fun (s.property i) p)⟩

def cyc240 (X : TopCat.{0}) : (short236 (n+1) X).moduleCatLeftHomologyData.K ⟶ (K231 X).cycles (n+2) :=
  (short236 (n+1) X).moduleCatCyclesIso.inv ≫
    ((K231 X).cyclesIsoSc' (n+3) (n+2) (n+1) ((ComplexShape.down ℕ).prev_eq' (by rfl))
      ((ComplexShape.down ℕ).next_eq' (by rfl))).inv

theorem selectedV7240Inclusion (z : Cy236 X (n+1)) :
    (K231 X).iCycles (n+2) (cyc240 n X (cycles236 (n+1) X z)) = send231 X (n+2) z.val := by
  rw [← ModuleCat.comp_apply,cyc240,Category.assoc,cyclesIsoSc'_inv_iCycles]
  change ((short236 (n+1) X).moduleCatCyclesIso.inv ≫ (short236 (n+1) X).iCycles) _ = _
  rw [ShortComplex.moduleCatCyclesIso_inv_iCycles]
  rfl

theorem selectedV7240Projection (z : Cy236 X (n+1)) :
    (K231 X).homologyπ (n+2) (cyc240 n X (cycles236 (n+1) X z)) =
      comparison236 (n+1) X (QuotientAddGroup.mk z) := by
  have a : cyc240 n X ≫ (K231 X).homologyπ (n+2) =
      (short236 (n+1) X).moduleCatLeftHomologyData.π ≫ (out236 (n+1) X).inv := by
    unfold cyc240 out236
    rw [Category.assoc,← π_homologyIsoSc'_inv,Iso.trans_inv,← Category.assoc]
    change ((short236 (n+1) X).moduleCatCyclesIso.inv ≫ (short236 (n+1) X).homologyπ) ≫ _ = _
    rw [ShortComplex.moduleCatCyclesIso_inv_π,Category.assoc]
    rfl
  rw [← ModuleCat.comp_apply,a]
  change (out236 (n+1) X).inv (class236 (n+1) X z) = _
  exact (congrArg (fun v => (out236 (n+1) X).inv v) (selectedV7240Class n z).symm).trans
    (ModuleCat.inv_hom_apply (out236 (n+1) X) _)

theorem selectedV7240NaturalCell (f : X ⟶ Y) (s : reduced236 o (n+1)) :
    (functor236 (n+1)).map f (comparison236 (n+1) X (cl236 s)) =
      comparison236 (n+1) Y (cl236 (push240 n f s)) := by
  let z := cell236 s
  let w := cell236 (push240 n f s)
  have a : cyclesMap (chain232 f) (n+2) (cyc240 n X (cycles236 (n+1) X z)) = cyc240 n Y (cycles236 (n+1) Y w) := by
    apply (ModuleCat.mono_iff_injective ((K231 Y).iCycles (n+2))).mp inferInstance
    rw [← ModuleCat.comp_apply,cyclesMap_i,ModuleCat.comp_apply,
      selectedV7240Inclusion,selectedV7240Inclusion]
    dsimp only [z,w,cell236,delta236]
    simp only [send231,map_sub,selectedV7231Basis]
    rw [selectedV7232Map f s.val,selectedV7232Map f (ContinuousMap.const _ o : Sim231 X (n+2))]
    rfl
  change homologyMap (chain232 f) (n+2) (comparison236 (n+1) X (QuotientAddGroup.mk z)) =
    comparison236 (n+1) Y (QuotientAddGroup.mk w)
  rw [← selectedV7240Projection,← ModuleCat.comp_apply,homologyπ_naturality,
    ModuleCat.comp_apply,a,selectedV7240Projection]

def post240 (f : X ⟶ Y) (p : GenLoop (Fin (n+2)) X o) : GenLoop (Fin (n+2)) Y (f o) :=
  ⟨f.hom.comp p.val,fun z hz => congrArg f (p.property z hz)⟩

def onPi240 (f : X ⟶ Y) (o : X) (u : Group238 o n) : Group238 (f o) n :=
  Additive.ofMul (Quotient.map (post240 n (o := o) f)
    (fun _ _ h => ContinuousMap.HomotopicRel.comp_continuousMap h f.hom) u.toMul)

abbrev Conn240 (o : X) (m : ℕ) :=
  ∀ i : ℕ, i ≤ m → Subsingleton (HomotopyGroup.Pi (i+2) X o)

def hur240 (o : X) [SimplyConnectedSpace X] (h : Conn240 o n) :=
  (selectedV7239Hurewicz o n h).choose

theorem selectedV7240Rep (o : X) [SimplyConnectedSpace X] (h : Conn240 o n)
    (s : reduced236 o (n+2)) :
    hur240 n o h (deg238 s) = comparison236 (n+2) X (cl236 s) :=
  (selectedV7239Hurewicz o n h).choose_spec s

theorem selectedV7240Natural [SimplyConnectedSpace X] [SimplyConnectedSpace Y]
    (f : X ⟶ Y) (o : X) (h : Conn240 o n) (k : Conn240 (f o) n) (u : Group238 o (n+1)) :
    (functor236 (n+2)).map f (hur240 n o h u) =
      hur240 n (f o) k (onPi240 (n+1) f o u) := by
  obtain ⟨s,rfl⟩ := selectedV7238Onto o (n+1) u
  change _ = hur240 n (f o) k (deg238 (push240 (n+1) f s))
  rw [selectedV7240Rep,selectedV7240Rep,selectedV7240NaturalCell]

theorem selectedV7240Compose {Z : TopCat.{0}} (f : X ⟶ Y) (g : Y ⟶ Z) (o : X)
    (u : Group238 o n) : onPi240 n (f ≫ g) o u = onPi240 n g (f o) (onPi240 n f o u) := by
  obtain ⟨s,rfl⟩ := selectedV7238Onto o n u
  rfl
end Comparison

section Motion
variable {p : X}
def Motion240 (γ : Path o p) (s : reduced236 o (n+1)) (t : reduced236 p (n+1)) :=
  ∃ F : C(Cylinder231 (n+2),X), (∀ y, F (0,y) = s.val y) ∧ (∀ y, F (1,y) = t.val y) ∧
    ∀ i u y, F (u,face228 i y) = γ u

theorem selectedV7240Move (γ : Path o p) (s : reduced236 o (n+1)) :
    ∃ t : reduced236 p (n+1), Motion240 γ s t := by
  let E : C(Cylinder231 (n+1),X) := ⟨fun z => γ z.1,γ.continuous.comp continuous_fst⟩
  obtain ⟨F,a,b⟩ := selectedV7231Extend s.val (fun _ => E)
    (fun i y => γ.source.trans (DFunLike.congr_fun (s.property i) y).symm)
    (fun _ _ _ _ _ => rfl)
  exact ⟨⟨end234 F,fun i => ContinuousMap.ext fun y => (b i 1 y).trans γ.target⟩,F,a,fun _ => rfl,b⟩

theorem selectedV7240Motion (γ : Path o p) (s : reduced236 o (n+1)) (t : reduced236 p (n+1))
    (h : Motion240 γ s t) : cl236 s = cl236 t := by
  obtain ⟨F,a,b,c⟩ := h
  let G : C(Cylinder231 (n+2),X) := ⟨fun z => γ z.1,γ.continuous.comp continuous_fst⟩
  have e (i : Fin (n+3)) : wall239 F i = wall239 G i := ContinuousMap.ext fun z => c i z.1 z.2
  unfold cl236
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  refine ⟨prism239 G - prism239 F,?_⟩
  change boundary236 X (n+2) _ = (cell236 s).val - (cell236 t).val
  rw [map_sub,selectedV7239Prism F s.val t.val a b,selectedV7239Prism G
    (ContinuousMap.const _ o) (ContinuousMap.const _ p) (fun _ => γ.source) (fun _ => γ.target)]
  simp only [e,cell236,delta236]
  abel

variable [SimplyConnectedSpace X]
def transport240 (h : Conn240 o n) (k : Conn240 p n) :=
  (hur240 n o h).trans (hur240 n p k).symm

theorem selectedV7240Along (γ : Path o p) (h : Conn240 o n) (k : Conn240 p n)
    (u : Group238 o (n+1)) (v : Group238 p (n+1)) :
    (∃ s t, deg238 s = u ∧ deg238 t = v ∧ Motion240 γ s t) ↔ transport240 h k u = v := by
  have a (s : reduced236 o (n+2)) (t : reduced236 p (n+2)) (w : Motion240 γ s t) :
      transport240 h k (deg238 s) = deg238 t := by
    apply (hur240 n p k).injective
    change hur240 n p k ((hur240 n p k).symm (hur240 n o h (deg238 s))) = _
    rw [AddEquiv.apply_symm_apply,selectedV7240Rep,selectedV7240Rep,selectedV7240Motion γ s t w]
  constructor
  · rintro ⟨s,t,rfl,rfl,w⟩
    exact a s t w
  intro e
  obtain ⟨s,rfl⟩ := selectedV7238Onto o (n+1) u
  obtain ⟨t,w⟩ := selectedV7240Move γ s
  exact ⟨s,t,rfl,(a s t w).symm.trans e,w⟩

theorem selectedV7240Transport [SimplyConnectedSpace Y] (f : X ⟶ Y)
    (h : Conn240 o n) (k : Conn240 p n) (a : Conn240 (f o) n) (b : Conn240 (f p) n)
    (u : Group238 o (n+1)) :
    onPi240 (n+1) f p (transport240 h k u) = transport240 a b (onPi240 (n+1) f o u) := by
  apply (hur240 n (f p) b).injective
  rw [← selectedV7240Natural n f p k b]
  simp only [transport240,AddEquiv.trans_apply,AddEquiv.apply_symm_apply,selectedV7240Natural n f o h a]
end Motion


local notation "U" => target231
local notation "O" => base230
local notation "T" => tetra238
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply

section Fill
def slow240 (u t : I) := clip232 ((2-u.val)*t.val-(1-u.val))
theorem selectedV7240Clip (x : ℝ) (h : x ≤ 0) : clip232 x = 0 := by
  apply Subtype.ext
  change max 0 (min 1 x) = 0
  exact max_eq_left (le_trans (min_le_right _ _) h)

theorem selectedV7240Slow (u : I) : slow240 u 0 = 0 ∧ slow240 u 1 = 1 := by
  constructor
  · exact selectedV7240Clip _ (by change (2-u.val)*0-(1-u.val) ≤ 0; linarith [u.property.2])
  unfold slow240
  rw [show (1:I).val = 1 from rfl,show (2-u.val)*1-(1-u.val) = 1 by ring,selectedV7232Ends.2]

theorem selectedV7240Delay :
    ∃ g : C(Cylinder231 3,D 3), ∀ u t y, g (u,Cone y t) = Cone y (slow240 u t) := by
  let A := I × Cylinder231 2
  let f : C(A,Cylinder231 3) := ⟨fun z => (z.1,Cone z.2.2 z.2.1),
    continuous_fst.prodMk (selectedV7232Cone.comp
      ((continuous_snd.comp continuous_snd).prodMk (continuous_fst.comp continuous_snd)))⟩
  let g : C(A,D 3) := ⟨fun z => Cone z.2.2 (slow240 z.1 z.2.1),
    selectedV7232Cone.comp ((continuous_snd.comp continuous_snd).prodMk
      (selectedV7232Clip.comp (by fun_prop)))⟩
  have b : Function.Surjective f := by
    rintro ⟨u,p⟩
    obtain ⟨y,t,rfl⟩ := selectedV7232Onto p
    exact ⟨(u,t,y),rfl⟩
  obtain ⟨r,h⟩ := selectedV7231Descend (X := TopCat.of (D 3)) f b g (by
    rintro ⟨u,t,y⟩ ⟨v,s,x⟩ e
    change (u,Cone y t) = (v,Cone x s) at e
    obtain ⟨rfl,k⟩ := Prod.mk.inj e
    obtain ⟨rfl,w⟩ := selectedV7232Fibres y x t s k
    change Cone y (slow240 u t) = Cone x (slow240 u t)
    rcases w with rfl|rfl
    · rw [(selectedV7240Slow u).1,(selectedV7128Ends _).1,(selectedV7128Ends _).1]
    rfl)
  exact ⟨r,fun u t y => h (u,t,y)⟩

theorem selectedV7240Fill (w : Fin 5 → Sim231 U 3)
    (v : ∀ i : Fin 4, w i.succ (V 0) = O)
    (e : ∀ i j : Fin 4, i ≤ j → face231 (w j.succ) i = face231 (w i.castSucc) j) :
    ∃ q : Sim231 U 4, ∀ i, face231 q i = w i := by
  let L (i : Fin 4) : C(Cylinder231 2,U) := ⟨fun z => w i.succ (Cone z.2 (σ z.1)),
    (w i.succ).continuous.comp (selectedV7232Cone.comp
      (continuous_snd.prodMk (unitInterval.continuous_symm.comp continuous_fst)))⟩
  obtain ⟨H,l,r⟩ := selectedV7231Extend (w 0) L (by
    intro i p
    change w i.succ (Cone p (σ 0)) = _
    rw [unitInterval.symm_zero,(selectedV7128Ends p).2]
    exact DFunLike.congr_fun (e 0 i (Fin.zero_le i)) p) (by
    intro i j h t p
    change w j.succ.succ (Cone (Face i p) (σ t)) = w i.castSucc.succ (Cone (Face j p) (σ t))
    rw [selectedV7128Natural,selectedV7128Natural]
    exact DFunLike.congr_fun (e i.succ j.succ (Nat.succ_le_succ h)) _)
  let s : reduced236 (X := U) O 2 := ⟨end234 H,fun i => ContinuousMap.ext fun y => by
    change H (1,face228 i y) = O
    rw [r]
    change w i.succ (Cone y (σ 1)) = O
    rw [unitInterval.symm_one,(selectedV7128Ends _).1,v]⟩
  obtain ⟨K,a,b,c⟩ := selectedV7237CoverRelative (by decide : 3 ≤ 2+1) (point238 (X := U) O 2) s
  let p (z : Cylinder231 3) := if z.1.val ≤ 1/2 then K (clip232 (2*z.1.val),z.2)
    else H (σ (clip232 (2*z.1.val-1)),z.2)
  have cp : Continuous p := by
    unfold p
    apply continuous_if_le (continuous_subtype_val.comp continuous_fst) continuous_const
    · exact (K.continuous.comp ((selectedV7232Clip.comp
        (continuous_const.mul (continuous_subtype_val.comp continuous_fst))).prodMk continuous_snd)).continuousOn
    · exact (H.continuous.comp ((unitInterval.continuous_symm.comp (selectedV7232Clip.comp
        ((continuous_const.mul (continuous_subtype_val.comp continuous_fst)).sub continuous_const))).prodMk
        continuous_snd)).continuousOn
    intro z h
    change z.1.val = 1/2 at h
    rw [h,show (2:ℝ)*(1/2) = 1 by norm_num,sub_self,selectedV7232Ends.1,selectedV7232Ends.2,
      unitInterval.symm_zero,b]
    rfl
  have start (x : D 3) : p (0,x) = O := by
    simp only [p,show (0:I).val = 0 by rfl,mul_zero,selectedV7232Ends.1,if_pos (by norm_num : (0:ℝ) ≤ 1/2),a]
    rfl
  let F : C(Cylinder231 3,D 4) :=
    ⟨fun z => Cone z.2 z.1,selectedV7232Cone.comp (continuous_snd.prodMk continuous_fst)⟩
  have onto : Function.Surjective F := by
    intro y
    obtain ⟨x,t,rfl⟩ := selectedV7232Onto y
    exact ⟨(t,x),rfl⟩
  obtain ⟨q,k⟩ := selectedV7231Descend (X := U) F onto ⟨p,cp⟩ (by
    rintro ⟨t,y⟩ ⟨u,z⟩ h
    obtain ⟨rfl,m⟩ := selectedV7232Fibres y z t u h
    rcases m with rfl|rfl
    · exact (start y).trans (start z).symm
    rfl)
  obtain ⟨g,hg⟩ := selectedV7240Delay
  let W : Fin 5 → C(Cylinder231 3,U) := Fin.cons
    (⟨fun z => w 0 z.2,(w 0).continuous.comp continuous_snd⟩ : C(Cylinder231 3,U))
    (fun i => (w i.succ).comp g)
  have zero (t : I) (x : D 3) : W 0 (t,x) = w 0 x := rfl
  have succ (i : Fin 4) (t : I) (x : D 3) : W i.succ (t,x) = w i.succ (g (t,x)) := by
    rw [show W i.succ = (w i.succ).comp g from Fin.cons_succ _ _ _]; rfl
  have side (i : Fin 4) (t : I) (y : D 2) : W i.succ (t,Face 0 y) = w 0 (Face i y) := by
    rw [succ,← (selectedV7128Ends y).2,hg,(selectedV7240Slow t).2,(selectedV7128Ends y).2]
    exact DFunLike.congr_fun (e 0 i (Fin.zero_le i)) y
  obtain ⟨Q,_,d⟩ := selectedV7231Extend q W (by
    intro i x
    cases i using Fin.cases with
    | zero =>
      change w 0 x = q (Face 0 x)
      rw [← (selectedV7128Ends x).2]
      refine Eq.trans ?_ (k (1,x)).symm
      change w 0 x = p (1,x)
      simp only [p,show (1:I).val = 1 by rfl,if_neg (by norm_num : ¬(1:ℝ) ≤ 1/2),
        show (2:ℝ)*1-1 = 1 by norm_num,selectedV7232Ends.2,unitInterval.symm_one,l]
    | succ i =>
      obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
      change W i.succ (0,Cone y t) = q (Face i.succ (Cone y t))
      rw [succ,hg,← selectedV7128Natural]
      refine Eq.trans ?_ (k (t,face228 i y)).symm
      change w i.succ (Cone y (slow240 0 t)) = p (t,face228 i y)
      unfold p slow240
      simp only [show (0:I).val = 0 from rfl,sub_zero]
      split
      · rename_i ht
        rw [c,show clip232 (2*t.val-1) = 0 from selectedV7240Clip _ (by linarith),
          (selectedV7128Ends _).1,v]
      rw [r]
      change _ = w i.succ (Cone y (σ (σ (clip232 (2*t.val-1)))))
      simp) (by
    intro i j a' u x
    cases i using Fin.cases with
    | zero => exact side j u x
    | succ i =>
      cases j using Fin.cases with
      | zero => exact False.elim (Fin.succ_ne_zero i (le_antisymm a' (Fin.zero_le _)))
      | succ j =>
        obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
        change W j.succ.succ (u,Face i.succ (Cone y t)) =
          W i.castSucc.succ (u,Face j.succ (Cone y t))
        rw [succ,succ,← selectedV7128Natural,← selectedV7128Natural,hg,hg,
          selectedV7128Natural,selectedV7128Natural]
        exact DFunLike.congr_fun (e i.succ j.succ a') _)
  refine ⟨end234 Q,fun i => ContinuousMap.ext fun x => (d i 1 x).trans ?_⟩
  cases i using Fin.cases with
  | zero => rfl
  | succ i =>
    obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
    rw [succ,hg,show slow240 1 t = t by
      unfold slow240
      rw [show (1:I).val = 1 from rfl,sub_self,sub_zero,show (2:ℝ)-1 = 1 by norm_num,one_mul]
      exact Set.projIcc_val _ _]

def faces240 (a b c d e f : ℤ) : Fin 5 → Sim231 U 3 := ![tetra238 (d-b+a) (e-c+a) (f-c+b),tetra238 d e f,
    tetra238 b c f,tetra238 a c e,tetra238 a b d]

theorem selectedV7240Realize (a b c d e f : ℤ) :
    ∃ q : Sim231 U 4, ∀ i, face231 q i = faces240 a b c d e f i := by
  let w := faces240 a b c d e f
  have seam (i j : Fin 4) (h : i ≤ j) :
      face231 (w j.succ) i = face231 (w i.castSucc) j := by
    have l (x y z : ℤ) (r : Fin 4) : face231 (tetra238 x y z) r =
        (tile238 (labels238 x y z r)).val := (selectedV7238Tetra x y z).choose_spec r
    fin_cases i <;> fin_cases j
    · change face231 (tetra238 d e f) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 0
      rw [l,l]
      change (tile238 (f-e+d)).val = (tile238 (f-c+b-(e-c+a)+(d-b+a))).val
      rw [show f-c+b-(e-c+a)+(d-b+a) = f-e+d by ring]
    · change face231 (tetra238 b c f) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 1
      rw [l,l]
      rfl
    · change face231 (tetra238 a c e) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 2
      rw [l,l]
      rfl
    · change face231 (tetra238 a b d) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 3
      rw [l,l]
      rfl
    · exact False.elim ((by decide : ¬ (1 : Fin 4) ≤ 0) h)
    · change face231 (tetra238 b c f) 1 = face231 (tetra238 d e f) 1
      rw [l,l]
      rfl
    · change face231 (tetra238 a c e) 1 = face231 (tetra238 d e f) 2
      rw [l,l]
      rfl
    · change face231 (tetra238 a b d) 1 = face231 (tetra238 d e f) 3
      rw [l,l]
      rfl
    · exact False.elim ((by decide : ¬ (2 : Fin 4) ≤ 0) h)
    · exact False.elim ((by decide : ¬ (2 : Fin 4) ≤ 1) h)
    · change face231 (tetra238 a c e) 2 = face231 (tetra238 b c f) 2
      rw [l,l]
      rfl
    · change face231 (tetra238 a b d) 2 = face231 (tetra238 b c f) 3
      rw [l,l]
      rfl
    · exact False.elim ((by decide : ¬ (3 : Fin 4) ≤ 0) h)
    · exact False.elim ((by decide : ¬ (3 : Fin 4) ≤ 1) h)
    · exact False.elim ((by decide : ¬ (3 : Fin 4) ≤ 2) h)
    · change face231 (tetra238 a b d) 3 = face231 (tetra238 a c e) 3
      rw [l,l]
      rfl
  exact selectedV7240Fill w (by intro i; fin_cases i <;> exact selectedV7238Vertex _ _ _) seam

def four240 (a b c d e f : ℤ) := (selectedV7240Realize a b c d e f).choose
end Fill


section Cup
def cup240 (w : Sim231 X 2 → ℤ) (s : Sim231 X 4) :=
  w (face231 (face231 s 4) 3) * w (face231 (face231 s 0) 0)

local notation "δ₀" => SimplexCategory.δ
local notation "M₀" => _root_.stdSimplex.map
def tri240 (s : Sim231 X 5) (i : Fin 6) (j : Fin 5) (k : Fin 4) :=
  face231 (face231 (face231 s i) j) k

theorem selectedV7240Tri (s : Sim231 X 5) (i a : Fin 6) (j b : Fin 5) (k c : Fin 4)
    (h : ∀ x : Fin 3, i.succAbove (j.succAbove (k.succAbove x)) =
      a.succAbove (b.succAbove (c.succAbove x))) :
    tri240 s i j k = tri240 s a b c := by
  apply ContinuousMap.ext; intro y
  change s (M₀ (δ₀ i).toOrderHom (M₀ (δ₀ j).toOrderHom (M₀ (δ₀ k).toOrderHom y))) =
    s (M₀ (δ₀ a).toOrderHom (M₀ (δ₀ b).toOrderHom (M₀ (δ₀ c).toOrderHom y)))
  simp only [_root_.stdSimplex.map_comp_apply]
  congr 2
  exact funext h

theorem selectedV7240Cup (w : Sim231 X 2 → ℤ) (h : Closed233 w) (s : Sim231 X 5) :
    extend231 (cup240 w) (boundary236 X 4 (basis231 s)) = 0 := by
  have a := h (face231 (face231 s 5) 4)
  have b := h (face231 (face231 s 0) 0)
  change w (tri240 s 5 4 0) + w (tri240 s 5 4 2) = w (tri240 s 5 4 3) + w (tri240 s 5 4 1) at a
  change w (tri240 s 0 0 0) + w (tri240 s 0 0 2) = w (tri240 s 0 0 3) + w (tri240 s 0 0 1) at b
  simp only [boundary236,selectedV7231Basis,map_sum,map_zsmul]
  rw [Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_one]
  norm_num [zsmul_eq_mul]
  change w (tri240 s 0 4 3) * w (tri240 s 0 0 0) + (-(w (tri240 s 1 4 3) * w (tri240 s 1 0 0)) + (w (tri240 s 2 4 3) * w (tri240 s 2 0 0) + (-(w (tri240 s 3 4 3) * w (tri240 s 3 0 0)) + (w (tri240 s 4 4 3) * w (tri240 s 4 0 0) + (-(w (tri240 s 5 4 3) * w (tri240 s 5 0 0))))))) = 0
  rw [selectedV7240Tri s 0 5 4 4 3 0 (by decide)]
  rw [selectedV7240Tri s 1 5 4 4 3 1 (by decide)]
  rw [selectedV7240Tri s 1 0 0 0 0 0 (by decide)]
  rw [selectedV7240Tri s 2 5 4 4 3 2 (by decide)]
  rw [selectedV7240Tri s 2 0 0 0 0 0 (by decide)]
  rw [selectedV7240Tri s 3 5 4 4 3 3 (by decide)]
  rw [selectedV7240Tri s 3 0 0 0 0 1 (by decide)]
  rw [selectedV7240Tri s 4 5 4 4 3 3 (by decide)]
  rw [selectedV7240Tri s 4 0 0 0 0 2 (by decide)]
  rw [selectedV7240Tri s 5 0 0 0 0 3 (by decide)]
  linear_combination w (tri240 s 0 0 0) * a + w (tri240 s 5 4 3) * b

def Closed240 (w : Sim231 X 4 → ℤ) :=
  ∀ s, extend231 w (boundary236 X 4 (basis231 s)) = 0

def evaluate240 (w : Sim231 X 4 → ℤ) (h : Closed240 w) : H236 X 3 →+ ℤ :=
  QuotientAddGroup.lift (Bd236 X 3) ((extend231 w).comp (Cy236 X 3).subtype) (by
    intro c hc
    obtain ⟨u,hu⟩ := hc
    change boundary236 X 4 u = c.val at hu
    change extend231 w c.val = 0
    have e : (extend231 w).comp (boundary236 X 4) = 0 := by
      apply selectedV7231Ext
      exact h
    rw [← hu]
    exact DFunLike.congr_fun e u)

theorem selectedV7240Tag : Closed233 (X := U) tag238 := by
  intro s
  have e := (selectedV7238Reduce s).1
  dsimp only at e
  omega

theorem selectedV7240Tile (a : ℤ) : tag238 (tile238 a).val = a := by
  rw [tag238,selectedV7231Fix,selectedV7238Tile]

theorem selectedV7240Flip (a : ℤ) :
    tag238 (deck233.hom.comp (tile238 a).val) =
      tag238 (zeroRed231 (X := U) (deck233 O)).val - a := by
  have e := selectedV7233Sphere tag238 selectedV7240Tag (deck233 O) (push232 deck233 (tile238 a))
  rw [← selectedV7232NaturalCell,selectedV7233Anti,map_neg,
    selectedV7233Sphere,selectedV7240Tile] at e
  have k : tag238 (zeroRed231 (X := U) O).val = 0 := by
    rw [tag238,selectedV7231Fix,num238,selectedV7232Zero,map_zero]
  rw [k] at e
  change -(a-0) = tag238 (deck233.hom.comp (tile238 a).val) -
    tag238 (zeroRed231 (X := U) (deck233 O)).val at e
  omega

def sum240 (s : Sim231 U 4) :=
  cup240 tag238 s + cup240 tag238 (deck233.hom.comp s)

def lower240 (s : Sim231 X₀ 4) := sum240 (pick238 s)

theorem selectedV7240Lower (s : Sim231 U 4) : lower240 (down230.comp s) = sum240 s := by
  unfold lower240
  rcases selectedV7238Sheet (pick238 (down230.comp s)) s (selectedV7238Pick _) with e|e
  · rw [e]
  rw [e,sum240,sum240,show deck233.hom.comp (deck233.hom.comp s) = s from
    ContinuousMap.ext (fun x => selectedV7239Involution (s x)),add_comm]

theorem selectedV7240Push (f : C(X,Y)) (n : ℕ) (c : Ch231 X (n+1)) :
    boundary236 Y n (push236 f (n+1) c) = push236 f n (boundary236 X n c) := by
  have e : (boundary236 Y n).comp (push236 f (n+1)) = (push236 f n).comp (boundary236 X n) := by
    apply selectedV7231Ext; intro s
    simp only [AddMonoidHom.comp_apply,push236,boundary236,selectedV7231Basis,map_sum,map_zsmul]
    rfl
  exact DFunLike.congr_fun e c

local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)
local notation "sw" => (fun i : ℕ => push236 (X := U) (Y := U) deck233.hom i)
local notation "ev" => (extend231 (X := U) (cup240 tag238))

theorem selectedV7240Trace (c : C233 4) :
    extend231 lower240 (dn 4 c) = ev c + ev (sw 4 c) := by
  have e : (extend231 lower240).comp (dn 4) = ev + (ev).comp (sw 4) := by
    apply selectedV7231Ext; intro s
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.add_apply,push236,selectedV7231Basis,selectedV7240Lower]
    rfl
  exact DFunLike.congr_fun e c

theorem selectedV7240Closed : Closed240 (X := X₀) lower240 := by
  intro s
  let t := pick238 s
  have k : dn 5 (B t) = basis231 s := by
    change push236 (X := U) (Y := X₀) down230 5 (B (pick238 s)) = _
    rw [push236,selectedV7231Basis,selectedV7238Pick]
  rw [← k,selectedV7240Push,selectedV7240Trace,← selectedV7240Push,
    selectedV7240Cup _ selectedV7240Tag,push236,selectedV7231Basis,selectedV7240Cup _ selectedV7240Tag,add_zero]

theorem selectedV7240Boundary (a b c d e f : ℤ) :
    boundary236 U 3 (B (four240 a b c d e f)) =
      B (T (d-b+a) (e-c+a) (f-c+b)) + B (T b c f) + B (T a b d) -
      (B (T d e f) + B (T a c e)) := by
  rw [selectedV7236Four,dFour235,selectedV7231Basis]
  simp only [four240,(selectedV7240Realize a b c d e f).choose_spec]
  rfl

theorem selectedV7240Value (a b c d e f : ℤ) :
    cup240 tag238 (four240 a b c d e f) = a * (f-e+d) ∧
    cup240 tag238 (deck233.hom.comp (four240 a b c d e f)) =
      let k := tag238 (zeroRed231 (X := U) (deck233 O)).val
      (k-a)*(k-(f-e+d)) := by
  let q := four240 a b c d e f
  have l : face231 (face231 q 4) 3 = (tile238 a).val := by
    unfold q four240
    rw [(selectedV7240Realize a b c d e f).choose_spec]
    exact (selectedV7238Tetra a b d).choose_spec 3
  have r : face231 (face231 q 0) 0 = (tile238 (f-e+d)).val := by
    unfold q four240
    rw [(selectedV7240Realize a b c d e f).choose_spec]
    change face231 (T (d-b+a) (e-c+a) (f-c+b)) 0 = _
    rw [tetra238,(selectedV7238Tetra _ _ _).choose_spec]
    change (tile238 (f-c+b-(e-c+a)+(d-b+a))).val = _
    rw [show f-c+b-(e-c+a)+(d-b+a) = f-e+d by ring]
  constructor
  · change tag238 (face231 (face231 q 4) 3) * tag238 (face231 (face231 q 0) 0) = _
    rw [l,r,selectedV7240Tile,selectedV7240Tile]
  change tag238 (deck233.hom.comp (face231 (face231 q 4) 3)) *
    tag238 (deck233.hom.comp (face231 (face231 q 0) 0)) = _
  rw [l,r,selectedV7240Flip,selectedV7240Flip]

def generator240 : C233 4 :=
  B (four240 0 1 0 1 1 0) - B (four240 0 1 0 1 1 1) -
  B (four240 1 0 0 0 0 0) + B (four240 1 0 0 0 1 1) +
  B (four240 1 1 0 0 0 1) - B (four240 1 1 0 1 1 0)

theorem selectedV7240Cycle : boundary236 U 3 generator240 = 0 := by
  simp only [generator240,map_sub,map_add,selectedV7240Boundary]
  norm_num
  abel

theorem selectedV7240Unit : ev generator240 = 1 := by
  simp only [generator240,map_add,map_sub,selectedV7231Basis,(selectedV7240Value _ _ _ _ _ _).1]
  norm_num

theorem selectedV7240Double : extend231 lower240 (dn 4 generator240) = 2 := by
  rw [selectedV7240Trace,selectedV7240Unit]
  simp only [generator240,map_sub,map_add,push236,selectedV7231Basis,(selectedV7240Value _ _ _ _ _ _).2]
  ring

def up240 : Cy236 U 3 := ⟨generator240,selectedV7240Cycle⟩
def down240 : Cy236 X₀ 3 := ⟨dn 4 generator240,by
  change boundary236 X₀ 3 _ = 0
  rw [selectedV7240Push,selectedV7240Cycle,map_zero]⟩
def period240 (w : Sim231 X 4 → ℤ) (h : Closed240 w) : (functor236 3).obj X →+ ℤ :=
  (evaluate240 w h).comp (comparison236 3 X).symm.toAddMonoidHom

theorem selectedV7240Period (w : Sim231 X 4 → ℤ) (h : Closed240 w) (z : Cy236 X 3) :
    period240 w h (comparison236 3 X (QuotientAddGroup.mk z)) = extend231 w z.val := by
  change evaluate240 w h ((comparison236 3 X).symm (comparison236 3 X _)) = _
  rw [AddEquiv.symm_apply_apply]; rfl

def classUp240 := comparison236 3 U (QuotientAddGroup.mk up240)
def classDown240 := comparison236 3 X₀ (QuotientAddGroup.mk down240)
def testUp240 := period240 (X := U) (cup240 tag238) (selectedV7240Cup _ selectedV7240Tag)
def testDown240 := period240 (X := X₀) lower240 selectedV7240Closed

theorem selectedV7240Integral :
    testUp240 classUp240 = 1 ∧ testDown240 classDown240 = 2 := by
  unfold testUp240 classUp240 testDown240 classDown240
  rw [selectedV7240Period,selectedV7240Period]
  exact ⟨selectedV7240Unit,selectedV7240Double⟩

theorem selectedV7240Infinite :
    Function.Injective (fun k : ℤ => k • classUp240) ∧
    Function.Injective (fun k : ℤ => k • classDown240) := by
  constructor
  · intro i j h
    have e := congrArg testUp240 h
    simp only [map_zsmul,selectedV7240Integral.1,zsmul_eq_mul,Int.cast_id,mul_one] at e
    exact e
  intro i j h
  have e := congrArg testDown240 h
  simp only [map_zsmul,selectedV7240Integral.2,zsmul_eq_mul,Int.cast_id] at e
  omega
end Cup


section Obstruction
abbrev Dual240 := H231 U →+ ℤ
def restriction240 : (TwH233 →+ ℤ) →+ Dual240 where
  toFun b := b.comp local233
  map_zero' := rfl
  map_add' _ _ := rfl

def obstruction240 : Dual240 →+ H3₇ where
  toFun a := a (number234.symm 1) • postnikov207
  map_zero' := zero_smul _ _
  map_add' _ _ := add_zsmul _ _ _

theorem selectedV7240Primitive : obstruction240 number234.toAddMonoidHom = postnikov207 := by
  change number234 (number234.symm 1) • postnikov207 = _
  rw [AddEquiv.apply_symm_apply,one_zsmul]

theorem selectedV7240Dual (a : Dual240) (y : H231 U) :
    a y = number234 y * a (number234.symm 1) := by
  have h : number234 y • number234.symm 1 = y := by
    apply number234.injective
    rw [map_zsmul,AddEquiv.apply_symm_apply,zsmul_eq_mul,mul_one,Int.cast_id]
  exact (congrArg a h.symm).trans ((map_zsmul a _ _).trans (zsmul_eq_mul _ _))

theorem selectedV7240Parity (a : Dual240) :
    obstruction240 a = 0 ↔ ∃ k : ℤ, a (number234.symm 1) = 2*k := by
  have h := selectedV7238Period (twisted235.symm (a (number234.symm 1)))
  rw [selectedV7236Even,AddEquiv.apply_symm_apply] at h
  unfold residue238 at h
  change twisted235 (twisted235.symm (a (number234.symm 1))) • postnikov207 = 0 ↔ _ at h
  rw [AddEquiv.apply_symm_apply] at h
  exact h

theorem selectedV7240Exact : obstruction240.ker = restriction240.range := by
  ext a
  change obstruction240 a = 0 ↔ ∃ b, restriction240 b = a
  rw [selectedV7240Parity]
  constructor
  · rintro ⟨k,h⟩
    refine ⟨k • twisted235.toAddMonoidHom,?_⟩
    apply AddMonoidHom.ext; intro y
    change k • number234 (tr234 (local233 y)) = a y
    rw [selectedV7234Trace,map_add,zsmul_eq_mul,Int.cast_id,selectedV7240Dual a y,h]
    ring
  rintro ⟨b,rfl⟩
  refine ⟨b (twisted235.symm 1),?_⟩
  change b (local233 (number234.symm 1)) = _
  rw [selectedV7236Period b]
  change number234 (tr234 (local233 (number234.symm 1))) * _ = _
  rw [selectedV7234Trace,map_add,AddEquiv.apply_symm_apply]
  norm_num

theorem selectedV7240Onto : Function.Surjective obstruction240 := by
  intro z
  rcases selectedV7238Dichotomy z with rfl|rfl
  · exact ⟨0,map_zero _⟩
  exact ⟨_,selectedV7240Primitive⟩

def quotient240 : (Dual240 ⧸ obstruction240.ker) ≃+ H3₇ :=
  QuotientAddGroup.quotientKerEquivOfSurjective obstruction240 selectedV7240Onto

theorem selectedV7240Characterize (d : Dual240 →+ H3₇)
    (h : d.ker = restriction240.range) : d = obstruction240 := by
  have e : d.ker = obstruction240.ker := h.trans selectedV7240Exact.symm
  apply AddMonoidHom.ext; intro a
  have k : d a = 0 ↔ obstruction240 a = 0 := by
    change a ∈ d.ker ↔ a ∈ obstruction240.ker
    rw [e]
  rcases selectedV7238Dichotomy (d a) with l|l
  · exact l.trans (k.mp l).symm
  rcases selectedV7238Dichotomy (obstruction240 a) with r|r
  · exact False.elim (selectedV7207Order.1 (l.symm.trans (k.mpr r)))
  exact l.trans r.symm
end Obstruction



section Pentagon
local notation "Z" => (SSet.toTop.obj K208)
local notation "W" => C(Z,Z)
local notation "D₉" => deck233.hom
local notation "F" => flip238
local notation "J₄" => (Fin 3 → I)

def fourfold240 : W := flip238.comp (flip238.comp (flip238.comp F))
def cube240 : C(J₄,W) := ⟨fun t =>
  (red209.comp D₉).comp ((bridge239 (t 0)).comp (deck233.hom.comp
    ((bridge239 (t 1)).comp (deck233.hom.comp ((bridge239 (t 2)).comp (deck233.hom.comp inc209)))))),by
  apply ContinuousMap.continuous_of_continuous_uncurry
  have step (i : Fin 3) (g : J₄ × Z → Cover230) (c : Continuous g) :
      Continuous (fun x : J₄ × Z => D₉ (bridge239 (x.1 i) (g x))) :=
    deck233.hom.continuous.comp (selectedV7239Bridge.comp
      (((continuous_apply i).comp continuous_fst).prodMk c))
  exact red209.continuous.comp (step 0 _ (step 1 _ (step 2 _
    ((deck233.hom.comp inc209).continuous.comp continuous_snd))))⟩

theorem selectedV7240Top : cube240 (fun _ => 1) = fourfold240 := by
  apply ContinuousMap.ext; intro x
  change red209 (D₉ (bridge239 1 (D₉ (bridge239 1 (D₉ (bridge239 1 (D₉ (inc209 x)))))))) = _
  rw [Path.target]; rfl

theorem selectedV7240Bottom : cube240 (fun _ => 0) = ContinuousMap.id Z := by
  apply ContinuousMap.ext; intro x
  change red209 (D₉ (bridge239 0 (D₉ (bridge239 0 (D₉ (bridge239 0 (D₉ (inc209 x)))))))) = _
  rw [Path.source]
  change red209 (D₉ (D₉ (D₉ (D₉ (inc209 x))))) = x
  rw [selectedV7239Involution,selectedV7239Involution,selectedV7209Retract]

theorem selectedV7240Outer (t : I) :
    cube240 ![t,1,1] = (square239 t).comp (flip238.comp F) ∧
    cube240 ![1,t,1] = flip238.comp ((square239 t).comp F) ∧
    cube240 ![1,1,t] = (flip238.comp F).comp (square239 t) := by
  have h (a b c : I) : cube240 ![a,b,c] =
      (red209.comp D₉).comp ((bridge239 a).comp (deck233.hom.comp
        ((bridge239 b).comp (deck233.hom.comp ((bridge239 c).comp (deck233.hom.comp inc209)))))) := rfl
  rw [h,h,h,Path.target]
  exact ⟨rfl,rfl,rfl⟩

theorem selectedV7240Four :
    ((tripleLeft239.map pre239.continuous).Homotopic (tripleRight239.map pre239.continuous)) ∧
    ((tripleLeft239.map post239.continuous).Homotopic (tripleRight239.map post239.continuous)) :=
  ⟨selectedV7239Coherence.map pre239,selectedV7239Coherence.map post239⟩

def time240 (r t : I) := clip232 (1+2*r.val-3*t.val)
theorem selectedV7240Times (r : I) : time240 r 0 = 1 ∧ time240 r 1 = 0 := by
  constructor
  · apply Subtype.ext
    change max 0 (min 1 (1+2*r.val-3*0)) = (1:ℝ)
    rw [min_eq_left (by linarith [r.property.1]),max_eq_right zero_le_one]
  exact selectedV7240Clip _ (by change 1+2*r.val-3*1 ≤ 0; linarith [r.property.2])

def schedule240 (r : J₄) : Path fourfold240 (ContinuousMap.id Z) where
  toFun t := cube240 (fun i => time240 (r i) t)
  continuous_toFun := cube240.continuous.comp (continuous_pi fun i =>
    selectedV7232Clip.comp (by fun_prop))
  source' := by simp only [selectedV7240Times,selectedV7240Top]
  target' := by simp only [selectedV7240Times,selectedV7240Bottom]

def family240 : C(J₄,Path fourfold240 (ContinuousMap.id Z)) :=
  ⟨schedule240,Path.continuous_uncurry_iff.mp (show Continuous
    (fun x : J₄ × I => cube240 (fun i => time240 (x.1 i) x.2)) from
      cube240.continuous.comp (continuous_pi fun i => selectedV7232Clip.comp (by fun_prop)))⟩

def segment240 (a b : J₄) : Path a b where
  toFun t i := clip232 ((1-t.val)*(a i).val+t.val*(b i).val)
  continuous_toFun := continuous_pi fun i => selectedV7232Clip.comp (by fun_prop)
  source' := by
    funext i
    simp only [show (0:I).val = 0 from rfl,sub_zero,one_mul,zero_mul,add_zero]
    exact Set.projIcc_val _ _
  target' := by
    funext i
    simp only [show (1:I).val = 1 from rfl,sub_self,zero_mul,one_mul,zero_add]
    exact Set.projIcc_val _ _

def rotate240 (a b : J₄) : Path (family240 a) (family240 b) :=
  (segment240 a b).map family240.continuous

theorem selectedV7240Pentagon (a b c d e : J₄) :
    ((rotate240 a b).trans (rotate240 b c)).Homotopic
      ((rotate240 a d).trans ((rotate240 d e).trans (rotate240 e c))) := by
  have contract (p q : Path a c) : p.Homotopic q := by
    refine ⟨{ toFun := fun z => segment240 (p z.2) (q z.2) z.1
              continuous_toFun := ?_
              map_zero_left := fun t => (segment240 (p t) (q t)).source
              map_one_left := fun t => (segment240 (p t) (q t)).target
              prop' := ?_ }⟩
    · change Continuous (fun z : I × I => fun i => clip232
        ((1-z.1.val)*(p z.2 i).val+z.1.val*(q z.2 i).val))
      exact continuous_pi fun i => selectedV7232Clip.comp (by fun_prop)
    intro t u h
    have k : q u = p u := by
      rcases h with rfl|rfl
      · rw [Path.source,Path.source]
      rw [Path.target,Path.target]
    funext i
    change clip232 ((1-t.val)*(p u i).val+t.val*(q u i).val) = p u i
    rw [k,show (1-t.val)*(p u i).val+t.val*(p u i).val = (p u i).val by ring]
    exact Set.projIcc_val _ _
  have h := (contract
    ((segment240 a b).trans (segment240 b c))
    ((segment240 a d).trans ((segment240 d e).trans (segment240 e c)))).map family240
  rw [Path.map_trans,Path.map_trans,Path.map_trans] at h
  exact h

/-- Split times for (((ab)c)d), (ab)(cd), a(b(cd)), (a(bc))d, a((bc)d). -/
theorem selectedV7240Trees :
    let m := clip232 (1/2)
    let a : J₄ := ![0,m,1]
    let b : J₄ := ![0,1,0]
    let c : J₄ := ![1,m,0]
    let d : J₄ := ![m,0,1]
    let e : J₄ := ![1,0,m]
    ((rotate240 a b).trans (rotate240 b c)).Homotopic
      ((rotate240 a d).trans ((rotate240 d e).trans (rotate240 e c))) :=
  selectedV7240Pentagon _ _ _ _ _
end Pentagon


section Descent
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)
local notation "d₂" => (dTwo231 U)
local notation "d₃" => (dThree231 U)
local notation "d₄" => (dFour235 U)

theorem selectedV7240Fixed (c : C233 n) (h : swap233 n c = c) :
    norm235 n (half238 n c) = c := by
  have e := selectedV7238Half c
  rw [h] at e
  exact (eq_sub_iff_add_eq.mp e)

theorem selectedV7240NormZero (c : C233 n) (h : norm235 n c = 0) :
    c = half238 n c - swap233 n (half238 n c) := by
  have k : swap233 n c = -c := by rw [eq_neg_iff_add_eq_zero,add_comm]; exact h
  have e := selectedV7238Half c
  rw [k,map_neg] at e
  calc
    c = -(-c - swap233 n (half238 n c)) - swap233 n (half238 n c) := by abel
    _ = _ := by rw [← e,neg_neg]

theorem selectedV7240First (c : C233 1) (h : norm235 1 c = 0) (a : bd235 c = 0) :
    ∃ y : C233 2, d₂ (y - swap233 2 y) = c := by
  let e := half238 1 c
  have k : c = e - swap233 1 e := selectedV7240NormZero c h
  rw [k,map_sub,selectedV7235Commute] at a
  let v := half238 0 (bd235 e)
  have b : norm235 0 v = bd235 e := selectedV7240Fixed _ (sub_eq_zero.mp a).symm
  have r : aug235 (bd235 e) = 0 := by
    have m : aug235.comp bd235 = 0 := by
      apply selectedV7231Ext; intro s
      simp only [AddMonoidHom.comp_apply,bd235,selectedV7231Basis,map_sub,aug235,
        sub_self,AddMonoidHom.zero_apply]
    exact DFunLike.congr_fun m e
  have j : aug235.comp (swap233 0) = aug235 := by
    apply selectedV7231Ext; intro s
    simp only [AddMonoidHom.comp_apply,swap233,selectedV7231Basis,aug235]
  have z : aug235 v = 0 := by
    rw [← b,norm235,map_add,show aug235 (swap233 0 v) = aug235 v from DFunLike.congr_fun j v] at r
    omega
  let t := e + norm235 1 (join235 v)
  have u : bd235 t = 0 := by
    unfold t
    rw [norm235,map_add,map_add,selectedV7235Commute,selectedV7235Join,z,zero_smul,zero_sub,map_neg,← b]
    unfold norm235
    abel
  refine ⟨fill235 t,?_⟩
  have l : d₂ (swap233 2 (fill235 t)) = swap233 1 (d₂ (fill235 t)) :=
    DFunLike.congr_fun selectedV7233Two _
  rw [map_sub,l,selectedV7235Fill t u,k]
  unfold t norm235
  rw [map_add,map_add,selectedV7235Swap]
  abel

theorem selectedV7240Second (z : C233 2) (h : d₂ z = 0) :
    ∃ b : C233 3, d₃ (norm235 3 b) = norm235 2 z := by
  let c : Z231 U := ⟨z,h⟩
  obtain ⟨x,e⟩ := selectedV7235IndexOne.2 (QuotientAddGroup.mk c)
  obtain ⟨w,rfl⟩ := QuotientAddGroup.mk'_surjective
    (d3tw233.range.comap d2tw233.ker.subtype) x
  have l : (QuotientAddGroup.mk c : H231 U) = QuotientAddGroup.mk (back234 w) := e.symm
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff] at l
  obtain ⟨b,hb⟩ := l
  change d₃ b = z - transfer234 2 w.val at hb
  refine ⟨b,?_⟩
  have k : d₃ (swap233 3 b) = swap233 2 (d₃ b) := DFunLike.congr_fun selectedV7233Three b
  have m : norm235 2 (transfer234 2 w.val) = 0 :=
    selectedV7238Norm _ (selectedV7238Vanish _)
  rw [norm235,map_add,k,hb,map_sub]
  unfold norm235 at m ⊢
  rw [sub_add_sub_comm,m,sub_zero]

theorem selectedV7240Invariant (z : C233 2) (h : d₂ z = 0) (a : swap233 2 z = z) :
    ∃ b : C233 3, d₃ (norm235 3 b) = z := by
  let y := half238 2 z
  have e : norm235 2 y = z := selectedV7240Fixed z a
  have k : norm235 1 (d₂ y) = 0 := by
    rw [← e,norm235,map_add,show d₂ (swap233 2 y) = swap233 1 (d₂ y) from
      DFunLike.congr_fun selectedV7233Two y] at h
    exact h
  obtain ⟨w,r⟩ := selectedV7240First _ k (selectedV7235Zero y)
  obtain ⟨b,hb⟩ := selectedV7240Second (y - (w - swap233 2 w)) (by rw [map_sub,r,sub_self])
  refine ⟨b,hb.trans ?_⟩
  rw [← e]
  unfold norm235
  rw [map_sub,map_sub,selectedV7235Swap]
  abel

theorem selectedV7240AntiThird (c : C233 3) (h : d₃ c = 0) (a : norm235 3 c = 0) :
    ∃ y : C233 4, d₄ (y - swap233 4 y) = c := by
  let e := half238 3 c
  have k : c = e - swap233 3 e := selectedV7240NormZero c a
  rw [k,map_sub,show d₃ (swap233 3 e) = swap233 2 (d₃ e) from
    DFunLike.congr_fun selectedV7233Three e] at h
  obtain ⟨b,hb⟩ := selectedV7240Invariant (d₃ e) (selectedV7231Complex e) (sub_eq_zero.mp h).symm
  obtain ⟨y,r⟩ := selectedV7238Up (e - norm235 3 b) (by rw [map_sub,hb,sub_self])
  have m : d₄ (swap233 4 y) = swap233 3 (d₄ y) :=
    selectedV7236Push (X := U) (Y := U) deck233.hom y
  refine ⟨y,?_⟩
  rw [map_sub,m,r,k]
  unfold norm235
  rw [map_sub,map_add,selectedV7235Swap]
  abel

theorem selectedV7240Surject (z : Cy236 X₀ 3) :
    ∃ u : Cy236 U 3, dn 4 u.val = z.val := by
  let c := lift238 4 z.val
  have h : dn 3 (d₄ c) = 0 := by
    rw [← selectedV7236Push,show dn 4 c = z.val from selectedV7238Lift _,
      ← selectedV7236Four]
    exact z.property
  have a : d₃ (d₄ c) = 0 := by
    rw [← selectedV7236Four,← selectedV7236Three,selectedV7236Complex]
  obtain ⟨b,hb⟩ := selectedV7240AntiThird (d₄ c) a (selectedV7238Norm _ h)
  refine ⟨⟨c - (b - swap233 4 b),?_⟩,?_⟩
  · change boundary236 U 3 _ = 0
    rw [selectedV7236Four,map_sub,hb,sub_self]
  change dn 4 (c - (b - swap233 4 b)) = _
  have k : dn 4 (b - swap233 4 b) = 0 := selectedV7238Vanish (proj233 4 b)
  rw [map_sub,k,sub_zero]
  exact selectedV7238Lift _


def projection240 : U ⟶ X₀ := TopCat.ofHom down230

theorem selectedV7240Project (u : Cy236 U 3) (z : Cy236 X₀ 3) (h : dn 4 u.val = z.val) :
    (functor236 3).map projection240 (comparison236 3 U (QuotientAddGroup.mk u)) =
      comparison236 3 X₀ (QuotientAddGroup.mk z) := by
  have k (c : C233 4) : (chain232 projection240).f 4 (send231 U 4 c) = send231 X₀ 4 (dn 4 c) := by
    let L : C233 4 →+ (K231 X₀).X 4 :=
      ((chain232 projection240).f 4).hom.toAddMonoidHom.comp (send231 U 4)
    have e : L = (send231 X₀ 4).comp (dn 4) := by
      apply selectedV7231Ext; intro s
      change (chain232 projection240).f 4 (send231 U 4 (B s)) = send231 X₀ 4 (push236 (X := U) (Y := X₀) down230 4 (B s))
      rw [push236,selectedV7231Basis,send231,send231,selectedV7231Basis,selectedV7231Basis,
        selectedV7232Map projection240 s]
      rfl
    exact DFunLike.congr_fun e c
  have a : cyclesMap (chain232 projection240) 4 (cyc240 2 U (cycles236 3 U u)) =
      cyc240 2 X₀ (cycles236 3 X₀ z) := by
    apply (ModuleCat.mono_iff_injective ((K231 X₀).iCycles 4)).mp inferInstance
    rw [← ModuleCat.comp_apply,cyclesMap_i,ModuleCat.comp_apply,
      selectedV7240Inclusion,selectedV7240Inclusion,k,h]
  change homologyMap (chain232 projection240) 4 (comparison236 3 U (QuotientAddGroup.mk u)) = _
  rw [← selectedV7240Projection 2,← ModuleCat.comp_apply,homologyπ_naturality,
    ModuleCat.comp_apply,a,selectedV7240Projection 2]

theorem selectedV7240OntoFourth : Function.Surjective ((functor236 3).map projection240) := by
  intro x
  obtain ⟨y,rfl⟩ := (comparison236 3 X₀).surjective x
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 X₀ 3) y
  obtain ⟨u,h⟩ := selectedV7240Surject z
  exact ⟨_,selectedV7240Project u z h⟩

theorem selectedV7240Image : (functor236 3).map projection240 classUp240 = classDown240 :=
  selectedV7240Project up240 down240 rfl

theorem selectedV7240Cyclic (h : ∃ g : (functor236 3).obj U, ∀ x, ∃ k : ℤ, k • g = x) :
    Function.Bijective (fun k : ℤ => k • classUp240) ∧
    Function.Bijective (fun k : ℤ => k • classDown240) := by
  obtain ⟨g,a⟩ := h
  obtain ⟨k,b⟩ := a classUp240
  have e := congrArg testUp240 b
  rw [map_zsmul,zsmul_eq_mul,Int.cast_id,selectedV7240Integral.1] at e
  have s : Function.Surjective (fun k : ℤ => k • classUp240) := by
    intro x
    obtain ⟨m,rfl⟩ := a x
    refine ⟨m * testUp240 g,?_⟩
    change (m * testUp240 g) • classUp240 = _
    rw [← b,← mul_smul,mul_assoc,mul_comm (testUp240 g),e,mul_one]
  refine ⟨⟨selectedV7240Infinite.1,s⟩,selectedV7240Infinite.2,?_⟩
  intro x
  obtain ⟨y,rfl⟩ := selectedV7240OntoFourth x
  obtain ⟨m,rfl⟩ := s y
  exact ⟨m,by rw [map_zsmul,selectedV7240Image]⟩
end Descent


section Primitive
local notation "d₂" => (dTwo231 U)
local notation "d₃" => (dThree231 U)
local notation "w₂" => (extend231 (X := U) tag238)
def conjugate240 (s : Sim231 U 2) := tag238 (deck233.hom.comp s)
def correction240 (c : C233 1) := (w₂) (norm235 2 (fill235 c))
def edge240 (s : Sim231 U 1) := correction240 (B s)

theorem selectedV7240Correct (s : Sim231 U 2) :
    edge240 (face231 s 2) + edge240 (face231 s 0) - edge240 (face231 s 1) =
      tag238 s + conjugate240 s := by
  let c := B s
  let z := c - fill235 (d₂ c)
  have h : d₂ z = 0 := by
    unfold z
    rw [map_sub,selectedV7235Fill _ (selectedV7235Zero _),sub_self]
  obtain ⟨b,k⟩ := selectedV7240Second z h
  have a : (w₂) (norm235 2 z) = 0 := by
    rw [← k]
    exact DFunLike.congr_fun ((selectedV7233Closed _).mp selectedV7240Tag) _
  have l : norm235 2 z = norm235 2 c - norm235 2 (fill235 (d₂ c)) := by
    unfold z norm235; rw [map_sub]; abel
  rw [l,map_sub] at a
  have e := (sub_eq_zero.mp a).symm
  have r : d₂ c = B (face231 s 2) + B (face231 s 0) - B (face231 s 1) := selectedV7231Basis _ _
  rw [r,map_sub,map_add] at e
  have p : (w₂) (norm235 2 c) = tag238 s + conjugate240 s := by
    unfold c norm235
    rw [map_add,swap233,selectedV7231Basis,selectedV7231Basis,selectedV7231Basis]
    rfl
  rw [p] at e
  unfold edge240 correction240 norm235
  unfold norm235 at e
  simp only [map_sub,map_add] at e ⊢
  rw [← e]
  abel

theorem selectedV7240Conjugate : Closed233 (X := U) conjugate240 :=
  fun s => selectedV7240Tag (deck233.hom.comp s)

def adjust240 (s : Sim231 U 3) :=
  edge240 (face231 (face231 s 3) 2) * conjugate240 (face231 s 0) -
    tag238 (face231 s 3) * edge240 (face231 (face231 s 0) 0)

local notation "δ₀" => SimplexCategory.δ
local notation "M₀" => _root_.stdSimplex.map
def edgeAt240 (s : Sim231 X 4) (i : Fin 5) (j : Fin 4) (k : Fin 3) :=
  face231 (face231 (face231 s i) j) k

theorem selectedV7240Edge (s : Sim231 X 4) (i a : Fin 5) (j b : Fin 4) (k c : Fin 3)
    (h : ∀ x : Fin 2, i.succAbove (j.succAbove (k.succAbove x)) =
      a.succAbove (b.succAbove (c.succAbove x))) :
    edgeAt240 s i j k = edgeAt240 s a b c := by
  apply ContinuousMap.ext; intro y
  change s (M₀ (δ₀ i).toOrderHom (M₀ (δ₀ j).toOrderHom (M₀ (δ₀ k).toOrderHom y))) =
    s (M₀ (δ₀ a).toOrderHom (M₀ (δ₀ b).toOrderHom (M₀ (δ₀ c).toOrderHom y)))
  simp only [_root_.stdSimplex.map_comp_apply]
  congr 2
  exact funext h


theorem selectedV7240Pair (s : Sim231 U 4) (i a : Fin 5) (j b : Fin 4)
    (h : ∀ x : Fin 3, i.succAbove (j.succAbove x) = a.succAbove (b.succAbove x)) :
    face231 (face231 s i) j = face231 (face231 s a) b := by
  apply ContinuousMap.ext; intro y
  change s (M₀ (δ₀ i).toOrderHom (M₀ (δ₀ j).toOrderHom y)) =
    s (M₀ (δ₀ a).toOrderHom (M₀ (δ₀ b).toOrderHom y))
  simp only [_root_.stdSimplex.map_comp_apply]
  congr 2
  exact funext h

theorem selectedV7240Leibniz (s : Sim231 U 4) :
    extend231 adjust240 (boundary236 U 3 (B s)) =
      cup240 conjugate240 s - cup240 tag238 s := by
  have a := selectedV7240Correct (face231 (face231 s 4) 3)
  have b := selectedV7240Correct (face231 (face231 s 0) 0)
  have c := selectedV7240Conjugate (face231 s 0)
  have d := selectedV7240Tag (face231 s 4)
  rw [selectedV7236Four,dFour235,selectedV7231Basis]
  simp only [map_sub,map_add,selectedV7231Basis,adjust240,cup240]
  rw [show face231 (face231 (face231 s 0) 3) 2 = face231 (face231 (face231 s 4) 3) 0 from selectedV7240Edge s 0 4 3 3 2 0 (by decide)]
  rw [show face231 (face231 (face231 s 0) 0) 0 = face231 (face231 (face231 s 2) 1) 0 from selectedV7240Edge s 0 2 0 1 0 0 (by decide)]
  rw [show face231 (face231 (face231 s 1) 3) 2 = face231 (face231 (face231 s 4) 3) 1 from selectedV7240Edge s 1 4 3 3 2 1 (by decide)]
  rw [show face231 (face231 (face231 s 1) 0) 0 = face231 (face231 (face231 s 2) 1) 0 from selectedV7240Edge s 1 2 0 1 0 0 (by decide)]
  rw [show face231 (face231 (face231 s 2) 3) 2 = face231 (face231 (face231 s 4) 3) 2 from selectedV7240Edge s 2 4 3 3 2 2 (by decide)]
  rw [show face231 (face231 (face231 s 2) 0) 0 = face231 (face231 (face231 s 2) 1) 0 from selectedV7240Edge s 2 2 0 1 0 0 (by decide)]
  rw [show face231 (face231 (face231 s 3) 3) 2 = face231 (face231 (face231 s 4) 3) 2 from selectedV7240Edge s 3 4 3 3 2 2 (by decide)]
  rw [show face231 (face231 (face231 s 3) 0) 0 = face231 (face231 (face231 s 3) 1) 0 from selectedV7240Edge s 3 3 0 1 0 0 (by decide)]
  rw [show face231 (face231 (face231 s 4) 0) 0 = face231 (face231 (face231 s 4) 1) 0 from selectedV7240Edge s 4 4 0 1 0 0 (by decide)]
  rw [show face231 (face231 (face231 s 0) 0) 0 = face231 (face231 (face231 s 2) 1) 0 from selectedV7240Edge s 0 2 0 1 0 0 (by decide),
    show face231 (face231 (face231 s 0) 0) 1 = face231 (face231 (face231 s 3) 1) 0 from selectedV7240Edge s 0 3 0 1 1 0 (by decide),
    show face231 (face231 (face231 s 0) 0) 2 = face231 (face231 (face231 s 4) 1) 0 from selectedV7240Edge s 0 4 0 1 2 0 (by decide)] at b
  rw [selectedV7240Pair s 1 0 0 0 (by decide),selectedV7240Pair s 2 0 0 1 (by decide),
    selectedV7240Pair s 3 0 0 2 (by decide),selectedV7240Pair s 4 0 0 3 (by decide),
    selectedV7240Pair s 0 4 3 0 (by decide),selectedV7240Pair s 1 4 3 1 (by decide),
    selectedV7240Pair s 2 4 3 2 (by decide),selectedV7240Pair s 3 4 3 3 (by decide)]
  rw [selectedV7240Pair s 0 4 3 0 (by decide)] at c
  linear_combination conjugate240 (face231 (face231 s 0) 0) * a -
    tag238 (face231 (face231 s 4) 3) * b -
    edge240 (face231 (face231 (face231 s 4) 3) 2) * c -
    edge240 (face231 (face231 (face231 s 2) 1) 0) * d

theorem selectedV7240EvenPeriod (x : (functor236 3).obj X₀) : ∃ k : ℤ, testDown240 x = 2*k := by
  obtain ⟨y,rfl⟩ := selectedV7240OntoFourth x
  obtain ⟨v,rfl⟩ := (comparison236 3 U).surjective y
  obtain ⟨u,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 U 3) v
  let z : Cy236 X₀ 3 := ⟨push236 (X := U) (Y := X₀) down230 4 u.val,by
    change boundary236 X₀ 3 _ = 0
    rw [selectedV7240Push,show boundary236 U 3 u.val = 0 from u.property,map_zero]⟩
  refine ⟨extend231 (X := U) (cup240 tag238) u.val,?_⟩
  change testDown240 ((functor236 3).map projection240 (comparison236 3 U (QuotientAddGroup.mk u))) = _
  rw [selectedV7240Project u z rfl,testDown240,selectedV7240Period]
  have e : (extend231 adjust240).comp (boundary236 U 3) =
      (extend231 (X := U) (cup240 tag238)).comp (swap233 4) -
      extend231 (X := U) (cup240 tag238) := by
    apply selectedV7231Ext; intro s
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,selectedV7240Leibniz,swap233,
      selectedV7231Basis]
    rfl
  have a := DFunLike.congr_fun e u.val
  simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,
    show boundary236 U 3 u.val = 0 from u.property,map_zero] at a
  exact (selectedV7240Trace u.val).trans (by
    change _ + extend231 (X := U) (cup240 tag238) (swap233 4 u.val) = _
    rw [sub_eq_zero.mp a.symm,two_mul])

def halfPeriod240 : (functor236 3).obj X₀ →+ ℤ where
  toFun x := testDown240 x / 2
  map_zero' := by rw [map_zero]; rfl
  map_add' x y := by
    obtain ⟨m,h⟩ := selectedV7240EvenPeriod x
    obtain ⟨n,k⟩ := selectedV7240EvenPeriod y
    rw [map_add,h,k]
    omega

theorem selectedV7240Split :
    ∀ k : ℤ, testUp240 (k • classUp240) = k ∧ halfPeriod240 (k • classDown240) = k := by
  intro k
  have h : halfPeriod240 classDown240 = 1 := by
    change testDown240 classDown240 / 2 = 1
    rw [selectedV7240Integral.2]; rfl
  rw [map_zsmul,map_zsmul,h,selectedV7240Integral.1,zsmul_eq_mul,Int.cast_id,mul_one]
  exact ⟨rfl,rfl⟩
end Primitive

/- Classical completion, external to the formal result above.
A CW approximation of the cover is a K(Z,2) by selectedV7230Simply,
coord233 and selectedV7237Up. By uniqueness (Hatcher, Algebraic Topology,
Prop. 4.30), its homotopy type is CP-infinity, whose cellular chain complex
has one generator in each even degree and no odd cells. Weak equivalence
preserves singular homology. This supplies the cyclicity input of
selectedV7240Cyclic in ordinary mathematics. The formal calculation below
isolates that input from the chain-level statements. -/

theorem selectedV7240Kernel :
    Function.Injective testUp240 ↔
      ∃ g : (functor236 3).obj U, ∀ x, ∃ k : ℤ, k • g = x := by
  constructor
  · intro h
    exact ⟨classUp240,fun x => ⟨testUp240 x,h (selectedV7240Split _).1⟩⟩
  intro h x y e
  obtain ⟨a,rfl⟩ := (selectedV7240Cyclic h).1.2 x
  obtain ⟨b,rfl⟩ := (selectedV7240Cyclic h).1.2 y
  change testUp240 (a • classUp240) = testUp240 (b • classUp240) at e
  rw [(selectedV7240Split a).1,(selectedV7240Split b).1] at e
  rw [e]

theorem selectedV7240NoSurj (f : Group238 (X := X₀) o₀ 2 → (functor236 3).obj X₀) :
    ¬ Function.Surjective f := by
  intro s
  obtain ⟨a,h⟩ := s ((0:ℤ) • classDown240)
  obtain ⟨b,k⟩ := s ((1:ℤ) • classDown240)
  have e : a = b := Additive.toMul.injective
    ((selectedV7237Base (n := 4) (by decide)).elim a.toMul b.toMul)
  have d : (0:ℤ) • classDown240 = (1:ℤ) • classDown240 := by
    rw [← k,← e,h]
  exact zero_ne_one (selectedV7240Infinite.2 d)
#print axioms selectedV7240Class
#print axioms selectedV7240Inclusion
#print axioms selectedV7240Projection
#print axioms selectedV7240NaturalCell
#print axioms selectedV7240Rep
#print axioms selectedV7240Natural
#print axioms selectedV7240Compose
#print axioms selectedV7240Move
#print axioms selectedV7240Motion
#print axioms selectedV7240Along
#print axioms selectedV7240Transport
#print axioms selectedV7240Clip
#print axioms selectedV7240Slow
#print axioms selectedV7240Delay
#print axioms selectedV7240Fill
#print axioms selectedV7240Realize
#print axioms selectedV7240Tri
#print axioms selectedV7240Cup
#print axioms selectedV7240Tag
#print axioms selectedV7240Tile
#print axioms selectedV7240Flip
#print axioms selectedV7240Lower
#print axioms selectedV7240Push
#print axioms selectedV7240Trace
#print axioms selectedV7240Closed
#print axioms selectedV7240Boundary
#print axioms selectedV7240Value
#print axioms selectedV7240Cycle
#print axioms selectedV7240Unit
#print axioms selectedV7240Double
#print axioms selectedV7240Period
#print axioms selectedV7240Integral
#print axioms selectedV7240Infinite
#print axioms selectedV7240Primitive
#print axioms selectedV7240Dual
#print axioms selectedV7240Parity
#print axioms selectedV7240Exact
#print axioms selectedV7240Onto
#print axioms selectedV7240Characterize
#print axioms selectedV7240Top
#print axioms selectedV7240Bottom
#print axioms selectedV7240Outer
#print axioms selectedV7240Four
#print axioms selectedV7240Times
#print axioms selectedV7240Pentagon
#print axioms selectedV7240Trees
#print axioms selectedV7240Fixed
#print axioms selectedV7240NormZero
#print axioms selectedV7240First
#print axioms selectedV7240Second
#print axioms selectedV7240Invariant
#print axioms selectedV7240AntiThird
#print axioms selectedV7240Surject
#print axioms selectedV7240Project
#print axioms selectedV7240OntoFourth
#print axioms selectedV7240Image
#print axioms selectedV7240Cyclic
#print axioms selectedV7240Correct
#print axioms selectedV7240Conjugate
#print axioms selectedV7240Edge
#print axioms selectedV7240Pair
#print axioms selectedV7240Leibniz
#print axioms selectedV7240EvenPeriod
#print axioms selectedV7240Split
#print axioms selectedV7240Kernel
#print axioms selectedV7240NoSurj
end
end KUOS.Architecture.QiC60KanV7240
