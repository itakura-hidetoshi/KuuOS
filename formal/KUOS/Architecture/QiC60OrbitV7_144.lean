import KUOS.Architecture.QiC60OptimalV7_143

/-! Finite obstruction checks, orbit separation and moving observations.
Copyright Hidetoshi Itakura. Exhaustive orbit classification is external to Lean. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7144
open KUOS.Architecture.QiC60SharedEdgeV7143
open KUOS.Architecture.QiC60SharedEdgeV7142
open KUOS.Architecture.QiC60SharedEdgeV7141
open KUOS.Architecture.QiC60SharedEdgeV7140
open KUOS.Architecture.DependentOriginationEtaV137 (spread)
open KUOS.Architecture.QiC60SharedEdgeV7139
open KUOS.Architecture.DependentOriginationEtaV155
open KUOS.Architecture.C60StrictPolarReal
open KUOS.Architecture.QiC60SharedEdgeV7138
open KUOS.Architecture.QiC60SharedEdgeV7137
open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7132
open KUOS.Architecture.QiC60SharedEdgeV7131
open KUOS.Architecture.QiC60SharedEdgeV7130
open KUOS.Architecture.QiC60SharedEdgeV7129
open KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 180000000
noncomputable section



local notation "L₆" => Fin 6 → Bool
local notation "P₂" => Polygon × Bool
local notation "B₅" => Bool × Bool × Bool × Bool × Bool


local notation "Ex₂" => SelectedV7141Exchange
local notation "Bk₂" => SelectedV7141Back
local notation "Ch₂" => SelectedV7140Change
local notation "Op₂" => SelectedV7140Opp
local notation "W₂" => SelectedV7134Optimal


local notation "Y₆" => (Bool × Bool × Bool) × (Bool × Bool × Bool)
local notation "Port₃" => Fin 3 × Bool
local notation "Tick₃" => Fin 60
local notation "One₃" => SelectedV7142One
local notation "Score₃" => SelectedV7142Score
local notation "Ext₃" => SelectedV7142Extend
local notation "Wire₃" => SelectedV7142Wire


local notation "Par₄" => SelectedV7143Parity
local notation "Sig₄" => SelectedV7142Signed
local notation "Key₄" => SelectedV7143Key
local notation "Plan₄" => Fin 60 → (Port₃)
local notation "Line₄" => SelectedV7143Line
local notation "Best₄" => SelectedV7143Best
local notation "Pole₄" => SelectedV7141Pole

-- A square in the six-cube has equal labels on opposite edges.
theorem selectedV7144Square (x : L₆) (a b c d : Fin 6)
    (ab : a ≠ b) (ac : a ≠ c) (h : Ch₂ b (Ch₂ a x) = Ch₂ d (Ch₂ c x)) :
    a = d ∧ b = c := by
  have u : a = d := by
    by_contra e
    have t := congrFun h a
    simp [SelectedV7140Change,ab,ac,e] at t
  subst d
  rw [(selectedV7140Change x b a).2.2.2] at h
  have k := congrArg (Ch₂ a) h
  rw [(selectedV7140Change _ a a).2.2.1,(selectedV7140Change _ a a).2.2.1] at k
  refine ⟨rfl,?_⟩
  by_contra bad
  have t := congrFun k b
  simp [SelectedV7140Change,bad] at t

theorem selectedV7144Prune (x y : L₆) (ne : x ≠ y)
    (a b c d e f : Fin 6) (ac : a ≠ c) (ae : a ≠ e)
    (p : Ch₂ b (Ch₂ a x) = y) (q : Ch₂ d (Ch₂ c x) = y)
    (r : Ch₂ f (Ch₂ e x) = y) : c = e := by
  have ab : a ≠ b := by
    rintro rfl
    exact ne (((selectedV7140Change x a a).2.2.1).symm.trans p)
  exact (selectedV7144Square x a b c d ab ac (p.trans q.symm)).2.symm.trans
    (selectedV7144Square x a b e f ab ae (p.trans r.symm)).2

-- Only the last finite exhaustion is an input here.
def SelectedV7144Check (c : Polygon → Bool) (S : Finset Edge) : Prop :=
  ∀ q : Polygon → (L₆), Function.Bijective (Ext₃ q) → Par₄ ∘ q = c →
    (∀ e ∈ S, ∃ j, Ch₂ j (q (faceAt e false)) = q (faceAt e true)) → False

theorem selectedV7144Certificate
    (check : ∀ c : Polygon → Bool, (∑ f, (c f).toNat) = 16 →
      (∑ a, SelectedV7143Mono c a) ≤ 3 →
      ∀ S : Finset Edge, S.card = 57 → (∀ e ∈ S, SelectedV7143Cut c e = 1) →
        SelectedV7144Check c S) (q : Polygon → (L₆)) (h : Function.Bijective (Ext₃ q)) :
    Score₃ q ≤ 56 := by
  by_contra bad
  obtain ⟨b,m,S,n,t⟩ := selectedV7143Reduction q h (by omega)
  exact check (Par₄ ∘ q) b m S n (fun e he => (t e he).1) q h rfl (fun e he => (t e he).2)

def SelectedV7144Layout (r : Fin 9) : Polygon → (L₆) :=
  SelectedV7143Word (![859695660525884265412138473315088265236046157533303802014,617228550580418095060382202876714073452632141355941948702,5538554310638057930311200207810778099213597678128016755584,5538554310658042851364386435274663219544519557181707168640,5557366315417240966815565006524868081230422390300135755136,4003557205723547141098895650585224532617278835713307713582,6102847973211075477505968691919393116684370090495172651176,987709219571691199290196498026328933426390382243270364056,806586022770131041990268350963879372255334501969563749938] r)

local notation "Q₄" => SelectedV7144Layout

set_option maxHeartbeats 800000000 in
theorem selectedV7144Layouts (r : Fin 9) :
    Function.Bijective (Ext₃ (Q₄ r)) ∧ Score₃ (Q₄ r) = 56 := by
  have k : ∀ (i : Fin 9) (x y : P₂), (∀ j, Ext₃ (Q₄ i) x j = Ext₃ (Q₄ i) y j) → x = y :=
    by decide +kernel
  exact ⟨(Fintype.bijective_iff_injective_and_card _).mpr ⟨fun x y e => k r x y (congrFun e),
    selectedV7141Count.1.trans (selectedV7140SixtyFour.1.symm.trans
      (Fintype.card_congr SelectedV7140Lines))⟩,
    (show ∀ i : Fin 9, Score₃ (Q₄ i) = 56 by decide +kernel) r⟩

