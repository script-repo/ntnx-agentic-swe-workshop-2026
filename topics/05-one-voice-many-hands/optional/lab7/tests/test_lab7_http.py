import json,os,re,tempfile,threading,unittest
from contextlib import contextmanager
from http.cookiejar import CookieJar
from http.server import ThreadingHTTPServer
from pathlib import Path
from unittest.mock import patch
from urllib.error import HTTPError
from urllib.parse import urlencode
from urllib.request import build_opener,HTTPCookieProcessor
from lab7.storage import Store,CAT
from lab7.server import Base,make_handler
from lab7.mock import fake_handler

@contextmanager
def server(handler):
    http=ThreadingHTTPServer(("127.0.0.1",0),handler)
    t=threading.Thread(target=http.serve_forever,daemon=True);t.start()
    try:yield f"http://127.0.0.1:{http.server_port}"
    finally:http.shutdown();http.server_close();t.join(timeout=3)

class ActualHTTP(unittest.TestCase):
    def exercise(self,topic):
        events=[]; mock_options={}
        provider_token="test-only-private-nai-token"
        mcp_token="test-only-private-mcp-token"
        operator="test-only-private-operator"
        with tempfile.TemporaryDirectory() as scratch,server(fake_handler(topic,provider_token,mcp_token,events,mock_options)) as api:
            db=Path(scratch,"session.sqlite")
            args={"inference":api+"/nai/v1","mcp":api+"/mcp","model":"demo-model"}
            env={"LAB7_INFERENCE_ALLOWLIST":args["inference"]+","+api+"/redirect-api","LAB7_MCP_ALLOWLIST":args["mcp"],
                 "LAB7_MODEL_ALLOWLIST":"demo-model,demo-model-small","LAB7_MOCK_LOOPBACK":"1","LAB7_SECURE_COOKIE":"0",
                 "NAI_API_KEY":provider_token,"MCP_API_TOKEN":mcp_token,"LAB7_SETTINGS_ADMIN_TOKEN":operator}
            with patch.dict(os.environ,env),server(make_handler(Base,Store(topic,str(db)))) as ui:
                web=build_opener(HTTPCookieProcessor(CookieJar()))
                def call(path,form=None):
                    try:
                        with web.open(ui+path,data=None if form is None else urlencode(form).encode(),timeout=4) as r:
                            return r.status,r.read().decode()
                    except HTTPError as e:return e.code,e.read().decode()
                code,page=call("/lab7")
                self.assertEqual(code,200)
                self.assertIn("illustrative_preseed",page)
                token=re.search(r'name="csrf" value="([^"]+)"',page).group(1)
                f={"csrf":token,"operator":operator}
                settings_form=args|f
                self.assertEqual(call("/lab7/settings",args|{"csrf":token,"action":"save"})[0],403)
                self.assertEqual(call("/lab7/settings",settings_form|{"action":"save","inference":"http://127.0.0.1:1/unauthorized"})[0],400)
                self.assertEqual(call("/lab7/settings",settings_form|{"action":"save","model":"other-model"})[0],400)
                with patch.dict(os.environ,{"LAB7_MOCK_LOOPBACK":"0"}):
                    self.assertEqual(call("/lab7/settings",settings_form|{"action":"save"})[0],400)
                self.assertEqual(call("/lab7/settings",settings_form|{"action":"save"})[0],200)
                code,page=call("/lab7/settings",settings_form|{"action":"sync"})
                self.assertEqual(code,200)
                self.assertIn("Read-only MCP discovery verified",page)
                self.assertIn("mock_mcp",page)
                self.assertNotIn("UNAPPROVED-OTHER",page)
                self.assertNotIn("not_an_approved_tool",page)
                ask={"csrf":token,"question":CAT[topic]["example"]}
                code,page=call("/lab7/ask",ask)
                self.assertEqual(code,200)
                self.assertIn("Proposed text · requires human review",page)
                self.assertIn("Source IDs:",page)
                self.assertTrue(any(x[0]=="generation" for x in events))
                before=len(events)
                code,page=call("/lab7/ask",ask|{"question":"Neptune orbital mechanics quasars"})
                self.assertEqual(code,200)
                self.assertIn("Held for a human",page)
                self.assertEqual(len(events),before,"Out of scope should not reach either service")
                mock_options["bad_citation"]=True
                self.assertEqual(call("/lab7/ask",ask)[0],400)
                mock_options["bad_citation"]=False
                # Server-side selection saved persistently and only then used by generation.
                choice=settings_form|{"action":"save","model":"demo-model-small"}
                self.assertEqual(call("/lab7/settings",choice)[0],200)
                self.assertEqual(call("/lab7/ask",ask)[0],200)
                self.assertEqual(events[-1][1],"demo-model-small")
                self.assertEqual(call("/lab7/settings",choice|{"action":"sync"})[0],200)
                fresh=Store(topic,str(db))
                self.assertEqual(fresh.settings().model,"demo-model-small")
                self.assertEqual(fresh.index()["channel"],"mock_mcp")
                self.assertTrue(any("refreshed from the local MCP" in x["text"] for x in fresh.retrieve(CAT[topic]["example"])))
                for s in (provider_token,mcp_token,operator):
                    self.assertNotIn(s,page)
                    self.assertNotIn(s.encode(),db.read_bytes())
                self.assertEqual(call("/lab7/settings",settings_form|{"action":"save","inference":api+"/redirect-api"})[0],200)
                count=sum(e[0]=="generation" for e in events)
                self.assertEqual(call("/lab7/ask",ask)[0],400)
                self.assertEqual(sum(e[0]=="generation" for e in events),count)
                self.assertTrue(any(e[0]=="redirect" for e in events))
                read_calls=[e[2] for e in events if e[:2]==("mcp","tools/call")]
                self.assertEqual(set(read_calls),{CAT[topic]["list_tool"],CAT[topic]["get_tool"]})
                init_steps={e[1] for e in events if e[0]=="mcp"}
                self.assertEqual(init_steps,{"initialize","notifications/initialized","tools/list","tools/call"})
        print(f"{topic}: actual HTTP IPC; approved endpoint/model + fixed read-only MCP; 3 persisted vectors; cited draft; abstention; off-list/model/non-operator/redirect/unapproved-source guards verified")
    def test_topic03(self):self.exercise("03")
    def test_topic05(self):self.exercise("05")
    def test_topic06(self):self.exercise("06")
