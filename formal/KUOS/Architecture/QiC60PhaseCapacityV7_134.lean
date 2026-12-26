import KUOS.Architecture.QiC60PhaseOrbitV7_133

/-! Finite probes, incidence enumeration, robust memory and split detection. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7134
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
set_option maxHeartbeats 16000000
noncomputable section

local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6

local notation "M₈" => Option P₅





-- A directed edge is degree * vertex + cyclic port. Six bits per reverse port.
def SelectedV7134Flip (table i : ℕ) := (table >>> (6*i)) % 64
def SelectedV7134Ico : ℕ := 1307704431574875137070263886029457933019925995812223032478353880178870087299710554966509183586082238026019461
def SelectedV7134Dual : ℕ := 1606520875521227204088682638452630276282350445100761616944444991581660137788897505596272337489027456424240197
def SelectedV7134V (i : ℕ) : Vertex :=
  match i with
  | 0 => .north
  | 1 => .upper 0
  | 2 => .upper 1
  | 3 => .upper 2
  | 4 => .upper 3
  | 5 => .upper 4
  | 6 => .lower 0
  | 7 => .lower 1
  | 8 => .lower 2
  | 9 => .lower 3
  | 10 => .lower 4
  | _ => .south
def SelectedV7134T (i : ℕ) : Triangle :=
  match i with
  | 0 => .top 0
  | 1 => .top 4
  | 2 => .top 1
  | 3 => .top 2
  | 4 => .top 3
  | 5 => .beltUpper 0
  | 6 => .beltUpper 4
  | 7 => .beltLower 4
  | 8 => .beltUpper 1
  | 9 => .beltLower 0
  | 10 => .beltUpper 2
  | 11 => .beltLower 1
  | 12 => .beltUpper 3
  | 13 => .beltLower 2
  | 14 => .beltLower 3
  | 15 => .bottom 0
  | 16 => .bottom 4
  | 17 => .bottom 1
  | 18 => .bottom 2
  | _ => .bottom 3

theorem selectedV7134Tables :
    (∀ i : Fin 60, let j := SelectedV7134Flip SelectedV7134Ico i.val
                   j < 60 ∧ SelectedV7134Flip SelectedV7134Ico j = i.val ∧
                   ∃ e : OrigEdge, let x := SelectedV7134V (i.val/5)
                                   let y := SelectedV7134V (j/5)
                                   endpoints e = (x,y) ∨ endpoints e = (y,x)) ∧
    (∀ i : Fin 60, let j := SelectedV7134Flip SelectedV7134Dual i.val
                   j < 60 ∧ SelectedV7134Flip SelectedV7134Dual j = i.val ∧
                   ∃ k, SelectedV7132Peer (SelectedV7134T (i.val/3)) k = SelectedV7134T (j/3)) := by
  decide

-- Compare every rotation, its mirror, the reversed word and its mirror.
def SelectedV7134Min (b cap key : ℕ) : ℕ → ℕ → Bool
  | 0,_ => true
  | n+1,w => decide (key ≤ w) && decide (key ≤ cap-1-w) &&
      SelectedV7134Min b cap key n (w / b + w % b * (cap / b))

-- Depth-first enumeration, rooted at directed edge 0. Turn digits exclude backtracking.
-- Low 16 bits count rooted words. High bits count dihedral and mirror minima.
def SelectedV7134DFS (d table cap : ℕ) : ℕ → ℕ → ℕ → ℕ → ℕ → ℕ → ℕ
  | 0,i,_,w,r,_ =>
    if i = 0 then
      if SelectedV7134Min (d-1) cap w (60/d) w && SelectedV7134Min (d-1) cap w (60/d) r
      then 65537 else 1
    else 0
  | n+1,i,seen,w,r,p =>
    let mask := 1 <<< (i/d)
    if seen &&& mask = 0 then
      let j := SelectedV7134Flip table i
      let go := fun k => SelectedV7134DFS d table cap n
        (j/d*d + (j%d+1+k)%d) (seen ||| mask) (w*(d-1)+k) (r+p*k) (p*(d-1))
      go 0 + go 1 + (if d = 5 then go 2 + go 3 else 0)
    else 0

set_option maxHeartbeats 800000000 in
theorem selectedV7134Seventeen :
    SelectedV7134DFS 5 SelectedV7134Ico (4^12) 12 0 0 0 0 1 = 17*65536+512 := by
  decide +kernel

set_option maxHeartbeats 800000000 in
theorem selectedV7134One :
    SelectedV7134DFS 3 SelectedV7134Dual (2^20) 20 0 0 0 0 1 = 65536+20 := by
  decide +kernel


