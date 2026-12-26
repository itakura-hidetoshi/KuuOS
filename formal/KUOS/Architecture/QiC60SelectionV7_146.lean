import KUOS.Architecture.QiC60ConcordanceV7_145

/-! Shared search certificates, polar choices and changing observations.
Copyright Hidetoshi Itakura. No exhaustive external enumeration is assumed. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7146
open KUOS.Architecture.QiC60SharedEdgeV7145
open KUOS.Architecture.QiC60SharedEdgeV7144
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


local notation "Q₄" => SelectedV7144Layout
local notation "N₄" => SelectedV7144Near
local notation "Dist₄" => SelectedV7144Dist
local notation "State₄" => (Fin 6 → Bool) × ZMod 5 × Fin 60
local notation "Act₄" => SelectedV7144Act
local notation "Eta₄" => SelectedV7140Eta
local notation "Face₅" => SelectedV7144Face

local notation "A₅" => SelectedV7145Auto
local notation "Row₅" => SelectedV7145Row
local notation "Low₅" => SelectedV7145Low
local notation "Param₅" => Fin 120 × Equiv.Perm (Fin 6) × (L₆)
local notation "Order₅" => SelectedV7144Order
local notation "Im₅" => SelectedV7145Image
local notation "Orb₅" => SelectedV7145Orbit
-- An earlier node may cover a smaller domain. No tree expansion is required.
local notation "Dom₆" => Polygon → Finset (L₆)
def SelectedV7146Node (U : Dom₆) : Prop :=
  ∀ q : Polygon → (L₆), Function.Bijective (Ext₃ q) → (∀ f, q f ∈ U f) →
    Score₃ q ≤ 56 ∧ (Score₃ q = 56 → ∃ r x, q = Im₅ r x)

theorem selectedV7146Budget (U : Dom₆) (B : Finset Edge)
    (bound : B.card < 56) (ok : ∀ e, SelectedV7145Possible U e → e ∈ B) :
    SelectedV7146Node U := by
  intro q bij mem
  refine ⟨selectedV7145Leaf U B bound.le ok q bij mem,fun eq => ?_⟩
  exfalso
  apply (not_le_of_gt bound)
  rw [← eq]
  unfold SelectedV7142Score SelectedV7142One
  rw [Finset.sum_boole,Nat.cast_id]
  apply Finset.card_le_card
  intro e he
  obtain ⟨i,t⟩ := (Finset.mem_filter.mp he).2
  apply ok e
  refine ⟨_,mem (faceAt e false),i,?_⟩
  rw [funext t]
  exact mem _

theorem selectedV7146Collision (U : Dom₆) (a b : Polygon) (ne : a ≠ b)
    (h : ∀ x ∈ U a, ∀ y ∈ U b, x = y ∨ x = Op₂ y) : SelectedV7146Node U := by
  intro q bij mem
  obtain ⟨inj,opp⟩ := (selectedV7142Complete q).mp bij
  rcases h _ (mem a) _ (mem b) with e|e
  · exact (ne (inj e)).elim
  · exact (opp a b e).elim

theorem selectedV7146Terminal (U : Dom₆) (r : Fin 9) (x : Param₅)
    (h : ∀ f, ∀ y ∈ U f, y = Im₅ r x f) : SelectedV7146Node U := by
  intro q _ m
  have e : q = Im₅ r x := funext fun f => h f _ (m f)
  exact ⟨le_of_eq ((congrArg Score₃ e).trans (selectedV7145Valid r x).2),fun _ => ⟨r,x,e⟩⟩

theorem selectedV7146DAG (D : ℕ → (Dom₆)) (root : ℕ)
    (step : ∀ n ≤ root, SelectedV7146Node (D n) ∨
      ∃ f i, ∀ b, ∃ j < n, ∀ z, SelectedV7145Split (D n) f i b z ⊆ D j z) :
    SelectedV7146Node (D root) := by
  suffices ∀ n ≤ root, SelectedV7146Node (D n) from this root le_rfl
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    rcases step n hn with h|⟨f,i,h⟩
    · exact h
    intro q bij mem
    obtain ⟨j,hj,sub⟩ := h (q f i)
    apply ih j hj (le_trans hj.le hn) q bij
    intro z
    exact sub z (Finset.mem_filter.mpr ⟨mem z,fun e => by rw [e]⟩)

def SelectedV7146Row : Fin 3 → Fin 9 := ![3,5,7]
def SelectedV7146Kind : Fin 10 → Fin 3 := ![0,0,0,0,1,1,1,1,2,2]
def SelectedV7146Move : Fin 10 → Fin 120 := ![24,26,44,46,50,59,60,67,32,54]
def SelectedV7146Layout (r : Fin 10) : Polygon → (L₆) :=
  SelectedV7143Word (![2842318390436622217279889354340420317809691575851818254730,4411199654142839131693243505874084225930987272141196132746,2768756298742122785390638919540500297452649785356221238966,4337636089614355688475554121615416338003605728132147596982,4168772039174980426473131499949312133552245393860247348748,1619339715071548876438997235987807276890798132329522480652,6127016275203995640483549563962702119536866066996210099364,439799331176943203338918645490903355175813313296324445348,807592577045042848600056737247017988156004580216457398546,853570926954267325761988481404989187216078186523142472112] r)
