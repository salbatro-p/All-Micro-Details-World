#!/usr/bin/env python3
"""Offline, explicit-source data ingestion; never enables a creature or edits catalog."""
import argparse, csv, json, sqlite3, hashlib
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument("--input",type=Path,required=True)
p.add_argument("--kind",choices=["col","pbdb","anage"],required=True)
p.add_argument("--source-url",required=True)
p.add_argument("--license",required=True)
p.add_argument("--release",required=True)
p.add_argument("--database",type=Path,required=True)
p.add_argument("--delimiter",choices=["tab","comma"],default="tab")
a=p.parse_args()
a.database.parent.mkdir(parents=True,exist_ok=True)
sha=hashlib.sha256()
with a.input.open("rb") as f:
    for chunk in iter(lambda:f.read(1024*1024),b""): sha.update(chunk)
con=sqlite3.connect(a.database)
con.execute("CREATE TABLE IF NOT EXISTS imports (digest TEXT PRIMARY KEY, kind TEXT, url TEXT, license TEXT, release TEXT, records INTEGER)")
con.execute("CREATE TABLE IF NOT EXISTS records (digest TEXT, row_number INTEGER, scientific_name TEXT, payload TEXT, PRIMARY KEY(digest,row_number))")
con.execute("CREATE INDEX IF NOT EXISTS records_name ON records(scientific_name)")
digest=sha.hexdigest()
count=0
with a.input.open(encoding="utf-8-sig",newline="") as f, con:
    if con.execute("SELECT 1 FROM imports WHERE digest=?",(digest,)).fetchone():
        raise SystemExit("Already imported")
    reader=csv.DictReader(f,delimiter="\t" if a.delimiter=="tab" else ",")
    headers=set(reader.fieldnames or [])
    if a.kind=="anage" and not {"Genus","Species"}<=headers: raise SystemExit("Expected AnAge Genus/Species columns")
    if a.kind=="col" and "scientificName" not in headers: raise SystemExit("Expected Darwin Core taxon table")
    if a.kind=="pbdb" and not ({"taxon_name","accepted_name","nam","accepted_name"}&headers): raise SystemExit("Expected PBDB taxon name column")
    for row in reader:
        if a.kind=="col":
            if row.get("kingdom")!="Animalia" or row.get("taxonRank","").lower()!="species" or row.get("taxonomicStatus","").lower()!="accepted": continue
            name=row.get("scientificName","")
        elif a.kind=="anage":
            name=" ".join([row.get("Genus",""),row.get("Species","")]).strip()
        else:
            name=row.get("accepted_name") or row.get("taxon_name") or row.get("nam") or ""
        if not name.strip(): continue
        count+=1
        con.execute("INSERT INTO records VALUES(?,?,?,?)",(digest,count,name,json.dumps(row,ensure_ascii=False)))
    con.execute("INSERT INTO imports VALUES(?,?,?,?,?,?)",(digest,a.kind,a.source_url,a.license,a.release,count))
print(json.dumps({"rows":count,"sha256":digest,"database":str(a.database)}))