def SelectedV7144Near (f : Polygon) : Finset Polygon :=
  let rows : List (List Polygon) := [
    [.hexagon (.top 0),.hexagon (.top 1),.hexagon (.top 2),.hexagon (.top 3),.hexagon (.top 4)],
    [.hexagon (.bottom 0),.hexagon (.bottom 1),.hexagon (.bottom 2),.hexagon (.bottom 3),.hexagon (.bottom 4)],
    [.hexagon (.top 0),.hexagon (.top 4),.hexagon (.beltUpper 0),.hexagon (.beltUpper 4),.hexagon (.beltLower 4)],
    [.hexagon (.top 0),.hexagon (.top 1),.hexagon (.beltUpper 0),.hexagon (.beltUpper 1),.hexagon (.beltLower 0)],
    [.hexagon (.top 1),.hexagon (.top 2),.hexagon (.beltUpper 1),.hexagon (.beltUpper 2),.hexagon (.beltLower 1)],
    [.hexagon (.top 2),.hexagon (.top 3),.hexagon (.beltUpper 2),.hexagon (.beltUpper 3),.hexagon (.beltLower 2)],
    [.hexagon (.top 3),.hexagon (.top 4),.hexagon (.beltUpper 3),.hexagon (.beltUpper 4),.hexagon (.beltLower 3)],
    [.hexagon (.bottom 0),.hexagon (.bottom 4),.hexagon (.beltUpper 0),.hexagon (.beltLower 0),.hexagon (.beltLower 4)],
    [.hexagon (.bottom 0),.hexagon (.bottom 1),.hexagon (.beltUpper 1),.hexagon (.beltLower 0),.hexagon (.beltLower 1)],
    [.hexagon (.bottom 1),.hexagon (.bottom 2),.hexagon (.beltUpper 2),.hexagon (.beltLower 1),.hexagon (.beltLower 2)],
    [.hexagon (.bottom 2),.hexagon (.bottom 3),.hexagon (.beltUpper 3),.hexagon (.beltLower 2),.hexagon (.beltLower 3)],
    [.hexagon (.bottom 3),.hexagon (.bottom 4),.hexagon (.beltUpper 4),.hexagon (.beltLower 3),.hexagon (.beltLower 4)],
    [.pentagon .north,.pentagon (.upper 0),.pentagon (.upper 1),.hexagon (.top 1),.hexagon (.top 4),.hexagon (.beltUpper 0)],
    [.pentagon .north,.pentagon (.upper 1),.pentagon (.upper 2),.hexagon (.top 0),.hexagon (.top 2),.hexagon (.beltUpper 1)],
    [.pentagon .north,.pentagon (.upper 2),.pentagon (.upper 3),.hexagon (.top 1),.hexagon (.top 3),.hexagon (.beltUpper 2)],
    [.pentagon .north,.pentagon (.upper 3),.pentagon (.upper 4),.hexagon (.top 2),.hexagon (.top 4),.hexagon (.beltUpper 3)],
    [.pentagon .north,.pentagon (.upper 0),.pentagon (.upper 4),.hexagon (.top 0),.hexagon (.top 3),.hexagon (.beltUpper 4)],
    [.pentagon .south,.pentagon (.lower 0),.pentagon (.lower 1),.hexagon (.bottom 1),.hexagon (.bottom 4),.hexagon (.beltLower 0)],
    [.pentagon .south,.pentagon (.lower 1),.pentagon (.lower 2),.hexagon (.bottom 0),.hexagon (.bottom 2),.hexagon (.beltLower 1)],
    [.pentagon .south,.pentagon (.lower 2),.pentagon (.lower 3),.hexagon (.bottom 1),.hexagon (.bottom 3),.hexagon (.beltLower 2)],
    [.pentagon .south,.pentagon (.lower 3),.pentagon (.lower 4),.hexagon (.bottom 2),.hexagon (.bottom 4),.hexagon (.beltLower 3)],
    [.pentagon .south,.pentagon (.lower 0),.pentagon (.lower 4),.hexagon (.bottom 0),.hexagon (.bottom 3),.hexagon (.beltLower 4)],
    [.pentagon (.upper 0),.pentagon (.upper 1),.pentagon (.lower 0),.hexagon (.top 0),.hexagon (.beltLower 0),.hexagon (.beltLower 4)],
    [.pentagon (.upper 1),.pentagon (.upper 2),.pentagon (.lower 1),.hexagon (.top 1),.hexagon (.beltLower 0),.hexagon (.beltLower 1)],
    [.pentagon (.upper 2),.pentagon (.upper 3),.pentagon (.lower 2),.hexagon (.top 2),.hexagon (.beltLower 1),.hexagon (.beltLower 2)],
    [.pentagon (.upper 3),.pentagon (.upper 4),.pentagon (.lower 3),.hexagon (.top 3),.hexagon (.beltLower 2),.hexagon (.beltLower 3)],
    [.pentagon (.upper 0),.pentagon (.upper 4),.pentagon (.lower 4),.hexagon (.top 4),.hexagon (.beltLower 3),.hexagon (.beltLower 4)],
    [.pentagon (.upper 1),.pentagon (.lower 0),.pentagon (.lower 1),.hexagon (.bottom 0),.hexagon (.beltUpper 0),.hexagon (.beltUpper 1)],
    [.pentagon (.upper 2),.pentagon (.lower 1),.pentagon (.lower 2),.hexagon (.bottom 1),.hexagon (.beltUpper 1),.hexagon (.beltUpper 2)],
    [.pentagon (.upper 3),.pentagon (.lower 2),.pentagon (.lower 3),.hexagon (.bottom 2),.hexagon (.beltUpper 2),.hexagon (.beltUpper 3)],
    [.pentagon (.upper 4),.pentagon (.lower 3),.pentagon (.lower 4),.hexagon (.bottom 3),.hexagon (.beltUpper 3),.hexagon (.beltUpper 4)],
    [.pentagon (.upper 0),.pentagon (.lower 0),.pentagon (.lower 4),.hexagon (.bottom 4),.hexagon (.beltUpper 0),.hexagon (.beltUpper 4)]]
  (rows.getD (Key₄ f) []).toFinset

local notation "N₄" => SelectedV7144Near

set_option maxHeartbeats 800000000 in
theorem selectedV7144Near : ∀ f z, z ∈ N₄ f ↔
    ∃ e : Edge, ∃ b : Bool, faceAt e b = f ∧ faceAt e (!b) = z := by decide +kernel

def SelectedV7144Dist (x y : L₆) : ℕ := ∑ i, (x i != y i).toNat
local notation "Dist₄" => SelectedV7144Dist

theorem selectedV7144Iso (σ : Equiv.Perm (Fin 6)) (b x y : L₆) :
    Dist₄ (Sig₄ σ b x) (Sig₄ σ b y) = Dist₄ x y := by
  unfold SelectedV7144Dist
  rw [← Equiv.sum_comp σ (fun i => (x i != y i).toNat)]
  apply Finset.sum_congr rfl
  intro i _
  exact congrArg Bool.toNat ((show ∀ a c d : Bool, ((a != c) != (a != d)) =
    (c != d) by decide) (b i) (x (σ i)) (y (σ i)))

def SelectedV7144Index (q : Polygon → (L₆)) :=
  ∑ f : Polygon, (∑ x ∈ N₄ f, ∑ y ∈ N₄ f, (Dist₄ (q x) (q y))^2)^2

local notation "Idx₄" => SelectedV7144Index

theorem selectedV7144Index (q r : Polygon → (L₆)) (g : Equiv.Perm Polygon)
    (h : ∀ f z, z ∈ N₄ f ↔ g z ∈ N₄ (g f))
    (σ : Equiv.Perm (Fin 6)) (b : L₆) (t : ∀ f, r (g f) = Sig₄ σ b (q f)) :
    Idx₄ r = Idx₄ q := by
  have m (f : Polygon) : N₄ (g f) = (N₄ f).map g.toEmbedding := by
    ext z
    obtain ⟨x,rfl⟩ := g.surjective z
    rw [← h,Finset.mem_map]
    exact ⟨fun e => ⟨x,e,rfl⟩,fun ⟨a,u,v⟩ => g.injective v ▸ u⟩
  unfold SelectedV7144Index
  rw [← Equiv.sum_comp g (fun f => (∑ x ∈ N₄ f, ∑ y ∈ N₄ f,
    (Dist₄ (r x) (r y))^2)^2)]
  apply Finset.sum_congr rfl
  intro f _
  rw [m]
  simp only [Finset.sum_map,Equiv.toEmbedding_apply,t,selectedV7144Iso]

def SelectedV7144Values : Fin 9 → ℕ :=
  ![505656,543048,529056,487440,489888,488208,512528,473360,532384]

set_option maxHeartbeats 800000000 in
theorem selectedV7144Values : ∀ i, Idx₄ (Q₄ i) = SelectedV7144Values i := by decide +kernel

theorem selectedV7144Separate (i j : Fin 9) (g : Equiv.Perm Polygon)
    (h : ∀ f z, z ∈ N₄ f ↔ g z ∈ N₄ (g f))
    (σ : Equiv.Perm (Fin 6)) (b : L₆) (t : ∀ f, Q₄ j (g f) = Sig₄ σ b (Q₄ i f)) :
    i = j := by
  have k := selectedV7144Index _ _ g h σ b t
  rw [selectedV7144Values,selectedV7144Values] at k
  exact (show ∀ a c, SelectedV7144Values a = SelectedV7144Values c → a = c by decide) i j k.symm

