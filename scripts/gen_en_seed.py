"""영어 확인 문제 · 이어진 글의 기획서 표를 읽어 시드 SQL을 만든다(글자 그대로 · 파일을 통째로 다시 쓴다).
저장소 루트에서, 윈도우는 PYTHONUTF8=1 을 주고 실행한다. 표의 꼴이 다르면 assert로 멈춘다.
새 코스를 더할 때: questions()의 which 갈래에 절 이름 · 코스 id · 파일 이름 · id 규칙 한 줄을 더하고 application.yml 두 곳에 등록한다.

python gen_en_seed.py questions en9 [끝 유닛=20]  · python gen_en_seed.py questions en1 · python gen_en_seed.py readings
en9 = §7 + §7B(끝 유닛까지), en1 = §7C → data-course-en-questions.sql, en2~en8 = 확인문제_문항/E2~E8.md (문항 id = 유닛 id + 번호, en2만 9200 + 10×유닛 + 번호)"""
import io,re,sys
from pathlib import Path
R=Path(__file__).resolve().parents[1].as_posix()+"/"; D=R+"작업자(AI)_문서/"; S=R+"src/main/resources/"
BAR="-- "+"═"*67+"\n"; BLANK="＿＿"
def read(p): return io.open(p,encoding='utf-8').read().replace('\r\n','\n')
def write(p,s):
    io.open(p,'w',encoding='utf-8',newline='\n').write(s); print(p)
def q(v):
    if v is None: return 'NULL'
    if isinstance(v,int): return str(v)
    assert '`' not in v and '**' not in v and v==v.strip() and v, repr(v)
    return "'"+v.replace("'","''")+"'"
def row(vals,lim): 
    for v,l in zip(vals,lim): assert l is None or v is None or len(v)<=l,(v,len(v),l)
    return '('+', '.join(map(q,vals))+')'
def section(doc,start):
    m=re.search(r'^## '+re.escape(start)+r'\..*?(?=^## |\Z)',doc,re.M|re.S); assert m,start
    return m.group(0)
TYPES={'빈칸':'BLANK','문장':'SENTENCE','표현':'EXPRESSION'}
def questions(which,last):
    src="기획_영어_확인문제.md" if which in('en1','en9') else f"확인문제_문항/E{which[2:]}.md"
    doc=read(D+src)
    if which not in('en1','en9'):
        assert re.fullmatch('en[2-8]',which),which
        text,cid,fn=doc,100+int(which[2:]),f'data-course-{which}-questions.sql'; last=last or 20
        us=dict((int(b),int(a)) for a,b in re.findall(rf"^\((\d+), {cid}, (\d+), '",read(S+f'data-course-{which}-units.sql'),re.M)); assert len(us)==20,us
        B=lambda u:us[u]; qid=lambda u,n:9200+10*u+n if cid==102 else us[u]+n
    elif which=='en9': text,cid,fn=section(doc,'7')+section(doc,'7B'),109,'data-course-en9-questions.sql'; B=lambda u:70000+100*u; qid=lambda u,n:B(u)+n; last=last or 20
    else: text,cid,fn=section(doc,'7C'),101,'data-course-en-questions.sql'; B=lambda u:9000+u; qid=lambda u,n:9000+10*u+n; last=last or 15
    if which=='en1':  # E1의 course_unit id는 시드에서 확인한다
        us=dict((int(b),int(a)) for a,b in re.findall(r"^\((\d+), 101, (\d+), '",read(S+'data-course-en-units.sql'),re.M)); assert len(us)==15,us
        B=lambda u:us[u]
    titles=dict((int(a),b) for a,b in re.findall(r'^### 유닛 (\d+) 「(.+?)」',text,re.M))
    by={}
    for line in text.split('\n'):
        m=re.match(r'\| (\d+)-(\d+) \|',line)
        if not m: continue
        u,n=int(m[1]),int(m[2])
        if u>last: continue
        c=[x.strip() for x in line.strip().strip('|').split('|')]; assert len(c)==6,line
        kind=TYPES[c[1].split(' · ')[0]]; target=int(re.findall(r'\d+',c[1])[-1])
        parts=c[2].split(' / '); scene=sent=ko=None
        if kind=='SENTENCE': scene=c[2].removeprefix('장면: ')
        else:
            if parts[0].startswith('장면: '): scene=parts.pop(0)[4:]
            assert len(parts)==2,line; sent,ko=parts; assert sent.count(BLANK)==1 and '＿' not in sent.replace(BLANK,''),line
        ch=c[3].split(' / '); assert len(ch)==3,line
        bold=[i for i,x in enumerate(ch) if re.fullmatch(r'\*\*.+\*\*',x)]; assert len(bold)==1,line
        ch=[x.replace('**','') for x in ch]
        ch=[None if x=='비움' else x for x in ch]; assert None not in ch[:2],line
        g,e=(None,target) if kind=='EXPRESSION' else (target,None)
        by.setdefault(u,[]).append((qid(u,n),B(u),n,kind,scene,sent,ko,*ch,bold[0]+1,c[4],g,e))
    assert sorted(by)==list(range(1,last+1)),sorted(by)
    out=BAR+f"-- 영어 코스 {cid} 확인 문제 (유닛 1~{last} · {sum(map(len,by.values()))}문항)\n"
    out+=f"-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/{src}`에서 글자 그대로\n--\n"
    out+="-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).\n"
    out+="-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.\n"
    out+="-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).\n"+BAR
    for u in sorted(by):
        assert [r[2] for r in by[u]]==list(range(1,len(by[u])+1))
        out+=f"\n-- 유닛 {u} 「{titles[u]}」\nINSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES\n"
        out+=',\n'.join(row(r,[None]*3+[None,300,300,300,200,200,200,None,300,None,None]) for r in by[u])+';\n'
    write(S+fn,out); print({u:len(v) for u,v in by.items()})
