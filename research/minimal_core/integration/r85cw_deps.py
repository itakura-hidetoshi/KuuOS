from pathlib import Path
import re,hashlib,json,sys
sys.setrecursionlimit(10000)
mapping={"R85BC":"R85BC_r1.lean","R85AX":"R85AX_r2.lean","R85BD":"R85BD_r1.lean","R85BE":"R85BE_r1.lean","R85BF":"R85BF_r2.lean","R85BG":"R85BG_r1.lean","R85BH":"R85BH_r2.lean","R85BI":"R85BI_r1.lean","R85BJ":"R85BJ_r1.lean","R85BK":"R85BK_r1.lean","R85BL":"R85BL_r2.lean","R85BM":"R85BM_r1.lean","R85BN":"R85BN_r1.lean","R85BO":"R85BO_r1.lean","R85BP":"R85BP_r1.lean","R85BQ":"R85BQ_r2.lean","R85BR":"R85BR_r1.lean","R85BS":"R85BS_r1.lean","R85BT":"R85BT_r1.lean","R85BU":"R85BU_r1.lean","R85BV":"R85BV_r2.lean","R85BW":"R85BW_r1.lean","R85BX":"R85BX_r1.lean","R85BY":"R85BY_r2.lean","R85BZ":"R85BZ_r2.lean","R85CA":"R85CA_r1.lean","R85CB":"R85CB_r1.lean","R85CC":"R85CC_r1.lean","R85CD":"R85CD_r1.lean","R85CE":"R85CE_r2.lean","R85CF":"R85CF_r2.lean","R85CG":"R85CG_r1.lean","R85CH":"R85CH_r1.lean","R85CI":"R85CI_r1.lean","R85CJ":"R85CJ_r1.lean","R85CK":"R85CK_r3.lean","R85CL":"R85CL_r1.lean","R85CM":"R85CM_r2.lean","R85CN":"R85CN_r2.lean","R85CO":"R85CO_r2.lean","R85CP":"R85CP_r1.lean","R85CQ":"R85CQ_r2.lean","R85CR":"R85CR_r3.lean","R85CRLocal":"R85CR_phase_p1.lean","R85CS":"R85CS_r3.lean","R85CT":"R85CT_r2.lean","R85CTActions":"R85CT_a1.lean","R85CFSite":"R85CF_site_r1.lean","R85CGSite":"R85CG_site_r1.lean","R85CHSite":"R85CH_site_r3.lean","R85CISite":"R85CI_site_r1.lean","R85CJSite":"R85CJ_site_r1.lean","R85CKSite":"R85CK_site_r3.lean","R85CLSite":"R85CL_site_r1.lean","R85CMSite":"R85CM_site_r2.lean","R85CNSite":"R85CN_site_r2.lean","R85COSite":"R85CO_site_r2.lean","R85CPSite":"R85CP_site_r1.lean","R85CRSite":"R85CR_site_r3.lean","R85CSSite":"R85CS_site_r3.lean","R85CTSite":"R85CT_site_r2.lean","R85CTX":"R85CT_x3.lean","R85CU":"R85CU_r4.lean","R85CUSite":"R85CU_site_r4.lean","R85CUGuards":"R85CU_g1.lean","WCore":"formal/KUOS/DependentOriginationAbstractPresentationDescentV4_49.lean (fragment)","R85CV":"R85CV_r6.lean","R85CVSite":"R85CV_site_r6.lean","R85CW":"R85CW_r4.lean","R85CWSite":"R85CW_site_r4.lean"}
here=Path("research/minimal_core/integration")
seen={}
def walk(m):
    if m in seen:return
    if m=="WCore":
        s=Path("formal/KUOS/DependentOriginationAbstractPresentationDescentV4_49.lean").read_text()
        s=s[s.index("universe u v"):s.index("/-- Invariant semantics have one unique")]
    elif m in mapping:s=(here/mapping[m]).read_text()
    elif m.startswith(("KUOS.","Kuu.")):s=(Path("certified/formal")/(m.replace(".","/")+".lean")).read_text()
    elif m.startswith(("Mathlib","Std","Init","Lean","Batteries","Aesop","Qq","ImportGraph","Plausible")):return
    else:raise ValueError(m)
    refs=re.findall(r"(?m)^\s*(?:public\s+)?import\s+([A-Za-z0-9_.]+)",s)
    seen[m]=[hashlib.sha256(s.encode()).hexdigest(),refs,"GrayGrade" in s]
    for r in refs:walk(r)
walk("R85CWSite")
print("research",len(seen))
walk("KUOS.Architecture.DependentOriginationEtaV114")
print("combined",len(seen))
bad=[m for m in seen if seen[m][2]]
print("GrayGrade literal hits",bad[:30])
Path('cw-closure.json').write_text(json.dumps(seen,sort_keys=True))
