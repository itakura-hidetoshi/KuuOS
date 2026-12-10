"""R22 common research lifecycle transition and durable ingress.

Historical receipt domains are replay-only. New admissions use a separate
policy. Generation-specific evidence is declarative data, not executable
callbacks. No production authority or canonical lifecycle transition.
"""
from contextlib import closing,contextmanager
from hashlib import sha256
from pathlib import Path
import hmac,json,sqlite3,re
from typed_handoff_adapter import seal
import typed_handoff_adapter as codec

def h(raw):return sha256(raw).hexdigest()
def require(ok,label):
    if not ok:raise ValueError(label)

def policy_for(b):
    return h(seal(['r22-common-research-selector-v1',h(seal(b)),h(Path(__file__).read_bytes()),h(Path(codec.__file__).read_bytes())]))

ROLES={'HARVEST':'curator','FADE':'operator','LEASE':'scheduler','RELEASE':'scheduler',
       'REVIEW':'reviewer','APPROVE':'authorizer','CLOSE':'executor','OBSERVE':'observer','GRAVE':'steward'}
KEY_ROLES=set(ROLES.values())
def tag(key,raw):return hmac.new(key,raw,sha256).hexdigest()

def initial(b):
    return dict(phase='ACTIVE',leases={},used_leases=[],components=[],review=None,approval=None,
        closed_at=None,observations=[],memorial=None,successor_selected=False,
        old_identity=b['old_head'],new_identity=b['successor_head'])

def step(s,p,b,accepted_at=None,*,profile):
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
        z.update(phase='QUARANTINE',closed_at=now,successor_selected=profile['provisional_selection'])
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
            type(checks['expected_cases']) is int and checks['expected_cases']==profile['expected_cases'] and
            type(checks['passed_cases']) is int and checks['passed_cases']==profile['expected_cases'] and checks['summary_status']=='RUNTIME_CHECK_PASSED' and
            checks['artifact_sha256']==profile['diagnostic_sha256'])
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
        if profile['memorial_extra']:
            z['memorial'].update(json.loads(seal(profile['memorial_extra'])))
    else:raise ValueError('unknown_operation')
    return z

def hex64(x):
    return type(x) is str and re.fullmatch('[0-9a-f]{64}',x) is not None

def image(x):return json.loads(seal(x))
def unique_ids(records):
    require(type(records) is list and all(type(x) is dict and type(x.get('path')) is str and x['path'] and hex64(x.get('sha256')) for x in records),'identity_inventory')
    ids=[(x['path'],x['sha256']) for x in records]
    require(len(ids)==len(set(ids)),'duplicate_identity')
    return set(ids)

