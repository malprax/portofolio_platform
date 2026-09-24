#!/usr/bin/env python3
"""
PostGetX Architecture Validator (Python Specialist Script)
Validates that lib/app/modules/ complies strictly with Clean Architecture + GetX rules.
"""

import os
import sys

MODULES_DIR = os.path.join(os.getcwd(), 'lib', 'app', 'modules')

def validate_modules():
    print("🔍 Memulai Validasi Arsitektur PostGetX (Python)...")
    print("=" * 56)

    if not os.path.isdir(MODULES_DIR):
        print(f"❌ Error: Direktori {MODULES_DIR} tidak ditemukan.")
        sys.exit(1)

    errors = 0
    modules = [d for d in os.listdir(MODULES_DIR) if os.path.isdir(os.path.join(MODULES_DIR, d))]
    modules.sort()

    for module in modules:
        module_path = os.path.join(MODULES_DIR, module)
        print(f"\n📁 Memeriksa Modul: {module}")

        # 1. Periksa sub-folder wajib
        for subfolder in ['bindings', 'controllers', 'views']:
            sub_path = os.path.join(module_path, subfolder)
            if not os.path.isdir(sub_path):
                print(f"  ❌ ERROR: Folder {subfolder}/ tidak ditemukan pada modul {module}")
                errors += 1

        # 2. Periksa file di views/
        views_path = os.path.join(module_path, 'views')
        if os.path.isdir(views_path):
            files = [f for f in os.listdir(views_path) if os.path.isfile(os.path.join(views_path, f))]
            for file in files:
                # Rule: Dilarang _page.dart
                if '_page.dart' in file:
                    print(f"  ❌ ERROR: File '{file}' menggunakan akhiran _page.dart! (Wajib: _view.dart)")
                    errors += 1

                # Rule: Wajib berakhiran _view.dart
                if not file.endswith('_view.dart'):
                    print(f"  ❌ ERROR: File '{file}' tidak berakhiran _view.dart")
                    errors += 1

                # Rule: Cek konten file
                file_full_path = os.path.join(views_path, file)
                with open(file_full_path, 'r', encoding='utf-8') as f:
                    content = f.read()

                    # Wajib extends GetView<
                    if 'extends GetView<' not in content:
                        print(f"  ❌ ERROR: File '{file}' tidak meng-extend GetView<T>")
                        errors += 1

                    # Dilarang Get.put( di UI
                    if 'Get.put(' in content:
                        print(f"  ❌ ERROR: Terdapat 'Get.put()' di dalam '{file}'! Inisialisasi wajib di Binding.")
                        errors += 1

    print("\n" + "=" * 56)
    if errors == 0:
        print(f"🎉 VALIDASI SUKSES: Seluruh {len(modules)} modul 100% patuh pada konvensi PostGetX!")
        return 0
    else:
        print(f"❌ VALIDASI GAGAL: Ditemukan {errors} pelanggaran konvensi arsitektur.")
        return 1

if __name__ == '__main__':
    sys.exit(validate_modules())
