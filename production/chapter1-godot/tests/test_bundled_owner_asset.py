"""Offline check of the exact bundled private owner model; no network or Godot."""
import hashlib
import json
from pathlib import Path
import unittest

class BundledOwnerAsset(unittest.TestCase):
    def test_exact_payload(self):
        directory=Path(__file__).resolve().parents[1]/"art"/"p03"/"owner_payload"
        manifest=json.loads((directory/"manifest.json").read_text(encoding="utf-8"))
        pieces=[]
        for item in manifest["parts"]:
            b=(directory/item["path"]).read_bytes()
            self.assertEqual(len(b),item["bytes"])
            self.assertEqual(hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest(),item["git_blob_sha"])
            pieces.append(b)
        model=b"".join(pieces)
        self.assertEqual(model[:4],b"glTF")
        self.assertEqual(len(model),20501572)
        self.assertEqual(hashlib.sha256(model).hexdigest(),"19c2533c6a3578f5e4a63ca588951a5241e54cbb5ab9c8f15125dd27982ab906")
if __name__=="__main__":
    unittest.main()
