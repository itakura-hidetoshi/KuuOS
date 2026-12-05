"""R18 bounded research selector: staged apoptosis and provenance-preserving reuse.
No production authority, canonical lifecycle receipt, deletion or Git mutation.
The store controls this selector only, not other interpreters or old profiles.
"""
from contextlib import closing,contextmanager
from hashlib import sha256
from pathlib import Path
import hmac,json,sqlite3
from recovery import h,seal,require

ROLES={'HARVEST':'curator','FADE':'operator','LEASE':'scheduler','RELEASE':'scheduler',
       'REVIEW':'reviewer','APPROVE':'authorizer','CLOSE':'executor','OBSERVE':'observer','GRAVE':'steward'}
KEY_ROLES=set(ROLES.values())
def tag(key,raw):return hmac.new(key,raw,sha256).hexdigest()

def initial(b):
    return dict(phase='ACTIVE',leases={},used_leases=[],components=[],review=None,approval=None,
        closed_at=None,observations=[],memorial=None,successor_selected=False,
        old_identity=b['old_head'],new_identity=b['successor_head'])

def step(s,p,b,accepted_at=None):
    """Pure transition; role, time and parent verified by the durable boundary."""
    z=json.loads(seal(s));op=p['op'];d=p['data'];now=p['at'] if accepted_at is None else accepted_at
    def exact(fields):require(type(d) is dict and set(d)==set(fields),'data_schema:'+op)
    if op=='HARVEST':
        exact(['component'])
        require(z['phase'] in ('ACTIVE','FADE') and z['review'] is None,'harvest_phase')
        require(d['component'] in b['components'],'unverified_component')
        require(d['component']['old_authority_transferred'] is False and
                d['component']['activation_granted'] is False,'authority_capture')
        cid=d['component']['component_id']
        require(cid not in {x['component_id'] for x in z['components']},'component_already_harvested')
        z['components'].append(d['component'])
    elif op=='FADE':
        exact([]);require(z['phase']=='ACTIVE','fade_phase')
        z['phase']='FADE'
    elif op=='LEASE':
        exact(['lease','module'])
        require(type(d['lease']) is str and d['lease'] and d['lease'] not in z['used_leases'],'lease_identity')
        require(z['phase']=='ACTIVE' and d['module'] in b['old_targets'],'old_ingress_closed')
        z['leases'][d['lease']]=d['module'];z['used_leases'].append(d['lease'])
    elif op=='RELEASE':
        exact(['lease']);require(d['lease'] in z['leases'],'lease_unknown')
        del z['leases'][d['lease']]
    elif op=='REVIEW':
        exact(['basis']);require(z['phase']=='FADE' and not z['leases'],'dependency_or_quiescence_unresolved')
        require(d['basis']==h(seal(b)),'review_basis')
        require(sorted(z['components'],key=lambda x:x['component_id'])==sorted(b['components'],key=lambda x:x['component_id']),'autophagy_not_complete')
        require(z['review'] is None or now>=z['review']['expires'] or
            (z['approval'] is not None and now>=z['approval']['expires']),'current_review_exists')
        z['review']={'receipt':h(seal(p)),'expires':p['expires']};z['approval']=None
    elif op=='APPROVE':
        exact(['review']);require(z['phase']=='FADE' and z['review'] is not None and
            z['review']['receipt']==d['review'] and now<z['review']['expires'] and not z['leases'] and z['approval'] is None,'review_or_approval_missing')
        z['approval']={'receipt':h(seal(p)),'expires':min(p['expires'],z['review']['expires'])}
    elif op=='CLOSE':
        exact(['approval']);require(z['phase']=='FADE' and not z['leases'] and z['approval'] is not None and
            z['approval']['receipt']==d['approval'] and now<z['approval']['expires'],'authorization_or_quiescence_missing')
        z.update(phase='QUARANTINE',closed_at=now,successor_selected=True)
    elif op=='OBSERVE':
        exact(['observation']);require(z['phase'] in ('QUARANTINE','ALERT','OBSERVED'),'observation_phase')
        o=d['observation']
        require(type(o) is dict and set(o)=={'basis','old_ingress_closed','successor_entry','successor_checks',
            'source_bytes_retained','old_module_imports','old_search_paths','forbidden_import_attempts','post_close_at'},'observation_schema')
        latest=z['closed_at'] if not z['observations'] else z['observations'][-1]['evidence']['post_close_at']
        require(o['basis']==h(seal(b)) and type(o['post_close_at']) is int and
            latest<o['post_close_at']<=p['at']<=now,'observation_time_or_basis')
        require(o['successor_entry']==b['successor_entries'][0],'observation_wrong_successor')
        checks=o['successor_checks']
        require(type(checks) is dict and set(checks)=={'expected_cases','passed_cases','summary_status','artifact_sha256'},'observation_check_schema')
        stable=(o['old_ingress_closed'] is True and o['source_bytes_retained'] is True and
            all(type(o[x]) is int and o[x]==0 for x in ('old_module_imports','old_search_paths','forbidden_import_attempts')) and
            type(checks['expected_cases']) is int and checks['expected_cases']==23 and
            type(checks['passed_cases']) is int and checks['passed_cases']==23 and checks['summary_status']=='RUNTIME_CHECK_PASSED' and
            checks['artifact_sha256']==b['certified_generation_case_log_sha256'])
        # A contradiction suspends the successor, never resurrects the old.
        z['observations'].append(dict(receipt=h(seal(p)),stable=stable,evidence=o,expires=p['expires']))
        z.update(phase='OBSERVED' if stable else 'ALERT',successor_selected=stable)
    elif op=='GRAVE':
        exact(['observation']);require(z['phase']=='OBSERVED' and not z['leases'] and
            z['observations'][-1]['stable'] is True and now<z['observations'][-1]['expires'] and
            d['observation']==z['observations'][-1]['receipt'],'stable_observation_required')
        z.update(phase='GRAVE',memorial=dict(basis_sha256=h(seal(b)),historical_evidence=b['historical_evidence'],
            retired=b['old_targets'],recovered=z['components'],observations=z['observations'],
            legacy_prefix_evidence=b['prefix_cases'],coverage=b['coverage'],old_schema_equivalence=b['old_schema_equivalence'],
            read_only=True,non_resurrection=True,repository_deleted=False,old_authority_transferred=False))
    else:raise ValueError('unknown_operation')
    return z