def SelectedV7146Mask (r : Fin 10) : L₆ :=
  fun i => (366006826857186060 : ℕ).testBit (6*r.val+i.val)
def SelectedV7146Sym (r : Fin 10) : Equiv.Perm (Fin 6) :=
  ![Equiv.refl _,Equiv.refl _,Equiv.refl _,Equiv.refl _,Equiv.swap 1 5,Equiv.swap 1 5,Equiv.swap 1 5,Equiv.swap 1 5,Equiv.swap 1 5,Equiv.swap 1 5] r

local notation "Q₆" => SelectedV7146Layout
local notation "Row₆" => SelectedV7146Row
local notation "Kind₆" => SelectedV7146Kind
local notation "Move₆" => SelectedV7146Move

set_option maxHeartbeats 1000000000 in
theorem selectedV7146Polar (r : Fin 10) :
    Q₆ r = Q₄ (Row₆ (Kind₆ r)) ∘ A₅ (Move₆ r) ∧ Score₃ (Q₆ r) = 56 ∧
    ∀ f, Q₆ r (Pole₄ f) = Sig₄ (SelectedV7146Sym r) (SelectedV7146Mask r) (Q₆ r f) := by
  have t : ∀ j f i, Q₆ j f i = Q₄ (Row₆ (Kind₆ j)) (A₅ (Move₆ j) f) i ∧
      Q₆ j (Pole₄ f) i = Sig₄ (SelectedV7146Sym j) (SelectedV7146Mask j) (Q₆ j f) i :=
    by decide +kernel
  exact ⟨funext fun f => funext fun i => (t r f i).1,
    (show ∀ j, Score₃ (Q₆ j) = 56 by decide +kernel) r,
    fun f => funext fun i => (t r f i).2⟩

def SelectedV7146Min : Fin 10 → ℕ := ![64,64,62,58,60,62,64,62,64,60]
def SelectedV7146Low : Fin 3 → ℕ := ![58,60,60]
def SelectedV7146Winner : Fin 3 → Fin 10 := ![3,4,9]

def SelectedV7146Plan (r : Fin 10) (t : Tick₃) : Port₃ :=
  let n : ℕ := ![395162026468948345171474548676852309459957181354198050,397227402318857601137720139443819710880275559584405154,444937849034085027426368119090113266530426712084501138,437214086913134938088646919047118185414865920816678930,445016760335022906276299314062851785096570496786890786,61894358896072435265458190524695751692311229241857696,383977806491561772051723556651291042393445934235501730,383885640544557498234235374965502973191037565005054114,397032562823455344300708953868411979266396406634895010,444495470961121735533490132521670533382787927849156864] r
  (⟨(n >>> (3*t.val+1)) % 4 % 3,by omega⟩,n.testBit (3*t.val))

