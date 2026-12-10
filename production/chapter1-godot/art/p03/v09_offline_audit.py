"""P03 independent sampled deformation audit. Run in extracted original v0.9 bundle.
Requires bundled refine_weights.py, NumPy, SciPy and PyTorch.
Does not alter the GLB or prove native engine results.
"""
import hashlib, json
from pathlib import Path
from refine_weights import GLB, primitive, metrics, summary, np
manifest = json.loads(Path("manifest.json").read_text())
assert all(hashlib.sha256(Path(p).read_bytes()).hexdigest() == s for p,s in manifest.items())
g = GLB("anfa_refined_v0.9.glb")
assert hashlib.sha256(g.raw).hexdigest() == "4e5f50b3d448a167489646b0c91dd426728ae8863e291cbc1c1e563f6087e0e8"
grid = np.array([.037,.096,.157,.217,.269,.337,.405,.463,.517,.583,.647,.709,.775,.837,.911,.967])
P, labels, rest = g.palettes(grid)
assert len(P) == 160
results = {}
for mesh in g.d["meshes"]:
    if mesh["name"] not in ["Sleeve-1","Sleeve1","Trouser-1","Trouser1"]:
        continue
    V,F,J,W = primitive(g,mesh)
    results[mesh["name"]] = summary(metrics(V,F,J,W,P))
print(json.dumps({"poses":len(P),"manifest_entries_verified":len(manifest),"results":results}, indent=2))
