"""Print the JSON priority lists of a WoWSims Forever checkout as readable text.

python tools/apl_text.py <checkout> <output folder>   (s123 = spell id, item123 = item id)
"""
import json,sys,re,glob,os
root,out=sys.argv[1:3]
OPS={'OpEq':'==','OpNe':'!=','OpGt':'>','OpGe':'>=','OpLt':'<','OpLe':'<=','OpAdd':'+','OpSub':'-','OpMul':'*','OpDiv':'/'}
def sid(d):
    if not isinstance(d,dict): return str(d)
    if 'spellId' in d and isinstance(d['spellId'],int): return 's%d%s'%(d['spellId'],'t%s'%d['tag'] if d.get('tag') else '')
    if 'itemId' in d: return 'item%d'%d['itemId']
    return str(d.get('otherId',d))
def v(x):
    if not isinstance(x,dict): return str(x)
    if 'spellId' in x and len(set(x)-{'spellId','rank','tag'})==0: return sid(x)
    x={k:y for k,y in x.items() if k!='uuid'}
    if len(x)!=1: return '{'+','.join(k+'='+v(y) for k,y in x.items())+'}'
    k,y=next(iter(x.items()))
    if k=='const': return y['val']
    if k in('and','or'): return '('+(' %s '%k).join(v(i) for i in y['vals'])+')'
    if k=='not': return 'not '+v(y['val'])
    if k in('cmp','math'): return '(%s %s %s)'%(v(y['lhs']),OPS.get(y['op'],y['op']),v(y['rhs']))
    if k=='variableRef': return '$'+y['name']
    if isinstance(y,dict): return k+'('+','.join((v(b) if a in('spellId','auraId','talentId') else a+'='+(v(b) if isinstance(b,dict) else str(b))) for a,b in y.items() if a!='includeReactionTime')+')'
    if isinstance(y,list): return k+'['+'; '.join(map(v,y))+']'
    return '%s=%s'%(k,y)
def act(a):
    a=dict(a); a.pop('uuid',None); c=a.pop('condition',None)
    k=next(iter(a),None); y=a.get(k,{})
    if k=='castSpell': t='cast '+sid(y['spellId'])
    elif k=='groupReference': t='GROUP '+y['groupName']
    elif 'Sequence' in str(k) and 'actions' in y: t=k+' ['+' | '.join(act(i) for i in y['actions'])+']'
    else: t=v(a)
    return t+(' IF '+v(c) if c else '')
def find(o):
    if isinstance(o,dict):
        if 'priorityList' in o: return o
        for y in o.values():
            r=find(y)
            if r: return r
    if isinstance(o,list):
        for y in o:
            r=find(y)
            if r: return r
for f in glob.glob(root+'/ui/specs/*/*/*/*.json'):
    d=json.load(open(f,encoding='utf8')); r=find(d)
    if not r: continue
    L=['#### '+os.path.relpath(f,root)]
    if isinstance(d,dict) and 'player' in d: L.append('talents '+str(d['player'].get('talentsString')))
    for x in r.get('valueVariables',[]): L.append('var $%s = %s'%(x['name'],v(x.get('value',{}))))
    for x in r.get('prepullActions',[]): L.append(('  -- HIDDEN ' if x.get('hide') else '  pre ')+v(x.get('doAtValue',{}))+' '+act(x.get('action',{})))
    for x in r['priorityList']: L.append(('  # ' if x.get('hide') else '  ')+act(x.get('action',{})))
    for g in r.get('groups',[]):
        L.append('group '+g['name']); L+=[('  # ' if x.get('hide') else '  ')+act(x.get('action',{})) for x in g.get('actions',[])]
    n='_'.join(f.replace('\\','/').split('/')[-4:]); open(out+'/'+n+'.txt','w',encoding='utf8').write('\n'.join(L))