section Clock
local notation "B₁₂" => SelectedV7132BranchIndex
local notation "Adj₀" => SelectedV7133Adj

def SelectedV7134Other : Dart → Vertex
  | .first e => (endpoints e).2
  | .second e => (endpoints e).1

theorem selectedV7134Cross (a b : Dart) (e : a.endpoint ≠ b.endpoint) :
    Adj₀ a b ↔ SelectedV7134Other a = b.endpoint ∧ SelectedV7134Other b = a.endpoint := by
  have same : ∀ t : AroundEdge, (edgeEndpoints (.around t)).1.endpoint =
      (edgeEndpoints (.around t)).2.endpoint := by decide
  have unique : ∀ x y : Dart, x.endpoint = y.endpoint →
      SelectedV7134Other x = SelectedV7134Other y → x = y := by decide
  constructor
  · rintro ⟨f,h|h⟩
    · have u := congrArg Prod.fst h
      have v := congrArg Prod.snd h
      change (edgeEndpoints f).1 = a at u
      change (edgeEndpoints f).2 = b at v
      subst a b
      cases f with
      | cross _ => exact ⟨rfl,rfl⟩
      | around t => exact False.elim (e (same t))
    · have u := congrArg Prod.fst h
      have v := congrArg Prod.snd h
      change (edgeEndpoints f).1 = b at u
      change (edgeEndpoints f).2 = a at v
      subst a b
      cases f with
      | cross _ => exact ⟨rfl,rfl⟩
      | around t => exact False.elim (e (same t).symm)
  · rintro ⟨h,k⟩
    cases a with
    | first f =>
      have z : Dart.second f = b := unique _ _ h k.symm
      exact ⟨.cross f,Or.inl (by rw [← z]; rfl)⟩
    | second f =>
      have z : Dart.first f = b := unique _ _ h k.symm
      exact ⟨.cross f,Or.inr (by rw [← z]; rfl)⟩

def SelectedV7134Hits (d : Fin 60 → Dart) :=
  Finset.univ.filter (fun i => Adj₀ (d i) (d (i+1)))

theorem selectedV7134Bound (d : Fin 60 → Dart) (p : Fin 12 ↪ Vertex)
    (inj : Function.Injective d) (loc : ∀ i, (d i).endpoint = p (B₁₂ i)) :
    (SelectedV7134Hits d).card ≤ 12 := by
  have next (i : Fin 60) : (d (i+1)).endpoint = p (B₁₂ i + 1) := by
    rw [loc,(selectedV7132Tick i).2]
  have tip (i : Fin 60) (hi : i ∈ SelectedV7134Hits d) :
      SelectedV7134Other (d i) = p (B₁₂ i + 1) := by
    have h : (d i).endpoint ≠ (d (i+1)).endpoint := by
      rw [loc,next]
      exact p.injective.ne ((show ∀ a : Fin 12, a ≠ a+1 by decide) _)
    exact ((selectedV7134Cross _ _ h).mp (Finset.mem_filter.mp hi).2).1.trans (next i)
  have unique : ∀ x y : Dart, x.endpoint = y.endpoint →
      SelectedV7134Other x = SelectedV7134Other y → x = y := by decide
  have h : Set.InjOn B₁₂ (↑(SelectedV7134Hits d) : Set (Fin 60)) := by
    intro i hi j hj eq
    apply inj
    apply unique
    · rw [loc,loc,eq]
    · rw [tip i hi,tip j hj,eq]
  rw [← Finset.card_image_iff.mpr h]
  exact (Finset.card_le_univ _).trans (by rw [Fintype.card_fin])

theorem selectedV7134NoGo (d : Fin 60 → Dart) (p : Fin 12 ↪ Vertex)
    (inj : Function.Injective d) (loc : ∀ i, (d i).endpoint = p (B₁₂ i)) :
    ¬ ∀ i, Adj₀ (d i) (d (i+1)) := by
  intro all
  have h := selectedV7134Bound d p inj loc
  have e : SelectedV7134Hits d = Finset.univ := by
    ext i
    simp only [SelectedV7134Hits,Finset.mem_filter,all,and_true]
  rw [e,Finset.card_univ,Fintype.card_fin] at h
  omega

def SelectedV7134Optimal (i : Fin 60) : Dart :=
  let j := B₁₂ i
  let shift : P₅ := match j.val with
    | 0 | 1 | 2 | 4 | 6 | 11 => 1
    | 3 | 5 | 10 => 4
    | 7 | 9 => 2
    | _ => 0
  let x := (SelectedV7132Ten i).1
  selectedV7123Pent (SelectedV7132Branch j) (shift + if j = 10 then -x else x)

