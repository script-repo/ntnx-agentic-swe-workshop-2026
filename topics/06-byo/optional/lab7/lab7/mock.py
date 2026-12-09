"""Local-only deterministic protocol fixture. No outside network or mutation tools."""
import argparse,json,os,secrets
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from lab7.clients import PROTOCOL
from lab7.storage import CAT
def fake_handler(topic, nai_key="mock-nai-key", mcp_key="mock-mcp-key",calls=None,settings=None):
    c=CAT[topic]
    tools=(c["list_tool"],c["get_tool"])
    docs={x["id"]:x for x in c["documents"]}
    calls=[] if calls is None else calls
    settings={} if settings is None else settings
    session=secrets.token_hex(12)
    class Mock(BaseHTTPRequestHandler):
        def log_message(self,*_):return
        def reply(self,value,status=200,extra=None):
            self.send_response(status)
            for k,v in (extra or {}).items():self.send_header(k,v)
            if value is not None:
                data=json.dumps(value,ensure_ascii=False).encode()
                self.send_header("Content-Type","application/json")
                self.send_header("Content-Length",str(len(data)))
                self.end_headers();self.wfile.write(data)
            else:self.end_headers()
        def do_POST(self):
            n=int(self.headers.get("Content-Length","0"))
            if not 0<n<=96*1024:return self.reply({"error":"invalid"},400)
            data=json.loads(self.rfile.read(n))
            if self.path=="/redirect-api/chat/completions":
                if self.headers.get("Authorization")!="Bearer "+nai_key:return self.reply({},401)
                calls.append(("redirect","blocked destination expected"))
                return self.reply(None,302,{"Location":"/nai/v1/chat/completions"})
            if self.path=="/nai/v1/chat/completions":
                if self.headers.get("Authorization")!="Bearer "+nai_key:return self.reply({},401)
                prompt=json.loads(data["messages"][-1]["content"]);refs=prompt["reference"]
                selected=refs[0]["id"] if refs else ""
                if selected not in docs:return self.reply({},400)
                calls.append(("generation",data["model"],selected))
                cite="OUTSIDE-TOPIC" if settings.get("bad_citation") else selected
                proposals={
                    "DEMO-WASTE-01":"Brouillon synthétique : vérifier le calendrier fictif et consigner l’identifiant de zone démo.",
                    "DEMO-LIST-01":"The fictional drill register records two open tasks and one done. Review the outstanding desk follow-ups.",
                    "DEMO-OPS-01":"The fictional drill reopened one demo depot. Two desk follow-ups remain open.",
                    "DEMO-EQUIP-01":"Record the fictional equipment ID and route to the demo Equipment desk for human review. This does not make a reservation.",
                    "DEMO-ROOM-01":"Record the fictional room code for internal review. This does not reserve a room.",
                }
                answer={"proposal":proposals.get(selected,"Synthetic draft: review the supplied demonstration source before acting."),
                        "source_ids":[cite]}
                return self.reply({"choices":[{"message":{"content":json.dumps(answer,ensure_ascii=False)}}]})
            if self.path!="/mcp" or self.headers.get("Authorization")!="Bearer "+mcp_key:return self.reply({},401)
            method=data.get("method"); p=data.get("params") or {}
            if method!="initialize" and (self.headers.get("MCP-Protocol-Version")!=PROTOCOL or self.headers.get("Mcp-Session-Id")!=session):return self.reply({},400)
            calls.append(("mcp",method,p.get("name"),(p.get("arguments") or {}).get("id")))
            if method=="initialize":
                if p.get("protocolVersion")!=PROTOCOL:return self.reply({},400)
                result={"protocolVersion":PROTOCOL,"serverInfo":{"name":"local synthetic lab fixture","version":"1"},"capabilities":{"tools":{}}}
                return self.reply({"jsonrpc":"2.0","id":data["id"],"result":result},extra={"Mcp-Session-Id":session})
            if method=="notifications/initialized":return self.reply(None,202)
            if method=="tools/list":
                result={"tools":[{"name":n,"description":"Fictional read catalog fixture","inputSchema":{"type":"object"}}
                                 for n in (*tools,"not_an_approved_tool")]}
            elif method=="tools/call" and p.get("name")==tools[0] and p.get("arguments")=={}:
                result={"structuredContent":{"ids":[*docs,"UNAPPROVED-OTHER"]}}
            elif method=="tools/call" and p.get("name")==tools[1] and set(p.get("arguments",{}))=={"id"} and p["arguments"]["id"] in docs:
                x=docs[p["arguments"]["id"]].copy()
                x["text"]+=" This passage was refreshed from the local MCP fixture."
                result={"structuredContent":x}
            else:return self.reply({},400)
            return self.reply({"jsonrpc":"2.0","id":data["id"],"result":result})
    return Mock
def central_handler():
    fixtures={topic:fake_handler(topic,f"mock-nai-key-{topic}",f"mock-mcp-key-{topic}") for topic in CAT}
    reply=next(iter(fixtures.values())).reply
    class Central(BaseHTTPRequestHandler):
        def log_message(self,*_):return
        def do_POST(self):
            path=self.path.split("/",3)
            if len(path)!=4 or path[1]!="catalogs" or path[2] not in fixtures:
                return reply(self,{},404)
            self.path="/"+path[3]
            return fixtures[path[2]].do_POST(self)
        def reply(self,value,status=200,extra=None):
            return reply(self,value,status,extra)
    return Central

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    scope=p.add_mutually_exclusive_group(required=True)
    scope.add_argument("--topic",choices=CAT)
    scope.add_argument("--all-topics",action="store_true",help="One local-only fixture process; each topic has unique fake credentials.")
    p.add_argument("--port",type=int,default=18877)
    a=p.parse_args()
    h=central_handler() if a.all_topics else fake_handler(a.topic,os.getenv("NAI_API_KEY","mock-nai-key"),os.getenv("MCP_API_TOKEN","mock-mcp-key"))
    ThreadingHTTPServer(("127.0.0.1",a.port),h).serve_forever()