def SelectedV7146Potential (r : Fin 10) (t : Tick₃) (p : Port₃) : ℕ :=
  let n : ℕ := ![21511334750927248515503293786063336570308917222443810909577187795033351131500145114781429019427679398560393905800681561563073094561762455176425700879196867548265638387138316605529625748857564584776592038569020880363735635567536438842638591716358126094639965368030536139660437110572282598861968243586290659387932632180466023360030044644875935202516879767398075171633653678461391142933370737197248814072992253300394975245494820351442285468174240449885328938316954247230882212485438020027138085370047603330520249438250770326743764177741481759024,13130296794712561317802108504770121477774627540077745097816719123437515747841698249729682346466054016279762892973903901971692996857328828041391111758158289164766044835380669402670294857026226174128386060797551385792227440437550926932984209405812129376292077977472462351603122198569878970409047574632411744461181746263024776606200483911903995650878462605706238171299552742535590596697776244444658658622933410822910394344945505315429360985613104161734350343095941989622663535592831406864732580892807605633307880014106286476235119506709087908024,11310312933716878614429215449143251161078093810232850309085041183857563475768459483682323817911167138296643987775090784550069270983737173378784994077508689979744564917614911719260326723994988683038076674835829781822958977299014515252516502912045985506715426540063566480696888911787231873926242285834220127021805563710277667085274050114869134458617978587946277729538217408192308244359941877785148873757709651734609283832148967796455196027302997752604866542924824479452333536821229911830398189893203470451739850733770654303116931096875431403620,8796001546592290793291724367580250491920095110839872707797512504651834056414053379483771032211375148466888964695218566537872269248392741404760530632167699623477854358159540730211788926056069613473783626843404873272448684447012942425286616599619297089860859854068197987683740059663240902542104472252506136044969353627142427984170927492554136678846482756668576933014334632404901759755814992903083258456428418842621497398291923940101200385083101962588826617794332462444514350334330982342261058088785668467810280571710536600787434171929760636996,12567472619506587773446635774806297638739218484646938378635643315471151567008965678243143723624920172874371780155168932256483409026924835912205891562367865989067620977267449333853788036678178152727986576342840317856700062584743870833613166818122197179306262054967583754591024725899701132951570818743812996331410409797644352718837909881327204442606140351620536175501278334162884663518542851595685749133169917231877852476602998244071118586911457479192839623608415032596580327395323008718392076961588169787202955026736375843947615600666340290740,10192837213733993796087081926907250769003535095089529827515003593279018820224042086662748789405694920818034872166172762327027996104604607896983652390444935841158153565635648996029203851210042346931167109096452464586357305095467564763687077648658287182962984057925507156325898059804676762860870901958547064906003208264537739731863041734797583632285108656364079792953850235290239609847286664031079601159779776901307637764743741921360322820634632797563161452524740267668678799011864965058331254906630922092529296640097968918163033048329945637008,21511334750927248515499740815491807500051427672477462986756770627855178117589779154825780558179230457941649740311158916349533804106228077379710811998099051795849742100928979065813090464486045917760198612779044222980438113194625801738834422073527382696431538792675037789236617327815806268300285509734193185274018964661035992618989409055267437407231954736783522821035092560447364335804440111141947709963734214992878380930787957486721218357670678665956490586801638816630876814174246272319086736890115892102572127343355700125788989997879086272816,15085872317699230833022356437276921855163948882306373577770290150126488829011398462417273097122953130212829211938229369554358211500362625981876533506193195300190364505872157295333841220375255103436230193913858244851951062734224486376558942802734129429008370368546279796177642436083596557824720236442287273974749449174239207110166367724809791061316208482018705268568466853377835395048270153122837544694327607561019780766263937727861144888445933441193789286256029347328034463269730382756378338365186412756975508730960590104890573049371868424406,21511334750927248515503293786063336570308917222443810909577187795033351131500145114781424810468226146475744190490129727830483746597660416406822734969195763914894762714202998441951968003840833519119583998053774495982969959978147484981684082077823795760882686795786813393639856112330187667450603400072205292305837806800666737920853577725390506412461584290982104223269848055742501661507410286762153019726767905979741325608599367095912269213205765393741798601150000226526789112561320367915465187299948358533537768912427266839797119843859945476400,8376949648911647264323778896809375688541300458843153166121474793443329003269561363171974417546690654811508398732176435351072605064534617766577020227639593135605546777540697881671931974260314468037452661605735019020477235378450028877337383119195001602346896402315834669342654976397520764209370943173709286794661868945804165911734820626277181696553159042224925004801836915811194454545843538389430502710952411308116568345487741424259678613616165840377553906645496708300728204881305664397878279717481276404656398071817948246628688945632667238460] r
  (n >>> (10*(3*t.val+p.1.val))) % 1024

local notation "D₆" => SelectedV7146Potential
local notation "M₆" => SelectedV7146Min
local notation "Cost₆" => SelectedV7145Cost
local notation "Total₆" => SelectedV7145Total
local notation "Low₆" => SelectedV7146Low
local notation "Win₆" => SelectedV7146Winner

set_option maxHeartbeats 1800000000 in
theorem selectedV7146Bellman : ∀ (r : Fin 10) (t : Tick₃) (p z : Port₃),
    D₆ r (t+1) z + M₆ r ≤ D₆ r t p + 60 * Cost₆ (Q₆ r) t p z := by decide +kernel

set_option maxHeartbeats 600000000 in
theorem selectedV7146Attain : ∀ r, Total₆ (Q₆ r) (SelectedV7146Plan r) = M₆ r := by decide +kernel

theorem selectedV7146Minimum (r : Fin 10) : IsLeast (Set.range (Total₆ (Q₆ r))) (M₆ r) := by
  refine ⟨⟨SelectedV7146Plan r,selectedV7146Attain r⟩,?_⟩
  rintro _ ⟨p,rfl⟩
  let shift : Equiv.Perm (Fin 60) := {
    toFun := fun i => i+1
    invFun := fun i => i-1
    left_inv := fun i => add_sub_cancel_right i 1
    right_inv := fun i => sub_add_cancel i 1 }
  have k := Finset.sum_le_sum (s := Finset.univ)
    (fun t _ => selectedV7146Bellman r t (p t) (p (t+1)))
  have sh : (∑ t : Tick₃, D₆ r (t+1) (p (t+1))) = ∑ t : Tick₃, D₆ r t (p t) :=
    Equiv.sum_comp shift (fun t => D₆ r t (p t))
  rw [Finset.sum_add_distrib,Finset.sum_add_distrib,sh,← Finset.mul_sum,
    Finset.sum_const,Finset.card_univ,Fintype.card_fin,smul_eq_mul] at k
  unfold SelectedV7145Total
  omega


