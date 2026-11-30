"""Recover today's reading independently of GitHub schedule/deployment timing."""
from datetime import date,datetime
from functools import lru_cache
from http.server import BaseHTTPRequestHandler
from pathlib import Path
from urllib.parse import parse_qs,urlsplit
from zoneinfo import ZoneInfo
import gzip,json,sys,urllib.request
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from scripts import update_daily as daily
CANONICAL='https://raw.githubusercontent.com/sakio06s/TagBible/main/data/daily/'
LIMIT=1024*1024

def download(url):
 with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'TagBible/1.0','Cache-Control':'no-cache'}),timeout=5) as response:
  data=response.read(LIMIT+1)
 if len(data)>LIMIT:raise ValueError('Source too large')
 return data.decode('utf-8-sig')

@lru_cache(maxsize=1)
def bible():
 with gzip.open(Path(__file__).resolve().parents[1]/'server/cuv.json.gz','rt',encoding='utf-8') as source:raw=json.load(source)
 return {book:{int(ch):{int(v):text for v,text in verses.items()} for ch,verses in chapters.items()} for book,chapters in raw.items()}

def valid_payload(payload,expected):
 if not isinstance(payload,dict) or payload.get('schemaVersion')!=1 or payload.get('date')!=expected or not isinstance(payload.get('title'),str) or not isinstance(payload.get('reference'),str) or not payload['reference'].strip():return False
 verses=payload.get('verses');seen=set()
 if not isinstance(verses,list) or not 1<=len(verses)<=500:return False
 for v in verses:
  if not isinstance(v,dict) or not isinstance(v.get('id'),str) or not v['id'] or v['id'] in seen or not isinstance(v.get('text'),str) or not v['text'].strip() or len(v['text'])>10000 or not isinstance(v.get('book'),str) or not isinstance(v.get('reference'),str) or type(v.get('chapter')) is not int or v['chapter']<1 or type(v.get('verse')) is not int or v['verse']<1:return False
  seen.add(v['id'])
 return True

def resolve(value,today):
 try:
  day=date.fromisoformat(value)
  if day.isoformat()!=value or day>today:raise ValueError()
 except (ValueError,TypeError):return 400,{'error':'Invalid date'},''
 try:published=download(CANONICAL+value+'.json')
 except OSError:published=None
 except ValueError:return 502,{'error':'Invalid published reading'},''
 if published is not None:
  try:
   payload=json.loads(published)
   if not valid_payload(payload,value):raise ValueError('Invalid published reading')
   return 200,payload,'published'
  except ValueError:return 502,{'error':'Invalid published reading'},''
 if day!=today:return 404,{'error':'Reading not published'},''
 try:
  ref,source=daily.resolve_daily_reference(lambda:download(daily.SOURCE_URL),lambda:download(daily.YOUTUBE_FEED),day)
  payload={'schemaVersion':1,'date':value,'title':'今日經文','reference':ref,'verses':daily.select_verses(ref,bible()),'planSource':source,'translation':'和合本（繁體、公版）','textSource':daily.BIBLE_URL,'licenseSource':daily.BIBLE_LICENSE}
  return 200,payload,'official' if source==daily.SOURCE_URL else 'youtube'
 except (OSError,ValueError):return 503,{'error':'Today’s progress sources are unavailable'},''

class handler(BaseHTTPRequestHandler):
 def do_GET(self):self.respond()
 def do_HEAD(self):self.respond(head=True)
 def do_POST(self):self.respond(method_error=True)
 def respond(self,head=False,method_error=False):
  today=datetime.now(ZoneInfo('Asia/Taipei')).date()
  query=parse_qs(urlsplit(self.path).query,keep_blank_values=True)
  values=query.get('date',[today.isoformat()])
  if method_error:status,body,source=405,{'error':'Method not allowed'},''
  elif len(values)!=1:status,body,source=400,{'error':'Invalid date'},''
  else:status,body,source=resolve(values[0],today)
  # No shared-cache entry may cross Taipei midnight or preserve a transient failure.
  now=datetime.now(ZoneInfo('Asia/Taipei'));midnight=datetime.combine(now.date(),datetime.min.time(),tzinfo=now.tzinfo).timestamp()+86400
  ttl=max(0,min(300,int(midnight-now.timestamp())))
  if status==200 and body['date']!=today.isoformat():ttl=3600
  if now.date()!=today:ttl=0
  self.send_response(status);self.send_header('Content-Type','application/json; charset=utf-8')
  self.send_header('Cache-Control',f'public, max-age=0, s-maxage={ttl}, must-revalidate' if status==200 and ttl else 'no-store')
  if source:self.send_header('X-TagBible-Source',source)
  if status==405:self.send_header('Allow','GET, HEAD')
  data=json.dumps(body,ensure_ascii=False).encode();self.send_header('Content-Length',str(len(data)));self.end_headers()
  if not head:self.wfile.write(data)
