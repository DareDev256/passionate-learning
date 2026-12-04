import unittest
from pathlib import Path
from yt_guard import old_host

class OldHost(unittest.TestCase):
    def test_refuses_in_any_field(self):
        self.assertEqual(old_host('title', 'play: a-b.vercel.app/x', None), 'a-b.vercel.app')
        self.assertIsNone(old_host('title', 'play: passionate-learning.pages.dev', 'tags'))

    def test_both_upload_paths_call_it(self):
        for f in ('yt.py', 'yt_queue.py'):
            self.assertIn('old_host(', (Path(__file__).parent / f).read_text(), f)

if __name__ == '__main__': unittest.main()
