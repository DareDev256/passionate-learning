"""No video text may carry a vercel.app address (James, 2026-12-04): those hosts are going away."""
import re

def old_host(*texts):
    for t in texts:
        m = re.search(r'[\w.-]*vercel\.app', str(t or ''), re.I)
        if m: return m.group(0)
    return None
