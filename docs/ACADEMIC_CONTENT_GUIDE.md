# Academic Content Guide

The academic content engine stores verified portfolio records in local JSON while keeping the UI independent from the future backend.

## Structure

Files live in `assets/data/academic/`: `profile.json`, `education.json`, `experience.json`, `research_areas.json`, `publications.json`, `intellectual_property.json`, `teaching.json`, `certifications.json`, and `awards.json`.

`profile.json` is an object. Every other file is an array. Array records require a stable, unique `id` and integer `sortOrder`. Optional strings, dates, years, and URLs may be empty; never use placeholders.

## Adding records

- Education: add degree, field, institution, optional location/years/status/description, and `sortOrder`.
- Publication: add a verified title, authors, type, venue, optional year/status/abstract/DOI/URLs/citation, and `sortOrder`.
- HAKI: add title, type, and only verified registration/status/year/certificate details.
- Teaching: add title, description, optional level/institution/category/keywords, and `sortOrder`.
- Certification: add title and issuer; credential data and dates remain optional.
- Award: add title and issuer; year, category, description, and URL remain optional.

To link a publication or HAKI record to an existing project, set `relatedProjectSlug` to a slug in `assets/data/projects/index.json`.

## Validation

Run `python3 tools/validate_academic_json.py` or `bash tools/check_all.sh`. The validator checks file presence, JSON roots, required fields, IDs, types, URLs, years, linked project slugs, assets, and placeholder content.

## PocketBase mapping

Each array file maps naturally to a collection: `education`, `professional_experience`, `research_areas`, `publications`, `intellectual_property`, `teaching`, `certifications`, and `awards`. Profile maps to a singleton `professional_profile` record. Stable IDs can be retained as import keys; `relatedProjectSlug` can later become a relation to `projects`.
