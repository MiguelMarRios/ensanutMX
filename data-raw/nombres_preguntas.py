import csv,collections,re,math,difflib,sys,json
R=list(csv.DictReader(open('trabajo/tmp/inv/preg.tsv',encoding='utf8'),delimiter='\t',quoting=3))
for r in R: r['orden']=int(r['orden']); r['n']=int(r['n'])
META=re.compile(r'^(nota.*|tiempo\d?|t_.*|hora_(ini|fin).*|fecha_(ini|fin).*|resultado_\d|folio.*|upm|mi_upm|est_.*|ponde.*|entidad1?|municipio1?|desc_.*|x_region|region.*|estrato|comentario.*|completa1?|localidad|edad|sexo)$')
def limpia(t,v):
    t=re.sub(r'\blos enos\b','los senos',t)
    t=re.sub(r'^'+re.escape(v)+r'\b[.:]?\s*','',t); t=re.sub(r'^[a-z]{1,4}\d[0-9a-z_]*[.:]?\s+','',t)
    t=re.sub(r'^\d+\.? ?[a-z]?\d*[a-z]?\d*[.)]?\d*\.?\d*[.)]?\s+(?=[a-z(]{2,}|a |[a-z]\))','',t)
    return re.sub(r'\s+',' ',t).strip(' .')
REP=[(r'\b(\w{3,})/(\w*ste)\b',r'\1'),(r'\ble/te\b|\bse/te\b',' '),(r'\(?usted/nombre\)?|\(nombre\)|\bnombre\b(?= (tiene|ha|recib|fue|va|puede))|\[nombre\]|\(mencione[^)]*\)|\(leer[^)]*\)|\(especifique\)|\(ddmmaaaa\)|\[[^\]]*\]',' '),
(r'\((s|n|es|a|as|o|os|la|lo|las|los|te|ron|r)\)',''),(r'\((?![^)]*(medicion|primera|segunda|tercera))[^)]*\)',' '),
(r'(algun[ao]?s? )?(medico|doctor)( o personal de salud| u otro personal de salud)?,? (le|te|les) ha(n)? dicho que (tiene|tuvo|padece|tienes)( o ha tenido)?','diagnostico'),
(r'recibio apoyo del programa','programa'),(r'que tan(ta|to)? (frecuente|a menudo|seguido)mente|con que frecuencia|que tan seguido|que tan a menudo','frecuencia'),
(r'en (los|las) ultim[oa]s? \d* ?(\w+ )?(meses|semanas|dias|anos|horas)|en el ultimo (ano|mes)|en la ultima semana|en los ultimos (tres|seis|doce) meses',' '),
(r'usted o alguien en su hogar|usted o algun integrante de su hogar|usted o algun|alguien en su hogar',' '),
(r'por falta de dinero u otros recursos',' '),(r'a que edad','edad'),(r'por que (razon|motivo)es?|cual(es)? (es|fue|son|fueron) (la|el|las|los)( principal(es)?)? (razon|motivo|causa)(es)?|por que','motivo'),
(r'cuanto dinero|cuanto gast\w+(/gastaste)?','gasto'),(r'\bcuant[ao]s?\b',' '),(r'\banos\b','anios'),(r'\bano\b','anio'),(r'al menos una vez',' '),(r'covid-?19|sars-cov-2|coronavirus','covid'),
(r'presion( arterial)? alta|hipertension( arterial)?|alta presion','hipertension'),(r'presion arterial','presion'),(r'personal de salud','personal'),(r'actividad(es)? fisica(s)?','actfisica'),
(r'colesterol alto','colesterol'),(r'trigliceridos altos','trigliceridos'),(r'fecha (de )?(la )?aplicacion','fecha'),(r'recordatorio de 24 horas','r24h'),(r'ente semana','entresemana'),
(r'se trata con|que se usa para','')]
STOP=set('''a al algo alguna algunas algun alguno algunos ante aqui asi aun aunque cada casi como con contra cual cuales cuando cuya de del desde donde dos durante e el ella ellos en entonces entre era es esa ese eso esta estaba estan estas este esto estos estuvo fue fueron ha habia han hay hasta he hizo iba la las le les lo los mas me mi mismo muy nos o os otra para pero poder podria por porque pregunta que quien quienes se sea segun ser si sido siguiente siguientes sobre solo son su sus tambien tan te tenia tener tiene tienen tienes tuvo tu tus u un una unas uno unos usted ustedes y ya yo decir decirme favor digame dime mencione voy ahora alguien hacer hace hizo no_se hacia hecho realizo realizado incluyendo incluye ejemplo etc etcetera u/o y/o eso nombre recuerde pensando piense quisiera saber siente sintio total aproximadamente esos dicho dijo dijeron le/te lo/la suyo cuyo ud vez veces_ fueron estado ud. leer opciones habitualmente generalmente normalmente misma'''.split())
SYN={'realizaron':'','realizar':'','considera':'','enfermedades':'enfermedad','medicamentos':'medicamento','ninos':'nino','personas':'personas','frecuencia':'frec','vacunas':'vacuna','sintomas':'sintoma','doctor':'medico','durante':'','cigarros':'cigarrillos','embarazada':'embarazo','medica':'medico'}
GEN=re.compile(r'^(especifi\w*:?.*|especificar.*|ninguno|dias?|meses|mes|anos?|horas?|minutos?|semanas?|fecha.*|cual(es)?|cuant[oa]s?.{0,10}|tiempo|cantidad|unidad|numero|quien es|otro|otra|pesos|gramos|quien|hora|dosis administrada|cuantas personas|informante)$')
def toks(s):
    for a,b in REP: s=re.sub(a,b,s)
    t=[SYN.get(x,x) for x in re.findall(r'[a-z0-9]+',s)]
    return [x for x in t if x and x not in STOP and (len(x)>1 or x.isdigit())]
