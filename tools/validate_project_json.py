#!/usr/bin/env python3

import json
import sys
from pathlib import Path
from typing import Any


PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_ROOT = PROJECT_ROOT / "assets" / "data" / "projects"
ASSET_ROOT = PROJECT_ROOT / "assets" / "projects"
INDEX_PATH = DATA_ROOT / "index.json"

REQUIRED_PROJECT_FIELDS = (
    "id",
    "slug",
    "title",
    "subtitle",
    "shortDescription",
    "description",
    "category",
    "status",
    "year",
    "technologies",
    "platforms",
    "features",
    "problem",
    "solution",
    "result",
    "architectureDescription",
    "timeline",
    "statistics",
    "featured",
    "assets",
)

REQUIRED_STATISTICS_FIELDS = (
    "duration",
    "version",
    "modules",
    "screens",
    "linesOfCode",
    "contributors",
)

REQUIRED_ASSET_FIELDS = (
    "thumbnail",
    "hero",
    "architecture",
    "gallery",
)

REQUIRED_TIMELINE_FIELDS = (
    "period",
    "title",
    "description",
)

SUPPORTED_IMAGE_EXTENSIONS = {
    ".png",
    ".jpg",
    ".jpeg",
    ".webp",
}

errors: list[str] = []
warnings: list[str] = []
seen_slugs: set[str] = set()
seen_ids: set[str] = set()


def add_error(message: str) -> None:
    errors.append(message)


def add_warning(message: str) -> None:
    warnings.append(message)


def load_json(path: Path) -> Any:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        add_error(f"File tidak ditemukan: {path.relative_to(PROJECT_ROOT)}")
    except json.JSONDecodeError as error:
        add_error(
            f"JSON tidak valid pada {path.relative_to(PROJECT_ROOT)} "
            f"(baris {error.lineno}, kolom {error.colno}): {error.msg}"
        )
    except OSError as error:
        add_error(
            f"Gagal membaca {path.relative_to(PROJECT_ROOT)}: {error}"
        )

    return None


def is_empty_string(value: Any) -> bool:
    return not isinstance(value, str) or not value.strip()


def validate_required_project_fields(
    project: dict[str, Any],
    label: str,
) -> None:
    for field in REQUIRED_PROJECT_FIELDS:
        if field not in project:
            add_error(f"{label}: field '{field}' tidak ditemukan")
            print(f"✗ {field}: missing")
            continue

        value = project[field]

        if value is None:
            add_error(f"{label}: field '{field}' bernilai null")
            print(f"✗ {field}: null")
            continue

        if isinstance(value, str) and not value.strip():
            add_error(f"{label}: field '{field}' kosong")
            print(f"✗ {field}: empty")
            continue

        if isinstance(value, list) and not value:
            add_warning(f"{label}: list '{field}' kosong")
            print(f"! {field}: empty list")
            continue

        print(f"✓ {field}")


def validate_identity(
    project: dict[str, Any],
    label: str,
    json_path: Path,
) -> None:
    project_id = str(project.get("id", "")).strip()
    slug = str(project.get("slug", "")).strip()

    if project_id:
        if project_id in seen_ids:
            add_error(f"{label}: ID duplikat '{project_id}'")
        else:
            seen_ids.add(project_id)

    if slug:
        if slug in seen_slugs:
            add_error(f"{label}: slug duplikat '{slug}'")
        else:
            seen_slugs.add(slug)

        if json_path.stem != slug:
            add_warning(
                f"{label}: nama file '{json_path.name}' "
                f"tidak sama dengan slug '{slug}'"
            )


def validate_string_list(
    value: Any,
    field_name: str,
    label: str,
) -> None:
    if not isinstance(value, list):
        add_error(f"{label}: '{field_name}' harus berupa array")
        return

    for index, item in enumerate(value):
        if is_empty_string(item):
            add_error(
                f"{label}: '{field_name}[{index}]' "
                "harus berupa string yang tidak kosong"
            )


def validate_project_lists(
    project: dict[str, Any],
    label: str,
) -> None:
    for field in ("technologies", "platforms", "features"):
        validate_string_list(project.get(field), field, label)


