"""Resource paths must match lowercase on-disk names on case-sensitive systems."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
FIXED = {'SKILL.md', 'GEMINI.md', 'AGENTS.md', 'AndroidManifest.xml'}
IGNORED = {'.git', '.godot', '.serena', '__pycache__'}


class ResourcePathsTest(unittest.TestCase):
    def test_names_and_resource_references(self):
        seen = set()
        for path in ROOT.rglob('*'):
            rel = path.relative_to(ROOT)
            if any(part in IGNORED for part in rel.parts):
                continue
            for part in rel.parts:
                self.assertTrue(part in FIXED or part == part.lower(), str(rel))
            folded = str(rel).lower()
            self.assertNotIn(folded, seen, str(rel))
            seen.add(folded)
            if not path.is_file() or path.suffix not in {'.gd', '.tscn', '.tres', '.godot', '.cfg', '.import'}:
                continue
            text = path.read_text(encoding='utf-8')
            for value in re.findall(r'res://[^\s"\'<>\)\],;]+', text):
                resource = value[6:]
                self.assertEqual(resource, resource.lower(), f'{rel}: {value}')
                # Download directory created by the optional AdMob iOS downloader.
                if resource == 'addons/admob/downloads/ios/':
                    continue
                self.assertTrue((ROOT / resource).exists(), f'{rel}: {value}')


if __name__ == '__main__':
    unittest.main()
