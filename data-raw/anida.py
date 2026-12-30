# ¿Son varias respuestas (se llenan en orden) o la misma pregunta para distintas cosas?
import sys,csv,zipfile,io,re,collections,json
csv.field_size_limit(10**9); sys.argv=['x']
exec(open('trabajo/tmp/nom.py').read().split("if __name__=='__main__':\n    c=")[0])
V={(str(x['a']),x['t'],x['v']):x for x in json.load(open('trabajo/tmp/inv/v.json'))}
G=collections.defaultdict(list)
for r in R:
    m=re.search(r'_resp_(\d+)$',r['nom'] or '')
    if m: G[(r['anio'],r['tabla'],r['nom'][:m.start()],raiz(r['variable']))].append(r['variable'])
C={}; out=[]
for (a,t,n,z),ks in G.items():
    if (a,t) not in C:
        Z=zipfile.ZipFile(f'trabajo/ens/cache/ensanut_{a}_{t}.zip'); f=[x for x in Z.namelist() if x.endswith('.csv') and not re.search('_(valores|variables)',x)][0]
        b=Z.read(f); 
        try: b=b.decode('utf-8-sig')
        except: b=b.decode('latin1')
        L=list(csv.reader(io.StringIO(b))); C[a,t]=({h.lower():i for i,h in enumerate(L[0])},L[1:])
    H,D=C[a,t]; mal=tot=0; rep=0
    for x in D:
        v=[x[H[k]].strip() for k in ks]; 
        for i in range(1,len(v)):
            if v[i]: tot+=1; mal+= not v[i-1]
        w=[y for y in v if y]; rep+= len(w)>1 and len(set(w))<len(w)
    d=V[(a,t,ks[0])]['k']; out.append([a,t,n,z,ks[0],ks[-1],len(ks),tot,mal,rep,len(d)])
json.dump(out,open('trabajo/tmp/inv/anida.json','w'))
for o in sorted(out,key=lambda o:(o[7]>0 and max(o[8],o[9])/o[7]>.02,o[3],o[0])): print(*o, 'MATRIZ' if o[7] and max(o[8],o[9])/o[7]>.02 else ('vacia' if not o[7] else ''))
