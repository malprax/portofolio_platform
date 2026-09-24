/// Helper pemformatan data PDDikti: gelar, nama lengkap, dan riwayat pendidikan
class PddiktiFormatter {
  PddiktiFormatter._();

  static const Set<String> _prefixDegrees = {
    'IR',
    'IR.',
    'DR',
    'DR.',
    'DRS',
    'DRS.',
    'DRA',
    'DRA.',
    'PROF',
    'PROF.',
  };

  /// Mengubah teks ke Title Case dengan penanganan kata hubung dan tanda baca
  static String toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text
        .toLowerCase()
        .split(' ')
        .map((word) => word.isNotEmpty
            ? '${word[0].toUpperCase()}${word.substring(1)}'
            : '')
        .join(' ');
  }

  /// Membandingkan urutan riwayat pendidikan:
  /// S1 (Sarjana) -> S2 (Magister) -> S3 (Doktor) dengan penempatan Profesi/Spesialis yang kronologis/hierarkis
  static int compareStudyHistory(Map<String, dynamic> a, Map<String, dynamic> b) {
    int getDegreeRank(String jenjang) {
      final j = jenjang.toUpperCase().trim();
      if (j.contains('D1') || j.contains('DIPLOMA 1')) return 1;
      if (j.contains('D2') || j.contains('DIPLOMA 2')) return 2;
      if (j.contains('D3') || j.contains('DIPLOMA 3')) return 3;
      if (j.contains('D4') ||
          j.contains('DIPLOMA 4') ||
          j.contains('S1') ||
          j.contains('SARJANA')) {
        return 4;
      }
      if (j.contains('PROFESI')) return 5;
      if (j.contains('S2') || j.contains('MAGISTER')) return 6;
      if (j.contains('SP') || j.contains('SPESIALIS')) return 7;
      if (j.contains('S3') || j.contains('DOKTOR') || j.contains('PH.D')) return 8;
      return 4;
    }

    final rankA = getDegreeRank('${a['jenjang'] ?? ''}');
    final rankB = getDegreeRank('${b['jenjang'] ?? ''}');

    final ya = (int.tryParse('${a['tahun_masuk']}') ?? 0) > 0
        ? int.tryParse('${a['tahun_masuk']}')!
        : (int.tryParse('${a['tahun_lulus']}') ?? 0);
    final yb = (int.tryParse('${b['tahun_masuk']}') ?? 0) > 0
        ? int.tryParse('${b['tahun_masuk']}')!
        : (int.tryParse('${b['tahun_lulus']}') ?? 0);

    // Jika keduanya memiliki tahun yang valid dan berbeda:
    // Urutkan kronologis masuk/lulus (misal S1 2006 -> S2 2011 -> Profesi/S3 2019)
    if (ya > 0 && yb > 0 && ya != yb) {
      return ya.compareTo(yb);
    }

    // Jika tahun sama atau tidak ada, gunakan hierarki jenjang
    if (rankA != rankB) {
      return rankA.compareTo(rankB);
    }

    if (ya != yb) {
      return ya.compareTo(yb);
    }

    return ('${a['jenjang'] ?? ''}').compareTo('${b['jenjang'] ?? ''}');
  }

  /// Memformat satu entri riwayat pendidikan untuk ditampilkan ke UI
  static String formatEducationEntry(Map<String, dynamic> item) {
    final jenjang = item['jenjang'] ?? 'S1';
    final rawProdi = item['nama_prodi']?.toString().trim() ?? '';
    final prodi = rawProdi.isNotEmpty ? '$rawProdi, ' : '';
    final pt = item['nama_pt'] ?? 'Perguruan Tinggi';
    final gelar = item['singkatan_gelar'] ?? item['gelar_akademik'] ?? '';
    final masuk = item['tahun_masuk']?.toString().trim() ?? '';
    final lulus = item['tahun_lulus']?.toString().trim() ?? '';

    String thn = '';
    if (masuk.isNotEmpty && lulus.isNotEmpty) {
      if (masuk == lulus) {
        thn = ' ($masuk)';
      } else {
        thn = ' ($masuk - $lulus)';
      }
    } else if (lulus.isNotEmpty) {
      thn = ' ($lulus)';
    } else if (masuk.isNotEmpty) {
      thn = ' ($masuk)';
    }

    final gelarStr = gelar.toString().trim().isNotEmpty
        ? ' - ${gelar.toString().trim()}'
        : '';
    return '$jenjang: $prodi$pt$gelarStr$thn';
  }

  /// Menyusun nama lengkap resmi dengan gelar awalan (Ir., Dr., Prof.) dan akhiran (S.Kom., M.T., dll.)
  /// diekstrak secara akurat dari riwayat studi resmi PDDikti
  static String assembleFullNameFromStudy(
    String rawName,
    List<Map<String, dynamic>> rawEduList, {
    String? fallbackFullName,
  }) {
    final cleanRaw = rawName.trim();
    if (cleanRaw.isEmpty) {
      if (fallbackFullName != null &&
          fallbackFullName.isNotEmpty &&
          !fallbackFullName.contains('Dosen Portofolio') &&
          !fallbackFullName.contains('Dosen Terdaftar')) {
        return fallbackFullName;
      }
      return 'Dosen Terdaftar';
    }

    // Jika nama mentah sudah memuat koma, format Title Case pada nama dasar dan pertahankan gelarnya
    if (cleanRaw.contains(',')) {
      final parts = cleanRaw.split(',');
      final namePart = toTitleCase(parts[0].trim());
      final degreePart = parts.sublist(1).join(', ').trim();
      return degreePart.isNotEmpty ? '$namePart, $degreePart' : namePart;
    }

    final formattedBaseName = toTitleCase(cleanRaw);

    // Ekstraksi gelar resmi dari riwayat pendidikan PDDikti
    if (rawEduList.isNotEmpty) {
      final sorted = List<Map<String, dynamic>>.from(rawEduList);
      sorted.sort(compareStudyHistory);

      final prefixes = <String>[];
      final suffixes = <String>[];

      for (final item in sorted) {
        final rawGelar = (item['singkatan_gelar'] ?? item['gelar_akademik'] ?? '')
            .toString()
            .trim();
        if (rawGelar.isEmpty) continue;

        final cleanG = rawGelar.replaceAll('.', '').trim().toUpperCase();
        if (_prefixDegrees.contains(cleanG) || _prefixDegrees.contains('$cleanG.')) {
          final p = '${cleanG[0].toUpperCase()}${cleanG.substring(1).toLowerCase()}.';
          if (!prefixes.contains(p)) {
            prefixes.add(p);
          }
        } else {
          final s = rawGelar.endsWith('.') ? rawGelar : '$rawGelar.';
          if (!suffixes.contains(s)) {
            suffixes.add(s);
          }
        }
      }

      final prefixStr = prefixes.isNotEmpty ? '${prefixes.join(' ')} ' : '';
      final suffixStr = suffixes.isNotEmpty ? ', ${suffixes.join(', ')}' : '';
      return '$prefixStr$formattedBaseName$suffixStr'.trim();
    }

    // Fallback jika tidak ada data riwayat studi live
    if (fallbackFullName != null &&
        fallbackFullName.isNotEmpty &&
        !fallbackFullName.contains('Dosen Portofolio') &&
        !fallbackFullName.contains('Dosen Terdaftar')) {
      if (fallbackFullName.contains(',')) {
        final deg = fallbackFullName.substring(fallbackFullName.indexOf(','));
        return '$formattedBaseName$deg';
      }
      return fallbackFullName;
    }

    return formattedBaseName;
  }
}
