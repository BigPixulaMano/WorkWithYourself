from publish import publish
env=dict(PLACE="123",CONFIRM="123",KEY="dummy",DEFAULT_BRANCH="main",GITHUB_REF="refs/heads/main")
def run(responses, **changes):
    def mock(method,path,key,body=None,mime=None):
        if method=="PATCH":
            assert path=="assets/123" and b'<roblox' in body and b'"published": true' in body
            return {"path":"operations/test"}
        assert method=="GET" and path=="operations/test"
        return responses.pop(0)
    publish(dict(env,**changes),mock,lambda _:None)
for change in [dict(KEY=""),dict(CONFIRM="456"),dict(GITHUB_REF="refs/heads/test")]:
    try: run([],**change)
    except ValueError: continue
    raise AssertionError()
for failure in [{"error":{"code":7}},{"done":True,"response":{"isPublished":False}}]:
    try: run([failure])
    except RuntimeError: continue
    raise AssertionError()
run([{},{"done":True,"response":{"isPublished":True,"path":"assets/123","revisionId":"mock"}}])