-- The two bits specify commuting half-turns on the real face set.
def SelectedV7144K (u : Bool × Bool) (f : Polygon) : Polygon :=
  if u.1 then
    let row : List Polygon := if u.2 then
      [.pentagon (.lower 1),.pentagon (.upper 4),.pentagon (.lower 2),.pentagon (.upper 2),.pentagon (.upper 1),.pentagon (.lower 0),.pentagon .south,.pentagon (.upper 3),.pentagon .north,.pentagon (.upper 0),.pentagon (.lower 4),.pentagon (.lower 3),.hexagon (.beltLower 1),.hexagon (.beltUpper 1),.hexagon (.beltLower 0),.hexagon (.bottom 0),.hexagon (.bottom 1),.hexagon (.top 3),.hexagon (.top 4),.hexagon (.beltUpper 4),.hexagon (.beltLower 3),.hexagon (.beltUpper 3),.hexagon (.beltUpper 2),.hexagon (.top 1),.hexagon (.beltUpper 0),.hexagon (.bottom 4),.hexagon (.bottom 2),.hexagon (.top 2),.hexagon (.top 0),.hexagon (.beltLower 4),.hexagon (.bottom 3),.hexagon (.beltLower 2)] else
      [.pentagon (.upper 4),.pentagon (.lower 1),.pentagon (.upper 3),.pentagon (.lower 3),.pentagon (.lower 4),.pentagon (.upper 0),.pentagon .north,.pentagon (.lower 2),.pentagon .south,.pentagon (.lower 0),.pentagon (.upper 1),.pentagon (.upper 2),.hexagon (.beltUpper 3),.hexagon (.beltLower 3),.hexagon (.beltUpper 4),.hexagon (.top 4),.hexagon (.top 3),.hexagon (.bottom 1),.hexagon (.bottom 0),.hexagon (.beltLower 0),.hexagon (.beltUpper 1),.hexagon (.beltLower 1),.hexagon (.beltLower 2),.hexagon (.bottom 3),.hexagon (.beltLower 4),.hexagon (.top 0),.hexagon (.top 2),.hexagon (.bottom 2),.hexagon (.bottom 4),.hexagon (.beltUpper 0),.hexagon (.top 1),.hexagon (.beltUpper 2)]
    row.getD (Key₄ f) f
  else if u.2 then Pole₄ f else f

def SelectedV7144S (u : Bool × Bool) : Equiv.Perm (Fin 6) :=
  if u.1 != u.2 then Equiv.swap 2 3 else Equiv.refl _

def SelectedV7144B (u : Bool × Bool) : L₆ :=
  let n : ℕ := if u.1 then (if u.2 then 12 else 34) else if u.2 then 46 else 0
  fun i => n.testBit i.val

local notation "K₄" => SelectedV7144K

theorem selectedV7144Klein :
    (∀ u, SelectedV7143Preserves (K₄ u)) ∧
    (∀ u v f, K₄ u (K₄ v f) = K₄ (u.1 != v.1,u.2 != v.2) f) ∧
    Function.Injective K₄ := by
  have t : ∀ u v, K₄ u (.pentagon .north) = K₄ v (.pentagon .north) → u = v := by decide +kernel
  refine ⟨?_,by decide +kernel,fun u v e => t u v (congrFun e _)⟩
  unfold SelectedV7143Preserves
  decide +kernel

theorem selectedV7144Both (u : Bool × Bool) (x : P₂) :
    Ext₃ Best₄ (K₄ u x.1,x.2) =
      Sig₄ (SelectedV7144S u) (SelectedV7144B u) (Ext₃ Best₄ x) ∧
    Ext₃ Best₄ (K₄ u x.1,!x.2) = Op₂ (Ext₃ Best₄ (K₄ u x.1,x.2)) := by
  have k : ∀ (v : Bool × Bool) (y : P₂) i,
      Ext₃ Best₄ (K₄ v y.1,y.2) i =
        Sig₄ (SelectedV7144S v) (SelectedV7144B v) (Ext₃ Best₄ y) i ∧
      Ext₃ Best₄ (K₄ v y.1,!y.2) i = Op₂ (Ext₃ Best₄ (K₄ v y.1,y.2)) i := by decide +kernel
  exact ⟨funext fun i => (k u x i).1,funext fun i => (k u x i).2⟩

def SelectedV7144Frame (s : Equiv.Perm (Fin 3)) : (Port₃) ≃ Fin 6 :=
  (Equiv.prodCongr s (Equiv.refl Bool)).trans Line₄

def SelectedV7144Switch (s t : Equiv.Perm (Fin 3)) :=
  (SelectedV7144Frame s).symm.trans (SelectedV7144Frame t)

theorem selectedV7144Frames (a b c : Equiv.Perm (Fin 3)) (p : Port₃) (j : Fin 6) :
    SelectedV7144Switch a b (SelectedV7144Frame a p) = SelectedV7144Frame b p ∧
    SelectedV7144Switch b c (SelectedV7144Switch a b j) = SelectedV7144Switch a c j ∧
    SelectedV7144Frame a (p.1,!p.2) = Fin.rev (SelectedV7144Frame a p) := by
  refine ⟨by simp [SelectedV7144Switch],by simp [SelectedV7144Switch],?_⟩
  exact (selectedV7143Line 0 (.pentagon .north,false)).1 (a p.1,p.2)

def SelectedV7144Read (r : Fin 9) (t : Tick₃) (p : Port₃) :=
  Ext₃ (Q₄ r) (SelectedV7142At (W₂ t) p.1,p.2)

def SelectedV7144Cost (r : Fin 9) (t : Tick₃) (p q : Port₃) :=
  Dist₄ (SelectedV7144Read r t p) (SelectedV7144Read r (t+1) q)

def SelectedV7144Total (r : Fin 9) (p : Plan₄) : ℕ :=
  ∑ t, SelectedV7144Cost r t (p t) (p (t+1))

def SelectedV7144Min : Fin 9 → ℕ := ![56,58,56,56,56,56,56,58,56]

def SelectedV7144Plan (r : Fin 9) (t : Tick₃) : Port₃ :=
  let n : ℕ := ![3509581836972210139511875390032974727042512639264638098,6957602928329815156038890512171632501512898291635918484,3509581562940653140299885225757204314608138626763145378,6957696529888903071273859037930264251110608623444771092,6958124003418900223526591612421093742876772921567979540,6958230617592590142794925747348977517012175166637097236,3448970375619321596695939642808880379122209411962585250,6944975645526736581934961231667440021177291598168699156,3509915802941585235181689192889613649288970797963395346] r
  (⟨(n >>> (3*t.val+1)) % 4 % 3,by omega⟩,n.testBit (3*t.val))