# contexto por tabla-ano
P=collections.defaultdict(list)
for r in R: P[(r['anio'],r['tabla'])].append(r)
esp={}
for k,L in P.items():
    L.sort(key=lambda r:r['orden']); ant=None
    for r in L: r['l']=limpia(r['texto'],r['variable'])
    # stem,item
    for i,r in enumerate(L):
        r['stem']=r['item']=None
        m=re.match(r'^(.{12,}?) ,(?=\S)(.+)$',r['l'])
        if m: r['stem'],r['item']=m[1],m[2]; continue
        best=''
        for j in (i-1,i+1,i-2,i+2):
            if 0<=j<len(L) and L[j]['variable'][:4]==r['variable'][:4]:
                a,b=r['l'],L[j]['l']; n=0
                while n<min(len(a),len(b)) and a[n]==b[n]: n+=1
                c=a[:n]; c=c[:c.rfind(' ')+1] if n<len(a) else ''
                if len(c)>len(best): best=c
        if len(best)>=28 and len(r['l'])-len(best)>=3: r['stem'],r['item']=best,r['l'][len(best):]
df=collections.Counter(); base=set()
for r in R:
    for s in ({r['stem'],r['item']} if r['stem'] else {r['l']}): base.add(s)
for s in base: df.update(set(toks(s)))
N=len(base); idf=lambda w:9 if w in('no','sin','100','500') else math.log(N/(1+df[w]))+(-3 if w.isdigit() else 0)
def corto(s,n,m=40):
    t=[]; 
    for w in toks(s):
        if w not in t: t.append(w)
    if len(t)>n:
        # las primeras palabras suelen decir el tema: pesan mas
        sc=sorted(range(len(t)),key=lambda i:-(min(idf(t[i]),6)-0.12*i))[:n]; t=[t[i] for i in sorted(sc)]
    while len('_'.join(t))>m and len(t)>1: t.pop(min(range(len(t)),key=lambda i:idf(t[i])))
    return '_'.join(t)
