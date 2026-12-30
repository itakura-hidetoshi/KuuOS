import Lean
namespace Madhyamaka.Ch24V27
#eval Lean.versionString
universe u v
variable {S : Type u}
inductive Reach (R : S → S → Prop) : S → S → Prop where
 | refl (s) : Reach R s s
 | step {s t z} : Reach R s t → R t z → Reach R s z
def NoGain (R : S → S → Prop) (P : S → Prop) := ∀ a b, R a b → ¬ P a → ¬ P b
def New (R : S → S → Prop) (P : S → Prop) (s : S) := ¬ P s ∧ ∃ t, Reach R s t ∧ P t
theorem no_gain_path {R : S → S → Prop} {P : S → Prop} (h : NoGain R P) {s t : S} (p : Reach R s t) (n : ¬ P s) : ¬ P t := by
 induction p with
 | refl => exact n
 | step _ e ih => exact h _ _ e ih
theorem no_gain_iff_paths {R : S → S → Prop} {P : S → Prop} :
 NoGain R P ↔ ∀ s t, Reach R s t → ¬ P s → ¬ P t := by
 constructor
 · exact fun h _ _ p n => no_gain_path h p n
 · exact fun h s t e n => h s t (.step (.refl s) e) n
theorem no_gain_no_new {R : S → S → Prop} {P : S → Prop} (h : NoGain R P) (s : S) : ¬ New R P s := by
 rintro ⟨n,t,p,q⟩
 exact no_gain_path h p n q
theorem fixed_no_gain {R : S → S → Prop} {P : S → Prop} (h : ∀ s t, R s t → (P s ↔ P t)) : NoGain R P :=
 fun s t e n q => n ((h s t e).mpr q)
theorem no_gain_and {R : S → S → Prop} {P Q : S → Prop} (hp : NoGain R P) (hq : NoGain R Q) : NoGain R (fun s => P s ∧ Q s) := by
 intro s t e n ⟨p,q⟩
 apply n
 constructor
 · classical
   exact Classical.byContradiction (fun np => hp s t e np p)
 · classical
   exact Classical.byContradiction (fun nq => hq s t e nq q)
theorem no_gain_or {R : S → S → Prop} {P Q : S → Prop} (hp : NoGain R P) (hq : NoGain R Q) : NoGain R (fun s => P s ∨ Q s) := by
 intro s t e n o
 cases o with
 | inl p => exact hp s t e (fun x => n (.inl x)) p
 | inr q => exact hq s t e (fun x => n (.inr x)) q
structure FourActs (S : Type u) where
 see : S → Prop
 cut : S → Prop
 realize : S → Prop
 cultivate : S → Prop
def AllActs (A : FourActs S) (s : S) := A.see s ∧ A.cut s ∧ A.realize s ∧ A.cultivate s
def NoneActs (A : FourActs S) (s : S) := ¬ A.see s ∧ ¬ A.cut s ∧ ¬ A.realize s ∧ ¬ A.cultivate s
def AllFrozen (R : S → S → Prop) (A : FourActs S) :=
 NoGain R A.see ∧ NoGain R A.cut ∧ NoGain R A.realize ∧ NoGain R A.cultivate
theorem none_retained {R : S → S → Prop} {A : FourActs S} {s t : S} (h : AllFrozen R A) (p : Reach R s t) (n : NoneActs A s) : NoneActs A t :=
 ⟨no_gain_path h.1 p n.1, no_gain_path h.2.1 p n.2.1, no_gain_path h.2.2.1 p n.2.2.1, no_gain_path h.2.2.2 p n.2.2.2⟩
theorem all_acts_no_gain {R : S → S → Prop} {A : FourActs S} (h : AllFrozen R A) : NoGain R (AllActs A) :=
 no_gain_and h.1 (no_gain_and h.2.1 (no_gain_and h.2.2.1 h.2.2.2))
theorem fruit_needs_bridge {A : FourActs S} {F : Fin 4 → S → Prop} (bridge : ∀ i s, F i s → AllActs A s) {s : S} (n : NoneActs A s) : ∀ i, ¬ F i s :=
 fun i f => n.1 (bridge i s f).1
theorem fruit_path_block {R : S → S → Prop} {A : FourActs S} {F : Fin 4 → S → Prop} (bridge : ∀ i s, F i s → AllActs A s) (h : AllFrozen R A) {s t : S} (n : NoneActs A s) (p : Reach R s t) : ∀ i, ¬ F i t :=
 fruit_needs_bridge bridge (none_retained h p n)