def SelectedV7144Potential (r : Fin 9) (t : Tick₃) (p : Port₃) : ℕ :=
  let n : ℕ := ![816706030029675735485709458767819396001641571471978098710027945786184625532407861638856586836462180477253506917448807535205977311615913665027322312775287749195528448319555058808253686059768536842276097047163410001527534846962250296390924032027646548172558789478775613983767070008284409727090341031457679732749849281366844323614333158148067741326480220248439383563774573830557661013861621702783299289204825956165045632780743534165342859821453611827607846074392862888953129361782816384185570839249113175072404439670393108116375476646181980105724017010411764465072751677602453569613842031761702886028821237031781580355518447089042972769871622279888701031123385421469739222503473535963754575783972078573929417461157615441941699609868432079665698646454732235033532193048579311843488136809275507777389035795621521849558542152999851582809219442831124852220227818614229290637228460975634768984271280299439595215254733744889258444724225446956351667590243949050452292540585277675081864,
    655067075821177962822138348791297299882740639418856954205819711256947727513140806408244574491825356545025782509517991307699316226808294866873747349094128637241489455896381452735558439228313411102793097529215918122088882394256615818951471249260527657724685297682607032894501524235862015594634008814239610023332719971097634526599469004329061215178414290618945377123388186436628495839139425725107546888289935425463744487758494513947812549360251690510255376974436350342432785356871694381597547132988705038482416058243822387895667066908101874569875083940583688296244756483169696132269598901622569594111074783048825024364328877061544697971521850226272048932724179894233617389545095989274893159075436389855091647654962113224404545401928639379248006790265787120808185180431495695225540403384339846135664479455806983426554269780944623061144858099056841311607652954365947738752073142440282454921956056771792896942787124769401921171895374182940492014327461408147479752440660119666112668,
    986854296040412980316314477151142695003696789960401906443901374680469912982142999335715758780341121251723041769803608001284269896767487592541175270097532044235911955508026008600436936278957965415525973377734401942491803040621643001811377744328353209425793053368316724395937814569006034828627186878455975459127055552282012145961401976059071170133397774913313526109882375258041740156708309133336621430569863727201221442875122475899569474907127121877646497105235806902369172643130312045160559121570841793278644428314544365283826136820684193999348913672887770850114391263737508686879721057194229289109155191269809870864654541652199539769321076771473841581182880880002604133959917871051768664872396368320327597040025646771750756670533844747855140801895325258313231200254873415862348041150230822749049979450883998930258041309710226770023021305450437362358839815504421436480183579833311785534681406133425527711426273718274844607127245904980055937276641663295855298101406954571290860,
    561486064990111675231217442441096431600411182391077369362581908489651577754776954387143516948186782796134310945857422767929910571773998266375845771516051359648098024526627811643191750127359498323301895984750344666033541577472860067369078095134715149905477915888273216280448839679883666506183253900547404848102896222493635810311961320706612397778213402318828041385146229836295849173784170166698944129442189145567249122818385092392081047279954897967568465614179095637341263564500394400301941605554648807695049284439365392898000595817499971598464783325994301358234661258883994281822997606879065533450624761074179561065331910717449819863555618398526691482354539537860034966268900618690021881812618083587904732510237683416365288943912930327273239466829833475244710025177673078839922334095667717353955346912358462735994388486715825571292937982857338988891153701685956283720347658319400470126850388592165276329290726040515241435009484142352803804539940633358570803068523561069121672,
    1054913213008461189129875957362622818494238485941874231726451647392869794778392163277489617018914664100726416660469890747097757900171320133589175062701377433299680330410527892892329639509296380255681608927147926997022903404811799051968401293832634077759557715388022803216415014585589027426301947167157036169392998460038524063505657218972709501125685500420709665165769698133524821692019374678956225796581581404654043998998865643662255759093993860515735571428242618624934340165805990716750345073041626522334174572686479948386388180144825817948528636967819239688198022621628404181653366519712224010247718306554814617785228651030222575049001478715823919121960719824060350361825390929293574909707525494870245857851631109517185685463292489099711032900967218568053285534958106174712727896885947948894279676702842052483636722138391619777150870138098002715966806596188336745056777121275098714872029512427214478039595950646144020952379888465863967701951929467717982471262427353677166844,
    544471335748099623027759516122897394240742841665536170122083696186351115337741050143988821867303940688811049077053044927719685580907623657233211306421796837769831883483134472427989925061412649144347395017990160027150504620072881780465628010089794415454235068384205115509789113994821733446355725846181310893234644340832475992728650966245240924446753108566869466759693425526041426651943113806688260463120147089916606800513638442435947569589879973132068781460292428504009075068268818545295781527595923591258192859119046820735604508803558348051287141182380420435533995021774737088006027720620411735138381193171350821471090430613054938189449264153986621261313555710704702982491022468370392241423501918062619744073252828875120540263364021431316016360671289551142288119387290849390169185616793072473787609423176115375094641749951363234616944510159609485052749908507228641765733496001721292586635370564526965915942450250688940002597800640733400915872032331007362737628125399993092228,
    986854296040412980316314476738812603167249489722167395739507808139079644927516454791637744238136249897904194791655025957983934360097216964862970053170481525248527800405137803008413517587226260782470317522524362717455770546835294013648423937304639410730915968434010517009260301021255041359428657854834592204806430700099689539772019520389620042533850432822424412941954344345345370370533715627991633816150701102661574249516602255597052025761117311012471336059539795310840145491479388395561149816023365751615930127268563057314394749160508609113241095893754951731895702284202465054656451027252022090121135284573083297546516643021740739431570129430101173159148905950329190412820915307469767895138448162331034429038145523927605866465997544934485154033106098193160720655617059329103858388616775381743407139304332298918684247610344647337573981820663701942955653657196120221804857510535575565346354880503662676634299150032458653078368606717980219221383609751095443755186288481288706284,
    1131479494597515424517447027666549114891420400736328000775544084683344005361018447950981191471813490414925792905785347110221516191844800826670946232042720574299615225167704123432031267345333195141046246653069084093717152185829955560474891811144603929458457613536365937093368572303816639181944388710159998743173675556079097605977500334941755291150241106212612295637529257409937904762005180323104964312958573846213462934490754575447889373200981075862863341910399086840449808486364874840197383512364339805196133426669053352302051334288817939468495639310917434626975095554136391177629676230832232746516620168309419809789106356738320892901105695974493974076374782780137206102561943710300142784915811822680113034494266830493460628238794524464386180107465202432416047153437328301286283008437708763135747962400887002663212246231865064738693093365938514064481145128935431067826003877221583162899091552108816836061707106649197629249463698031539638380301453166037082188778644286136785164,
    799691300787663683282305577585582591377733604745922815619170993635840571315647567189195456534567888560230678814768780521693207791135520951018531519670541880872867584847322898796123295880784380575019904458233064096099312190622908750913645355162399435691466183546225012449283922376613816524306470293834150129284827766691697053479667766227109196349481901832991629994784109457395401938858217837170858107997234795175847906652190180954326677437219664717349700177426049693585833283046891774568207138678710686212207182289727852148802239435140283227387641215859125413904504327334153789331936895098895844901273703616799205450961875337105677837838283717064422825154272818566622404270495811262113184981848180162125163737585804944436224603932710676659867111883928826551606116990586308574347317196461729039132157723552515876707917840267225239150138572432100749966086249393247321810948093831475617151654353146662311474982404507561344155349399876744641916852945690635112154805455249786110144] r
  (n >>> (9*(6*t.val+2*p.1.val+p.2.toNat))) % 512

local notation "D₄" => SelectedV7144Potential
local notation "M₄" => SelectedV7144Min
local notation "Cost₄" => SelectedV7144Cost
local notation "Total₄" => SelectedV7144Total

set_option maxHeartbeats 1500000000 in
theorem selectedV7144Bellman : ∀ (r : Fin 9) (t : Tick₃) (p q : Port₃),
    D₄ r (t+1) q + M₄ r ≤ D₄ r t p + 60 * Cost₄ r t p q := by decide +kernel

theorem selectedV7144Attain : ∀ r, Total₄ r (SelectedV7144Plan r) = M₄ r := by decide +kernel

theorem selectedV7144Minimum (r : Fin 9) : IsLeast (Set.range (Total₄ r)) (M₄ r) := by
  refine ⟨⟨SelectedV7144Plan r,selectedV7144Attain r⟩,?_⟩
  rintro _ ⟨p,rfl⟩
  let shift : Equiv.Perm (Fin 60) := {
    toFun := fun i => i+1
    invFun := fun i => i-1
    left_inv := fun i => add_sub_cancel_right i 1
    right_inv := fun i => sub_add_cancel i 1 }
  have k := Finset.sum_le_sum (s := Finset.univ)
    (fun t _ => selectedV7144Bellman r t (p t) (p (t+1)))
  have sh : (∑ t : Tick₃, D₄ r (t+1) (p (t+1))) = ∑ t : Tick₃, D₄ r t (p t) :=
    Equiv.sum_comp shift (fun t => D₄ r t (p t))
  rw [Finset.sum_add_distrib,Finset.sum_add_distrib,sh,← Finset.mul_sum,
    Finset.sum_const,Finset.card_univ,Fintype.card_fin,smul_eq_mul] at k
  unfold SelectedV7144Total
  omega

theorem selectedV7144Nine :
    IsLeast (Set.range (fun z : Fin 9 × (Plan₄) => Total₄ z.1 z.2)) 56 := by
  refine ⟨⟨(0,SelectedV7144Plan 0),selectedV7144Attain 0⟩,?_⟩
  rintro _ ⟨⟨r,p⟩,rfl⟩
  exact le_trans ((show ∀ i, 56 ≤ M₄ i by decide) r) ((selectedV7144Minimum r).2 ⟨p,rfl⟩)

