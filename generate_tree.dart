// ignore_for_file: avoid_print
import 'dart:io';

const excludeNames = {
  '.git', '.dart_tool', 'build', '.idea', '.vscode',
  'node_modules', '.gradle', 'Pods', 'coverage',
  'android', 'ios', 'web', 'windows', 'macos', 'linux'
};

void main() {
  final currentDir = Directory.current;
  print("📁 Pohon Struktur File: ${currentDir.path}");
  print("=" * 50);
  generateTree(currentDir, "");
  print("=" * 50);
}

void generateTree(Directory dir, String prefix) {
  try {
    final entries = dir.listSync().where((e) {
      final name = e.uri.pathSegments.where((s) => s.isNotEmpty).last;
      return !excludeNames.contains(name);
    }).toList()
      ..sort((a, b) {
        bool aIsDir = a is Directory;
        bool bIsDir = b is Directory;
        if (aIsDir != bIsDir) return aIsDir ? -1 : 1;
        return a.path.compareTo(b.path);
      });

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final isLast = i == entries.length - 1;
      final connector = isLast ? "└── " : "├── ";
      final name = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
      print("$prefix$connector$name");

      if (entry is Directory) {
        final newPrefix = prefix + (isLast ? "    " : "│   ");
        generateTree(entry, newPrefix);
      }
    }
  } catch (e) {
    // Abaikan jika ada folder yang terbatas aksesnya
  }
}