theorem independent_fruit_freeze {R : S → S → Prop} {F : Fin 4 → S → Prop} (h : ∀ i, NoGain R (F i)) {s t : S} (p : Reach R s t) (n : ∀ i, ¬ F i s) : ∀ i, ¬ F i t :=
 fun i => no_gain_path (h i) p (n i)
def Can (R : S → S → Prop) (P : S → Prop) (s : S) := ∃ t, Reach R s t ∧ P t
theorem joint_implies_individual {R : S → S → Prop} {P Q : S → Prop} {s : S} (h : Can R (fun t => P t ∧ Q t) s) : Can R P s ∧ Can R Q s := by
 obtain ⟨t,p,hp,hq⟩ := h
 exact ⟨⟨t,p,hp⟩,⟨t,p,hq⟩⟩
def fork (a b : Nat) : Prop := a = 0 ∧ (b = 1 ∨ b = 2)
theorem fork_left : Can fork (fun s => s = 1) 0 :=
 ⟨1,.step (.refl 0) ⟨rfl,.inl rfl⟩,rfl⟩
theorem fork_right : Can fork (fun s => s = 2) 0 :=
 ⟨2,.step (.refl 0) ⟨rfl,.inr rfl⟩,rfl⟩
theorem fork_no_joint : ¬ Can fork (fun s => s = 1 ∧ s = 2) 0 := by
 rintro ⟨s,_,a,b⟩
 omega
def grow (_ : Bool) (b : Bool) := b = true
def mixed : FourActs Bool := ⟨fun _ => False, fun b => b = true, fun _ => False, fun _ => False⟩
theorem fixed_seeing : NoGain grow mixed.see := by intro a b e n p; exact p
theorem cut_can_grow : New grow mixed.cut false :=
 ⟨by intro h; exact Bool.noConfusion h, true, .step (.refl false) rfl, rfl⟩
theorem seeing_not_enough : ¬ AllFrozen grow mixed := by
 intro h
 exact no_gain_no_new h.2.1 false cut_can_grow
def absent : FourActs Bool := ⟨fun _ => False, fun _ => False, fun _ => False, fun _ => False⟩
theorem absent_acts : NoneActs absent false := ⟨id,id,id,id⟩
theorem fruits_not_excluded_without_bridge :
 NoneActs absent false ∧ (fun (_ : Fin 4) (_ : Bool) => True) 0 false :=
 ⟨absent_acts, True.intro⟩
structure Status where
 causePresent : Bool
 painPresent : Bool
 recognized : Bool
 trained : Bool
 fruit : Bool
 reported : Bool
def before : Status := ⟨true,true,false,false,false,false⟩
def observe : Status := {before with recognized := true}
def train : Status := {before with trained := true}
def report : Status := {before with reported := true}
def cutCause : Status := {before with causePresent := false}
def temporaryStop : Status := {before with painPresent := false}
theorem recognition_not_cut : observe.recognized = true ∧ observe.causePresent = true := ⟨rfl,rfl⟩
theorem cut_not_cessation : cutCause.causePresent = false ∧ cutCause.painPresent = true := ⟨rfl,rfl⟩
theorem training_not_fruit : train.trained = true ∧ train.fruit = false := ⟨rfl,rfl⟩
theorem label_not_fruit : report.reported = true ∧ report.fruit = false := ⟨rfl,rfl⟩
theorem cessation_not_recognized : temporaryStop.painPresent = false ∧ temporaryStop.recognized = false := ⟨rfl,rfl⟩
theorem observed_stop_not_stable : temporaryStop.painPresent = false ∧ before.painPresent = true := ⟨rfl,rfl⟩
variable {W : Type u} {Act : Type v}
def Common (B : W → Prop) (ok : W → Act → Prop) (a : Act) := (∃ w, B w) ∧ ∀ w, B w → ok w a
def Worldwise (B : W → Prop) (ok : W → Act → Prop) := ∀ w, B w → ∃ a, ok w a
theorem common_worldwise {B : W → Prop} {ok : W → Act → Prop} {a : Act} (h : Common B ok a) : Worldwise B ok :=
 fun w b => ⟨a,h.2 w b⟩
theorem empty_not_common {ok : W → Act → Prop} {a : Act} : ¬ Common (fun _ => False) ok a := by
 rintro ⟨⟨w,b⟩,_⟩
 exact b