def SelectedV7146Case (r : Fin 3) (i : Fin 120) : ℕ :=
  let n : ℕ := ![760684388741288039932057378148317597430035090001637297097687167784923521203717790355907118450261963011750168358181668693323929305437240128935961148592193693636677790402056751513148242683197996486549306039893661615027619185919305463784065720251964165384822730501050272576942191321747240444843886468529283146672618340005767762969953466577810395965470081647147270568900250845299524643161616316885201552582441008778918153842446688107657739205122386911644539175126042289054574261167497478910523744920585721275022063470794784391197178874743000386496327947093576873290838974508268998148596230948833642824209249880430837045981041653870481011461902375445375020159529422318932075895295525101669094627505541318653746202545616254477564033719496816287349406244790710142481434167820982784774841864872961721971956322827549262679981785345768474829944697515076471990666864126002738064104312169365788829595316098331880567914996118236008505541795525940932239028527520595750337398675624874602168853539858322967363634794613386495579538264823356612399963698831549919493489323623277227567495948271904,760684389024665057024259226173242517239831306693573877844386841076827202424775829742722389774292842486297574351587513238019493493002284670994285935496139304508949861305605732955647154280992044729634201059214697821339330406453050271361831821098819420407049236146574795687716468557260055641177811445952121145137719399559568891517475360426626363098916259460619335440691015276590076309864948115953541278490082750258046491224213446905437807438204722423372171365558736654868084754776055482775803846280726077843879795969877325264702891437232610162037146508645826703020133795817481090748267041788047629895044589847106155450675857583548108173400548906406930864321086302103416609994445163291360918730317130283606302561069521781291467366759516004844010681855073906711931817350169996661318012031353217738996049505508783453762854583114522644476893673960120976766357075703915860771881138516899713275334091204966975824371936169776797037921547092525709991841831831844853540402807206892608264559634373066035870089149663462837573254487435079998762421054141564612449652593301223991076963672392160,3803421943139686161511426716881372629685433090960872903962415137550326115567716651910470520796302480061501128308236558265639751350577630001797284820570932342288027814448254416284064910684888341488943373999317118955837764732681816310210302216946267605966046610242188218160633951691197781860652775520424183293275541778956870873418565912743405710742206952289003614563875858337002670543597566922127297942599886105091997822476859721199228701845050175592037977748090859840317417236818097677836373001636058522549197779009900499747239069757955478038090321817095470497608408922067506051352257394815000553661911487004637953466802330096930094223394610268536914653610959902917884498380074888562931077376911818904326919900304651989751068269220838337595720409779005039195574725968338831547790702116281908491553781662542783721007380644513307518666475797134291417479736206857442669191903668490059447828653016926899392735444534917769886857584589161883970594018616284595235712841392317560749522660203963767987547031055552698261412519634778188934995342229622391138547623601592318255234345445884576] r
  (n >>> (30*i.val)) % 1073741824

def SelectedV7146Index (n : ℕ) : Fin 10 := ⟨n%64%10,by omega⟩
local notation "Idx₆" => SelectedV7146Index
local notation "Bits₆" => SelectedV7145Bits
local notation "Sh₆" => SelectedV7145Shuffle

set_option maxHeartbeats 1400000000 in
theorem selectedV7146Cases : ∀ (r : Fin 3) (i : Fin 120),
    let n := SelectedV7146Case r i
    let q := Q₄ (Row₆ r) ∘ A₅ i
    if n%64 < 32 then
      Kind₆ (Idx₆ n) = r ∧ (∀ j, Sh₆ n (Sh₆ n j) = j) ∧
      ∀ f j, Q₆ (Idx₆ n) f j = (Bits₆ n j != q f (Sh₆ n j))
    else
      let a := Face₅ (n%32)
      let b := Face₅ (n/64)
      Dist₄ (q a) (q b) ≠ Dist₄ (q (Pole₄ a)) (q (Pole₄ b)) := by decide +kernel

theorem selectedV7146Lower (r : Fin 3) (i : Fin 120) (p : Plan₄)
    (σ : Equiv.Perm (Fin 6)) (b : L₆)
    (h : ∀ f, Q₄ (Row₆ r) (A₅ i (Pole₄ f)) = Sig₄ σ b (Q₄ (Row₆ r) (A₅ i f))) :
    Low₆ r ≤ Total₆ (Q₄ (Row₆ r) ∘ A₅ i) p := by
  let n := SelectedV7146Case r i
  let q := Q₄ (Row₆ r) ∘ A₅ i
  have t := selectedV7146Cases r i
  by_cases c : n%64 < 32
  · dsimp only at t
    rw [if_pos c] at t
    obtain ⟨a,d,k⟩ := t
    let s : Equiv.Perm (Fin 6) := ⟨Sh₆ n,Sh₆ n,d,d⟩
    change Low₆ r ≤ Total₆ q p
    rw [← selectedV7145Transfer q (Q₆ (Idx₆ n)) s (Bits₆ n) (fun f => funext (k f)) p]
    have v := (show ∀ j, Low₆ (Kind₆ j) ≤ M₆ j by decide) (Idx₆ n)
    change Kind₆ (Idx₆ n) = r at a
    rw [a] at v
    exact le_trans v ((selectedV7146Minimum (Idx₆ n)).2 ⟨p,rfl⟩)
  · have u : ∀ x y, Dist₄ (q x) (q y) = Dist₄ (q (Pole₄ x)) (q (Pole₄ y)) := by
      intro x y
      change Dist₄ (q x) (q y) = Dist₄ (Q₄ (Row₆ r) (A₅ i (Pole₄ x))) (Q₄ (Row₆ r) (A₅ i (Pole₄ y)))
      rw [h,h,selectedV7144Iso]
      rfl
    dsimp only at t
    rw [if_neg c] at t
    exact (t (u _ _)).elim

