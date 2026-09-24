import 'package:flutter_test/flutter_test.dart';
import 'package:portofolio_platform/app/data/models/academic_metadata_model.dart';
import 'package:portofolio_platform/app/data/providers/pddikti_validator.dart';

void main() {
  group('PddiktiDataValidator Tests', () {
    group('NIDN Validation', () {
      test('validates correct 10-digit NIDN with valid birth date', () {
        final res1 = PddiktiDataValidator.validateNidn('0926048503');
        expect(res1.isValid, isTrue);
        expect(res1.value, '0926048503');

        final res2 = PddiktiDataValidator.validateNidn('0015098202');
        expect(res2.isValid, isTrue);
        expect(res2.value, '0015098202');
      });

      test('sanitizes whitespaces, dots, and hyphens in NIDN', () {
        final res = PddiktiDataValidator.validateNidn('  0926.0485-03 ');
        expect(res.isValid, isTrue);
        expect(res.value, '0926048503');
      });

      test('rejects empty or null NIDN', () {
        expect(PddiktiDataValidator.validateNidn('').isValid, isFalse);
        expect(PddiktiDataValidator.validateNidn('   ').isValid, isFalse);
        expect(PddiktiDataValidator.validateNidn(null).isValid, isFalse);
      });

      test('rejects NIDN with non-digit characters', () {
        final res = PddiktiDataValidator.validateNidn('092604850X');
        expect(res.isValid, isFalse);
        expect(res.errorMessage, contains('hanya boleh memuat angka'));
      });

      test('rejects NIDN with invalid length', () {
        final shortRes = PddiktiDataValidator.validateNidn('12345');
        expect(shortRes.isValid, isFalse);
        expect(shortRes.errorMessage, contains('tepat 10 digit'));

        final longRes = PddiktiDataValidator.validateNidn('092604850301');
        expect(longRes.isValid, isFalse);
        expect(longRes.errorMessage, contains('tepat 10 digit'));
      });

      test('rejects NIDN with invalid birth day or month', () {
        // Tanggal 35 tidak valid
        final invalidDay = PddiktiDataValidator.validateNidn('0935048503');
        expect(invalidDay.isValid, isFalse);
        expect(invalidDay.errorMessage, contains('tanggal lahir'));

        // Bulan 13 tidak valid
        final invalidMonth = PddiktiDataValidator.validateNidn('0926138503');
        expect(invalidMonth.isValid, isFalse);
        expect(invalidMonth.errorMessage, contains('bulan lahir'));
      });
    });

    group('Academic Rank (Pangkat) Validation', () {
      test('normalizes standard Indonesian academic ranks', () {
        expect(PddiktiDataValidator.validateAcademicRank('LEKTOR'), 'Lektor');
        expect(PddiktiDataValidator.validateAcademicRank('lektor kepala'), 'Lektor Kepala');
        expect(PddiktiDataValidator.validateAcademicRank('GURU BESAR (PROFESOR)'), 'Guru Besar');
        expect(PddiktiDataValidator.validateAcademicRank('asisten ahli'), 'Asisten Ahli');
        expect(PddiktiDataValidator.validateAcademicRank('tenaga pengajar'), 'Tenaga Pengajar');
      });

      test('provides fallback for unknown or empty rank', () {
        expect(PddiktiDataValidator.validateAcademicRank('', fallback: 'Lektor'), 'Lektor');
        expect(PddiktiDataValidator.validateAcademicRank(null, fallback: 'Asisten Ahli'), 'Asisten Ahli');
      });
    });

    group('University & Study Program Validation', () {
      test('normalizes and preserves common academic acronyms', () {
        expect(
          PddiktiDataValidator.validateUniversity('UNIVERSITAS NEGERI MAKASSAR'),
          'Universitas Negeri Makassar',
        );
        expect(
          PddiktiDataValidator.validateUniversity('universitas indonesia'),
          'Universitas Indonesia',
        );
        expect(
          PddiktiDataValidator.validateUniversity('kampus itb'),
          'Kampus ITB',
        );
      });

      test('replaces dummy university placeholders with fallback', () {
        expect(PddiktiDataValidator.validateUniversity('perguruan tinggi', fallback: 'UNM'), 'UNM');
        expect(PddiktiDataValidator.validateUniversity('null', fallback: 'Universitas Terdaftar'), 'Universitas Terdaftar');
      });

      test('validates study program properly', () {
        expect(
          PddiktiDataValidator.validateStudyProgram('pendidikan vokasional mekatronika'),
          'Pendidikan Vokasional Mekatronika',
        );
      });
    });

    group('Riwayat Pendidikan Validation', () {
      test('filters dummy entries and sorts chronologically and hierarchically', () {
        final raw = [
          {
            'jenjang': 'S2',
            'nama_pt': 'Universitas Hasanuddin',
            'nama_prodi': 'Teknik Mesin',
            'singkatan_gelar': 'M.T.',
            'tahun_masuk': '2008',
            'tahun_lulus': '2011',
          },
          {
            'jenjang': '',
            'nama_pt': '',
            'nama_prodi': '',
          }, // Data sampah
          {
            'jenjang': 'S1',
            'nama_pt': 'Universitas Hasanuddin',
            'nama_prodi': 'Teknik Mesin',
            'singkatan_gelar': 'S.T.',
            'tahun_masuk': '2002',
            'tahun_lulus': '2008',
          },
        ];

        final validated = PddiktiDataValidator.validateEducationHistory(raw);
        expect(validated.length, 2);
        // S1 harus berada sebelum S2
        expect(validated[0]['jenjang'], 'S1');
        expect(validated[1]['jenjang'], 'S2');
      });

      test('deduplicates identical degrees and corrects inverted years', () {
        final raw = [
          {
            'jenjang': 'S1',
            'nama_pt': 'Institut Teknologi Bandung',
            'nama_prodi': 'Teknik Elektro',
            'tahun_masuk': '2008', // Terbalik
            'tahun_lulus': '2004',
          },
          {
            'jenjang': 'S1',
            'nama_pt': 'Institut Teknologi Bandung',
            'nama_prodi': 'Teknik Elektro',
            'tahun_masuk': '2004',
            'tahun_lulus': '2008',
          }, // Duplikat
        ];

        final validated = PddiktiDataValidator.validateEducationHistory(raw);
        expect(validated.length, 1);
        expect(validated[0]['tahun_masuk'], 2004);
        expect(validated[0]['tahun_lulus'], 2008);
      });
    });

    group('Pengajaran (Teaching) Validation', () {
      test('sanitizes SKS and deduplicates duplicate course offerings', () {
        final list = [
          TeachingHistoryMetadata(
            id: 't1',
            semester: '2024/2025 Ganjil',
            courseCode: 'MK101',
            courseName: 'Pemrograman Flutter',
            className: 'Kelas A',
            creditHours: 0, // Anomali
          ),
          TeachingHistoryMetadata(
            id: 't2',
            semester: '2024/2025 Ganjil',
            courseCode: 'MK101',
            courseName: 'Pemrograman Flutter',
            className: 'Kelas A',
            creditHours: 3, // Duplikat matakuliah/semester/kelas
          ),
          TeachingHistoryMetadata(
            id: 't3',
            semester: '2024/2025 Ganjil',
            courseCode: 'MK102',
            courseName: '', // Data sampah tanpa nama
            className: 'Kelas B',
            creditHours: 3,
          ),
        ];

        final validated = PddiktiDataValidator.validateTeachingList(list);
        expect(validated.length, 1);
        expect(validated[0].courseCode, 'MK101');
        expect(validated[0].creditHours, 3); // 0 disanitasi ke 3
      });
    });

    group('Penelitian, PkM, HKI & Publikasi Validation', () {
      test('filters dummy titles and deduplicates researches', () {
        final list = [
          ResearchMetadata(
            id: 'r1',
            title: 'Sistem Deteksi Anomali IoT',
            grantScheme: 'Matching Fund',
            year: 2026,
            role: 'peneliti',
            fundingAmount: -1000,
          ),
          ResearchMetadata(
            id: 'r2',
            title: 'Sistem Deteksi Anomali IoT',
            grantScheme: 'Matching Fund',
            year: 2026,
            role: 'Ketua',
          ), // Duplikat
          ResearchMetadata(
            id: 'r3',
            title: '---', // Sampah
            grantScheme: '',
            year: 2026,
            role: '',
          ),
        ];

        final validated = PddiktiDataValidator.validateResearchList(list);
        expect(validated.length, 1);
        expect(validated[0].title, 'Sistem Deteksi Anomali IoT');
        expect(validated[0].role, 'Ketua Peneliti');
        expect(validated[0].fundingAmount, 0); // Minus disanitasi
      });

      test('validates and standardizes IPR types', () {
        final list = [
          IprMetadata(
            id: 'ipr1',
            title: 'Aplikasi Platform Edukasi',
            registrationNumber: 'EC0020261234',
            iprType: 'program komputer hak cipta',
            year: 2026,
          ),
          IprMetadata(
            id: 'ipr2',
            title: 'Alat Pengering Padi Tenaga Surya',
            registrationNumber: 'IDP00005678',
            iprType: 'paten sederhana mandiri',
            year: 2025,
          ),
        ];

        final validated = PddiktiDataValidator.validateIprList(list);
        expect(validated[0].iprType, 'Hak Cipta');
        expect(validated[1].iprType, 'Paten Sederhana');
      });

      test('validates full AcademicMetadataModel aggregate', () {
        final model = AcademicMetadataModel(
          nidn: ' 0926048503 ',
          sintaId: '6763650',
          fullName: 'Aulia Sabril, S.T., M.T.',
          researches: [],
          communityServices: [],
          publications: [],
          iprs: [],
        );

        final validated = PddiktiDataValidator.validateMetadata(model);
        expect(validated.nidn, '0926048503');
        expect(validated.fullName, 'Aulia Sabril, S.T., M.T.');
      });
    });
  });
}
