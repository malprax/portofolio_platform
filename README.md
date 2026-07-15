# portofolio_platform

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

Roadmap berikutnya

Kalau mengikuti filosofi Malprax (Reusable + Scalable + Premium), saya akan mengerjakannya dalam urutan berikut:

Sprint 1 — Premium Landing Page

* ✅ Hero showcase lebih hidup
* ✅ Navbar premium (blur + active state)
* ✅ Trusted Technologies interaktif
* ✅ Footer profesional

Sprint 2 — Dynamic Portfolio

* ProjectRepository
* ProjectModel
* ProjectController
* Dynamic Project Card
* Filter
* Search

Sprint 3 — Project Detail

* Halaman detail setiap proyek
* Galeri screenshot
* Architecture diagram
* Tech stack
* Timeline
* Challenges
* Lessons learned

Sprint 4 — Academic Profile

* Publications
* Research
* HAKI
* Awards
* Teaching
* Certifications
* Download CV

Menurut saya, Sprint 2 (Dynamic Portfolio) sebaiknya menjadi fokus berikutnya. Ini akan mengubah portfolio dari sekadar halaman statis menjadi platform yang siap berkembang seiring bertambahnya proyek tanpa perlu mengubah struktur UI.


## Tambahkan ke `README.md`

Di bagian dokumentasi project tambahkan:

```md
## Developer Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Coding Standards](docs/CODING_STANDARDS.md)
- [Developer Handbook](docs/DEVELOPER_HANDBOOK.md)
- [Developer Toolkit](docs/DEVELOPER_TOOLKIT.md)
- [Deployment Guide](docs/DEPLOYMENT.md)
- [Testing Guide](docs/TESTING_GUIDE.md)
- [Release Checklist](docs/RELEASE_CHECKLIST.md)

✅ Phase 1
Framework
Routing
UI
Responsive
Navigation

✅ Phase 2
Project Detail
Gallery
Related
Statistics
Timeline

⬜ Phase 3 (Sekarang)
Real Project Data
Asset Project
Search
Filter
Category

⬜ Phase 4
SEO
Analytics
Contact Form
OpenGraph

⬜ Phase 5
Deployment
GitHub Pages / Firebase Hosting / Vercel


Portfolio Platform

✅ UI

✅ Responsive

✅ Detail Project

✅ JSON

⬜ Dynamic Repository

⬜ Search Engine

⬜ Filter Engine

⬜ Featured Engine

⬜ Statistics Engine

⬜ Technology Engine

⬜ Auto Discovery Project


Complete search by adding platforms and features, with unit/widget tests for all nine fields.
Convert HeroShowcase to consume HomeController.currentWorkProjects; remove manually supplied project slugs and content.
Make featured and related previews use ProjectAssetService.thumbnail() instead of legacy project.thumbnail.
Decide on the architecture behavior:add real assets.architecture images, or
render an explicit architecture placeholder when the field is empty.

Replace the duplicated dummy images with project-specific thumbnail, hero, and gallery assets.
Choose one asset metadata source. Prefer embedded assets in each main project JSON, then remove the stale standalone project_assets.json loading path.
Remove legacy thumbnail, gallery, and architectureImage only after every UI consumer uses ProjectAssets.
Remove .bak files and confirmed dead code.
Add integration/widget coverage for:exactly five loaded projects;
dynamic categories;
all search fields;
correct slug navigation;
featured selection;
related-project exclusion/scoring;
thumbnail, hero, gallery, and architecture fallback behavior.