def SelectedV7146Admissible (r : Fin 3) (n : ℕ) : Prop :=
  ∃ (g : Equiv.Perm Polygon) (p : Plan₄) (σ : Equiv.Perm (Fin 6)) (b : L₆),
    (∀ f z, z ∈ N₄ f ↔ g z ∈ N₄ (g f)) ∧
    (∀ f, Q₄ (Row₆ r) (g (Pole₄ f)) = Sig₄ σ b (Q₄ (Row₆ r) (g f))) ∧
    Total₆ (Q₄ (Row₆ r) ∘ g) p = n

theorem selectedV7146Joint (r : Fin 3) :
    IsLeast {n | SelectedV7146Admissible r n} (Low₆ r) ∧
    ¬ SelectedV7146Admissible r 56 := by
  have low (n : ℕ) (u : SelectedV7146Admissible r n) : Low₆ r ≤ n := by
    obtain ⟨g,p,σ,b,h,t,rfl⟩ := u
    obtain ⟨i,k,_⟩ := selectedV7145All g h
    have e : (g : Polygon → Polygon) = A₅ i := funext k
    rw [e] at t ⊢
    exact selectedV7146Lower r i p σ b t
  refine ⟨⟨?_,fun n hn => low n hn⟩,fun t =>
    (not_le_of_gt ((show ∀ a, 56 < Low₆ a by decide) r)) (low 56 t)⟩
  let w := Win₆ r
  have e : Q₆ w = Q₄ (Row₆ r) ∘ A₅ (Move₆ w) := by
    rw [(selectedV7146Polar w).1,show Kind₆ w = r from (show ∀ a, Kind₆ (Win₆ a) = a by decide) r]
  refine ⟨SelectedV7145Perm (Move₆ w),SelectedV7146Plan w,SelectedV7146Sym w,
    SelectedV7146Mask w,selectedV7145Near _,?_,?_⟩
  · have t := (selectedV7146Polar w).2.2
    rw [e] at t
    exact t
  · have t := selectedV7146Attain w
    rw [e] at t
    exact t.trans ((show ∀ a, M₆ (Win₆ a) = Low₆ a by decide) r)

open scoped Classical
set_option maxRecDepth 2048 in
theorem selectedV7146Exact (all : Finset (Polygon → (L₆))) (full : ∀ z, z ∈ all)
    (P : Finset (Param₅)) (hp : ∀ x, x ∈ P) (size : P.card = 120 * 46080)
    (root : SelectedV7146Node (fun _ => Finset.univ)) :
    (all.filter (fun q => Function.Bijective (Ext₃ q) ∧ Score₃ q = 56)).card = 23500800 := by
  apply le_antisymm _ (selectedV7145LowerCount all full)
  rw [← selectedV7145Union P hp size]
  apply Finset.card_le_card
  intro q h
  obtain ⟨_,bij,e⟩ := Finset.mem_filter.mp h
  obtain ⟨r,x,rfl⟩ := (root q bij (fun _ => Finset.mem_univ _)).2 e
  exact Finset.mem_biUnion.mpr ⟨r,Finset.mem_univ _,Finset.mem_image.mpr ⟨x,hp x,rfl⟩⟩

-- A fixed-face generator preserves each parity. An orbit partition certificate
-- need only propagate arbitrary invariant binary functions to the block sums.
def SelectedV7146Fixed (S : Finset (Fin 120)) (c : Polygon → Bool) :=
  ∀ i ∈ S, (∃ f, A₅ i f = f) → ∀ z, c (A₅ i z) = c z

theorem selectedV7146Obstruction (q : Polygon → (L₆)) (bij : Function.Bijective (Ext₃ q))
    (S : Finset (Fin 120))
    (sym : ∀ i ∈ S, ∃ (σ : Equiv.Perm (Fin 6)) (b : L₆), ∀ f, q (A₅ i f) = Sig₄ σ b (q f))
    (blocks : 20 < S.card → ∀ c, SelectedV7146Fixed S c →
      ∃ a b d : Bool, (∑ f, (c f).toNat) = 8*a.toNat + 12*b.toNat + 12*d.toNat ∨
        (∑ f, (c f).toNat) = 12*a.toNat + 20*b.toNat) :
    S.card ≤ 20 := by
  by_contra! h
  have t : SelectedV7146Fixed S (fun f => Par₄ (q f)) := by
    intro i hi fixed
    obtain ⟨σ,b,k⟩ := sym i hi
    exact selectedV7145Fixed q _ σ b k fixed
  obtain ⟨a,b,d,e⟩ := blocks h _ t
  rw [selectedV7143Balanced q bij] at e
  exact (show ∀ x y z : Bool, ¬ (16 = 8*x.toNat + 12*y.toNat + 12*z.toNat ∨
    16 = 12*x.toNat + 20*y.toNat) by decide) a b d e

