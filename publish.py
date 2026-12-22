import json
import os
import re
import time
import uuid
from pathlib import Path
from http.client import HTTPSConnection

def send(method, path, key, body=None, mime=None):
    conn = HTTPSConnection("apis.roblox.com", timeout=30)
    headers = {"x-api-key": key}
    if mime:
        headers["Content-Type"] = mime
    try:
        conn.request(method, "/assets/v1/" + path, body, headers)
        response = conn.getresponse()
        if not 200 <= response.status < 300:
            raise RuntimeError(f"Roblox HTTP {response.status} at {path}")
        return json.loads(response.read())
    finally:
        conn.close()

def publish(env, request=send, sleep=time.sleep):
    place = env["PLACE"]
    if (not re.fullmatch("[1-9][0-9]*", place) or env["CONFIRM"] != place
            or env["GITHUB_REF"] != "refs/heads/" + env["DEFAULT_BRANCH"]
            or not env["KEY"].strip()):
        raise ValueError("Check default branch, ROBLOX_PLACE_ID, confirmation and ROBLOX_API_KEY")
    boundary = uuid.uuid4().hex
    data = json.dumps(dict(assetId=int(place), assetType="Place", published=True))
    body = (f'--{boundary}\r\nContent-Disposition: form-data; name="request"\r\n\r\n{data}\r\n'
            f'--{boundary}\r\nContent-Disposition: form-data; name="fileContent"; filename="game.rbxlx"\r\n'
            'Content-Type: application/xml\r\n\r\n').encode()
    body += Path("WorkWithYourself.rbxlx").read_bytes() + f'\r\n--{boundary}--\r\n'.encode()
    path = request("PATCH", "assets/"+place, env["KEY"], body,
                   "multipart/form-data; boundary="+boundary)["path"]
    if not re.fullmatch(r"operations/[a-zA-Z0-9_-]+", path):
        raise ValueError("Unexpected operation ID")
    print(path, flush=True)
    for _ in range(60):
        sleep(3)
        op = request("GET", path, env["KEY"])
        if "error" in op:
            raise RuntimeError("Roblox operation failed: "+str(op["error"].get("code")))
        if op.get("done"):
            result = op["response"]
            if result.get("isPublished") is not True or result.get("path") != "assets/"+place:
                raise RuntimeError("Publication unconfirmed")
            print("Published revision", result.get("revisionId"), "https://www.roblox.com/games/"+place)
            return
    raise TimeoutError("Check the operation on Roblox before trying again")

if __name__ == "__main__":
    publish(os.environ)