sys.path.insert(0,'trabajo/tmp')
from reglas import RG
RU=[(re.compile('^(?:'+l.rsplit('|',1)[0]+')'),l.rsplit('|',1)[1]) for l in RG]
LAC=re.compile(r'^(?:el \(la\)|de) (.+?) (a que edad comenzo.*?regularmente|cuantas veces.*|lo\(a\) toma.*|cual fue.*)(.*)$')
def pre0(r): return 'gasto_' if r['anio']=='2020' and r['tabla']=='hogar' and re.match(r'h070[2468]\d|h070[1357]\d',r['variable']) else ''
def nombre(r,padre):
    MAN={'completa1':'completa','an06':'estado_fisiologico','a1214':'intento_quitarse_vida_12_meses','d0820':'intento_quitarse_vida_12_meses','ad0217a':'intento_quitarse_vida_12_meses',
         'desc_ent1':'nombre_entidad','desc_mun1':'nombre_municipio','entidad1':'clave_entidad','municipio1':'clave_municipio','num_int':'numero_integrantes'}
    if r['variable'] in MAN: return MAN[r['variable']]
    if META.match(r['variable']): return r['variable']
    if re.match('(donde|en que institucion) le dieron servicio',r['l']): return 'institucion_deteccion'
    if re.match('como lo hizo|como lo hiciste',r['l']): return 'intento_quitarse_vida_como'
    if re.match('que fue lo que hizo$',r['l']): return 'por_su_cuenta_hizo'
    l=r['l']
    if not l or l==r['variable']: return None if not re.fullmatch(r'[a-z]+(_[a-z0-9]+)*',r['variable']) else r['variable']
    m=re.match(r'^especifi(?:que|ca|car) ?:? ?((?:otros?|otras?) .+)$',l)
    if m: return pre0(r)+corto(m[1],4,34)+'_cual'
    l2=re.sub(r'^[a-z]{1,2}\) ?','',l)
    HI=[(r'institucion (que aplico|de aplicacion)','institucion'),(r'fecha (de )?(la )?aplicacion','fecha'),(r'anotar el numero de sitios','numero_sitios'),(r'si la respuesta indica mas de un','distancia'),(r'que tan (facil|dificil).*result','dificultad_responder'),(r'quien es$','renglon'),(r'cuantas dosis','dosis')]
    if padre:
        for g,suf in HI:
            if re.match(g,l2): return (re.sub('_(institucion|fecha|numero_sitios|distancia|dificultad_responder|renglon|dosis)$','',padre)+'_'+suf)
    if GEN.match(l) and padre: 
        c='cual' if re.match('especif|cual|otr',l) else corto(re.sub('aplicacion','',l),2) or 'cual'
        return (padre+'_'+c)[:60]
    m=LAC.match(l)
    if m:
        f=m[2]; suf='edad_inicio' if 'edad' in f else 'veces' if 'veces' in f else 'primero' if 'cual' in f else 'toma'
        x=corto(m[3],1); return corto(re.sub(r'\(.*\)','',m[1]),3)+'_'+suf+('_'+x if x else '')
    m=re.match(r'^(?:el \(la\)|de) (.+?) a que edad comenzo \(nombre\) a tomarlo\(a\)',l)
    for g,pre in RU:
        m=g.match(l)
        if m and m.end()>0:
            b=corto(l[m.end():],4,34); return (pre+'_'+b if b else pre)
    if r['stem']:
        a=corto(r['stem'],3,24); b=corto(r['item'],3,28)
        return a+'_'+b if b else a
    return pre0(r)+(corto(l,4 if pre0(r) else 5,40) or r['variable'])
for k,L in P.items():
    padre=None
    for r in L:
        r['nom']=nombre(r,padre)
        if r['nom'] and not GEN.match(r['l']) and not META.match(r['variable']): padre=re.sub('_cual$','',r['nom'])

def crudo(l): return set(re.findall(r'[a-z0-9]+',l))-{'usted','nombre','de','la','el','los','las','que','en','a','o','y','u','su','se','le','lo'}
NEG={'no','ni','sin','nunca'}
ORD=set('primera segunda tercera cuarta quinta primer segundo tercer lunes martes miercoles jueves viernes sabado domingo madre padre hombre mujer dia dias mes meses ano anos horas minutos manana tarde noche con'.split())
def igual(a,b,lim):
    A,B=crudo(a),crudo(b); d=A^B
    if d&NEG or d&ORD or d&{'especifique','otra','otro','otras','otros'} or any(x.isdigit() for x in d): return False
    if [x for x in re.findall('[a-z]+',a) if x in ('no','sin','ni')]!=[x for x in re.findall('[a-z]+',b) if x in ('no','sin','ni')]: return False
    return difflib.SequenceMatcher(None,a,b,autojunk=False).ratio()>=lim
