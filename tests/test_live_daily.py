import importlib.util,json,unittest
from datetime import date
from pathlib import Path
from unittest.mock import patch
p=Path(__file__).parents[1]/'api/daily-live.py'
class LiveDailyTest(unittest.TestCase):
 def setUp(self):
  self.assertTrue(p.exists(),'On-demand recovery endpoint is missing')
  spec=importlib.util.spec_from_file_location('live_daily',p);self.m=importlib.util.module_from_spec(spec);spec.loader.exec_module(self.m)
 def test_missing_schedule_recovers_official_with_identical_verses(self):
  today=date(2026,12,1)
  def get(url):
   if url.startswith(self.m.CANONICAL):raise FileNotFoundError()
   if url==self.m.daily.SOURCE_URL:return '<p>2026年12月1日</p><span class="range">哥林多後書6:1-13</span>'
   raise AssertionError(url)
  with patch.object(self.m,'download',side_effect=get):
   status,payload,source=self.m.resolve(today.isoformat(),today)
  self.assertEqual(status,200);self.assertEqual(payload['date'],'2026-12-01');self.assertEqual(payload['verses'][0]['id'],'2CO.6.1');self.assertEqual(len(payload['verses']),13);self.assertEqual(source,'official')
 def test_canonical_wins_without_contacting_live_sources(self):
  payload=json.loads((Path(__file__).parents[1]/'data/daily/2026-11-30.json').read_text())
  with patch.object(self.m,'download',return_value=json.dumps(payload)) as get:
   status,result,source=self.m.resolve('2026-11-30',date(2026,11,30))
  self.assertEqual(status,200);self.assertEqual(result,payload);self.assertEqual(source,'published');self.assertEqual(get.call_count,1)
 def test_malformed_published_data_is_not_replaced_with_live(self):
  with patch.object(self.m,'download',return_value='{"date":"2026-12-01"}') as get:
   status,_,_=self.m.resolve('2026-12-01',date(2026,12,1))
  self.assertEqual(status,502);self.assertEqual(get.call_count,1)
 def test_historical_missing_never_uses_todays_progress(self):
  with patch.object(self.m,'download',side_effect=OSError('missing')) as get:
   status,_,_=self.m.resolve('2026-11-29',date(2026,12,1))
  self.assertEqual(status,404);self.assertEqual(get.call_count,1)
 def test_stale_official_uses_validated_youtube(self):
  feed='''<feed xmlns="http://www.w3.org/2005/Atom" xmlns:yt="http://www.youtube.com/xml/schemas/2015"><yt:channelId>UCqUnxXxHSFb6At-njlSX9AQ</yt:channelId><entry><yt:channelId>UCqUnxXxHSFb6At-njlSX9AQ</yt:channelId><yt:videoId>abcdefghijk</yt:videoId><title>2026/12/01 哥林多後書6:1-13</title></entry></feed>'''
  def get(url):
   if url.startswith(self.m.CANONICAL):raise OSError()
   return feed if url==self.m.daily.YOUTUBE_FEED else '<p>2026年11月30日</p><span class="range">哥林多後書5:11-21</span>'
  with patch.object(self.m,'download',side_effect=get):status,payload,source=self.m.resolve('2026-12-01',date(2026,12,1))
  self.assertEqual(status,200);self.assertEqual(source,'youtube');self.assertIn('watch?v=abcdefghijk',payload['planSource'])
 def test_invalid_or_future_dates_do_not_fetch(self):
  for value in ['2026-02-30','2026-12-02','../secret']:
   with patch.object(self.m,'download') as get:
    status,_,_=self.m.resolve(value,date(2026,12,1))
   self.assertEqual(status,400);get.assert_not_called()
 def test_both_sources_fail_no_false_current_reading(self):
  with patch.object(self.m,'download',side_effect=OSError('offline')):status,body,_=self.m.resolve('2026-12-01',date(2026,12,1))
  self.assertEqual(status,503);self.assertIn('error',body)

class LiveHTTPTest(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
  import threading
  from http.server import HTTPServer
  spec=importlib.util.spec_from_file_location('live_http',p);cls.m=importlib.util.module_from_spec(spec);spec.loader.exec_module(cls.m)
  cls.server=HTTPServer(('127.0.0.1',0),cls.m.handler);cls.thread=threading.Thread(target=cls.server.serve_forever,daemon=True);cls.thread.start()
 @classmethod
 def tearDownClass(cls):cls.server.shutdown();cls.server.server_close();cls.thread.join()
 def request(self,path='/',method='GET'):
  import http.client
  client=http.client.HTTPConnection('127.0.0.1',self.server.server_port);client.request(method,path);response=client.getresponse();result=response.status,dict(response.getheaders()),response.read();client.close();return result
 def test_failures_not_cached_and_methods_validated(self):
  with patch.object(self.m,'download',side_effect=OSError('offline')):
   code,headers,_=self.request();self.assertEqual(code,503);self.assertEqual(headers['Cache-Control'],'no-store')
   code,headers,_=self.request(method='POST');self.assertEqual(code,405);self.assertEqual(headers['Allow'],'GET, HEAD')
   code,_,_=self.request('/?date=2026-11-30&date=2026-12-01');self.assertEqual(code,400)
 def test_success_has_short_cache_and_head_without_body(self):
  d=self.m.datetime.now(self.m.ZoneInfo('Asia/Taipei')).date().isoformat()
  body=json.loads((Path(__file__).parents[1]/'data/latest.json').read_text());body['date']=d
  with patch.object(self.m,'download',return_value=json.dumps(body)):
   code,headers,data=self.request();self.assertEqual(code,200);self.assertEqual(headers['X-TagBible-Source'],'published');self.assertIn('s-maxage=',headers['Cache-Control']);self.assertEqual(json.loads(data)['date'],d)
   code,_,data=self.request(method='HEAD');self.assertEqual(code,200);self.assertEqual(data,b'')
 def test_midnight_during_resolution_does_not_cache_yesterdays_default(self):
  from datetime import datetime
  tz=self.m.ZoneInfo('Asia/Taipei');times=iter([datetime(2026,12,1,23,59,59,tzinfo=tz),datetime(2026,12,2,0,0,1,tzinfo=tz)])
  class Clock(datetime):
   @classmethod
   def now(cls,tz=None):return next(times)
  body=json.loads((Path(__file__).parents[1]/'data/latest.json').read_text());body['date']='2026-12-01'
  with patch.object(self.m,'datetime',Clock),patch.object(self.m,'download',return_value=json.dumps(body)):
   code,headers,_=self.request();self.assertEqual(code,200);self.assertEqual(headers['Cache-Control'],'no-store')

if __name__=='__main__':unittest.main()