def permitted (w a : Bool) := w = a
theorem each_world_permitted : Worldwise (fun _ => True) permitted := fun w _ => ⟨w,rfl⟩
theorem no_common_action : ¬ ∃ a, Common (fun _ => True) permitted a := by
 rintro ⟨a,_,h⟩
 have x := h false True.intro
 have y := h true True.intro
 exact Bool.noConfusion (x.trans y.symm)
theorem after_discriminator (b : Bool) : Common (fun w => w = b) permitted b :=
 ⟨⟨b,rfl⟩,fun _ h => h⟩
theorem same_observation_no_policy {O : Type} (obs : Bool → O) (h : obs false = obs true) : ¬ ∃ p : O → Bool, ∀ w, permitted w (p (obs w)) := by
 rintro ⟨p,hp⟩
 have e := congrArg p h
 exact Bool.noConfusion ((hp false).trans (e.trans (hp true).symm))
theorem common_refine {B C : W → Prop} {ok : W → Act → Prop} {a : Act} (h : Common B ok a) (sub : ∀ w, C w → B w) (ne : ∃ w, C w) : Common C ok a :=
 ⟨ne,fun w c => h.2 w (sub w c)⟩
def Eligible (B : W → Prop) (ok : W → Act → Prop) (auth : Act → Prop) (a : Act) := Common B ok a ∧ auth a
theorem authority_separate {B : W → Prop} {ok : W → Act → Prop} {auth : Act → Prop} {a : Act} (n : ¬ auth a) : ¬ Eligible B ok auth a :=
 fun h => n h.2
theorem common_not_authorized (b : Bool) : Common (fun w => w = b) permitted b ∧ ¬ Eligible (fun w => w = b) permitted (fun _ => False) b :=
 ⟨after_discriminator b,authority_separate id⟩
-- A historical dependency is weaker than requiring all practices now.
def Prior (R : S → S → Prop) (P : S → Prop) (s t : S) :=
 ∃ z, Reach R s z ∧ P z ∧ Reach R z t
theorem reach_trans {R : S → S → Prop} {s t z : S} (p : Reach R s t) (q : Reach R t z) : Reach R s z := by
 induction q with
 | refl => exact p
 | step _ e ih => exact .step ih e
theorem prior_no_gain {R : S → S → Prop} {P : S → Prop} {s t : S} (h : NoGain R P) (n : ¬ P s) :
 ¬ Prior R P s t := by
 rintro ⟨z,p,pz,_⟩
 exact no_gain_path h p n pz
theorem historical_fruit_block {R : S → S → Prop} {A : FourActs S} {F : Fin 4 → S → Prop} {s t : S}
 (h : NoGain R A.cultivate) (n : ¬ A.cultivate s)
 (bridge : ∀ i, F i t → Prior R A.cultivate s t) : ∀ i, ¬ F i t :=
 fun i f => prior_no_gain h n (bridge i f)
def line (a b : Nat) := b = a + 1
theorem prior_not_current :
 Prior line (fun x => x = 1) 0 2 ∧ ¬ (2 : Nat) = 1 :=
 ⟨⟨1,.step (.refl 0) rfl,rfl,.step (.refl 1) rfl⟩,by decide⟩
theorem prior_reachable {R : S → S → Prop} {P : S → Prop} {s t : S} (h : Prior R P s t) : Reach R s t := by
 obtain ⟨z,p,_,q⟩ := h
 exact reach_trans p q
-- A bounded strong policy is distinct from a merely possible path.
inductive Win {B : Type u} {A : Type v} (ok : B → A → Prop) (out : B → A → B → Prop) (goal : B → Prop) : Nat → B → Prop where
 | done (n b) : goal b → Win ok out goal n b
 | move {n b a} : ok b a → (∃ c, out b a c) → (∀ c, out b a c → Win ok out goal n c) → Win ok out goal (n+1) b
theorem win_zero {B : Type u} {A : Type v} {ok : B → A → Prop} {out : B → A → B → Prop} {goal : B → Prop} {b : B} :
 Win ok out goal 0 b ↔ goal b := by
 constructor
 · intro h
   cases h with
   | done _ _ h => exact h
 · exact fun h => .done 0 b h