class Ledger:
    def __init__(self,path,basis,keys,clock,*,expected_basis):
        self.path=str(path);self.b=json.loads(seal(basis));self.keys=dict(keys);self.clock=clock
        require(set(keys)==KEY_ROLES and all(type(v) is bytes and len(v)>=32 for v in keys.values()) and
            len(set(keys.values()))==len(keys),'distinct_fixture_role_keys_required')
        self.root=h(seal(basis))
        require(self.root==expected_basis,'trusted_basis_mismatch')
        self.policy=h(seal(['r18-research-selector-v1',self.root,h(Path(__file__).read_bytes()),h((Path(__file__).resolve().parent.parent/'r18'/'recovery.py').read_bytes())]))
        self.keyring=h(seal(sorted([k,h(v)] for k,v in keys.items())))
        require(basis['scope']=='isolated R18 research selector only' and basis['authority_granted'] is False and
            basis['production_cutover'] is False and basis['repository_deletion_allowed'] is False,'basis_scope')
        with self.tx() as c:
            c.execute('CREATE TABLE IF NOT EXISTS meta(k TEXT PRIMARY KEY,v TEXT NOT NULL)')
            c.execute('CREATE TABLE IF NOT EXISTS journal(seq INTEGER PRIMARY KEY,ref TEXT UNIQUE NOT NULL,body BLOB NOT NULL,tag TEXT NOT NULL,accepted_at INTEGER NOT NULL,acceptance_tag TEXT NOT NULL)')
            for name in ('meta','journal'):
                for verb in ('UPDATE','DELETE'):
                    c.execute('CREATE TRIGGER IF NOT EXISTS no_'+verb.lower()+'_'+name+' BEFORE '+verb+' ON '+name+
                        " BEGIN SELECT RAISE(ABORT,'append_only'); END")
            for k,v in [('policy',self.policy),('basis',self.root),('keyring',self.keyring)]:
                c.execute('INSERT OR IGNORE INTO meta VALUES(?,?)',(k,v))
                require(c.execute('SELECT v FROM meta WHERE k=?',(k,)).fetchone()[0]==v,'store_identity:'+k)
            self.replay(c)
    @contextmanager
    def tx(self):
        with closing(sqlite3.connect(self.path,isolation_level=None,timeout=30)) as c:
            c.execute('PRAGMA recursive_triggers=ON')
            c.execute('PRAGMA synchronous=FULL')
            c.execute('BEGIN IMMEDIATE')
            try:yield c;c.commit()
            except BaseException:c.rollback();raise
    def authenticate(self,raw,signature):
        p=json.loads(raw)
        require(type(p) is dict and set(p)=={'policy','parent','op','role','data','at','expires'} and seal(p)==raw,'receipt_image')
        require(p['policy']==self.policy and p['op'] in ROLES and p['role']==ROLES[p['op']],'receipt_scope')
        require(hmac.compare_digest(tag(self.keys[p['role']],raw),signature),'role_authentication')
        require(type(p['at']) is int and type(p['expires']) is int and 0<=p['at']<p['expires'],'receipt_time')
        return p
    def replay(self,c):
        s=initial(self.b);tip=self.root;last=-1;seen={}
        for seq,ref,raw,signature,at,acceptance_tag in c.execute('SELECT seq,ref,body,tag,accepted_at,acceptance_tag FROM journal ORDER BY seq'):
            p=self.authenticate(raw,signature)
            require(seq==len(seen)+1 and ref==h(raw) and p['parent']==tip and last<=p['at']<=at<p['expires'],'journal_chain')
            require(hmac.compare_digest(tag(self.keys['executor'],seal([self.policy,seq,ref,at])),acceptance_tag),'acceptance_authentication')
            s=step(s,p,self.b,at);tip=ref;last=at;seen[ref]=(raw,signature)
        return s,tip,last,seen
    def view(self,expected_tip=None):
        with self.tx() as c:
            s,tip,_,_=self.replay(c)
            if expected_tip is not None:require(tip==expected_tip,'external_checkpoint_mismatch')
            return dict(state=s,tip=tip)
    def request(self,op,data,expires):
        now=self.clock();v=self.view()
        require(op in ROLES,'unknown_operation')
        return seal(dict(policy=self.policy,parent=v['tip'],op=op,role=ROLES[op],data=data,at=now,expires=expires))
    def submit(self,raw,signature):
        with self.tx() as c:
            s,tip,last,seen=self.replay(c);p=self.authenticate(raw,signature);ref=h(raw);now=self.clock()
            if ref in seen:
                require(seen[ref]==(raw,signature),'replay_image')
                return dict(status='REPLAYED',tip=tip,state=s)
            require(p['parent']==tip,'stale_parent')
            require(type(now) is int and last<=p['at']<=now<p['expires'],'stale_or_expired_receipt')
            # Evaluate approval expiration at real acceptance, not just issue.
            if p['op']=='CLOSE' and s['approval'] is not None:require(now<s['approval']['expires'],'approval_expired')
            z=step(s,p,self.b,now)
            seq=len(seen)+1
            acceptance_tag=tag(self.keys['executor'],seal([self.policy,seq,ref,now]))
            c.execute('INSERT INTO journal VALUES(?,?,?,?,?,?)',(seq,ref,raw,signature,now,acceptance_tag))
            return dict(status='COMMITTED',tip=ref,state=z)
    def select_successor(self,entry):
        s=self.view()['state']
        require(s['successor_selected'] is True and s['phase'] in ('QUARANTINE','OBSERVED','GRAVE'),'successor_not_selected')
        require(entry in self.b['successor_entries'],'entry_not_in_successor_profile')
        return dict(entry=entry,authority_granted=False,execution_permission=False)
    def select_diagnostic(self,entry):
        s=self.view()['state']
        require(s['phase'] in ('QUARANTINE','ALERT','OBSERVED') and entry in self.b['successor_entries'],'diagnostic_not_available')
        return dict(entry=entry,authority_granted=False,execution_permission=False,diagnostic_only=True)
    def memorial(self):
        m=self.view()['state']['memorial'];require(m is not None,'memorial_unavailable')
        return json.loads(seal(m))