theorem selectedV7146Front (r : Fin 4) (n : ℕ) (h : SelectedV7145Admissible r n) :
    58 ≤ n ∧ (n = 58 → r = 0 ∨ r = 1) ∧
    Score₃ (Q₄ (Row₅ r)) = 56 ∧ Order₅ (Row₅ r) = 4 := by
  have k : Low₅ r ≤ n := (selectedV7145Joint r).1.2 h
  have a := (show ∀ i, 58 ≤ Low₅ i ∧ (Low₅ i ≤ 58 → i = 0 ∨ i = 1) ∧
    Order₅ (Row₅ i) = 4 by decide) r
  exact ⟨le_trans a.1 k,fun e => a.2.1 (e ▸ k : Low₅ r ≤ 58),
    (selectedV7144Layouts _).2,a.2.2⟩

def SelectedV7146Ties (q : Polygon → (L₆)) : ℕ :=
  ∑ d : Dart, if SelectedV7145Radius q d 1 = SelectedV7145Radius q d 2 then 1 else 0

theorem selectedV7146Compare :
    SelectedV7145Admissible 0 58 ∧ SelectedV7145Admissible 1 58 ∧
    SelectedV7146Ties (Q₄ 2) = 32 ∧ SelectedV7146Ties (Q₄ 4) = 28 := by
  exact ⟨(selectedV7145Joint 0).1.1,(selectedV7145Joint 1).1.1,by decide +kernel,by decide +kernel⟩

theorem selectedV7146Refine (q w : Polygon → (L₆)) (d : Dart) :
    (SelectedV7145Frame q d <|> SelectedV7145Frame w d) = none ↔
      SelectedV7145Radius q d 1 = SelectedV7145Radius q d 2 ∧
      SelectedV7145Radius w d 1 = SelectedV7145Radius w d 2 := by
  rw [← selectedV7145Tie,← selectedV7145Tie]
  cases SelectedV7145Frame q d <;> simp

-- Propagate a root frame along available edges only.
theorem selectedV7146Loop {I : Type} (R : I → I → Prop) (r : I)
    (s : I → I → Equiv.Perm (Fin 6)) (p : I → Equiv.Perm (Fin 6))
    (start : p r = Equiv.refl _)
    (reach : ∀ P : I → Prop, P r → (∀ a b, R a b → p b = (p a).trans (s a b) → P a → P b) →
      ∀ a, P a) :
    (∃ f : I → Equiv.Perm (Fin 6), ∀ a b, R a b → ∀ j, s a b (f a j) = f b j) ↔
      ∀ a b, R a b → ∀ j, s a b (p a j) = p b j := by
  constructor
  · rintro ⟨f,h⟩
    have u : ∀ a, ∀ j, p a (f r j) = f a j := by
      apply reach (fun a => ∀ j, p a (f r j) = f a j)
      · intro j
        rw [start]
        rfl
      · intro a b hab e ih j
        rw [e,Equiv.trans_apply,ih,h a b hab]
    intro a b hab j
    obtain ⟨k,rfl⟩ := (f r).surjective j
    rw [u,u,h a b hab]
  · exact fun h => ⟨p,h⟩

-- Cumulative delivered progress can stall or jump. Saturation prevents overshoot.
theorem selectedV7146Service (n m : ℕ) (u v : ℕ → ℕ) (D : ℕ)
    (au : ∀ t, u t + 1 ≤ u (t+D)) (av : ∀ t, v t + 1 ≤ v (t+D)) :
    let k := SelectedV7145Epoch n m
    let t := max (960*k-n) (3264*k-m) * D
    n + min (u t) (960*k-n) = 960*k ∧ m + min (v t) (3264*k-m) = 3264*k ∧
    SelectedV7135Time (960*k) = 3264*k := by
  have g (j : ℕ) : j ≤ u (j*D) ∧ j ≤ v (j*D) := by
    induction j with
    | zero => exact ⟨Nat.zero_le _,Nat.zero_le _⟩
    | succ j ih =>
      rw [Nat.succ_mul]
      exact ⟨le_trans (Nat.succ_le_succ ih.1) (au _),le_trans (Nat.succ_le_succ ih.2) (av _)⟩
  let k := SelectedV7145Epoch n m
  obtain ⟨a,b⟩ := (selectedV7145Epoch n m).1.1
  change n ≤ 960*k at a
  change m ≤ 3264*k at b
  obtain ⟨c,d⟩ := g (max (960*k-n) (3264*k-m))
  unfold k at a b c d
  refine ⟨?_,?_,(selectedV7145Epoch n m).2⟩ <;> omega

