import json
import sys
from pathlib import Path

INDEX_PATH = Path("assets/data/projects/index.json")

ALLOWED_STATUSES = {
    "In Development",
    "MVP",
    "Production Ready",
    "Research",
    "Research Development",
    "Archived",
}

errors = []
warnings = []
seen_slugs = set()


def add_error(message: str) -> None:
    errors.append(message)


def add_warning(message: str) -> None:
    warnings.append(message)


def load_json(path: Path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        add_error(f"File not found: {path}")
    except json.JSONDecodeError as error:
        add_error(
            f"Invalid JSON in {path}: "
            f"line {error.lineno}, column {error.colno}"
        )

    return None


def validate_string(
    project: dict,
    field: str,
    source: Path,
    *,
    required: bool = True,
) -> None:
    value = project.get(field)

    if required and (not isinstance(value, str) or not value.strip()):
        add_error(f"{source}: '{field}' must be a non-empty string")


def validate_string_list(
    project: dict,
    field: str,
    source: Path,
) -> None:
    value = project.get(field)

    if not isinstance(value, list):
        add_error(f"{source}: '{field}' must be an array")
        return

    for index, item in enumerate(value):
        if not isinstance(item, str) or not item.strip():
            add_error(
                f"{source}: '{field}[{index}]' "
                "must be a non-empty string"
            )


def validate_project(project: dict, source: Path) -> None:
    if not isinstance(project, dict):
        add_error(f"{source}: project root must be an object")
        return

    validate_string(project, "id", source)
    validate_string(project, "slug", source)
    validate_string(project, "title", source)
    validate_string(project, "subtitle", source)
    validate_string(project, "shortDescription", source)
    validate_string(project, "description", source)
    validate_string(project, "category", source)
    validate_string(project, "status", source)
    validate_string(project, "problem", source)
    validate_string(project, "solution", source)
    validate_string(project, "result", source)
    validate_string(project, "architectureDescription", source)

    slug = str(project.get("slug", "")).strip()

    if slug:
        if slug in seen_slugs:
            add_error(f"{source}: duplicate slug '{slug}'")
        else:
            seen_slugs.add(slug)

    status = project.get("status")

    if isinstance(status, str) and status not in ALLOWED_STATUSES:
        add_warning(
            f"{source}: status '{status}' is not in the approved list"
        )

    year = project.get("year")

    if not isinstance(year, int) or year < 2000:
        add_error(f"{source}: 'year' must be a valid integer")

    if not isinstance(project.get("featured"), bool):
        add_error(f"{source}: 'featured' must be boolean")

    validate_string_list(project, "technologies", source)
    validate_string_list(project, "platforms", source)
    validate_string_list(project, "features", source)

    timeline = project.get("timeline")

    if not isinstance(timeline, list):
        add_error(f"{source}: 'timeline' must be an array")
    else:
        for index, item in enumerate(timeline):
            if not isinstance(item, dict):
                add_error(
                    f"{source}: timeline[{index}] must be an object"
                )
                continue

            for field in ("period", "title", "description"):
                value = item.get(field)

                if not isinstance(value, str) or not value.strip():
                    add_error(
                        f"{source}: timeline[{index}].{field} "
                        "must be a non-empty string"
                    )

    statistics = project.get("statistics")

    if not isinstance(statistics, dict):
        add_error(f"{source}: 'statistics' must be an object")
    else:
        for field in (
            "modules",
            "screens",
            "linesOfCode",
            "contributors",
        ):
            value = statistics.get(field)

            if not isinstance(value, int) or value < 0:
                add_error(
                    f"{source}: statistics.{field} "
                    "must be a non-negative integer"
                )

    assets = project.get("assets")

    if not isinstance(assets, dict):
        add_error(f"{source}: 'assets' must be an object")
    else:
        for field in ("thumbnail", "hero", "architecture"):
            value = assets.get(field)

            if not isinstance(value, str):
                add_error(
                    f"{source}: assets.{field} must be a string"
                )

        gallery = assets.get("gallery")

        if not isinstance(gallery, list):
            add_error(
                f"{source}: assets.gallery must be an array"
            )
        else:
            for index, item in enumerate(gallery):
                if not isinstance(item, str) or not item.strip():
                    add_error(
                        f"{source}: assets.gallery[{index}] "
                        "must be a non-empty string"
                    )


def main() -> int:
    index_data = load_json(INDEX_PATH)

    if index_data is None:
        return 1

    if not isinstance(index_data, dict):
        add_error("index.json root must be an object")
        return 1

    projects = index_data.get("projects")

    if not isinstance(projects, list):
        add_error("index.json must contain a projects array")
        return 1

    seen_paths = set()

    for index, entry in enumerate(projects):
        if not isinstance(entry, dict):
            add_error(
                f"index.json projects[{index}] must be an object"
            )
            continue

        slug = str(entry.get("slug", "")).strip()
        raw_path = str(entry.get("path", "")).strip()

        if not slug:
            add_error(
                f"index.json projects[{index}].slug is required"
            )

        if not raw_path:
            add_error(
                f"index.json projects[{index}].path is required"
            )
            continue

        if raw_path in seen_paths:
            add_error(
                f"index.json contains duplicate path: {raw_path}"
            )
            continue

        seen_paths.add(raw_path)

        project_path = Path(raw_path)
        project = load_json(project_path)

        if project is None:
            continue

        if isinstance(project, dict):
            project_slug = str(project.get("slug", "")).strip()

            if slug and project_slug and slug != project_slug:
                add_error(
                    f"{project_path}: slug '{project_slug}' "
                    f"does not match index slug '{slug}'"
                )

        validate_project(project, project_path)

    print()
    print("Project JSON Validation Result")
    print("--------------------------------")

    if warnings:
        print(f"Warnings: {len(warnings)}")
        for warning in warnings:
            print(f"- WARNING: {warning}")

    if errors:
        print(f"Errors: {len(errors)}")
        for error in errors:
            print(f"- ERROR: {error}")

        return 1

    print(f"Projects validated: {len(projects)}")
    print("No validation errors found.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
