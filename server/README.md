# Bundled public-domain Bible

`cuv.json.gz` contains the unmodified verse strings parsed by `scripts/update_daily.py` from the pinned Traditional Chinese Union Version USFX corpus:
https://raw.githubusercontent.com/seven1m/open-bibles/df3d5958933e0e1a62495fe95527b5949bb04a9f/chi-cuv.usfx.xml

License/source attribution: https://github.com/seven1m/open-bibles/blob/master/README.md (public domain). It contains Bible text only, no devotional articles or videos.

Rebuild reproducibly with `python3 scripts/bundle_bible.py`. gzip mtime is zero. The live endpoint uses this package to avoid downloading a full Bible for every recovery request; each response retains translation/textSource/licenseSource metadata. Vercel function includeFiles explicitly includes the corpus and the shared parser.