def validate_timeline(
    project: dict[str, Any],
    label: str,
) -> None:
    timeline = project.get("timeline")

    if not isinstance(timeline, list):
        add_error(f"{label}: 'timeline' harus berupa array")
        return

    if not timeline:
        add_warning(f"{label}: timeline masih kosong")
        return

    for index, item in enumerate(timeline):
        if not isinstance(item, dict):
            add_error(f"{label}: timeline[{index}] harus berupa object")
            continue

        for field in REQUIRED_TIMELINE_FIELDS:
            if is_empty_string(item.get(field)):
                add_error(
                    f"{label}: timeline[{index}].{field} "
                    "harus berupa string yang tidak kosong"
                )


def validate_statistics(
    project: dict[str, Any],
    label: str,
) -> None:
    statistics = project.get("statistics")

    if not isinstance(statistics, dict):
        add_error(f"{label}: 'statistics' harus berupa object")
        return

    for field in REQUIRED_STATISTICS_FIELDS:
        if field not in statistics:
            add_error(f"{label}: statistics.{field} tidak ditemukan")
            continue

        value = statistics[field]

        if field in {"duration", "version"}:
            if is_empty_string(value):
                add_warning(f"{label}: statistics.{field} kosong")
            continue

        if not isinstance(value, int):
            add_error(f"{label}: statistics.{field} harus berupa integer")
        elif value < 0:
            add_error(
                f"{label}: statistics.{field} tidak boleh bernilai negatif"
            )


def validate_asset_file(
    *,
    label: str,
    project_dir: Path,
    field_name: str,
    relative_path: str,
    required: bool,
) -> None:
    normalized_path = relative_path.strip()

    if not normalized_path:
        if required:
            add_error(f"{label}: assets.{field_name} kosong")
        else:
            add_warning(f"{label}: assets.{field_name} belum tersedia")
        return

    if normalized_path.startswith(("http://", "https://")):
        return

    asset_path = project_dir / normalized_path

    if not asset_path.exists():
        add_error(
            f"{label}: asset tidak ditemukan: "
            f"{asset_path.relative_to(PROJECT_ROOT)}"
        )
        return

    if not asset_path.is_file():
        add_error(
            f"{label}: path asset bukan file: "
            f"{asset_path.relative_to(PROJECT_ROOT)}"
        )
        return

    if asset_path.suffix.lower() not in SUPPORTED_IMAGE_EXTENSIONS:
        add_warning(
            f"{label}: ekstensi asset tidak umum: "
            f"{asset_path.relative_to(PROJECT_ROOT)}"
        )


def validate_assets(
    project: dict[str, Any],
    label: str,
) -> None:
    assets = project.get("assets")

    if not isinstance(assets, dict):
        add_error(f"{label}: 'assets' harus berupa object")
        return

    for field in REQUIRED_ASSET_FIELDS:
        if field not in assets:
            add_error(f"{label}: assets.{field} tidak ditemukan")

    slug = str(project.get("slug", "")).strip()

    if not slug:
        return

    project_dir = ASSET_ROOT / slug

    if not project_dir.exists():
        add_error(
            f"{label}: folder asset tidak ditemukan: "
            f"{project_dir.relative_to(PROJECT_ROOT)}"
        )
        return

    validate_asset_file(
        label=label,
        project_dir=project_dir,
        field_name="thumbnail",
        relative_path=str(assets.get("thumbnail", "")),
        required=True,
    )

    validate_asset_file(
        label=label,
        project_dir=project_dir,
        field_name="hero",
        relative_path=str(assets.get("hero", "")),
        required=True,
    )

    validate_asset_file(
        label=label,
        project_dir=project_dir,
        field_name="architecture",
        relative_path=str(assets.get("architecture", "")),
        required=False,
    )

    gallery = assets.get("gallery")

    if not isinstance(gallery, list):
        add_error(f"{label}: assets.gallery harus berupa array")
        return

    if not gallery:
        add_warning(f"{label}: gallery belum memiliki gambar")
        return

    for index, item in enumerate(gallery):
        if is_empty_string(item):
            add_error(
                f"{label}: assets.gallery[{index}] "
                "harus berupa string yang tidak kosong"
            )
            continue

        validate_asset_file(
            label=label,
            project_dir=project_dir,
            field_name=f"gallery[{index}]",
            relative_path=str(item),
            required=True,
        )


