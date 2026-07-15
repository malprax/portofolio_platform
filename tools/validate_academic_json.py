#!/usr/bin/env python3
import json
import re
import sys
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
ACADEMIC = ROOT / "assets/data/academic"
FILES = {
    "profile.json": (dict, ["fullName", "professionalTitle", "academicTitle", "biography"]),
    "education.json": (list, ["id", "degree", "institution", "sortOrder"]),
    "experience.json": (list, ["id", "role", "institution", "sortOrder"]),
    "research_areas.json": (list, ["id", "title", "description", "iconName", "sortOrder"]),
    "publications.json": (list, ["id", "title", "publicationType", "sortOrder"]),
    "intellectual_property.json": (list, ["id", "title", "type", "sortOrder"]),
    "teaching.json": (list, ["id", "title", "description", "sortOrder"]),
    "certifications.json": (list, ["id", "title", "issuer", "sortOrder"]),
    "awards.json": (list, ["id", "title", "issuer", "sortOrder"]),
}
URL_FIELDS = {"website", "linkedInUrl", "githubUrl", "scholarUrl", "researchGateUrl", "orcidUrl", "cvUrl", "url", "pdfUrl", "certificateUrl", "credentialUrl"}
ASSET_FIELDS = {"profileImage", "cvUrl", "pdfUrl", "certificateUrl"}
PLACEHOLDER = re.compile(r"yourdomain\.com|example\.com|lorem ipsum|\bTODO\b|\bTBD\b|\bdummy\b|coming soon", re.I)

def valid_url(value):
    parsed = urlparse(value)
    return parsed.scheme in {"http", "https"} and bool(parsed.netloc)

def validate(root=ROOT):
    academic = root / "assets/data/academic"
    errors, warnings = [], []
    project_slugs = set()
    index_path = root / "assets/data/projects/index.json"
    if index_path.exists():
        index = json.loads(index_path.read_text(encoding="utf-8"))
        project_slugs = {item.get("slug", "") for item in index.get("projects", [])}

    for name, (root_type, required) in FILES.items():
        path = academic / name
        if not path.exists():
            errors.append(f"{name}: file is missing")
            continue
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (json.JSONDecodeError, UnicodeDecodeError) as error:
            errors.append(f"{name}: invalid UTF-8 JSON ({error})")
            continue
        if not isinstance(data, root_type):
            errors.append(f"{name}: root must be {root_type.__name__}")
            continue
        records = data if isinstance(data, list) else [data]
        ids, titles = set(), set()
        for position, record in enumerate(records):
            if not isinstance(record, dict):
                errors.append(f"{name}[{position}]: item must be an object")
                continue
            for field in required:
                if field not in record or (field != "sortOrder" and not str(record[field]).strip()):
                    errors.append(f"{name}[{position}]: missing required field {field}")
            if "sortOrder" in record and not isinstance(record["sortOrder"], int):
                errors.append(f"{name}[{position}]: sortOrder must be an integer")
            record_id = str(record.get("id", "")).strip()
            if record_id:
                if record_id in ids: errors.append(f"{name}: duplicate id {record_id}")
                ids.add(record_id)
            title = str(record.get("title", "")).strip().casefold()
            if title:
                if title in titles: warnings.append(f"{name}: suspicious duplicate title {title}")
                titles.add(title)
            for field, value in record.items():
                if isinstance(value, str) and PLACEHOLDER.search(value):
                    errors.append(f"{name}[{position}].{field}: placeholder value is not allowed")
                if field in URL_FIELDS and value and not valid_url(value) and not str(value).startswith("assets/"):
                    errors.append(f"{name}[{position}].{field}: invalid URL")
                if field in ASSET_FIELDS and str(value).startswith("assets/") and not (root / value).exists():
                    errors.append(f"{name}[{position}].{field}: asset does not exist")
                if field.lower().endswith("year") and value not in (None, "", 0):
                    if not isinstance(value, int) or not 1900 <= value <= 2100:
                        errors.append(f"{name}[{position}].{field}: invalid year")
            slug = str(record.get("relatedProjectSlug", "")).strip()
            if slug and slug not in project_slugs:
                errors.append(f"{name}[{position}]: unknown relatedProjectSlug {slug}")
    return errors, warnings

if __name__ == "__main__":
    errors, warnings = validate()
    for item in warnings: print(f"WARNING: {item}")
    for item in errors: print(f"ERROR: {item}")
    print(f"Academic files checked: {len(FILES)}; errors: {len(errors)}; warnings: {len(warnings)}")
    sys.exit(1 if errors else 0)