theorem selectedV7144Resync (order : (Y₆) ≃ Fin 64) (x : Tick₃ × (Y₆)) (a : Fin 24) (n : ℕ) :
    (SelectedV7142Season ⟨(a.val+n)%24,by omega⟩ = SelectedV7142Season a ∧
      SelectedV7140Clock order x n = x) ↔
    ∃ k, n = 960*k ∧ SelectedV7135Time n = 3264*k := by
  rw [selectedV7143Clock]
  constructor
  · rintro ⟨k,rfl⟩
    refine ⟨k,rfl,?_⟩
    have h := (selectedV7136Sync (16*k)).1
    rw [show 60*(16*k) = 960*k by omega] at h
    omega
  · rintro ⟨k,h,_⟩
    exact ⟨k,h⟩

-- Six changes, generation, control, and one scheduled physical journey.
local notation "State₄" => (Fin 6 → Bool) × ZMod 5 × Fin 60
def SelectedV7144Act (x : State₄) (a : Fin 9) : State₄ :=
  if h : a.val < 6 then (Ch₂ ⟨a.val,h⟩ x.1,x.2)
  else if a = 6 then (x.1,generationPhase x.2.1,x.2.2)
  else if a = 7 then (x.1,controlPhase x.2.1,x.2.2)
  else (x.1,x.2.1,x.2.2+1)

local notation "Act₄" => SelectedV7144Act

theorem selectedV7144Physical (x : State₄) :
    (Act₄ x 7).2.1 = (Act₄ (Act₄ x 6) 6).2.1 ∧
    directControlPath x.2.1 ≠ twoGenerationPath x.2.1 ∧
    SelectedV7135Walk (SelectedV7135Road x.2.2) (W₂ x.2.2) = some (W₂ (Act₄ x 8).2.2) := by
  exact ⟨rotation_control_eq_generation_twice x.2.1,directControlPath_ne_twoGenerationPath x.2.1,
    (selectedV7135Roads x.2.2).1⟩

def SelectedV7144Pick (E : (State₄) → ℕ) (x : State₄) : Fin 9 :=
  Classical.choose (Finset.exists_min_image Finset.univ (fun a => E (Act₄ x a))
    Finset.univ_nonempty)

def SelectedV7144Next (E : (State₄) → ℕ) (x : State₄) : State₄ :=
  let y := Act₄ x (SelectedV7144Pick E x)
  if E y < E x then y else x

theorem selectedV7144Stationary (E : (State₄) → ℕ) (x : State₄) :
    SelectedV7144Next E x = x ↔ ∀ a, E x ≤ E (Act₄ x a) := by
  have low (a : Fin 9) : E (Act₄ x (SelectedV7144Pick E x)) ≤ E (Act₄ x a) :=
    (Classical.choose_spec (Finset.exists_min_image Finset.univ
      (fun b => E (Act₄ x b)) Finset.univ_nonempty)).2 a (Finset.mem_univ _)
  simp only [SelectedV7144Next]
  split
  · rename_i h
    exact ⟨fun e => False.elim ((ne_of_lt h) (congrArg E e)),
      fun k => False.elim ((not_le_of_gt h) (k _))⟩
  · rename_i h
    exact ⟨fun _ a => le_trans (le_of_not_gt h) (low a),fun _ => rfl⟩

theorem selectedV7144Converge (E : (State₄) → ℕ) (x : ℕ → (State₄))
    (step : ∀ n, x (n+1) = SelectedV7144Next E (x n)) :
    ∃ n ≤ E (x 0), (∀ a, E (x n) ≤ E (Act₄ (x n) a)) ∧ ∀ m ≥ n, x m = x n := by
  have stop : ∃ n ≤ E (x 0), x (n+1) = x n := by
    by_contra! bad
    have d (n : ℕ) (hn : n ≤ E (x 0)) : E (x (n+1)) < E (x n) := by
      have k := bad n hn
      rw [step] at k ⊢
      simp only [SelectedV7144Next] at k ⊢
      split
      · assumption
      · rename_i e
        rw [if_neg e] at k
        exact (k rfl).elim
    have t (n : ℕ) (hn : n ≤ E (x 0)+1) : E (x n)+n ≤ E (x 0) := by
      induction n with
      | zero => simp
      | succ n ih =>
        have := d n (by omega)
        have := ih (by omega)
        omega
    have := t (E (x 0)+1) le_rfl
    omega
  obtain ⟨n,hn,h⟩ := stop
  rw [step] at h
  refine ⟨n,hn,(selectedV7144Stationary E _).mp h,?_⟩
  intro m hm
  induction m,hm using Nat.le_induction with
  | base => rfl
  | succ m _ ih => rw [step,ih,h]

local notation "Eta₄" => SelectedV7140Eta
local notation "Ga₄" => SelectedV7141Gauge
local notation "Hist₄" => ℕ → Polygon → Bool

-- The domain can be spacetime, with arbitrary overlapping and missing charts.
theorem selectedV7144Dynamic {I A : Type} (U : I → Set A)
    (s : I → Equiv.Perm A) (p : I → A → Bool) :
    (∀ x y : A → Bool, (∀ i,
      Eta₄ (U i) (fun a => p i a != x (s i a)) =
      Eta₄ (U i) (fun a => p i a != y (s i a))) → x = y) ↔
    ∀ b, ∃ i, (s i).symm b ∈ U i := by
  let V : I → Set A := fun i => {b | (s i).symm b ∈ U i}
  have law (x y : A → Bool) (i : I) :
      Eta₄ (U i) (fun a => p i a != x (s i a)) =
      Eta₄ (U i) (fun a => p i a != y (s i a)) ↔ Eta₄ (V i) x = Eta₄ (V i) y := by
    rw [selectedV7140Eta,selectedV7140Eta]
    constructor
    · intro h b hb
      have k := h ((s i).symm b) hb
      rw [Equiv.apply_symm_apply] at k
      exact (show ∀ a c d : Bool, (a != c) = (a != d) → c = d by decide) _ _ _ k
    · intro h a ha
      have k := h (s i a) (by change (s i).symm (s i a) ∈ U i; simpa using ha)
      rw [k]
  simp_rw [law]
  exact selectedV7140Cover V

theorem selectedV7144Calibration {I J : Type} (U : ℕ → I → Set Polygon)
    (cover : ∀ t f, ∃ i, f ∈ U t i) (V : ℕ → J → Set Polygon)
    (anchor : ∀ f, ∃ t j, f ∈ V t j) (p x q y : Hist₄)
    (cal : ∀ t j, Eta₄ (V t j) (p t) = Eta₄ (V t j) (q t))
    (drift : ∀ t, Ga₄ (p t) (p (t+1)) = Ga₄ (q t) (q (t+1)))
    (obs : ∀ t i, Eta₄ (U t i) (Ga₄ (p t) (x t)) = Eta₄ (U t i) (Ga₄ (q t) (y t))) :
    p = q ∧ x = y := by
  refine selectedV7143Recover U cover p x q y ?_ drift obs
  funext f
  obtain ⟨t,j,h⟩ := anchor f
  have k : p t f = q t f := (selectedV7140Eta _ _ _).mp (cal t j) f h
  have back (n : ℕ) : p n f = q n f → p 0 f = q 0 f := by
    induction n with
    | zero => exact id
    | succ n ih =>
      intro e
      exact ih ((show ∀ a b c d : Bool, (a != b) = (c != d) → b = d → a = c by decide)
        _ _ _ _ (congrFun (drift n) f) e)
  exact back t k

theorem selectedV7144Functor {C D : Type} [Category.{0} C] [Category.{0} D]
    (F : C ⥤ D) (L : D ⥤ C) (e : 𝟭 C ≅ F ⋙ L) {X Y : C} (f g : X ⟶ Y) :
    F.map f = F.map g ↔ f = g := by
  refine ⟨fun h => ?_,fun h => h ▸ rfl⟩
  apply (cancel_mono (e.hom.app Y)).mp
  have a := e.hom.naturality f
  have b := e.hom.naturality g
  simp only [Functor.id_map,Functor.comp_map,h] at a b
  exact a.trans b.symm

-- A marked face and two rounds of neighbour sums distinguish every face.
def SelectedV7144Anchor : Fin 9 → Polygon :=
  ![.pentagon (.upper 0),.pentagon (.upper 0),.pentagon .north,.pentagon .north,.pentagon (.upper 0),.pentagon (.lower 2),.pentagon (.upper 0),.pentagon .north,.pentagon .north]