-- Learn a local phase origin and relative penalties from a reference observation.
def SelectedV7146Fit (r : Fin 9) (y x : State₄) : ℕ :=
  let t := x.2.2
  let ref := SelectedV7144Read r y.2.2 (SelectedV7144Plan r y.2.2)
  let z := SelectedV7144Read r t (SelectedV7144Plan r t)
  let offset := y.2.1 - (y.2.2.val : ZMod 5)
  (1 + Dist₄ y.1 ref) * Dist₄ x.1 z +
    (if x.2.1 = offset + (t.val : ZMod 5) then 0 else 1 + (SelectedV7135Road y.2.2).length) +
    (SelectedV7135Road t).length

theorem selectedV7146Settle (r : Fin 9) (x y : ℕ → (State₄)) (T : ℕ)
    (stable : ∀ n ≥ T, y n = y T)
    (step : ∀ n, x (n+1) = SelectedV7144Next (SelectedV7146Fit r (y n)) (x n)) :
    ∃ n ≤ T + SelectedV7146Fit r (y T) (x T),
      T ≤ n ∧ (∀ a, SelectedV7146Fit r (y T) (x n) ≤ SelectedV7146Fit r (y T) (Act₄ (x n) a)) ∧
      ∀ m ≥ n, x m = x n := by
  obtain ⟨j,h,l,k⟩ := selectedV7144Converge (SelectedV7146Fit r (y T)) (fun i => x (T+i))
    (fun i => by dsimp only; rw [← Nat.add_assoc,step,stable (T+i) (by omega)])
  refine ⟨T+j,Nat.add_le_add_left h T,by omega,l,?_⟩
  intro m hm
  have e := k (m-T) (by omega)
  rw [show T+(m-T) = m by omega] at e
  exact e

