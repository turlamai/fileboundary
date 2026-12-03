from pathlib import Path
from html.parser import HTMLParser
import json

root = Path(__file__).resolve().parents[1]
class Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.refs = []
        self.ids = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if 'id' in a:
            self.ids.append(a['id'])
        for key in ('href', 'src'):
            v = a.get(key, '')
            if v and not v.startswith(('https:', 'http:', '#', 'mailto:', 'data:')):
                self.refs.append(v)
for path in (root/'site/index.html', root/'design/index.html', root/'design/prototype/main-window.html'):
    page = Page()
    page.feed(path.read_text(encoding='utf-8'))
    assert len(page.ids) == len(set(page.ids)), path
    for ref in page.refs:
        target = root/'design/index.html' if path.parent.name == 'site' and ref == 'design/' else path.parent/ref
        assert target.exists(), (path, ref)
    print('Checked', path.relative_to(root))