# apoyos sociales: la letra de la clave dice el programa (h0601j -> h0605j...)
for k,L in P.items():
    if k[1]!='integrantes': continue
    pr={r['variable'][5]:re.sub('^programa_','',r['nom']) for r in L if re.fullmatch('h0601[a-z]',r['variable'])}
    for r in L:
        m=re.match(r'h060[2-9]([a-z])',r['variable'])
        if m and m[1] in pr and r['variable'][:5] in('h0603','h0604','h0605','h0606'):
            q='_'.join(pr[m[1]].split('_')[:2]); n=re.sub('^programa_','',r['nom']); r['nom']='apoyo_'+q+'_'+'_'.join(w for w in n.split('_') if w not in q.split('_'))
# Varias respuestas a la misma pregunta: a, b, c... Se comprobó con los datos (anida.py) que la segunda sólo
# se llena cuando hay primera. Estas son la excepción: la misma pregunta para distintas cosas.
MATRIZ={('adultos','adul302'),('adolescentes','d0516o'),('integrantes','h0603'),('menores','m0514'),('menores','m0522'),('menores','m0534d'),('menores','m0534n'),('utilizadores','u0314')}|{('etiquetado','eti%02d'%i) for i in (6,7,8,9,10,12)}
raiz=lambda v:re.sub(r'(?<=\d[a-z]{2})[a-z]\d?$|(?<=\d)[a-z]\d?$|_\d+$|(?<=[a-z]\d)[a-z]$|(?<=\d[a-z])[a-z]\d?$','',v)
for k,L in P.items():
    g=collections.defaultdict(list)
    for r in L:
        if not META.match(r['variable']) and r['l'] and not GEN.match(r['l']): g[(raiz(r['variable']),r['l'],r['nom'])].append(r)
    # estudios de detección: la letra dice cuál (a1001d diabetes -> a1004d)
    det={}
    if k[1]=='adultos':
        for r in L:
            m=re.fullmatch('a1001([a-z])',r['variable'])
            if m: det[m[1]]='_'.join([w for w in corto(re.sub(r'.*?\b[a-z](\.?\d)?\) ?','',r['l']) or r['l'],9,99).split('_') if w not in('prevencion','deteccion','prueba','medicion','ultimos','profesional','detectar','tomo','exploracion','clinica')][:3])
    for (z,_,n),x in g.items():
        if len(x)>1:
            junta=[r for r in x if r['variable']==z]; x=[r for r in x if r['variable']!=z]
            for r in junta: r['nom']+='_todas'; r['l']+=' todas'
            if k[1]=='adultos' and re.fullmatch('a100[2-8]',z):
                for r in x: c=det.get(r['variable'][5],r['variable'][5:]); r['nom']+='_'+c; r['l']+=' '+c.replace('_',' ')
                continue
            if (k[1],z) in MATRIZ:
                for r in x: r['nom']+='_'+r['variable']; r['l']+=' '+r['variable']
                continue
            for i,r in enumerate(x,1): r['nom']+='_resp_%d'%i; r['l']+=' respuesta %d'%i
# grupos de una misma pregunta dentro de cada tabla
TB=collections.defaultdict(list)
for r in R:
    if not META.match(r['variable']) or r['nom']!=r['variable']: TB[r['tabla']].append(r)
