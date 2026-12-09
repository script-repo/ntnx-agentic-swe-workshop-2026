"""Dedicated topic-scoped SQLite settings and persistent demonstration vector index."""
from contextlib import contextmanager,closing
import hashlib,json,math,os,re,sqlite3
from pathlib import Path
from lab7.clients import Settings,Blocked,Catalog

CAT=json.loads((Path(__file__).with_name("catalog.json")).read_text())
DIM=128
STOP=set("a an and are before check de des du for in is la le les of on our should the to un une what which with".split())
def vector(text):
    result=[0]*DIM
    for w in re.findall(r"[\w]+",text.casefold()):
        if len(w)<2 or w in STOP:continue
        where=int.from_bytes(hashlib.blake2s(w.encode(),digest_size=4).digest(),"big")%DIM
        result[where]+=1
    norm=math.sqrt(sum(x*x for x in result))
    return [x/norm for x in result] if norm else result
def normalize_doc(doc,ids):
    if not isinstance(doc,dict) or set(doc)!={"id","title","text"}:raise Blocked("Invalid catalog document")
    d={k:doc[k].strip() if isinstance(doc[k],str) else "" for k in doc}
    if d["id"] not in ids or not 1<=len(d["title"])<=120 or not 1<=len(d["text"])<=3000:
        raise Blocked("Catalog document outside approved scope")
    for key in ("NAI_API_KEY","MCP_API_TOKEN","LAB7_SETTINGS_ADMIN_TOKEN"):
        secret=os.getenv(key)
        if secret and len(secret)>=8 and any(secret in v for v in d.values()):raise Blocked("Catalog content rejected")
    return d
class Store:
    def __init__(self,topic,path=None):
        if topic not in CAT:raise Blocked("Topic not allowed")
        self.topic=topic;self.cat=CAT[topic];self.path=path or os.getenv("LAB7_SQLITE_PATH","lab7.sqlite")
        with self.db() as dbc:
            dbc.executescript("""
CREATE TABLE IF NOT EXISTS settings(topic TEXT PRIMARY KEY, inference TEXT NOT NULL, model TEXT NOT NULL, mcp TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS docs(topic TEXT NOT NULL, id TEXT NOT NULL, title TEXT NOT NULL, body TEXT NOT NULL, vec TEXT NOT NULL, PRIMARY KEY(topic,id));
CREATE TABLE IF NOT EXISTS catalog_state(topic TEXT PRIMARY KEY, channel TEXT NOT NULL, version TEXT NOT NULL);
""")
            self._seed(dbc)
    @contextmanager
    def db(self):
        with closing(sqlite3.connect(self.path,timeout=3)) as dbc,dbc:
            dbc.row_factory=sqlite3.Row
            yield dbc
    def _seed(self,d):
        state=d.execute("SELECT 1 FROM catalog_state WHERE topic=?",(self.topic,)).fetchone()
        if state:return
        self._put(d,self.cat["documents"],"illustrative_preseed")
    def _put(self,d,docs,channel):
        d.execute("DELETE FROM docs WHERE topic=?",(self.topic,))
        for x in docs:
            d.execute("INSERT INTO docs VALUES(?,?,?,?,?)",(self.topic,x["id"],x["title"],x["text"],json.dumps(vector(x["title"]+" "+x["text"]))))
        h=hashlib.sha256(json.dumps(docs,sort_keys=True,ensure_ascii=False).encode()).hexdigest()[:12]
        d.execute("INSERT OR REPLACE INTO catalog_state VALUES(?,?,?)",(self.topic,channel,h))
    def settings(self):
        with self.db() as db:
            r=db.execute("SELECT inference,model,mcp FROM settings WHERE topic=?",(self.topic,)).fetchone()
        if r:return Settings(*r)
        return Settings(os.getenv("NAI_BASE_URL",""),os.getenv("NAI_MODEL",""),os.getenv("LAB7_MCP_URL",""))
    def set(self,s):
        s=s.validate()
        with self.db() as db:
            old=db.execute("SELECT inference,model,mcp FROM settings WHERE topic=?",(self.topic,)).fetchone()
            db.execute("INSERT OR REPLACE INTO settings VALUES(?,?,?,?)",(self.topic,s.inference,s.model,s.mcp))
            # Reset previously synchronized data after changing endpoint/connection.
            if not old or tuple(old)!=(s.inference,s.model,s.mcp):
                self._put(db,self.cat["documents"],"illustrative_preseed")
    def sync(self,s):
        s=s.validate()
        remote=Catalog(s.mcp,self.cat["list_tool"],self.cat["get_tool"])
        found=remote.tools()
        listed=remote.list().get("ids")
        ids={d["id"] for d in self.cat["documents"]}
        if not isinstance(listed,list) or len(listed)>32 or any(not isinstance(x,str) for x in listed) or len(listed)!=len(set(listed)) or not ids.issubset(set(listed)):
            raise Blocked("Catalog missing approved source IDs")
        docs=[normalize_doc(remote.get(i),{i}) for i in sorted(ids)]
        with self.db() as db:
            db.execute("BEGIN IMMEDIATE")
            row=db.execute("SELECT inference,model,mcp FROM settings WHERE topic=?",(self.topic,)).fetchone()
            current=(Settings(*row) if row else Settings(os.getenv("NAI_BASE_URL",""),os.getenv("NAI_MODEL",""),os.getenv("LAB7_MCP_URL",""))).validate()
            if current != s: raise Blocked("Connection changed during synchronization")
            self._put(db,docs,"mock_mcp" if s.mock() else "approved_mcp")
        return found,len(docs)
    def index(self):
        with self.db() as db:
            c=db.execute("SELECT channel,version FROM catalog_state WHERE topic=?",(self.topic,)).fetchone()
            docs=[dict(r) for r in db.execute("SELECT id,title FROM docs WHERE topic=? ORDER BY id",(self.topic,))]
        return dict(c)|{"documents":docs,"method":"SQLite persisted 128-d hashed lexical cosine vectors (not embeddings)"}
    def retrieve(self,q):
        qv=vector(q); words=set(re.findall(r"\w+",q.casefold()))-STOP
        out=[]
        with self.db() as db:
            db.execute("PRAGMA query_only=ON")
            for d in db.execute("SELECT id,title,body,vec FROM docs WHERE topic=?",(self.topic,)):
                allwords=set(re.findall(r"\w+",(d["title"]+" "+d["body"]).casefold()))
                if not any(len(x)>2 for x in words&allwords):continue
                score=sum(x*y for x,y in zip(qv,json.loads(d["vec"])))
                if score>=.14:out.append((score,{"id":d["id"],"title":d["title"],"text":d["body"]}))
        return [x[1] for x in sorted(out,key=lambda x:(-x[0],x[1]["id"]))[:2]]
