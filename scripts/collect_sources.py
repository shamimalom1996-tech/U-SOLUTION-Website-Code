#!/usr/bin/env python3
"""Collect RSS/Atom entries into a review queue. Never auto-publishes content."""
import json, urllib.request, urllib.parse, xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FEEDS = ROOT / "data" / "feeds.json"
QUEUE = ROOT / "data" / "inbox.json"
now = datetime.now(timezone.utc).isoformat()
feeds = json.loads(FEEDS.read_text(encoding="utf-8"))
try:
    queue = json.loads(QUEUE.read_text(encoding="utf-8"))
except FileNotFoundError:
    queue = []
known = {x.get("source_url") for x in queue}
added = 0
for feed in feeds:
    url = feed.get("url", "")
    if not url.startswith("https://"):
        continue
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "USolutionInfoBot/1.0 (+source attribution; contact site owner)"})
        with urllib.request.urlopen(req, timeout=20) as response:
            root = ET.fromstring(response.read(2_000_000))
        entries = root.findall(".//item")
        if not entries:
            entries = root.findall(".//{http://www.w3.org/2005/Atom}entry")
        for item in entries[:30]:
            def val(path, atom_path=None):
                node = item.find(path)
                if node is None and atom_path:
                    node = item.find(atom_path)
                if node is None:
                    return ""
                if node.tag.endswith("}link"):
                    return node.attrib.get("href", "")
                return (node.text or "").strip()
            title = val("title", "{http://www.w3.org/2005/Atom}title")
            link = val("link")
            if not link:
                link = val("{http://www.w3.org/2005/Atom}link")
            summary = val("description", "{http://www.w3.org/2005/Atom}summary")
            published = val("pubDate", "{http://www.w3.org/2005/Atom}updated") or val("{http://www.w3.org/2005/Atom}published")
            if not title or not link or link in known:
                continue
            queue.append({
                "id": "inbox-" + str(abs(hash(link))),
                "title": title[:300], "summary": summary[:3000],
                "category": feed.get("category", "সাধারণ"),
                "source_name": feed.get("name", "অজ্ঞাত উৎস"),
                "source_url": link, "feed_url": url,
                "published_at": published, "collected_at": now,
                "status": "pending_review",
                "review_note": "প্রশাসকের যাচাই ও অনুমোদন বাকি"
            })
            known.add(link); added += 1
    except Exception as exc:
        print("Feed skipped:", url, str(exc)[:180])
QUEUE.write_text(json.dumps(queue, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"Collected {added} new items; queue total {len(queue)}. Nothing was published.")