FIN={}; rep=[]; uni=[]
for t,L in TB.items():
    G=[]  # grupo: texto representativo, claves, anios, nombre
    bykey=collections.defaultdict(list); byname=collections.defaultdict(list)
    for r in L:
        g=None
        for c in bykey[r['variable']]:
            if (len(r['l'])<18 or GEN.match(r['l'])) and c['nom']!=r['nom']: continue
            if r['anio'] not in c['y'] or c['l']==r['l']:
                if c['l']==r['l'] and c['nom']==r['nom'] or igual(c['l'],r['l'],.9): g=c; break
        if g is None:
            for c in byname[r['nom']]:
                if r['anio'] not in c['y'] and (c['l']==r['l'] or igual(c['l'],r['l'],.85)): g=c; break
        if g is None:
            g=dict(l=r['l'],nom=r['nom'],y=set(),k=set(),m=[]); G.append(g)
        elif g['l']!=r['l']: uni.append((t,r['variable'],g['nom'],g['l'],r['l']))
        g['y'].add(r['anio']); g['k'].add(r['variable']); g['m'].append(r)
        if g not in bykey[r['variable']]: bykey[r['variable']].append(g)
        if g not in byname[r['nom']]: byname[r['nom']].append(g)
    cnt=collections.defaultdict(list)
    for g in G: 
        w=[x for x in (g['nom'] or '').split('_') if x]
        w=[x for i,x in enumerate(w) if i==0 or x!=w[i-1]]
        if w and w[0]!=g['m'][0]['variable']:
            while len(w)>1 and re.match(r'\d',w[0]): w.pop(0)
        n='_'.join(w); n=re.sub(r'(espespecifica|especifique|especificar|esp_especifica)$','cual',n)
        g['nom']=n if n and not n[0].isdigit() else g['m'][0]['variable']; cnt[g['nom']].append(g)
    usados=set(cnt)|{r['variable'] for r in R if r['tabla']==t}
    for n,X in list(cnt.items()):
        if len(X)==1: continue
        com=set.intersection(*[set(toks(g['l'])) for g in X])
        for g in X[1:] if len({g['l'] for g in X})>1 else X[1:]:
            ex=[w for w in toks(g['l']) if w not in com and w not in n.split('_')]; ex=sorted(dict.fromkeys(ex),key=lambda w:-idf(w))[:2]
            c=n+('_'+'_'.join(ex) if ex else ''); 
            if c in usados or len(c)>52: c=n+'_'+sorted(g['k'])[0]
            g['nom']=c; usados.add(c); rep.append((t,n,c,g['l'][:90]))
    for g in G:
        for r in g['m']: FIN[(t,r['anio'],r['variable'])]=g['nom']
for r in R: r['fin']=FIN.get((r['tabla'],r['anio'],r['variable']),r['variable'])
if __name__=='__main__':
    c=collections.Counter((r['anio'],r['tabla'],r['fin']) for r in R); print('repetidos',[k for k,v in c.items() if v>1][:10])
    print('columnas',len(R),'con nombre',sum(r['fin']!=r['variable'] or bool(META.match(r['variable'])) for r in R)); print('desambiguados',len(rep),'unidos',len(uni))
    print(collections.Counter(r['variable'] for r in R if r['fin']==r['variable'] and not META.match(r['variable'])).most_common(70))
    print('largo',max(len(r['fin']) for r in R),sum(len(r['fin'])>50 for r in R))
    import random; random.seed(2)
    print('--rep'); [print(x) for x in random.sample(rep,40)]
    print('--uni'); [print(x[0][:8],x[1],x[2],'\n   ',x[3][-120:],'\n   ',x[4][-120:]) for x in sorted(uni,key=lambda x:difflib.SequenceMatcher(None,x[3],x[4]).ratio())[:45]]
    vis=set()
    for r in R:
        k=(r['anio'],r['tabla'],r['fin'])
        if k in vis and r['fin']!=r['variable']: r['fin']=r['fin']+'_'+r['variable']
        vis.add((r['anio'],r['tabla'],r['fin']))
    c=collections.Counter((r['anio'],r['tabla'],r['fin']) for r in R if not META.match(r['variable'])); print('repetidos sin meta',[k for k,v in c.items() if v>1][:10])
    with open('trabajo/tmp/inv/nombres.tsv','w',encoding='utf8') as f:
        f.write('tabla\tanio\tclave\tnombre\tfin\n')
        for r in R:
            if r['fin']!=r['variable']: f.write('\t'.join([r['tabla'],r['anio'],r['variable'],r['fin'],r['texto'][-40:]])+'\n')