def SelectedV7144Weight (q : Polygon → (L₆)) (f : Polygon) : ℕ :=
  ∑ x ∈ N₄ f, ∑ y ∈ N₄ f, (Dist₄ (q x) (q y))^2

def SelectedV7144Mix (z : Polygon → ℕ) (i : Polygon) :=
  (z i ^ 2 + ∑ j ∈ N₄ i, z j ^ 3) % 1000000007

def SelectedV7144WeightCode (r : Fin 9) (f : Polygon) : ℕ :=
  let t : ℕ := ![321497467091493220894566767839603429183744278753883654945090371209693777889911339985145677570124,
    284011974819385280737497414801382221647947612675124906814080617190761244771732735745843477463152,
    283999708792458416302915725317838420692160825632407020197408418731613695399065143391589882757216,
    300687107526131877459432664964643680731358661109427048299946055635775929833681828328947448897632,
    321509748939428275275406223127431537194446104207008547126638840983899735277064525654280970002520,
    321509752918055903508381352668177682907527990842164993413805983615488204131331105475177102794832,
    288090156561917133542227591719990581434673166250648882004138522562042219670797924036581125095520,
    238109406097581283771839143818566278898363068862763833220386355572823157343362803173441979637848,
    333980487122482402326133031827293345643798500573193758937675493550652690251004090907023567302732] r
  (t >>> (10*Key₄ f)) % 1024

def SelectedV7144First (r : Fin 9) (f : Polygon) : ℕ :=
  let t : ℕ := ![439065123583209529303063114044116495897155327261295130372570001062391085246860393852697601201143529278298749313809846972867479177683656584930552510620920040753481900958914292359463042549219795864708622750518660573551167179478424576248800663712673857402098677066281528969921960623537572155,
    531239301406373796792025298262348199239195870733845398396183291710874801370494044661262835528436660290025574789170986798017774197719553066593602846381026926064046011080888698810066054073101826463120436453384989671954909075751023184424345481439370006828147808527655384783960447050251689604,
    6869150344890063203078394391741905176556292615993571178737940724153193504952472015642671402972278406854572946660892521354276611944906378482755630446415660292440602384180987982481782957211522541209840780887138495905174963101094564823926883612963475401166707880391339357620111916703625550662,
    8790173392587061571275398227814315760071261849274377206327750240147535589181020114588274692379599499798368760815520881393313983792184396362375975595038392903192028811198490607704977413449355456376322487313282332123859593157163327403361949948433435974370839187216227529756674732681325557912,
    7600212782366403324883234955564769733650714915573292411262045734482374612106094299179734603116420520287651299317835185557901376251878979235323721882624209107607485440978634158426289558434223377223424109710379407782450531703686099956599182866711922841404617523941869733437265673437986643701,
    3987413281272395227904078582597372918881875660856832043705541723806737908349949064249570230360576073315537083973641796000564843991220858650851497076809843023633982460747671731119662144920511893544724160047272929504645276573816766786746159372894573244714698472122635709936046522317279503497,
    5721794779831481663408583444835996002329506171207420929661725091244448790204651272931709440460545075671443268930595645542832490966667352963100980071224288449018888313623771743559284999332880581123317302436224453257585303487713082436187043754932144648179519243076649095794917441959608090596,
    6493371996453435683794759532223338732302150125126657742010176399467148400059901297983490567428505301005080467873794870131357665380735063289134042731826489322934794728552627661420285765188255827561790229413757573736503987198986659274877330299066941384059944594354226889530611988332928689676,
    6100409946238461705367183030831575855898920923559759485700786716719642016720411301089031564468654332513529128032587886768006199273647885661809069504380559564640731414675095745318835970326739535899538863181881777737476162641839559291166362926238364700216663022677051472134171925060253433690] r
  (t >>> (30*Key₄ f)) % 1073741824

def SelectedV7144Last (r : Fin 9) (f : Polygon) : ℕ :=
  let t : ℕ := ![5903434722374487263839818015470421381619365210016529011594805623483700197394021126075901722549013802882752492659160837709362674621943139686693373615466595322931654340253707890769486322166186532895863489322087543901330036701200133164681999937418819865887967328956794511972881102139681568692,
    2506913349716182344135730871182018523485525362302054438394380006322555857846323883069071927704954373177582829818951128472807848220420788525774693897850439206043797791836389259038550391256385071132791108850672990643554874451877911976839377544962334684568497502922595089704130040769179296493,
    665705225864670874817465265436686718279981035362671785894976519488166033756263955225783752703171675108151224663922924702550115721325653074386395512920263011409054671550432073781556495695214933107064029864575795696034826211428584191941693858966538613129900500296004622789191267212807245511,
    3533440115740461197939031908848096571291778776614216944217008567213055290525927468474824195738717398785195802686411513073404511354518439784877599556481904549883045033207484384337433847475640179591084817322662771076201642167972146367133688404338770949926077188924271409319220936260724982750,
    2611469057903199293913418961948630350817637128148767423094411528007090499800469784845267581978562870100396854161432988977576218577005664918824359644230623129326998440197532640626931589273902780878793891543971571713950544002609511881027731046125246963259603503130900423003116233169104546258,
    1760245880430098161742441791490374292627986414514873344104650299323134346084559196171731859637367155549331361941519334047659545780515878503417836325062426341991547896616439127452303698795489034062058314302890461050274985890254271568958529976943167178014816539654576483007262996961399205161,
    8970970174008855200611019371399800875097480791111380968298959496163214190007917469769372855258193012900039584009229116163603786681050727489364677378825800094800941452406687537717681079200500590861093058128154022428599768537743516226311613088871979346684272531333663431966283182788828175269,
    5037632186463931050918136212910480600421300440429404336715998342936748703208615739370047561199644539196326375201373399189364304108214733964568967034249001988677184267106527125834256914977263756306344376568917410873516262312056368496076879429754522573768640182527156318055856949100728720206,
    8935751420289014690511605338049053425208761462770238690707085077857419276304792651060314573339738520844138541092389266613743903489691212737635675787997219117576806388425984523401663386726159777441457381882529057979500610351183023439651025392355014786700643024355151297920111784395626337005] r
  (t >>> (30*Key₄ f)) % 1073741824

local notation "Anchor₄" => SelectedV7144Anchor
local notation "Weight₄" => SelectedV7144WeightCode
local notation "Mix₄" => SelectedV7144Mix
local notation "First₄" => SelectedV7144First
local notation "Last₄" => SelectedV7144Last

def SelectedV7144Mark (r : Fin 9) (f : Polygon) :=
  Weight₄ r f * 10 + Dist₄ (Q₄ r f) (Q₄ r (Anchor₄ r))

def SelectedV7144Order : Fin 9 → ℕ := ![1,1,4,2,4,2,4,4,4]

set_option maxHeartbeats 900000000 in
theorem selectedV7144Refine :
    (∀ r f, Weight₄ r f = SelectedV7144Weight (Q₄ r) f) ∧
    (∀ r f, First₄ r f = Mix₄ (SelectedV7144Mark r) f) ∧
    (∀ r f, Last₄ r f = Mix₄ (First₄ r) f) ∧
    (∀ r f z, Last₄ r f = Last₄ r z → f = z) ∧
    ∀ r, (Finset.univ.filter (fun f => Weight₄ r f = Weight₄ r (Anchor₄ r))).card =
      SelectedV7144Order r := by decide +kernel

def SelectedV7144Sym (r : Fin 9) (g : Equiv.Perm Polygon) : Prop :=
  (∀ f z, z ∈ N₄ f ↔ g z ∈ N₄ (g f)) ∧
    ∃ (σ : Equiv.Perm (Fin 6)) (b : L₆), ∀ f, Q₄ r (g f) = Sig₄ σ b (Q₄ r f)

theorem selectedV7144Map (g : Equiv.Perm Polygon) (h : ∀ f z, z ∈ N₄ f ↔ g z ∈ N₄ (g f))
    (f : Polygon) : N₄ (g f) = (N₄ f).map g.toEmbedding := by
  ext z
  obtain ⟨x,rfl⟩ := g.surjective z
  rw [← h,Finset.mem_map]
  exact ⟨fun e => ⟨x,e,rfl⟩,fun ⟨a,u,v⟩ => g.injective v ▸ u⟩

