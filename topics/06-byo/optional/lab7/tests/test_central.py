import os,tempfile,unittest
from pathlib import Path
from unittest.mock import patch
from lab7.clients import Blocked,Catalog,Settings,generate
from lab7.mock import central_handler
from lab7.storage import Store,CAT
from tests.test_lab7_http import server
class Central(unittest.TestCase):
    def test_one_server_three_catalogs_and_cross_topic_denial(self):
        with server(central_handler()) as host,tempfile.TemporaryDirectory() as folder:
            db=str(Path(folder,"isolated.sqlite"))
            all_mcp=",".join(f"{host}/catalogs/{t}/mcp" for t in CAT)
            all_nai=",".join(f"{host}/catalogs/{t}/nai/v1" for t in CAT)
            env={"LAB7_INFERENCE_ALLOWLIST":all_nai,"LAB7_MCP_ALLOWLIST":all_mcp,"LAB7_MODEL_ALLOWLIST":"demo-model","LAB7_MOCK_LOOPBACK":"1"}
            with patch.dict(os.environ,env):
                for t,c in CAT.items():
                    s=Settings(f"{host}/catalogs/{t}/nai/v1","demo-model",f"{host}/catalogs/{t}/mcp")
                    store=Store(t,db)
                    store.set(s)
                    with patch.dict(os.environ,{"MCP_API_TOKEN":f"mock-mcp-key-{t}","NAI_API_KEY":f"mock-nai-key-{t}"}):
                        _,n=store.sync(s);self.assertEqual(n,3)
                        retrieved=store.retrieve(c["example"])
                        self.assertTrue(retrieved)
                        self.assertEqual(set(x["id"] for x in store.index()["documents"]),set(x["id"] for x in c["documents"]))
                        r=generate(s,c["example"],retrieved)
                        self.assertTrue(r["source_ids"])
                        for other,profile in CAT.items():
                            if t==other:continue
                            with self.assertRaises(Blocked):
                                Catalog(f"{host}/catalogs/{other}/mcp",profile["list_tool"],profile["get_tool"])
                for t in CAT:
                    self.assertIn(f"/catalogs/{t}/",Store(t,db).settings().mcp)
        print("One centralized localhost process: three catalog scopes; each matching fake token and route succeeds; all six cross-topic token/route pairs refused. SQLite scope retained.")