def profile_for(b,mode):
    require(b['authority_granted'] is False and b['production_cutover'] is False and b['repository_deletion_allowed'] is False,'basis_authority')
    old=unique_ids(b['old_targets'])
    require(bool(old),'empty_retirement')
    require(type(b['components']) is list and all(x['old_authority_transferred'] is False and x['activation_granted'] is False and hex64(x['component_id']) for x in b['components']),'component_authority')
    require(len({x['component_id'] for x in b['components']})==len(b['components']),'duplicate_component')
    require(type(b['successor_entries']) is list and len(b['successor_entries'])>0,'successor_entry')
    if mode=='r18':
        require(b['scope']=='isolated R18 research selector only','basis_scope')
        return dict(expected_cases=23,diagnostic_sha256=b['certified_generation_case_log_sha256'],memorial_extra={},provisional_selection=True)
    if mode=='r21':
        require(b['scope']=='isolated R21 second-generation research selector only','basis_scope')
        require(b['diagnostic_expected_cases']==59 and hex64(b['diagnostic_image_sha256']),'diagnostic_profile')
        require(h(seal(b['diagnostic_image']))==b['diagnostic_image_sha256'],'diagnostic_image')
        require(b['selected_ancestor'] in b['ancestor_history_branches'] and b['ancestor_memorial']['retired']==b['prior_retired'],'ancestor_binding')
        require(not old&unique_ids(b['prior_retired']),'retired_identity_reintroduced')
        return dict(expected_cases=59,diagnostic_sha256=b['diagnostic_image_sha256'],provisional_selection=True,
            memorial_extra={k:b[k] for k in ('ancestor_memorial','ancestor_history_branches','selected_ancestor','diagnostic_image_sha256')})
    require(mode=='new' and b['scope']=='isolated R22 reusable research selector only','basis_scope')
    require(type(b['generation']) is int and b['generation']>=3,'generation')
    prior=unique_ids(b['prior_retired'])
    require(not old&prior,'retired_identity_reintroduced')
    entries=unique_ids(b['successor_entries'])
    require(bool(entries) and not entries&(old|prior),'successor_is_retired')
    require(b['old_head']!=b['successor_head'] and hex64(b['lineage_id']),'generation_identity')
    require(type(b['diagnostic_image']) is dict and bool(b['diagnostic_image']),'diagnostic_inventory')
    for k,v in b['diagnostic_image'].items():
        require(type(k) is str and k and type(v) is dict and set(v)=={'cases','sha256'} and type(v['cases']) is int and v['cases']>0 and hex64(v['sha256']),'diagnostic_item')
    n=sum(v['cases'] for v in b['diagnostic_image'].values())
    require(n==b['diagnostic_expected_cases'] and h(seal(b['diagnostic_image']))==b['diagnostic_image_sha256'],'diagnostic_image')
    m=b['ancestor_memorial'];require(m['non_resurrection'] is True and m['read_only'] is True and not m['old_authority_transferred'] and not m['repository_deleted'],'ancestor_boundary')
    require(hex64(b['ancestor_tip']) and hex64(b['ancestor_memorial_sha256']) and h(seal(m))==b['ancestor_memorial_sha256'],'ancestor_memorial_identity')
    if 'generation' in m:
        require(m['generation']+1==b['generation'] and m['lineage_id']==b['lineage_id'],'ancestor_generation_or_lineage')
    else:require(b['generation']==3,'initial_common_generation')
    inherited=list(m['retired'])+list(m.get('prior_retired',m.get('ancestor_memorial',{}).get('retired',[])))
    require(unique_ids(inherited)==prior and inherited==b['prior_retired'],'ancestor_inventory')
    require(type(b['historical_evidence']) is dict and bool(b['historical_evidence']),'historical_evidence')
    return dict(expected_cases=n,diagnostic_sha256=b['diagnostic_image_sha256'],provisional_selection=False,
        memorial_extra={k:b[k] for k in ('generation','lineage_id','ancestor_tip','ancestor_memorial','ancestor_memorial_sha256','prior_retired','diagnostic_image_sha256')})

def authenticate(policy,keys,raw,signature):
    p=json.loads(raw)
    require(type(p) is dict and set(p)=={'policy','parent','op','role','data','at','expires'} and seal(p)==raw,'receipt_image')
    require(p['policy']==policy and p['op'] in ROLES and p['role']==ROLES[p['op']],'receipt_scope')
    require(hmac.compare_digest(tag(keys[p['role']],raw),signature),'role_authentication')
    require(type(p['at']) is int and type(p['expires']) is int and 0<=p['at']<p['expires'],'receipt_time')
    return p

def checked_keys(keys):
    require(set(keys)==KEY_ROLES and all(type(v) is bytes and len(v)>=32 for v in keys.values()) and len(set(keys.values()))==len(keys),'distinct_fixture_role_keys_required')

def replay_rows(b,profile,policy,keys,rows,expected_tip=None):
    s=initial(b);tip=h(seal(b));last=-1;seen={}
    for seq,ref,raw,signature,at,acceptance_tag in rows:
        p=authenticate(policy,keys,raw,signature)
        require(type(at) is int and seq==len(seen)+1 and ref==h(raw) and p['parent']==tip and last<=p['at']<=at<p['expires'],'journal_chain')
        require(hmac.compare_digest(tag(keys['executor'],seal([policy,seq,ref,at])),acceptance_tag),'acceptance_authentication')
        s=step(s,p,b,at,profile=profile);tip=ref;last=at;seen[ref]=(raw,signature)
    if expected_tip is not None:require(tip==expected_tip,'external_checkpoint_mismatch')
    return s,tip,last,seen