theorem selectedV7134Sharp :
    Function.Bijective SelectedV7134Optimal ∧
    (∀ i, (SelectedV7134Optimal i).endpoint = SelectedV7132Branch (B₁₂ i)) ∧
    (SelectedV7134Hits SelectedV7134Optimal).card = 12 := by
  have h : ∀ i j, SelectedV7134Optimal i = SelectedV7134Optimal j → i = j := by decide
  refine ⟨(Fintype.bijective_iff_injective_and_card _).mpr
    ⟨fun i j => h i j,by decide⟩,by decide,?_⟩
  let s : Finset (Fin 60) := {6,8,10,13,15,40,43,45,48,50,53,59}
  have k : ∀ i, Adj₀ (SelectedV7134Optimal i) (SelectedV7134Optimal (i+1)) ↔ i ∈ s := by
    unfold s
    decide
  have e : SelectedV7134Hits SelectedV7134Optimal = s := by
    ext i
    simp only [SelectedV7134Hits,Finset.mem_filter,Finset.mem_univ,true_and,k]
  rw [e]
  unfold s
  decide
end Clock

-- Flag symmetries of the two rotation systems. Binary paths: 0 turns and 1 crosses.
section Flags
local notation "D₆₀" => Fin 60

def SelectedV7134Port (dual rev : Bool) (i : D₆₀) : D₆₀ :=
  let d : ℕ := if dual then 3 else 5
  ⟨(i.val/d*d + (i.val%d + (if rev then d-1 else 1))%d)%60,Nat.mod_lt _ (by decide)⟩

def SelectedV7134Rev (dual : Bool) (i : D₆₀) : D₆₀ :=
  ⟨SelectedV7134Flip (if dual then SelectedV7134Dual else SelectedV7134Ico)
    i.val % 60,Nat.mod_lt _ (by decide)⟩

def SelectedV7134PathCode (dual : Bool) (i : D₆₀) :=
  let tab : ℕ := if dual then 628057738346862398666298842940393657878807854874520647222347426635026810355296857791448939646587152518404400905314302288039721875754958564158924448692377122274295092834432280072495049933593000199427022233519152602330585372614371328001
    else 503902144481033588568827438285104080901618042603497099693734371597983936781049355482786606743366841028710413452423124872789420283879058049887224296757676298376114936771728432537608764882925570125941820406379508072064449609954710536193
  (tab >>> (13*i.val)) % 8192

def SelectedV7134Follow (dual rev : Bool) (x : D₆₀) : ℕ → ℕ → D₆₀
  | 0,_ => x
  | n+1,p =>
    if p ≤ 1 then x else
      let y := SelectedV7134Follow dual rev x n (p/2)
      if p%2 = 1 then SelectedV7134Rev dual y else SelectedV7134Port dual rev y

def SelectedV7134Act (dual rev : Bool) (x i : D₆₀) :=
  SelectedV7134Follow dual rev x 13 (SelectedV7134PathCode dual i)

def SelectedV7134Law (d b : Bool) (g : D₆₀ → D₆₀) :=
  ∀ i, g (SelectedV7134Rev d i) = SelectedV7134Rev d (g i) ∧
    g (SelectedV7134Port d false i) = SelectedV7134Port d b (g i)

theorem selectedV7134Paths : ∀ d i, SelectedV7134Act d false 0 i = i := by decide +kernel

set_option maxHeartbeats 800000000 in
theorem selectedV7134Transport :
    ∀ d b x, SelectedV7134Act d b x 0 = x ∧ SelectedV7134Law d b (SelectedV7134Act d b x) := by
  unfold SelectedV7134Law
  decide +kernel

theorem selectedV7134Unique (d b : Bool) (g : D₆₀ → D₆₀) (h : SelectedV7134Law d b g) :
    g = SelectedV7134Act d b (g 0) := by
  have aux (n p : ℕ) : g (SelectedV7134Follow d false 0 n p) =
      SelectedV7134Follow d b (g 0) n p := by
    induction n generalizing p with
    | zero => rfl
    | succ n ih =>
      rw [SelectedV7134Follow,SelectedV7134Follow]
      by_cases e : p ≤ 1
      · simp only [e,↓reduceIte]
      · simp only [if_neg e]
        split
        · rw [(h _).1,ih]
        · rw [(h _).2,ih]
  funext i
  exact (congrArg g (selectedV7134Paths d i)).symm.trans (aux 13 (SelectedV7134PathCode d i))