theorem selectedV7144Invariant (r : Fin 9) (g : Equiv.Perm Polygon)
    (h : SelectedV7144Sym r g) (f : Polygon) : Weight₄ r (g f) = Weight₄ r f := by
  obtain ⟨h,σ,b,t⟩ := h
  rw [selectedV7144Refine.1,selectedV7144Refine.1]
  unfold SelectedV7144Weight
  rw [selectedV7144Map g h]
  simp only [Finset.sum_map,Equiv.toEmbedding_apply,t,selectedV7144Iso]

theorem selectedV7144Transport (r : Fin 9) (g : Equiv.Perm Polygon)
    (h : SelectedV7144Sym r g) (f : Polygon) :
    Last₄ r f = Mix₄ (Mix₄ (fun z => Weight₄ r z * 10 +
      Dist₄ (Q₄ r z) (Q₄ r (g (Anchor₄ r))))) (g f) := by
  let w := fun z => Weight₄ r z * 10 + Dist₄ (Q₄ r z) (Q₄ r (g (Anchor₄ r)))
  have a (x : Polygon) : w (g x) = SelectedV7144Mark r x := by
    unfold w SelectedV7144Mark
    rw [selectedV7144Invariant r g h]
    obtain ⟨σ,b,t⟩ := h.2
    rw [t,t,selectedV7144Iso]
  have k (x : Polygon) : Mix₄ w (g x) = First₄ r x := by
    rw [selectedV7144Refine.2.1]
    unfold SelectedV7144Mix
    rw [selectedV7144Map g h.1]
    simp only [Finset.sum_map,Equiv.toEmbedding_apply,a]
  change Last₄ r f = Mix₄ (Mix₄ w) (g f)
  rw [selectedV7144Refine.2.2.1]
  have transport (x y : Polygon → ℕ) (m : ∀ z, y (g z) = x z) : Mix₄ x f = Mix₄ y (g f) := by
    unfold SelectedV7144Mix
    rw [selectedV7144Map g h.1]
    simp only [Finset.sum_map,Equiv.toEmbedding_apply,m]
  exact transport (First₄ r) (Mix₄ w) k

theorem selectedV7144Bound (r : Fin 9) (S : Finset (Equiv.Perm Polygon))
    (ok : ∀ g ∈ S, SelectedV7144Sym r g) : S.card ≤ SelectedV7144Order r := by
  rw [← selectedV7144Refine.2.2.2.2 r]
  apply Finset.card_le_card_of_injOn (fun g : Equiv.Perm Polygon => g (Anchor₄ r))
  · intro g hg
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,selectedV7144Invariant r g (ok g hg) _⟩
  · intro g hg h hh e
    change g (Anchor₄ r) = h (Anchor₄ r) at e
    apply Equiv.ext
    intro f
    let z := h.symm (g f)
    have v : h z = g f := h.apply_symm_apply _
    have a := selectedV7144Transport r g (ok g hg) f
    have b := selectedV7144Transport r h (ok h hh) z
    rw [e] at a
    rw [v] at b
    have l := selectedV7144Refine.2.2.2.1 r f z (a.trans b.symm)
    exact v.symm.trans (congrArg h l.symm)

def SelectedV7144Face (i : ℕ) : Polygon :=
  ([.pentagon .north,.pentagon .south,.pentagon (.upper 0),.pentagon (.upper 1),.pentagon (.upper 2),.pentagon (.upper 3),.pentagon (.upper 4),.pentagon (.lower 0),.pentagon (.lower 1),.pentagon (.lower 2),.pentagon (.lower 3),.pentagon (.lower 4),.hexagon (.top 0),.hexagon (.top 1),.hexagon (.top 2),.hexagon (.top 3),.hexagon (.top 4),.hexagon (.bottom 0),.hexagon (.bottom 1),.hexagon (.bottom 2),.hexagon (.bottom 3),.hexagon (.bottom 4),.hexagon (.beltUpper 0),.hexagon (.beltUpper 1),.hexagon (.beltUpper 2),.hexagon (.beltUpper 3),.hexagon (.beltUpper 4),.hexagon (.beltLower 0),.hexagon (.beltLower 1),.hexagon (.beltLower 2),.hexagon (.beltLower 3),.hexagon (.beltLower 4)] : List Polygon).getD i (.pentagon .north)

def SelectedV7144G (r : Fin 9) (u : Fin 4) (f : Polygon) : Polygon :=
  let n : ℕ := ([1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1219929947253323180342050839169391659997491178497,
    1122790248694930034202078216893192996454364352835,
    1299553005697622256207343557181841182986842711146,
    1459980823972598128486511383358617792788444579872,
    1299553005697622256207343557181841182986842711146,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1179920971822080984178805068629612698691921291265,
    855493734336564762293920197908641296291599820005,
    634587946773818866232373986460918783765260602535,
    1459980823972598128486511383358617792788444579872,
    1122790248694930034202078216893192996454364352835,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1459980823972598128486511383358617792788444579872,
    1129971524636239904254605635837764364733462684673,
    1122790248694930034202078216893192996454364352835,
    1439329897931767194249010764060713643422788922474,
    1459980823972598128486511383358617792788444579872,
    1129971524636239904254605635837764364733462684673,
    804678772988052529449764191079923808926171242852,
    703436479255814406817453351017640351527869945995,
    1459980823972598128486511383358617792788444579872,
    1179920971822080984178805068629612698691921291265,
    855493734336564762293920197908641296291599820005,
    634587946773818866232373986460918783765260602535] : List ℕ).getD (4*r.val+u.val) 0
  SelectedV7144Face ((n >>> (5*Key₄ f)) % 32)

def SelectedV7144Coord (r : Fin 9) (u : Fin 4) (i : Fin 6) : Fin 6 :=
  let n : ℕ := ([181896,181896,181896,181896,181896,181896,181896,181896,181896,181448,181448,181896,181896,181896,181896,181896,181896,181840,181896,181840,181896,50856,181896,181896,181896,83784,180888,82776,181896,173832,42792,50856,181896,173832,173832,181896] : List ℕ).getD (4*r.val+u.val) 0
  ⟨(n >>> (3*i.val)) % 8 % 6,by omega⟩

def SelectedV7144Mask (r : Fin 9) (u : Fin 4) : L₆ :=
  let n : ℕ := ([0,0,0,0,0,0,0,0,0,46,34,12,0,12,0,0,0,54,6,48,0,20,0,0,0,46,46,0,0,34,54,20,0,30,54,40] : List ℕ).getD (4*r.val+u.val) 0
  fun i => n.testBit i.val

local notation "G₄" => SelectedV7144G
local notation "C₄" => SelectedV7144Coord
local notation "Order₄" => SelectedV7144Order

set_option maxHeartbeats 1200000000 in
theorem selectedV7144Witnesses :
    (∀ r u f, G₄ r u (G₄ r u f) = f) ∧
    (∀ r u i, C₄ r u (C₄ r u i) = i) ∧
    (∀ r u f z, z ∈ N₄ f ↔ G₄ r u z ∈ N₄ (G₄ r u f)) ∧
    (∀ r u f i, Q₄ r (G₄ r u f) i = (SelectedV7144Mask r u i != Q₄ r f (C₄ r u i))) ∧
    (∀ r, Order₄ r ≤ 4) ∧
    ∀ (r : Fin 9) (u v : Fin 4), u.val < Order₄ r → v.val < Order₄ r →
      G₄ r u (Anchor₄ r) = G₄ r v (Anchor₄ r) → u = v := by decide +kernel

def SelectedV7144Perm (r : Fin 9) (u : Fin 4) : Equiv.Perm Polygon :=
  ⟨G₄ r u,G₄ r u,selectedV7144Witnesses.1 r u,selectedV7144Witnesses.1 r u⟩