def validate_project_file(json_path: Path) -> None:
    project = load_json(json_path)

    if project is None:
        return

    if not isinstance(project, dict):
        add_error(
            f"{json_path.relative_to(PROJECT_ROOT)}: root JSON harus object"
        )
        return

    label = str(project.get("slug", "")).strip() or json_path.stem

    print()
    print("=" * 60)
    print(label)
    print("=" * 60)

    validate_required_project_fields(project, label)
    validate_identity(project, label, json_path)
    validate_project_lists(project, label)
    validate_timeline(project, label)
    validate_statistics(project, label)
    validate_assets(project, label)

    year = project.get("year")

    if not isinstance(year, int):
        add_error(f"{label}: 'year' harus berupa integer")
    elif year < 2000 or year > 2100:
        add_warning(f"{label}: nilai year terlihat tidak wajar: {year}")

    if not isinstance(project.get("featured"), bool):
        add_error(f"{label}: 'featured' harus berupa boolean")


def validate_index(project_files: list[Path]) -> None:
    if not INDEX_PATH.exists():
        add_error("assets/data/projects/index.json tidak ditemukan")
        return

    index_data = load_json(INDEX_PATH)

    if index_data is None:
        return

    if not isinstance(index_data, dict):
        add_error("index.json: root harus berupa object")
        return

    entries = index_data.get("projects")

    if not isinstance(entries, list):
        add_error("index.json: 'projects' harus berupa array")
        return

    indexed_paths: set[str] = set()
    indexed_slugs: set[str] = set()

    for index, entry in enumerate(entries):
        if not isinstance(entry, dict):
            add_error(f"index.json: projects[{index}] harus berupa object")
            continue

        slug = str(entry.get("slug", "")).strip()
        raw_path = str(entry.get("path", "")).strip()

        if not slug:
            add_error(f"index.json: projects[{index}].slug kosong")

        if not raw_path:
            add_error(f"index.json: projects[{index}].path kosong")
            continue

        if slug in indexed_slugs:
            add_error(f"index.json: slug duplikat '{slug}'")

        if raw_path in indexed_paths:
            add_error(f"index.json: path duplikat '{raw_path}'")

        indexed_slugs.add(slug)
        indexed_paths.add(raw_path)

        project_path = PROJECT_ROOT / raw_path

        if not project_path.exists():
            add_error(f"index.json: file tidak ditemukan '{raw_path}'")

    actual_paths = {
        str(path.relative_to(PROJECT_ROOT))
        for path in project_files
    }

    missing_from_index = actual_paths - indexed_paths
    orphaned_index_paths = indexed_paths - actual_paths

    for path in sorted(missing_from_index):
        add_error(f"Project JSON belum terdaftar di index.json: {path}")

    for path in sorted(orphaned_index_paths):
        add_error(f"index.json merujuk file yang tidak tersedia: {path}")


def main() -> int:
    if not DATA_ROOT.exists():
        print(f"ERROR: Folder tidak ditemukan: {DATA_ROOT}")
        return 1

    project_files = sorted(
        path
        for path in DATA_ROOT.glob("*.json")
        if path.name != "index.json"
    )

    if not project_files:
        print("ERROR: Tidak ada file JSON proyek yang ditemukan.")
        return 1

    validate_index(project_files)

    for json_path in project_files:
        validate_project_file(json_path)

    print()
    print("=" * 60)
    print("PROJECT AUDIT SUMMARY")
    print("=" * 60)
    print(f"Projects checked : {len(project_files)}")
    print(f"Errors           : {len(errors)}")
    print(f"Warnings         : {len(warnings)}")

    if errors:
        print()
        print("ERRORS")

        for item in errors:
            print(f"- {item}")

    if warnings:
        print()
        print("WARNINGS")

        for item in warnings:
            print(f"- {item}")

    if errors:
        print()
        print("Project JSON validation failed.")
        return 1

    print()
    print("Semua JSON dan asset utama berhasil divalidasi.")

    if warnings:
        print(
            "Validasi lulus dengan warning yang tidak menghambat build."
        )

    return 0


if __name__ == "__main__":
    sys.exit(main())