theorem selectedV7134Flags (d b : Bool) (x : D₆₀) :
    ∃! g : D₆₀ → D₆₀, g 0 = x ∧ SelectedV7134Law d b g ∧ Function.Bijective g := by
  let a := SelectedV7134Act d b x
  obtain ⟨root,law⟩ := selectedV7134Transport d b x
  have sur : Function.Surjective a := by
    have back : ∀ dual rev i, ∃ j, SelectedV7134Act dual rev i j = 0 := by
      let idx := fun (dual rev : Bool) (i : D₆₀) =>
        let k := SelectedV7134Flip (if dual then 1538273609188441932868940120996900551376183821126699843700188332464273457324545252118436965543554659955249280 else 2198837046302107825762203473265452651088247836474194411755366741997599061285962920015649571298542372820365568) i.val
        let j := if rev then SelectedV7134Flip (if dual then 1527262886235897859429539396702417831669086848678057649648883948620032550737034192676926767550297468650393728 else 2125462870159364344400644112159560228317155725496852847286026888136272840196155301427119862576420843717931264) k else k
        (⟨j%60,Nat.mod_lt _ (by decide)⟩ : D₆₀)
      have check : ∀ dual rev i, SelectedV7134Act dual rev i (idx dual rev i) = 0 := by
        unfold idx
        decide +kernel
      exact fun dual rev i => ⟨_,check dual rev i⟩
    obtain ⟨o,ho⟩ := back d b x
    have aux (n p : ℕ) : ∃ y, a y = SelectedV7134Follow d false 0 n p := by
      induction n generalizing p with
      | zero => exact ⟨o,ho⟩
      | succ n ih =>
        obtain ⟨y,hy⟩ := ih (p/2)
        rw [SelectedV7134Follow]
        split
        · exact ⟨o,ho⟩
        · split
          · exact ⟨SelectedV7134Rev d y,(law y).1.trans (congrArg (SelectedV7134Rev d) hy)⟩
          · cases b
            · exact ⟨SelectedV7134Port d false y,(law y).2.trans
                (congrArg (SelectedV7134Port d false) hy)⟩
            · let z := SelectedV7134Port d true y
              have inv : ∀ dual j, SelectedV7134Port dual false (SelectedV7134Port dual true j) = j ∧
                  SelectedV7134Port dual true (SelectedV7134Port dual false j) = j := by decide
              have hz : a y = SelectedV7134Port d true (a z) :=
                (congrArg a (inv d y).1).symm.trans (law z).2
              exact ⟨z,((inv d (a z)).1.symm.trans
                (congrArg (SelectedV7134Port d false) (hz.symm.trans hy)))⟩
    intro j
    obtain ⟨y,e⟩ := aux 13 (SelectedV7134PathCode d j)
    exact ⟨y,e.trans (selectedV7134Paths d j)⟩
  refine ⟨a,⟨root,law,?_⟩,?_⟩
  · exact ⟨(Finite.injective_iff_surjective).mpr sur,sur⟩
  · rintro g ⟨gx,h,_⟩
    exact (selectedV7134Unique _ _ _ h).trans (congrArg (SelectedV7134Act d b) gx)
end Flags

section Tests
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

def SelectedV7134Fits (k : ℕ) (S : Set ℕ) :=
  ∃ q : List Bool → Fin k, ∀ x y, q x = q y → ∀ z n, n ∈ S →
    SelectedV7133Test G (x ++ z) (i,n) = SelectedV7133Test G (y ++ z) (i,n)