def replay_archive(b,mode,policy,keys,raw,*,expected_basis,expected_tip,expected_archive_sha256):
    """Read-only historical replay. Does not return an admission object.
    The caller pins the exact historical policy and archive identities."""
    checked_keys(keys)
    require(mode in ('r18','r21','new'),'historical_mode')
    require(h(seal(b))==expected_basis and hex64(policy) and hex64(expected_tip),'historical_identity')
    require(type(raw) is bytes and h(raw)==expected_archive_sha256,'archive_bytes_mismatch')
    if mode=='new':require(policy==policy_for(b),'new_archive_policy')
    items=[json.loads(x) for x in raw.splitlines()]
    require(raw==b''.join(seal(x)+b'\n' for x in items),'archive_encoding')
    require(all(set(x)=={'seq','ref','body','tag','accepted_at','acceptance_tag'} for x in items),'archive_schema')
    rows=[(x['seq'],x['ref'],seal(x['body']),x['tag'],x['accepted_at'],x['acceptance_tag']) for x in items]
    s,tip,_,_=replay_rows(b,profile_for(b,mode),policy,keys,rows,expected_tip)
    require(s['phase']=='GRAVE','historical_not_terminal')
    return dict(state=s,tip=tip,rows=len(rows),admission_allowed=False)

class Ledger:
    """Only the new generation has an admission API. The basis and domain
    are fixed at opening; historical policies cannot open this database."""
    def __init__(self,path,basis,keys,clock,*,expected_basis):
        self.path=str(path);self.b=image(basis);self.keys=dict(keys);self.clock=clock
        checked_keys(keys)
        self.root=h(seal(self.b))
        require(self.root==expected_basis,'trusted_basis_mismatch')
        self.profile=profile_for(self.b,'new')
        self.policy=policy_for(self.b)
        self.keyring=h(seal(sorted([k,h(v)] for k,v in keys.items())))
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
    def replay(self,c):
        return replay_rows(self.b,self.profile,self.policy,self.keys,
            c.execute('SELECT seq,ref,body,tag,accepted_at,acceptance_tag FROM journal ORDER BY seq'))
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
            s,tip,last,seen=self.replay(c);p=authenticate(self.policy,self.keys,raw,signature);ref=h(raw);now=self.clock()
            if ref in seen:
                require(seen[ref]==(raw,signature),'replay_image')
                return dict(status='REPLAYED',tip=tip,state=s)
            require(p['parent']==tip,'stale_parent')
            require(type(now) is int and last<=p['at']<=now<p['expires'],'stale_or_expired_receipt')
            if p['op']=='CLOSE' and s['approval'] is not None:require(now<s['approval']['expires'],'approval_expired')
            z=step(s,p,self.b,now,profile=self.profile)
            seq=len(seen)+1
            acceptance_tag=tag(self.keys['executor'],seal([self.policy,seq,ref,now]))
            c.execute('INSERT INTO journal VALUES(?,?,?,?,?,?)',(seq,ref,raw,signature,now,acceptance_tag))
            return dict(status='COMMITTED',tip=ref,state=z)
    def select_successor(self,entry):
        s=self.view()['state']
        require(s['successor_selected'] is True and s['phase'] in ('OBSERVED','GRAVE'),'successor_not_selected')
        require(entry in self.b['successor_entries'],'entry_not_in_successor_profile')
        return dict(entry=entry,authority_granted=False,execution_permission=False)
    def select_diagnostic(self,entry):
        s=self.view()['state']
        require(s['phase'] in ('QUARANTINE','ALERT','OBSERVED') and entry in self.b['successor_entries'],'diagnostic_not_available')
        return dict(entry=entry,authority_granted=False,execution_permission=False,diagnostic_only=True)
    def memorial(self):
        m=self.view()['state']['memorial'];require(m is not None,'memorial_unavailable')
        return image(m)
