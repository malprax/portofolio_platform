import json
import tempfile
import unittest
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from validate_academic_json import FILES, validate

class ValidatorTest(unittest.TestCase):
    def fixture(self):
        temp = tempfile.TemporaryDirectory()
        root = Path(temp.name)
        academic = root / "assets/data/academic"
        projects = root / "assets/data/projects"
        academic.mkdir(parents=True)
        projects.mkdir(parents=True)
        (projects / "index.json").write_text('{"projects":[]}', encoding="utf-8")
        profile = {"fullName":"Aulia Sabril","professionalTitle":"Software Engineer","academicTitle":"Lecturer","biography":"Verified"}
        for name, (kind, _) in FILES.items():
            value = profile if kind is dict else []
            (academic / name).write_text(json.dumps(value), encoding="utf-8")
        return temp, root, academic

    def test_valid_fixture_passes(self):
        temp, root, _ = self.fixture()
        self.addCleanup(temp.cleanup)
        self.assertEqual(validate(root)[0], [])

    def test_duplicate_id_invalid_url_and_missing_field_fail(self):
        temp, root, academic = self.fixture()
        self.addCleanup(temp.cleanup)
        records = [
            {"id":"same","title":"One","description":"Valid","iconName":"science","sortOrder":1,"url":"bad"},
            {"id":"same","title":"Two","iconName":"science","sortOrder":2},
        ]
        (academic / "research_areas.json").write_text(json.dumps(records), encoding="utf-8")
        errors, _ = validate(root)
        self.assertTrue(any("duplicate id" in error for error in errors))
        self.assertTrue(any("missing required field description" in error for error in errors))

if __name__ == "__main__":
    unittest.main()
