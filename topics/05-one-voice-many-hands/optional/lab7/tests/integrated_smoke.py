"""Prove /lab7 is mounted without replacing baseline code, then exercise configured HTTP paths."""
import json,os,re,socket,subprocess,sys,time
from http.cookiejar import CookieJar
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import build_opener,HTTPCookieProcessor,urlopen
from lab7.mock import fake_handler
from lab7.storage import CAT
from tests.test_lab7_http import server

ROOT=Path(__file__).resolve().parents[1]
def run(topic):
    key="integrated-only-fake-naikey"; mcp="integrated-only-fake-mcptoken"; op="integrated-only-fake-operator"
    events=[]
    with server(fake_handler(topic,key,mcp,events)) as api:
        with socket.socket() as s:s.bind(("127.0.0.1",0));port=s.getsockname()[1]
        cwd=ROOT/"integration"/topic
        db=ROOT/"evidence"/f"lab7-{topic}.sqlite"
        if db.exists():db.unlink()
        settings={"inference":api+"/nai/v1","mcp":api+"/mcp","model":"demo-approved"}
        env=os.environ|{"PYTHONDONTWRITEBYTECODE":"1","LAB7_INFERENCE_ALLOWLIST":settings["inference"],
            "LAB7_MCP_ALLOWLIST":settings["mcp"],"LAB7_MODEL_ALLOWLIST":settings["model"],
            "LAB7_MOCK_LOOPBACK":"1","LAB7_SECURE_COOKIE":"0","LAB7_SQLITE_PATH":str(db),"NAI_API_KEY":key,
            "MCP_API_TOKEN":mcp,"LAB7_SETTINGS_ADMIN_TOKEN":op,"APP_BUILD_NUMBER":"7","APP_VERSION":"main-abcdef0-1796750000",
            "DB_PATH":str(ROOT/"evidence"/f"baseline-{topic}.sqlite")}
        proc=subprocess.Popen([sys.executable,"-m","lab7.server","--topic",topic,"--port",str(port)],cwd=cwd,
                              env=env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        try:
            url=f"http://127.0.0.1:{port}"
            web=build_opener(HTTPCookieProcessor(CookieJar()))
            def get(path):
                with web.open(url+path,timeout=3) as r:return r.read().decode()
            end=time.monotonic()+8
            while True:
                try:assert get("/health");break
                except OSError:
                    if time.monotonic()>end or proc.poll() is not None:raise
                    time.sleep(.08)
            baseline=get("/")
            assert "Build 7" in baseline and "main-abcdef0-1796750000" in baseline
            page=get("/lab7")
            csrf=re.search(r'name="csrf" value="([^"]+)"',page).group(1)
            def post(path,**fields):
                with web.open(url+path,data=urlencode(fields|{"csrf":csrf}).encode(),timeout=5) as r:return r.read().decode()
            assert "Settings saved" in post("/lab7/settings",**settings,action="save",operator=op)
            moc=post("/lab7/settings",**settings,action="sync",operator=op)
            assert "Read-only MCP discovery verified" in moc
            proposal=post("/lab7/ask",question=CAT[topic]["example"])
            assert "Proposed text · requires human review" in proposal
            assert "Source IDs:" in proposal
            assert all(x not in proposal for x in (key,mcp,op))
            assert "Build 7" in get("/")
            result={"topic":topic,"baseline_health":True,"baseline_badge":"Build 7","lab7_endpoint":"/lab7",
                    "mcp_tool_names":sorted({e[2] for e in events if e[:2]==("mcp","tools/call")}),
                    "generated_citation":next(e[2] for e in events if e[0]=="generation"),
                    "mock_only":True,"operator_credentials_not_in_html":True}
            (ROOT/"evidence"/f"topic-{topic}-integration.json").write_text(json.dumps(result,indent=2)+"\n")
            # Persist a sanitized visual result, never provider secrets or session tokens.
            proposal=re.sub(r'(<input type="hidden" name="csrf" value=")[^"]+',r'\1redacted',proposal)
            (ROOT/"evidence"/f"topic-{topic}-proposal.html").write_text(proposal)
            print(json.dumps(result))
        finally:
            proc.terminate();proc.wait(timeout=4)
if __name__=="__main__":
    for t in ("03","05","06"):run(t)
