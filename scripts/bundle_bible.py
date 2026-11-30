#!/usr/bin/env python3
"""Bundle the importer's pinned public-domain CUV, without changing verse text."""
import gzip,json
from pathlib import Path
from update_daily import download,parse_usfx,BIBLE_URL
if __name__=='__main__':
 target=Path(__file__).resolve().parents[1]/'server/cuv.json.gz'
 target.write_bytes(gzip.compress(json.dumps(parse_usfx(download(BIBLE_URL)),ensure_ascii=False,separators=(',',':')).encode(),mtime=0))
 print(target,target.stat().st_size)