theorem selectedV7144Maximum (r : Fin 9) :
    IsGreatest {n : ℕ | ∃ S : Finset (Equiv.Perm Polygon),
      (∀ g ∈ S, SelectedV7144Sym r g) ∧ S.card = n} (Order₄ r) := by
  classical
  obtain ⟨_,a,b,c,d,e⟩ := selectedV7144Witnesses
  let j : Fin (Order₄ r) → Fin 4 := fun i => ⟨i.val,lt_of_lt_of_le i.isLt (d r)⟩
  let g := fun i => SelectedV7144Perm r (j i)
  have inj : Function.Injective g := by
    intro u v h
    have t := e r (j u) (j v) u.isLt v.isLt (congrArg
      (fun w : Equiv.Perm Polygon => w (Anchor₄ r)) h)
    exact Fin.ext (congrArg (fun i : Fin 4 => i.val) t)
  refine ⟨⟨Finset.univ.image g,?_,?_⟩,?_⟩
  · intro y hy
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hy
    exact ⟨b r (j i),⟨C₄ r (j i),C₄ r (j i),a r (j i),a r (j i)⟩,
      SelectedV7144Mask r (j i),fun f => funext (c r (j i) f)⟩
  · rw [Finset.card_image_of_injective _ inj,Finset.card_univ,Fintype.card_fin]
  · rintro n ⟨S,hs,rfl⟩
    exact selectedV7144Bound r S hs

-- A face relabelling can carry the specified pole exchange to a stabilizer.
def SelectedV7144Align (r : Fin 9) (f : Polygon) : Polygon :=
  let n : ℕ := ![1459980823972598128486511383358617792788444579872,1459980823972598128486511383358617792788444579872,1455655998339586796141498034515071077265586718752,1171134042226436624513673416317678322007466318114,1321586577940600963166605496540895647853407473696,586089697027587911205221161094286538294701457637,586089697027587911205221161094286538294701457637,1218279256121208626420457573211168103894746138947,1321586577940600963166605496540895647853407473696] r
  SelectedV7144Face ((n >>> (5*Key₄ f)) % 32)

def SelectedV7144PoleIndex : Fin 9 → Fin 4 := ![0,0,1,1,1,1,2,3,1]

local notation "Align₄" => SelectedV7144Align
local notation "PI₄" => SelectedV7144PoleIndex

set_option maxHeartbeats 900000000 in
theorem selectedV7144Align :
    (∀ r x y, Align₄ r x = Align₄ r y → x = y) ∧
    (∀ r f z, z ∈ N₄ f ↔ Align₄ r z ∈ N₄ (Align₄ r f)) ∧
    ∀ (r : Fin 9), 2 ≤ r.val → ∀ f, Align₄ r (Pole₄ f) = G₄ r (PI₄ r) (Align₄ r f) :=
  by decide +kernel

theorem selectedV7144Polar (r : Fin 9) :
    (∃ g h : Equiv.Perm Polygon, (∀ f z, z ∈ N₄ f ↔ g z ∈ N₄ (g f)) ∧
      SelectedV7144Sym r h ∧ ∀ f, g (Pole₄ f) = h (g f)) ↔ 2 ≤ r.val := by
  classical
  constructor
  · rintro ⟨g,h,_,hs,e⟩
    have k : h ≠ Equiv.refl Polygon := by
      intro he
      have v := e (.pentagon .north)
      rw [he] at v
      exact (by decide +kernel : Pole₄ (.pentagon .north) ≠ .pentagon .north) (g.injective v)
    have idok : SelectedV7144Sym r (Equiv.refl Polygon) := by
      refine ⟨fun _ _ => Iff.rfl,Equiv.refl _,fun _ => false,?_⟩
      intro f
      funext i
      change Q₄ r f i = (false != Q₄ r f i)
      cases Q₄ r f i <;> rfl
    have t := selectedV7144Bound r {h,Equiv.refl Polygon} (by
      intro w hw
      simp only [Finset.mem_insert,Finset.mem_singleton] at hw
      rcases hw with rfl|rfl
      · exact hs
      · exact idok)
    have b : 2 ≤ Order₄ r := by simpa [k] using t
    exact (show ∀ a : Fin 9, 2 ≤ Order₄ a → 2 ≤ a.val by decide) r b
  · intro hr
    obtain ⟨inj,near,t⟩ := selectedV7144Align
    obtain ⟨_,a,b,c,_⟩ := selectedV7144Witnesses
    let u := PI₄ r
    let g := Equiv.ofBijective (Align₄ r)
      ((Fintype.bijective_iff_injective_and_card _).mpr ⟨fun _ _ => inj r _ _,rfl⟩)
    exact ⟨g,SelectedV7144Perm r u,near r,
      ⟨b r u,⟨C₄ r u,C₄ r u,a r u,a r u⟩,SelectedV7144Mask r u,
        fun f => funext (c r u f)⟩,t r hr⟩

theorem selectedV7144PolarBoth (r : Fin 9) (hr : 2 ≤ r.val) (x : P₂) :
    let q := Q₄ r ∘ Align₄ r
    let u := PI₄ r
    let s : Equiv.Perm (Fin 6) := ⟨C₄ r u,C₄ r u,selectedV7144Witnesses.2.1 r u,
      selectedV7144Witnesses.2.1 r u⟩
    Ext₃ q (Pole₄ x.1,!x.2) = Op₂ (Sig₄ s (SelectedV7144Mask r u) (Ext₃ q x)) := by
  obtain ⟨f,b⟩ := x
  funext i
  have k := selectedV7144Witnesses.2.2.2.1 r (PI₄ r) (Align₄ r f) i
  rw [← selectedV7144Align.2.2 r hr f] at k
  cases b
  · exact congrArg Bool.not k
  · exact k.trans ((show ∀ a b : Bool, (a != b) = !(a != !b) by decide) _ _)

#print axioms selectedV7144Square
#print axioms selectedV7144Prune
#print axioms SelectedV7144Check
#print axioms selectedV7144Certificate
#print axioms SelectedV7144Layout
#print axioms selectedV7144Layouts
#print axioms SelectedV7144Near
#print axioms selectedV7144Near
#print axioms SelectedV7144Dist
#print axioms selectedV7144Iso
#print axioms SelectedV7144Index
#print axioms selectedV7144Index
#print axioms SelectedV7144Values
#print axioms selectedV7144Values
#print axioms selectedV7144Separate
#print axioms SelectedV7144K
#print axioms SelectedV7144S
#print axioms SelectedV7144B
#print axioms selectedV7144Klein
#print axioms selectedV7144Both
#print axioms SelectedV7144Frame
#print axioms SelectedV7144Switch
#print axioms selectedV7144Frames
#print axioms SelectedV7144Read
#print axioms SelectedV7144Cost
#print axioms SelectedV7144Total
#print axioms SelectedV7144Min
#print axioms SelectedV7144Plan
#print axioms SelectedV7144Potential
#print axioms selectedV7144Bellman
#print axioms selectedV7144Attain
#print axioms selectedV7144Minimum
#print axioms selectedV7144Nine
#print axioms selectedV7144Resync
#print axioms SelectedV7144Act
#print axioms selectedV7144Physical
#print axioms SelectedV7144Pick
#print axioms SelectedV7144Next
#print axioms selectedV7144Stationary
#print axioms selectedV7144Converge
#print axioms selectedV7144Dynamic
#print axioms selectedV7144Calibration
#print axioms selectedV7144Functor
#print axioms SelectedV7144Anchor
#print axioms SelectedV7144Weight
#print axioms SelectedV7144Mix
#print axioms SelectedV7144WeightCode
#print axioms SelectedV7144First
#print axioms SelectedV7144Last
#print axioms SelectedV7144Mark
#print axioms SelectedV7144Order
#print axioms selectedV7144Refine
#print axioms SelectedV7144Sym
#print axioms selectedV7144Map
#print axioms selectedV7144Invariant
#print axioms selectedV7144Transport
#print axioms selectedV7144Bound
#print axioms SelectedV7144Face
#print axioms SelectedV7144G
#print axioms SelectedV7144Coord
#print axioms SelectedV7144Mask
#print axioms selectedV7144Witnesses
#print axioms SelectedV7144Perm
#print axioms selectedV7144Maximum
#print axioms SelectedV7144Align
#print axioms SelectedV7144PoleIndex
#print axioms selectedV7144Align
#print axioms selectedV7144Polar
#print axioms selectedV7144PolarBoth

end
end KUOS.Architecture.QiC60SharedEdgeV7144