-- Transport a non-discrete category via the observed image. Hom types retain
-- actual witnesses. No quotient of parallel arrows is taken.
theorem selectedV7146Live {I A B : Type} (live : I → Prop)
    (U : I → Set A) (s : I → Equiv.Perm A) (p : I → A → Bool)
    (read : (A → Bool) → B)
    (spec : ∀ x y, read x = read y ↔ ∀ i : {i // live i},
      Eta₄ (U i.val) (fun a => p i.val a != x (s i.val a)) =
      Eta₄ (U i.val) (fun a => p i.val a != y (s i.val a)))
    (cover : ∀ b, ∃ i, live i ∧ (s i).symm b ∈ U i) :
    Function.Injective read := by
  intro x y e
  apply (selectedV7144Dynamic (fun i : {i // live i} => U i.val)
    (fun i => s i.val) (fun i => p i.val)).mpr _ x y ((spec x y).mp e)
  intro b
  obtain ⟨i,a,t⟩ := cover b
  exact ⟨⟨i,a⟩,t⟩

def SelectedV7146Lift {C B : Type} [Category C] (read : C → B) (h : Function.Injective read) :
    InducedCategory C (Equiv.ofInjective read h).symm ⥤ C :=
  inducedFunctor (Equiv.ofInjective read h).symm

theorem selectedV7146Reflect {C B : Type} [Category C] (read : C → B) (h : Function.Injective read)
    {x y : InducedCategory C (Equiv.ofInjective read h).symm} (f g : x ⟶ y) :
    ((SelectedV7146Lift read h).map f = (SelectedV7146Lift read h).map g ↔ f = g) ∧
    (IsIso ((SelectedV7146Lift read h).map f) ↔ IsIso f) := by
  unfold SelectedV7146Lift
  constructor
  · exact ⟨fun e => (inducedFunctor (Equiv.ofInjective read h).symm).map_injective e,
      fun e => by rw [e]⟩
  · constructor
    · intro hf
      exact isIso_of_reflects_iso f (inducedFunctor (Equiv.ofInjective read h).symm)
    · intro hf
      infer_instance

-- Pareto comparison across all nine representatives, using actual admissible
-- transports, the maximum symmetry order of the representative and closed plans.
def SelectedV7146Feasible (r : Fin 9) (n : ℕ) : Prop :=
  ∃ (g h : Equiv.Perm Polygon) (p : Plan₄), (∀ f z, z ∈ N₄ f ↔ g z ∈ N₄ (g f)) ∧
    SelectedV7144Sym r h ∧ (∀ f, g (Pole₄ f) = h (g f)) ∧ Total₆ (Q₄ r ∘ g) p = n

theorem selectedV7146Pareto (r : Fin 9) (n : ℕ) (ok : SelectedV7146Feasible r n) :
    Score₃ (Q₄ r) = 56 ∧ Order₅ r ≤ 4 ∧ 58 ≤ n ∧
    (Order₅ r = 4 → n = 58 → r = 2 ∨ r = 4) := by
  obtain ⟨g,h,p,near,sym,eq,cost⟩ := ok
  have low := (selectedV7144Polar r).mp ⟨g,h,near,sym,eq⟩
  obtain ⟨σ,b,k⟩ := sym.2
  have signed (f : Polygon) : Q₄ r (g (Pole₄ f)) = Sig₄ σ b (Q₄ r (g f)) := by
    rw [eq,k]
  refine ⟨(selectedV7144Layouts r).2,(show ∀ a, Order₅ a ≤ 4 by decide) r,?_⟩
  rcases (show ∀ a : Fin 9, 2 ≤ a.val →
    (∃ i, a = Row₅ i) ∨ (∃ j, a = Row₆ j) by decide) r low with ⟨i,rfl⟩|⟨j,rfl⟩
  · have u := selectedV7146Front i n ⟨g,p,σ,b,near,signed,cost⟩
    refine ⟨u.1,fun _ e => ?_⟩
    rcases u.2.1 e with rfl|rfl
    · exact Or.inl rfl
    · exact Or.inr rfl
  · have u : Low₆ j ≤ n := (selectedV7146Joint j).1.2
      (show SelectedV7146Admissible j n from ⟨g,p,σ,b,near,signed,cost⟩)
    have a := (show ∀ i, 58 ≤ Low₆ i ∧ (Order₅ (Row₆ i) = 4 → 58 < Low₆ i) by decide) j
    exact ⟨le_trans a.1 u,fun o e => (not_le_of_gt (a.2 o) (e ▸ u : Low₆ j ≤ 58)).elim⟩

set_option maxHeartbeats 800000000 in
theorem selectedV7146PolarTies : ∀ i : Fin 120,
    SelectedV7146Ties (Q₄ 2 ∘ A₅ i) = 32 ∧ SelectedV7146Ties (Q₄ 4 ∘ A₅ i) = 28 := by
  decide +kernel

theorem selectedV7146SignedTies (q z : Polygon → (L₆)) (σ : Equiv.Perm (Fin 6)) (b : L₆)
    (e : ∀ f, z f = Sig₄ σ b (q f)) : SelectedV7146Ties z = SelectedV7146Ties q := by
  unfold SelectedV7146Ties SelectedV7145Radius
  simp only [e,selectedV7144Iso]

-- A triangular filler exists exactly when its image has a filler; the
-- recovered arrow is the preimage of the given witness.
theorem selectedV7146Filler {C B : Type} [Category C] (read : C → B) (h : Function.Injective read)
    {x y z : InducedCategory C (Equiv.ofInjective read h).symm} (f : x ⟶ y) (g : x ⟶ z) :
    let F := SelectedV7146Lift read h
    (∃ k : y ⟶ z, f ≫ k = g) ↔ (∃ l : F.obj y ⟶ F.obj z, F.map f ≫ l = F.map g) := by
  let F := inducedFunctor (Equiv.ofInjective read h).symm
  constructor
  · rintro ⟨k,rfl⟩
    exact ⟨F.map k,(F.map_comp f k).symm⟩
  · rintro ⟨l,hl⟩
    refine ⟨F.preimage l,F.map_injective ?_⟩
    rw [F.map_comp,F.map_preimage]
    exact hl

#print axioms SelectedV7146Node
#print axioms selectedV7146Budget
#print axioms selectedV7146Collision
#print axioms selectedV7146Terminal
#print axioms selectedV7146DAG
#print axioms SelectedV7146Row
#print axioms SelectedV7146Kind
#print axioms SelectedV7146Move
#print axioms SelectedV7146Layout
#print axioms SelectedV7146Mask
#print axioms SelectedV7146Sym
#print axioms selectedV7146Polar
#print axioms SelectedV7146Min
#print axioms SelectedV7146Low
#print axioms SelectedV7146Winner
#print axioms SelectedV7146Plan
#print axioms SelectedV7146Potential
#print axioms selectedV7146Bellman
#print axioms selectedV7146Attain
#print axioms selectedV7146Minimum
#print axioms SelectedV7146Case
#print axioms SelectedV7146Index
#print axioms selectedV7146Cases
#print axioms selectedV7146Lower
#print axioms SelectedV7146Admissible
#print axioms selectedV7146Joint
#print axioms selectedV7146Exact
#print axioms SelectedV7146Fixed
#print axioms selectedV7146Obstruction
#print axioms selectedV7146Front
#print axioms SelectedV7146Ties
#print axioms selectedV7146Compare
#print axioms selectedV7146Refine
#print axioms selectedV7146Loop
#print axioms selectedV7146Service
#print axioms SelectedV7146Fit
#print axioms selectedV7146Settle
#print axioms selectedV7146Live
#print axioms SelectedV7146Lift
#print axioms selectedV7146Reflect
#print axioms SelectedV7146Feasible
#print axioms selectedV7146Pareto
#print axioms selectedV7146PolarTies
#print axioms selectedV7146SignedTies
#print axioms selectedV7146Filler

end
end KUOS.Architecture.QiC60SharedEdgeV7146