GP={5:(60102,60301,60302,60402,60503),10:(60601,60702,60803,60901,61003),15:(61103,61202,61303,61402,61501),20:(60102,60701,61401,61702,61903)}
def pair(s):
    m=re.match(r'`([^`]+)` / (.+)$',s); assert m,s
    return m[1],m[2].strip()
def readings():
    text=section(read(D+"기획_영어_긴글.md"),'5').split('\n### 5-1')[0]
    out=BAR+"-- 영어 코스 8(E8 「긴 글 읽어 내기」) 이어진 글 네 편 (유닛 5 · 10 · 15 · 20)\n"
    out+="-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 reading · 08 C-72 · 글자는 `작업자(AI)_문서/기획_영어_긴글.md` §5에서 글자 그대로\n--\n"
    out+="-- ★ `data-course-en8-units.sql` 뒤에 적재한다(유닛 · 문법을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).\n"
    out+="-- ★ id = 60000 + 100×유닛(+ n). sort_order는 글 전체 순번이다(문단마다 다시 세지 않는다).\n"
    out+="-- ★ 그 유닛의 회화가 소리 내어 읽은 줄은 글과 영어 · 한국어가 글자 그대로 같다 — 한쪽만 고치지 않는다.\n"+BAR
    for pt in re.split(r'^### 편 ',text,flags=re.M)[1:]:
        u=int(re.search(r'유닛 (\d+)',pt)[1]); b=60000+100*u
        f=lambda k:re.search(r'^- \*\*'+k+r'\*\*[ ★]*: (.+)$',pt,re.M)[1]
        src=re.search(r'「(.+)」',f('글 종류 · 출처'))[1]; guide=re.search(r'「(.+)」',f('안내'))[1]
        t,tk=pair(f('제목')); tk=re.sub(r' \(.*\)$','',tk); g,gk=pair(f('요점 한 줄'))
        sents=[];para=0
        for l in pt.split('\n'):
            m=re.match(r'\| \*\*문단 (\d+)\*\*',l)
            if m: para=int(m[1]); continue
            m=re.match(r'\| (\d+)[ ★☆]* \| (.+) \| (.+) \|$',l)
            if m: n=int(m[1]); assert n==len(sents)+1; sents.append((b+n,b,para,n,m[2],None,m[3]))
        pts=[]
        names=dict(re.findall(r"^\((\d+), '((?:[^']|'')+)',",read(S+'data-course-en8-content.sql'),re.M))
        for m in re.finditer(r'^  (\d+)\. 유닛 (\d+) · (.+?) — (`.+`) / (.+)$',pt,re.M):
            n=int(m[1]); gid=GP[u][n-1]
            assert names[str(gid)].replace("''","'").split(' (')[0]==m[3],(gid,names[str(gid)],m[3])
            assert (gid-60000)//100==int(m[2])
            pts.append((b+n,b,n,int(m[2]),gid,m[4].replace('`',''),m[5]))
        assert len(pts)==5,(u,pts)
        out+=f"\n-- 유닛 {u} 「{t}」 — {len(sents)}문장 · {para}문단\n"
        out+="INSERT INTO reading (id, unit_id, title, title_ko, source, guide, gist, gist_ko) VALUES\n"+row((b,b,t,tk,src,guide,g,gk),[None,None,200,200,100,200,300,300])+";\n"
        out+="INSERT INTO reading_sentence (id, reading_id, paragraph_no, sort_order, text, kana, meaning_ko) VALUES\n"+',\n'.join(row(r,[None]*4+[500]*3) for r in sents)+";\n"
        out+="INSERT INTO reading_point (id, reading_id, sort_order, unit_no, grammar_point_id, place, note) VALUES\n"+',\n'.join(row(r,[None]*5+[200,300]) for r in pts)+";\n"
    write(S+'data-course-en8-readings.sql',out)
if __name__=='__main__':
    readings() if sys.argv[1]=='readings' else questions(sys.argv[2],int(sys.argv[3]) if len(sys.argv)>3 else None)