theorem selectedV7134Budget {k : ℕ} {S : Set ℕ} (h : SelectedV7134Fits i k S) :
    S ⊆ Set.Iio k := by
  obtain ⟨q,run⟩ := h
  intro n hn
  let w := fun a : Fin (n+2) => List.replicate a.val false
  have sep (a b : Fin (n+2)) (lt : a.val < b.val) (e : q (w a) = q (w b)) : False := by
    let z := List.replicate (n+1-b.val) false
    have eq := run _ _ e z n hn
    change SelectedV7131Out i.val.1 i.val.2 ((w a ++ z).drop n) =
      SelectedV7131Out i.val.1 i.val.2 ((w b ++ z).drop n) at eq
    rw [selectedV7131Detect _ _ i.property.2.2,selectedV7131Detect _ _ i.property.2.2] at eq
    have l : ((w a ++ z).drop n).length = 0 := by
      simp only [List.length_drop,List.length_append,w,z,List.length_replicate]
      omega
    have r : ((w b ++ z).drop n).length = 1 := by
      simp only [List.length_drop,List.length_append,w,z,List.length_replicate]
      omega
    rw [List.length_eq_zero_iff.mp l] at eq
    cases h' : (w b ++ z).drop n with
    | nil => rw [h'] at r; cases r
    | cons _ _ => rw [h'] at eq; cases eq
  have inj : Function.Injective (fun a => q (w a)) := by
    intro a b e
    rcases lt_trichotomy a.val b.val with h|h|h
    · exact False.elim (sep a b h e)
    · exact Fin.ext h
    · exact False.elim (sep b a h e.symm)
  have card := Fintype.card_le_of_injective _ inj
  rw [Fintype.card_fin,Fintype.card_fin] at card
  change n < k
  omega

theorem selectedV7134Maximal {k : ℕ} (S : Set ℕ) :
    SelectedV7134Fits i k S ↔ ∃ T, S ⊆ T ∧ Maximal (SelectedV7134Fits i k) T := by
  constructor
  · intro h
    have fin : {T | SelectedV7134Fits i k T}.Finite :=
      (Set.finite_Iio k).powerset.subset (fun _ a => selectedV7134Budget i a)
    exact fin.exists_le_maximal (a := S) h
  · rintro ⟨T,sub,m⟩
    obtain ⟨q,ok⟩ := m.1
    exact ⟨q,fun x y e z n hn => ok x y e z n (sub hn)⟩

theorem selectedV7134NoMax (S : Set ℕ) (k : ℕ) (h : SelectedV7134Fits i k S) :
    ∃ T, S ⊂ T ∧ ∃ m, SelectedV7134Fits i m T := by
  obtain ⟨q,run⟩ := h
  let P := Fin (k+1) → Option Bool
  let u : List Bool → P := fun w j => (w.drop j.val).head?
  have no : k ∉ S := fun m => (lt_irrefl k) (selectedV7134Budget i ⟨q,run⟩ m)
  refine ⟨insert k S,⟨Set.subset_insert _ _,fun back => no (back (Set.mem_insert k S))⟩,
    Fintype.card (Fin k × P),fun w => Fintype.equivFin _ (q w,u w),?_⟩
  intro x y e z n hn
  have p : (q x,u x) = (q y,u y) := (Fintype.equivFin _).injective e
  rcases Set.mem_insert_iff.mp hn with eq|m
  · subst n
    change SelectedV7131Out i.val.1 i.val.2 ((x ++ z).drop k) =
      SelectedV7131Out i.val.1 i.val.2 ((y ++ z).drop k)
    rw [selectedV7131Detect _ _ i.property.2.2,selectedV7131Detect _ _ i.property.2.2]
    have a (j : ℕ) (hj : j ≤ k) : (x.drop j).head? = (y.drop j).head? :=
      congrFun (congrArg Prod.snd p) ⟨j,Nat.lt_succ_of_le hj⟩
    suffices aux : ∀ (m : ℕ) (l r : List Bool), (∀ j ≤ m, (l.drop j).head? = (r.drop j).head?) →
        ((l ++ z).drop m).head? = ((r ++ z).drop m).head? from aux k x y a
    intro m
    induction m with
    | zero =>
      intro l r h
      have b := h 0 le_rfl
      cases l <;> cases r <;> simp only [List.drop_zero,List.head?_nil,
        List.head?_cons,List.nil_append,List.cons_append] at b ⊢ <;> first | exact b | rfl | contradiction
    | succ m ih =>
      intro l r h
      have b := h 0 (Nat.zero_le _)
      cases l <;> cases r
      · rfl
      · cases b
      · cases b
      · exact ih _ _ (fun j hj => h (j+1) (Nat.succ_le_succ hj))
  · exact run x y (congrArg Prod.fst p) z n m
end Tests

section Redundancy
local notation "Q₀" => SelectedV7132State

-- A word of length n is within f adversarial symbol changes.
def SelectedV7134Close {n : ℕ} (f : ℕ) (a b : Fin n → H₆) :=
  ∃ S : Finset (Fin n), S.card ≤ f ∧ ∀ i, i ∉ S → a i = b i

def SelectedV7134Safe {n : ℕ} (f : ℕ) (c : Q₀ → Fin n → H₆) :=
  ∀ r x y, SelectedV7134Close f (c x) r → SelectedV7134Close f (c y) r → x = y

theorem selectedV7134Distance {n f : ℕ} (c : Q₀ → Fin n → H₆) :
    SelectedV7134Safe f c ↔
      ∀ (S : Finset (Fin n)), S.card ≤ 2*f → ∀ x y, (∀ i, i ∉ S → c x i = c y i) → x = y := by
  constructor
  · intro h S hs x y e
    obtain ⟨A,sub,card⟩ := Finset.exists_subset_card_eq (show min f S.card ≤ S.card from min_le_right _ _)
    let r : Fin n → H₆ := fun i => if i ∈ A then c y i else c x i
    apply h r x y
    · exact ⟨A,card.trans_le (min_le_left _ _),fun i hi => (if_neg hi).symm⟩
    · refine ⟨S \ A,?_,?_⟩
      · have t := Finset.card_sdiff_add_card_eq_card sub
        omega
      · intro i hi
        by_cases a : i ∈ A
        · exact (if_pos a).symm
        · have t : i ∉ S := fun b => hi (Finset.mem_sdiff.mpr ⟨b,a⟩)
          exact (e i t).symm.trans (if_neg a).symm
  · rintro h r x y ⟨A,m,p⟩ ⟨B,k,q⟩
    apply h (A ∪ B) ((Finset.card_union_le _ _).trans (by omega)) x y
    intro i hi
    exact (p i (fun e => hi (Finset.mem_union_left _ e))).trans
      (q i (fun e => hi (Finset.mem_union_right _ e))).symm

theorem selectedV7134Lower {n f : ℕ} (c : Q₀ → Fin n → H₆)
    (safe : SelectedV7134Safe f c) : 2*f+2 ≤ n := by
  by_contra bad
  have sep := (selectedV7134Distance c).mp safe
  cases n with
  | zero =>
    exact selectedV7133Loss (fun _ => 0) (fun x y _ =>
      sep ∅ (by simp) x y (fun i => Fin.elim0 i))
  | succ m =>
    apply selectedV7133Loss (fun x => c x 0)
    intro x y h
    apply sep (Finset.univ.erase 0) _ x y
    · intro i hi
      have k : i = 0 := by simpa using hi
      rw [k]
      exact h
    · rw [Finset.card_erase_of_mem (Finset.mem_univ _),Finset.card_univ,Fintype.card_fin]
      omega

-- Affine polynomials of degree at most one over five symbols, with the slope at infinity.
def SelectedV7134RS (x : Q₀) (i : Fin 6) : H₆ :=
  let p := SelectedV7133Encode x
  let a : P₅ := ↑((p.1.val*6+p.2.val)/5)
  let b : P₅ := ↑((p.1.val*6+p.2.val)%5)
  let r := if i.val = 5 then a else a * (i.val : P₅) + b
  ↑r.val

theorem selectedV7134Two : ∀ x y i j, i ≠ j →
    SelectedV7134RS x i = SelectedV7134RS y i →
    SelectedV7134RS x j = SelectedV7134RS y j → x = y := by decide

theorem selectedV7134OptimalCode (f : ℕ) (limit : f ≤ 2) :
    ∃ c : Q₀ → Fin (2*f+2) → H₆, SelectedV7134Safe f c := by
  let g : Fin (2*f+2) → Fin 6 := fun i => ⟨i.val,by omega⟩
  refine ⟨fun x i => SelectedV7134RS x (g i),?_⟩
  rw [selectedV7134Distance]
  intro S h x y ok
  have size : 1 < (Finset.univ \ S).card := by
    have a := Finset.card_sdiff_add_card_eq_card (Finset.subset_univ S)
    rw [Finset.card_univ,Fintype.card_fin] at a
    omega
  obtain ⟨i,hi,j,hj,ne⟩ := Finset.one_lt_card.mp size
  exact selectedV7134Two x y (g i) (g j) (fun t => ne (Fin.ext
    (congrArg (fun z : Fin 6 => z.val) t))) (ok i (Finset.mem_sdiff.mp hi).2)
    (ok j (Finset.mem_sdiff.mp hj).2)

-- A local decoder need only return a word consistent with the fault bound.
theorem selectedV7134Heal {n f : ℕ} (c : Q₀ → Fin n → H₆) (safe : SelectedV7134Safe f c)
    (r : ℕ → Fin n → H₆) (x : Q₀) (N : ℕ)
    (fault : ∀ m ≥ N, SelectedV7134Close f (c x) (r m))
    (s : ℕ → Fin n → H₆) (grant : ℕ → Fin n → Prop)
    (fair : ∀ i, ∃ m ≥ N, grant m i)
    (run : ∀ m ≥ N, ∀ i, (grant m i → ∃ y, SelectedV7134Close f (c y) (r m) ∧ s (m+1) i = c y i) ∧
      (¬ grant m i → s (m+1) i = s m i)) : ∃ M, ∀ m ≥ M, s m = c x := by
  classical
  choose t bound hit using fair
  have good (m : ℕ) (h : N ≤ m) (i : Fin n) (g : grant m i) : s (m+1) i = c x i := by
    obtain ⟨y,k,e⟩ := (run m h i).1 g
    rw [e,safe _ y x k (fault m h)]
  refine ⟨Finset.univ.sup (fun i => t i + 1),?_⟩
  intro m hm
  funext i
  have ht : t i + 1 ≤ m :=
    le_trans (Finset.le_sup (f := fun j => t j + 1) (Finset.mem_univ i)) hm
  clear hm
  induction m, ht using Nat.le_induction with
  | base => exact good _ (bound i) i (hit i)
  | succ m h ih =>
    have b := (bound i).trans (Nat.le_of_succ_le h)
    by_cases a : grant m i
    · exact good m b i a
    · exact ((run m b i).2 a).trans ih
end Redundancy

section Split
universe a b c d
variable {A : Type a} [Category.{b} A] {B : Type c} [Category.{d} B]
  (F : A ⥤ B) (L : B ⥤ A) (e : 𝟭 A ≅ F ⋙ L) {X : A} (p q : X ⟶ X)

include e in
theorem selectedV7134Split : SelectedV7133Keep F p q := by
  let s : X ≅ L.obj (F.obj X) := e.app X
  have nat (a : X ⟶ X) : a ≫ s.hom = s.hom ≫ L.map (F.map a) :=
    e.hom.naturality a
  refine ⟨?_,?_,?_⟩
  · intro ne eq
    apply ne
    apply (cancel_mono (s.hom)).mp
    exact (nat p).trans ((congrArg (fun w => s.hom ≫ L.map w) eq).trans (nat q).symm)
  · rintro bad ⟨Z,i,j,h⟩
    apply bad
    refine ⟨L.obj Z,s.hom ≫ L.map i,s.hom ≫ L.map j,?_⟩
    rw [← Category.assoc,nat,Category.assoc,← L.map_comp,h,L.map_comp,
      ← Category.assoc q,nat q,Category.assoc]
  · intro bad iso
    apply bad
    have t : p = s.hom ≫ L.map (F.map p) ≫ s.inv := by
      rw [← Category.assoc,← nat,Category.assoc,s.hom_inv_id,Category.comp_id]
    rw [t]
    letI : IsIso (F.map p) := iso
    infer_instance
end Split

section Stack


open CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV49 (NativeCocont)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118 (stackGen stackDReverse directedObject)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed arbitrarySite)
set_option backward.isDefEq.respectTransparency false
universe w
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
local notation "Tr₀" => SelectedV7129Trace u v
local notation "J₀" => SelectedV7129Site Tr₀
variable (E : Type w) [Bicategory.{0,0} E]


local notation "T₀" => SelectedV7130Stack Tr₀


theorem selectedV7134Extension (R : Pseudofunctor (StackObjects J₀) E) (h : NativeCocont R)
    (L : (R.obj T₀ ⟶ R.obj T₀) ⥤ (T₀ ⟶ T₀))
    (e : 𝟭 (T₀ ⟶ T₀) ≅ (R.mapFunctor T₀ T₀) ⋙ L) :
    (directedObject J₀ (constructed J₀) E ⟨R,h⟩).val.obj (SelectedV7130System Tr₀) =
      R.obj T₀ ∧ ∀ (X' : T₀ ⟶ T₀) (p q : X' ⟶ X'),
        SelectedV7133Keep (R.mapFunctor T₀ T₀) p q :=
  ⟨selectedV7132Evaluate u v E R h,fun _ p q => selectedV7134Split _ L e p q⟩
end Stack

-- Keep both orientations. A class is represented by the least cyclic reading
-- among the two directions and their global mirrors.
def SelectedV7134Key (b cap : ℕ) : ℕ → ℕ → ℕ → ℕ → ℕ
  | 0,_,_,k => k
  | n+1,u,v,k =>
    let rot := fun w => w / b + w % b * (cap / b)
    let best := min (min u (cap-1-u)) (min v (cap-1-v))
    SelectedV7134Key b cap n (rot u) (rot v) (min best k)

def SelectedV7134Words (d table : ℕ) : ℕ → ℕ → ℕ → ℕ → ℕ → ℕ → List (ℕ × ℕ)
  | 0,i,_,w,r,_ =>
    if i = 0 then [(w,r)] else []
  | n+1,i,seen,w,r,p =>
    let mask := 1 <<< (i/d)
    if seen &&& mask = 0 then
      let j := SelectedV7134Flip table i
      let go := fun k => SelectedV7134Words d table n
        (j/d*d + (j%d+1+k)%d) (seen ||| mask) (w*(d-1)+k) (r+p*k) (p*(d-1))
      go 0 ++ go 1 ++ (if d = 5 then go 2 ++ go 3 else [])
    else []


def SelectedV7134Orbits (d table : ℕ) : Finset ℕ :=
  let n := 60/d
  let cap := (d-1)^n
  ((SelectedV7134Words d table n 0 0 0 0 1).map
    (fun p => SelectedV7134Key (d-1) cap n p.1 p.2 cap)).toFinset

set_option maxHeartbeats 800000000 in
theorem selectedV7134Counts :
    (SelectedV7134Orbits 5 SelectedV7134Ico).card = 17 ∧
    (SelectedV7134Orbits 3 SelectedV7134Dual).card = 1 := by
  decide +kernel

theorem selectedV7134Class (d table k : ℕ) :
    k ∈ SelectedV7134Orbits d table ↔
    ∃ p ∈ SelectedV7134Words d table (60/d) 0 0 0 0 1,
      SelectedV7134Key (d-1) ((d-1)^(60/d)) (60/d) p.1 p.2 ((d-1)^(60/d)) = k := by
  simp only [SelectedV7134Orbits,List.mem_toFinset,List.mem_map]

theorem selectedV7134Repeat (d : Fin 60 → Dart) :
    (∀ i, (d i).endpoint ≠ (d (i+1)).endpoint ∧ SelectedV7133Adj (d i) (d (i+1))) ↔
    (∀ i, (d i).endpoint ≠ (d (i+1)).endpoint ∧
      SelectedV7134Other (d i) = (d (i+1)).endpoint ∧ d (i+1+1) = d i) := by
  have unique : ∀ x y : Dart, x.endpoint = y.endpoint →
      SelectedV7134Other x = SelectedV7134Other y → x = y := by decide
  constructor
  · intro h i
    obtain ⟨a,b⟩ := (selectedV7134Cross _ _ (h i).1).mp (h i).2
    obtain ⟨c,e⟩ := (selectedV7134Cross _ _ (h (i+1)).1).mp (h (i+1)).2
    exact ⟨(h i).1,a,unique _ _ (c.symm.trans b) (e.trans a.symm)⟩
  · intro h i
    refine ⟨(h i).1,(selectedV7134Cross _ _ (h i).1).mpr ⟨(h i).2.1,?_⟩⟩
    rw [(h (i+1)).2.1,(h i).2.2]

theorem selectedV7134NoLift (d : Fin 60 → Dart) (p : Fin 12 ↪ Vertex)
    (loc : ∀ i, (d i).endpoint = p (SelectedV7132BranchIndex i)) :
    ¬ ∀ i, SelectedV7133Adj (d i) (d (i+1)) := by
  intro h
  have e : ∀ i, (d i).endpoint ≠ (d (i+1)).endpoint := by
    intro i
    rw [loc,loc,(selectedV7132Tick i).2]
    exact p.injective.ne ((show ∀ a : Fin 12, a ≠ a+1 by decide) _)
  have z := congrArg Dart.endpoint (((selectedV7134Repeat d).mp (fun i => ⟨e i,h i⟩) 0).2.2)
  rw [loc,loc] at z
  exact (show SelectedV7132BranchIndex (0+1+1) ≠ SelectedV7132BranchIndex 0 by decide) (p.injective z)

#print axioms SelectedV7134Flip
#print axioms SelectedV7134Ico
#print axioms SelectedV7134Dual
#print axioms SelectedV7134V
#print axioms SelectedV7134T
#print axioms selectedV7134Tables
#print axioms SelectedV7134Min
#print axioms SelectedV7134DFS
#print axioms selectedV7134Seventeen
#print axioms selectedV7134One
#print axioms SelectedV7134Other
#print axioms selectedV7134Cross
#print axioms SelectedV7134Hits
#print axioms selectedV7134Bound
#print axioms selectedV7134NoGo
#print axioms SelectedV7134Optimal
#print axioms selectedV7134Sharp
#print axioms SelectedV7134Port
#print axioms SelectedV7134Rev
#print axioms SelectedV7134PathCode
#print axioms SelectedV7134Follow
#print axioms SelectedV7134Act
#print axioms SelectedV7134Law
#print axioms selectedV7134Paths
#print axioms selectedV7134Transport
#print axioms selectedV7134Unique
#print axioms selectedV7134Flags
#print axioms SelectedV7134Fits
#print axioms selectedV7134Budget
#print axioms selectedV7134Maximal
#print axioms selectedV7134NoMax
#print axioms SelectedV7134Close
#print axioms SelectedV7134Safe
#print axioms selectedV7134Distance
#print axioms selectedV7134Lower
#print axioms SelectedV7134RS
#print axioms selectedV7134Two
#print axioms selectedV7134OptimalCode
#print axioms selectedV7134Heal
#print axioms selectedV7134Split
#print axioms selectedV7134Extension
#print axioms SelectedV7134Key
#print axioms SelectedV7134Words
#print axioms SelectedV7134Orbits
#print axioms selectedV7134Counts
#print axioms selectedV7134Class
#print axioms selectedV7134Repeat
#print axioms selectedV7134NoLift

end
end KUOS.Architecture.QiC60SharedEdgeV7134