theorem win_has_possible_path {B : Type u} {A : Type v} {ok : B → A → Prop} {out : B → A → B → Prop} {goal : B → Prop} {n : Nat} {b : B}
 (h : Win ok out goal n b) : ∃ c, Reach (fun b c => ∃ a, ok b a ∧ out b a c) b c ∧ goal c := by
 induction h with
 | done _ b g => exact ⟨b,.refl b,g⟩
 | move k ne _ ih =>
   obtain ⟨d,e⟩ := ne
   obtain ⟨c,p,g⟩ := ih d e
   exact ⟨c,reach_trans (.step (.refl _) ⟨_,k,e⟩) p,g⟩
def riskyOut (b : Bool) (_ : Unit) (c : Bool) := b = c ∨ c = true
theorem risky_possible : Can (fun b c => ∃ a : Unit, True ∧ riskyOut b a c) (fun b => b = true) false :=
 ⟨true,.step (.refl false) ⟨(),True.intro,.inr rfl⟩,rfl⟩
theorem risky_not_strong (n : Nat) : ¬ Win (fun (_ : Bool) (_ : Unit) => True) riskyOut (fun b => b = true) n false := by
 induction n with
 | zero =>
   intro h
   cases h with
   | done _ _ g => exact Bool.noConfusion g
 | succ n ih =>
   intro h
   cases h with
   | done _ _ g => exact Bool.noConfusion g
   | move _ _ all => exact ih (all false (.inl rfl))
end Madhyamaka.Ch24V27
#print axioms Madhyamaka.Ch24V27.no_gain_path
#print axioms Madhyamaka.Ch24V27.no_gain_iff_paths
#print axioms Madhyamaka.Ch24V27.no_gain_no_new
#print axioms Madhyamaka.Ch24V27.fixed_no_gain
#print axioms Madhyamaka.Ch24V27.no_gain_and
#print axioms Madhyamaka.Ch24V27.no_gain_or
#print axioms Madhyamaka.Ch24V27.none_retained
#print axioms Madhyamaka.Ch24V27.all_acts_no_gain
#print axioms Madhyamaka.Ch24V27.fruit_needs_bridge
#print axioms Madhyamaka.Ch24V27.fruit_path_block
#print axioms Madhyamaka.Ch24V27.independent_fruit_freeze
#print axioms Madhyamaka.Ch24V27.joint_implies_individual
#print axioms Madhyamaka.Ch24V27.fork_left
#print axioms Madhyamaka.Ch24V27.fork_right
#print axioms Madhyamaka.Ch24V27.fork_no_joint
#print axioms Madhyamaka.Ch24V27.fixed_seeing
#print axioms Madhyamaka.Ch24V27.cut_can_grow
#print axioms Madhyamaka.Ch24V27.seeing_not_enough
#print axioms Madhyamaka.Ch24V27.absent_acts
#print axioms Madhyamaka.Ch24V27.fruits_not_excluded_without_bridge
#print axioms Madhyamaka.Ch24V27.recognition_not_cut
#print axioms Madhyamaka.Ch24V27.cut_not_cessation
#print axioms Madhyamaka.Ch24V27.training_not_fruit
#print axioms Madhyamaka.Ch24V27.label_not_fruit
#print axioms Madhyamaka.Ch24V27.cessation_not_recognized
#print axioms Madhyamaka.Ch24V27.observed_stop_not_stable
#print axioms Madhyamaka.Ch24V27.common_worldwise
#print axioms Madhyamaka.Ch24V27.empty_not_common
#print axioms Madhyamaka.Ch24V27.each_world_permitted
#print axioms Madhyamaka.Ch24V27.no_common_action
#print axioms Madhyamaka.Ch24V27.after_discriminator
#print axioms Madhyamaka.Ch24V27.same_observation_no_policy
#print axioms Madhyamaka.Ch24V27.common_refine
#print axioms Madhyamaka.Ch24V27.authority_separate
#print axioms Madhyamaka.Ch24V27.common_not_authorized
#print axioms Madhyamaka.Ch24V27.reach_trans
#print axioms Madhyamaka.Ch24V27.prior_no_gain
#print axioms Madhyamaka.Ch24V27.historical_fruit_block
#print axioms Madhyamaka.Ch24V27.prior_not_current
#print axioms Madhyamaka.Ch24V27.prior_reachable
#print axioms Madhyamaka.Ch24V27.win_zero
#print axioms Madhyamaka.Ch24V27.win_has_possible_path
#print axioms Madhyamaka.Ch24V27.risky_possible
#print axioms Madhyamaka.Ch24V27.risky_not_strong
