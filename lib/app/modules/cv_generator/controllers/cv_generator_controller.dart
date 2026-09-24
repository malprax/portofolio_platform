import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/helpers/pdf_export_helper.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/models/academic_metadata_model.dart';
import '../../../data/models/tri_dharma_model.dart';
import '../../../data/providers/pddikti_national_registry.dart';
import '../../../data/repositories/lecturer_repository.dart';
import '../../../data/repositories/tri_dharma_repository.dart';
import '../../home/controllers/home_controller.dart';

enum CvPdfTemplate {
  modernAcademic,
  classicFormal,
  minimalistClean,
}

class CvGeneratorController extends GetxController {
  final ITriDharmaRepository repository;
  final LecturerRepository? lecturerRepository;

  CvGeneratorController({
    required this.repository,
    this.lecturerRepository,
  });

  // State Template & Kustomisasi PDF
  final selectedTemplate = CvPdfTemplate.modernAcademic.obs;
  final onlyLast5Years = true.obs;

  // Slider / Limit Jumlah Tiap Tridharma
  final maxResearchCount = 6.obs;
  final maxPkmCount = 6.obs;
  final maxPubCount = 10.obs;
  final maxIprCount = 10.obs;
  final maxTeachingCount = 10.obs;

  // Toggle Komponen
  final includePhoto = true.obs;
  final includeCampusLogo = true.obs;
  final includeEducation = true.obs;
  final includeSignature = true.obs;

  // Kustomisasi Teks Pengesahan & Tanda Tangan
  final signatureTitle = 'Dosen Pengusul / Pemilik Portofolio'.obs;
  final showSignatureTitle = true.obs;
  final signatureStyle = 'digital'.obs; // 'digital', 'qr', 'both', 'manual'
  final customPhotoUrl = ''.obs;
  final customCampusLogoUrl = ''.obs;

  final isGenerating = false.obs;
  final isPrinting = false.obs;

  final metadata = Rxn<AcademicMetadataModel>();
  final activities = <TriDharmaModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAllAcademicData();
  }

  Future<void> loadAllAcademicData() async {
    isGenerating.value = true;
    try {
      final currentDoc = AuthService.to.currentLecturer.value;
      String nidn = currentDoc.nidn;
      if (nidn.isEmpty && Get.isRegistered<HomeController>()) {
        final homeMeta = Get.find<HomeController>().pddiktiMetadata.value;
        if (homeMeta != null && homeMeta.nidn.isNotEmpty) {
          nidn = homeMeta.nidn;
        }
      }
      if (nidn.isEmpty) {
        nidn = '0919108403';
      }
      final record = PddiktiNationalRegistry.resolve(nidn);

      if (lecturerRepository != null) {
        final data = await lecturerRepository!.fetchTridharmaMetadata(nidn);
        metadata.value = data;
      } else {
        metadata.value = AcademicMetadataModel(
          nidn: record.nidn,
          sintaId: record.sintaId,
          fullName: (currentDoc.fullName.isNotEmpty && currentDoc.nidn == nidn) ? currentDoc.fullName : record.fullName,
          profile: record.toPddiktiProfile(),
          teachingHistories: record.teaching,
          researches: record.researches,
          communityServices: record.communityServices,
          publications: record.publications,
          iprs: record.iprs,
          lastSyncedAt: DateTime.now(),
        );
      }

      // Default photo & logo from currentDoc or fallback record
      if (customPhotoUrl.value.isEmpty) {
        customPhotoUrl.value = (currentDoc.profilePhotoUrl != null && currentDoc.profilePhotoUrl!.isNotEmpty && currentDoc.nidn == nidn)
            ? currentDoc.profilePhotoUrl!
            : (record.profilePhotoUrl ?? '');
      }
      if (customCampusLogoUrl.value.isEmpty) {
        customCampusLogoUrl.value = (currentDoc.campusLogoUrl != null && currentDoc.campusLogoUrl!.isNotEmpty && currentDoc.nidn == nidn)
            ? currentDoc.campusLogoUrl!
            : (record.campusLogoUrl ?? '');
      }

      // Sesuaikan skala dan jumlah slider dengan data riil yang ada
      maxResearchCount.value = totalResearchAvailable;
      maxPkmCount.value = totalPkmAvailable;
      maxPubCount.value = totalPubAvailable > 10 ? 10 : totalPubAvailable;
      maxIprCount.value = totalIprAvailable;
      maxTeachingCount.value = totalTeachingAvailable > 15 ? 15 : totalTeachingAvailable;

      final list = await repository.getActivities('current-lecturer');
      activities.assignAll(list);
    } catch (e) {
      debugPrint('Error loading academic data for PDF: $e');
    } finally {
      isGenerating.value = false;
    }
  }

  void setTemplate(CvPdfTemplate template) {
    selectedTemplate.value = template;
  }

  void toggleLast5Years(bool val) {
    onlyLast5Years.value = val;
  }

  void setSignatureStyle(String style) {
    signatureStyle.value = style;
  }

  void setSignatureTitle(String title) {
    signatureTitle.value = title;
  }

  void toggleSignatureTitle(bool val) {
    showSignatureTitle.value = val;
  }

  // ===========================================================================
  // FILTER & SORTIRAN TRIDHARMA (TERBARU & 5 TAHUN TERAKHIR)
  // ===========================================================================

  List<ResearchMetadata> get filteredResearches {
    final meta = metadata.value;
    if (meta == null) return [];
    var list = List<ResearchMetadata>.from(meta.researches);
    // Sortir tahun terbaru descending
    list.sort((a, b) => b.year.compareTo(a.year));
    if (onlyLast5Years.value) {
      const minYear = 2021; // 5 tahun terakhir (2021-2026)
      list = list.where((item) => item.year >= minYear).toList();
    }
    return list.take(maxResearchCount.value).toList();
  }

  List<CommunityServiceMetadata> get filteredCommunityServices {
    final meta = metadata.value;
    if (meta == null) return [];
    var list = List<CommunityServiceMetadata>.from(meta.communityServices);
    list.sort((a, b) => b.year.compareTo(a.year));
    if (onlyLast5Years.value) {
      const minYear = 2021;
      list = list.where((item) => item.year >= minYear).toList();
    }
    return list.take(maxPkmCount.value).toList();
  }

  List<PublicationMetadata> get filteredPublications {
    final meta = metadata.value;
    if (meta == null) return [];
    var list = List<PublicationMetadata>.from(meta.publications);
    if (onlyLast5Years.value) {
      // Filter tahun jika tertera di journalOrConference atau default
      list = list.where((item) {
        final yearMatch = RegExp(r'20[12][0-9]').firstMatch(item.journalOrConference);
        if (yearMatch != null) {
          final year = int.tryParse(yearMatch.group(0)!) ?? 2024;
          return year >= 2021;
        }
        return true;
      }).toList();
    }
    return list.take(maxPubCount.value).toList();
  }

  List<IprMetadata> get filteredIprs {
    final meta = metadata.value;
    if (meta == null) return [];
    var list = List<IprMetadata>.from(meta.iprs);
    list.sort((a, b) => b.year.compareTo(a.year));
    if (onlyLast5Years.value) {
      const minYear = 2021;
      list = list.where((item) => item.year >= minYear).toList();
    }
    return list.take(maxIprCount.value).toList();
  }

  List<TeachingHistoryMetadata> get filteredTeachingHistories {
    final meta = metadata.value;
    if (meta == null) return [];
    var list = List<TeachingHistoryMetadata>.from(meta.teachingHistories);
    return list.take(maxTeachingCount.value).toList();
  }

  // ===========================================================================
  // HITUNGAN DINAMIS KUANTITAS TIAP TRIDHARMA
  // ===========================================================================

  int get totalResearchAvailable {
    final list = metadata.value?.researches;
    if (list == null || list.isEmpty) return 1;
    if (onlyLast5Years.value) {
      final count = list.where((e) => e.year >= 2021).length;
      return count > 0 ? count : 1;
    }
    return list.length;
  }

  int get totalPkmAvailable {
    final list = metadata.value?.communityServices;
    if (list == null || list.isEmpty) return 1;
    if (onlyLast5Years.value) {
      final count = list.where((e) => e.year >= 2021).length;
      return count > 0 ? count : 1;
    }
    return list.length;
  }

  int get totalPubAvailable {
    final list = metadata.value?.publications;
    if (list == null || list.isEmpty) return 1;
    return list.length;
  }

  int get totalIprAvailable {
    final list = metadata.value?.iprs;
    if (list == null || list.isEmpty) return 1;
    if (onlyLast5Years.value) {
      final count = list.where((e) => e.year >= 2021).length;
      return count > 0 ? count : 1;
    }
    return list.length;
  }

  int get totalTeachingAvailable {
    final list = metadata.value?.teachingHistories;
    if (list == null || list.isEmpty) return 1;
    return list.length;
  }

  // ===========================================================================
  // AKSI PRINT & UNDUH DOKUMEN PDF (FUNGSIONAL)
  // ===========================================================================

  Future<void> downloadPdfDocument() async {
    isPrinting.value = true;
    try {
      final meta = metadata.value;
      final doc = Get.isRegistered<AuthService>()
          ? AuthService.to.currentLecturer.value
          : null;

      final fullName = (meta?.profile?.fullName != null && meta!.profile!.fullName.isNotEmpty)
          ? meta.profile!.fullName
          : (meta?.fullName.isNotEmpty == true
              ? meta!.fullName
              : ((doc != null && doc.fullName.isNotEmpty)
                  ? doc.fullName
                  : 'Mayyadah Syuaib, S.T., M.T.'));

      final university = (meta?.profile?.universityName != null && meta!.profile!.universityName.isNotEmpty)
          ? meta.profile!.universityName
          : ((doc != null && doc.universityName.isNotEmpty)
              ? doc.universityName
              : 'Universitas Islam Negeri Alauddin Makassar');

      final nidn = (meta?.nidn != null && meta!.nidn.isNotEmpty)
          ? meta.nidn
          : ((doc != null && doc.nidn.isNotEmpty)
              ? doc.nidn
              : '0919108403');

      final rank = (meta?.profile?.academicRank != null && meta!.profile!.academicRank.isNotEmpty)
          ? meta.profile!.academicRank
          : ((doc != null && doc.academicRank.isNotEmpty)
              ? doc.academicRank
              : 'Asisten Ahli');

      final studyProgram = (meta?.profile?.studyProgram != null && meta!.profile!.studyProgram.isNotEmpty)
          ? meta.profile!.studyProgram
          : ((doc != null && doc.studyProgram.isNotEmpty)
              ? doc.studyProgram
              : 'Teknik Arsitektur');

      final isClassic = selectedTemplate.value == CvPdfTemplate.classicFormal;
      final isMinimal = selectedTemplate.value == CvPdfTemplate.minimalistClean;

      // Foto profil resmi
      String photoUrl = customPhotoUrl.value.isNotEmpty
          ? customPhotoUrl.value
          : ((doc != null && doc.nidn == nidn && doc.profilePhotoUrl != null && doc.profilePhotoUrl!.isNotEmpty)
              ? doc.profilePhotoUrl!
              : '');
      if (photoUrl.isEmpty) {
        photoUrl = PddiktiNationalRegistry.resolve(nidn).profilePhotoUrl ??
            'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=600&auto=format&fit=crop&q=80';
      }

      // Logo universitas resmi
      String campusLogoUrl = customCampusLogoUrl.value.isNotEmpty
          ? customCampusLogoUrl.value
          : ((doc != null && doc.nidn == nidn && doc.campusLogoUrl != null && doc.campusLogoUrl!.isNotEmpty)
              ? doc.campusLogoUrl!
              : '');
      if (campusLogoUrl.isEmpty) {
        final uniLower = university.toLowerCase();
        if (uniLower.contains('uin') || uniLower.contains('alauddin')) {
          campusLogoUrl = 'https://upload.wikimedia.org/wikipedia/commons/2/23/Logo_UIN_Alauddin_Makassar.png';
        } else if (uniLower.contains('unm') || uniLower.contains('negeri makassar')) {
          campusLogoUrl = 'https://upload.wikimedia.org/wikipedia/commons/f/fc/Logo_UNM.png';
        } else {
          campusLogoUrl = 'https://upload.wikimedia.org/wikipedia/commons/2/23/Logo_UIN_Alauddin_Makassar.png';
        }
      }

      final docTitle = isClassic
          ? 'DAFTAR KINERJA TRIDHARMA DOSEN (BKD / SERDOS)'
          : (isMinimal ? 'ACADEMIC PORTFOLIO CURRICULUM VITAE' : 'PORTOFOLIO TRIDHARMA PERGURUAN TINGGI');

      final researches = filteredResearches;
      final pkms = filteredCommunityServices;
      final pubs = filteredPublications;
      final iprs = filteredIprs;
      final teachings = filteredTeachingHistories;
      final eduList = (includeEducation.value && meta?.profile != null)
          ? meta!.profile!.educationHistory
          : <String>[];
      final hasEdu = eduList.isNotEmpty;

      // HTML Rows untuk Tabel (Modern & Classic)
      final researchRows = researches.asMap().entries.map((e) {
        return '<tr><td>${e.key + 1}</td><td><strong>${e.value.title}</strong></td><td>${e.value.grantScheme}</td><td>${e.value.year}</td><td><span class="badge">${e.value.role}</span></td></tr>';
      }).join('');

      final pkmRows = pkms.asMap().entries.map((e) {
        final loc = e.value.partnerLocation.isNotEmpty ? e.value.partnerLocation : '-';
        return '<tr><td>${e.key + 1}</td><td><strong>${e.value.title}</strong></td><td>$loc</td><td>${e.value.year}</td><td><span class="badge">Pelaksana PkM</span></td></tr>';
      }).join('');

      final pubRows = pubs.asMap().entries.map((e) {
        return '<tr><td>${e.key + 1}</td><td><strong>${e.value.title}</strong></td><td>${e.value.journalOrConference}</td><td><span class="badge">${e.value.indexingSource}</span></td></tr>';
      }).join('');

      final iprRows = iprs.asMap().entries.map((e) {
        return '<tr><td>${e.key + 1}</td><td><strong>${e.value.title}</strong></td><td>${e.value.iprType}<br><small>${e.value.registrationNumber}</small></td><td>${e.value.year}</td></tr>';
      }).join('');

      final teachingRows = teachings.asMap().entries.map((e) {
        return '<tr><td>${e.key + 1}</td><td><strong>${e.value.courseCode}</strong> - ${e.value.courseName}</td><td>${e.value.semester}</td><td>${e.value.className}</td><td>${e.value.creditHours} SKS</td><td><span class="badge">${e.value.status}</span></td></tr>';
      }).join('');

      // Section Titles
      final eduTitle = isClassic ? 'I. RIWAYAT PENDIDIKAN FORMAL' : 'A. RIWAYAT PENDIDIKAN FORMAL';
      final resTitle = isClassic ? '${hasEdu ? "II" : "I"}. RIWAYAT PENELITIAN & RISET AKADEMIK (${researches.length} Kegiatan)' : '${hasEdu ? "B" : "A"}. RIWAYAT PENELITIAN & RISET AKADEMIK (${researches.length} Kegiatan)';
      final pkmTitle = isClassic ? '${hasEdu ? "III" : "II"}. PENGABDIAN KEPADA MASYARAKAT / PKM (${pkms.length} Kegiatan)' : '${hasEdu ? "C" : "B"}. PENGABDIAN KEPADA MASYARAKAT / PKM (${pkms.length} Kegiatan)';
      final pubTitle = isClassic ? '${hasEdu ? "IV" : "III"}. PUBLIKASI KARYA ILMIAH (${pubs.length} Publikasi)' : '${hasEdu ? "D" : "C"}. PUBLIKASI KARYA ILMIAH (${pubs.length} Publikasi)';
      final iprTitle = isClassic ? '${hasEdu ? "V" : "IV"}. HAK KEKAYAAN INTELEKTUAL & PATEN (${iprs.length} Item)' : '${hasEdu ? "E" : "D"}. HAK KEKAYAAN INTELEKTUAL & PATEN (${iprs.length} Item)';
      final teachTitle = isClassic ? '${hasEdu ? "VI" : "V"}. RIWAYAT PENGAJARAN TERDAFTAR DI PDDIKTI (${teachings.length} Matakuliah)' : '${hasEdu ? "F" : "E"}. RIWAYAT PENGAJARAN TERDAFTAR DI PDDIKTI (${teachings.length} Matakuliah)';

      // Section HTML Content
      final String eduSectionHtml;
      if (!hasEdu) {
        eduSectionHtml = '';
      } else if (isMinimal) {
        eduSectionHtml = '''
          <h2>$eduTitle</h2>
          <div class="minimal-list">
            ${eduList.map((edu) => '''
              <div class="minimal-row">
                <div class="minimal-left">
                  <div class="minimal-title">${edu.replaceAll('•', '').trim()}</div>
                  <div class="minimal-sub">$university</div>
                </div>
                <div class="minimal-right">Terverifikasi</div>
              </div>
            ''').join('')}
          </div>
        ''';
      } else if (isClassic) {
        eduSectionHtml = '''
          <h2>$eduTitle</h2>
          <table class="data-table">
            <thead>
              <tr>
                <th style="width: 30px;">No</th>
                <th>Jenjang & Bidang Studi</th>
                <th>Perguruan Tinggi / Keterangan</th>
                <th style="width: 100px;">Gelar</th>
              </tr>
            </thead>
            <tbody>
              ${eduList.asMap().entries.map((e) {
                final text = e.value.replaceAll('•', '').trim();
                final degree = text.contains(',') ? text.split(',').last.trim() : '-';
                return '<tr><td>${e.key + 1}</td><td><strong>$text</strong></td><td>$university</td><td><span class="badge">$degree</span></td></tr>';
              }).join('')}
            </tbody>
          </table>
        ''';
      } else {
        eduSectionHtml = '''
          <h2>$eduTitle</h2>
          <ul style="margin: 6px 0 16px 20px; padding: 0; font-size: 10pt; color: #334155;">
            ${eduList.map((edu) => '<li style="margin-bottom: 4px;"><strong>${edu.replaceAll('•', '').trim()}</strong> • $university</li>').join('')}
          </ul>
        ''';
      }

      final String researchSectionHtml;
      if (researches.isEmpty) {
        researchSectionHtml = '<h2>$resTitle</h2><p style="color: #64748b; font-style: italic;">Belum ada data penelitian pada rentang ini.</p>';
      } else if (isMinimal) {
        researchSectionHtml = '''
          <h2>$resTitle</h2>
          <div class="minimal-list">
            ${researches.map((r) => '''
              <div class="minimal-row">
                <div class="minimal-left">
                  <div class="minimal-title">${r.title}</div>
                  <div class="minimal-sub">${r.grantScheme} • ${r.role}</div>
                </div>
                <div class="minimal-right">${r.year}</div>
              </div>
            ''').join('')}
          </div>
        ''';
      } else {
        researchSectionHtml = '''
          <h2>$resTitle</h2>
          <table class="data-table">
            <thead>
              <tr>
                <th style="width: 30px;">No</th>
                <th>Judul Penelitian</th>
                <th style="width: 200px;">Skema & Sumber Dana</th>
                <th style="width: 70px;">Tahun</th>
                <th style="width: 110px;">Peran</th>
              </tr>
            </thead>
            <tbody>
              $researchRows
            </tbody>
          </table>
        ''';
      }

      final String pkmSectionHtml;
      if (pkms.isEmpty) {
        pkmSectionHtml = '<h2>$pkmTitle</h2><p style="color: #64748b; font-style: italic;">Belum ada data pengabdian pada rentang ini.</p>';
      } else if (isMinimal) {
        pkmSectionHtml = '''
          <h2>$pkmTitle</h2>
          <div class="minimal-list">
            ${pkms.map((p) => '''
              <div class="minimal-row">
                <div class="minimal-left">
                  <div class="minimal-title">${p.title}</div>
                  <div class="minimal-sub">${p.partnerLocation.isNotEmpty ? p.partnerLocation : '-'} • Pelaksana PkM</div>
                </div>
                <div class="minimal-right">${p.year}</div>
              </div>
            ''').join('')}
          </div>
        ''';
      } else {
        pkmSectionHtml = '''
          <h2>$pkmTitle</h2>
          <table class="data-table">
            <thead>
              <tr>
                <th style="width: 30px;">No</th>
                <th>Judul Pengabdian</th>
                <th style="width: 160px;">Lokasi Mitra</th>
                <th style="width: 70px;">Tahun</th>
                <th style="width: 110px;">Status</th>
              </tr>
            </thead>
            <tbody>
              $pkmRows
            </tbody>
          </table>
        ''';
      }

      final String pubSectionHtml;
      if (pubs.isEmpty) {
        pubSectionHtml = '<h2>$pubTitle</h2><p style="color: #64748b; font-style: italic;">Belum ada data publikasi pada rentang ini.</p>';
      } else if (isMinimal) {
        pubSectionHtml = '''
          <h2>$pubTitle</h2>
          <div class="minimal-list">
            ${pubs.map((p) => '''
              <div class="minimal-row">
                <div class="minimal-left">
                  <div class="minimal-title">${p.title}</div>
                  <div class="minimal-sub">${p.journalOrConference}</div>
                </div>
                <div class="minimal-right">${p.indexingSource}</div>
              </div>
            ''').join('')}
          </div>
        ''';
      } else {
        pubSectionHtml = '''
          <h2>$pubTitle</h2>
          <table class="data-table">
            <thead>
              <tr>
                <th style="width: 30px;">No</th>
                <th>Judul Publikasi Ilmiah</th>
                <th style="width: 250px;">Jurnal / Konferensi</th>
                <th style="width: 100px;">Indeksasi</th>
              </tr>
            </thead>
            <tbody>
              $pubRows
            </tbody>
          </table>
        ''';
      }

      final String iprSectionHtml;
      if (iprs.isEmpty) {
        iprSectionHtml = '<h2>$iprTitle</h2><p style="color: #64748b; font-style: italic;">Belum ada data HKI pada rentang ini.</p>';
      } else if (isMinimal) {
        iprSectionHtml = '''
          <h2>$iprTitle</h2>
          <div class="minimal-list">
            ${iprs.map((i) => '''
              <div class="minimal-row">
                <div class="minimal-left">
                  <div class="minimal-title">${i.title}</div>
                  <div class="minimal-sub">${i.iprType} • ${i.registrationNumber}</div>
                </div>
                <div class="minimal-right">${i.year}</div>
              </div>
            ''').join('')}
          </div>
        ''';
      } else {
        iprSectionHtml = '''
          <h2>$iprTitle</h2>
          <table class="data-table">
            <thead>
              <tr>
                <th style="width: 30px;">No</th>
                <th>Judul Ciptaan / Paten</th>
                <th style="width: 180px;">Jenis & No. Pendaftaran</th>
                <th style="width: 70px;">Tahun</th>
              </tr>
            </thead>
            <tbody>
              $iprRows
            </tbody>
          </table>
        ''';
      }

      final String teachingSectionHtml;
      if (teachings.isEmpty) {
        teachingSectionHtml = '<h2>$teachTitle</h2><p style="color: #64748b; font-style: italic;">Belum ada data pengajaran pada rentang ini.</p>';
      } else if (isMinimal) {
        teachingSectionHtml = '''
          <h2>$teachTitle</h2>
          <div class="minimal-list">
            ${teachings.map((t) => '''
              <div class="minimal-row">
                <div class="minimal-left">
                  <div class="minimal-title">${t.courseCode} - ${t.courseName}</div>
                  <div class="minimal-sub">${t.semester} • ${t.className} • ${t.creditHours} SKS</div>
                </div>
                <div class="minimal-right">${t.status}</div>
              </div>
            ''').join('')}
          </div>
        ''';
      } else {
        teachingSectionHtml = '''
          <h2>$teachTitle</h2>
          <table class="data-table">
            <thead>
              <tr>
                <th style="width: 30px;">No</th>
                <th>Kode & Nama Matakuliah</th>
                <th style="width: 140px;">Semester</th>
                <th style="width: 70px;">Kelas</th>
                <th style="width: 60px;">SKS</th>
                <th style="width: 100px;">Status</th>
              </tr>
            </thead>
            <tbody>
              $teachingRows
            </tbody>
          </table>
        ''';
      }

      final now = DateTime.now();
      final dateStr = '${now.day} / ${now.month} / ${now.year}';
      final sigTitleHtml = showSignatureTitle.value && signatureTitle.value.trim().isNotEmpty
          ? '<div style="font-weight: bold; margin-top: 4px;">${signatureTitle.value.trim()},</div>'
          : '';
      final sigVisualHtml = (signatureStyle.value == 'qr' || signatureStyle.value == 'both')
          ? '<svg width="76" height="76" viewBox="0 0 100 100"><rect width="100" height="100" fill="white"/><rect x="5" y="5" width="28" height="28" fill="black"/><rect x="9" y="9" width="20" height="20" fill="white"/><rect x="13" y="13" width="12" height="12" fill="black"/><rect x="67" y="5" width="28" height="28" fill="black"/><rect x="71" y="9" width="20" height="20" fill="white"/><rect x="75" y="13" width="12" height="12" fill="black"/><rect x="5" y="67" width="28" height="28" fill="black"/><rect x="9" y="71" width="20" height="20" fill="white"/><rect x="13" y="75" width="12" height="12" fill="black"/><rect x="42" y="10" width="16" height="16" fill="black"/><rect x="42" y="42" width="16" height="16" fill="black"/><rect x="10" y="42" width="16" height="16" fill="black"/><rect x="74" y="42" width="16" height="16" fill="black"/><rect x="42" y="74" width="16" height="16" fill="black"/><rect x="74" y="74" width="16" height="16" fill="black"/></svg>'
          : (signatureStyle.value == 'digital'
              ? '<div style="font-family: ${isClassic ? "serif" : "sans-serif"}; font-style: italic; font-size: 20pt; color: ${isMinimal ? "#0f172a" : (isClassic ? "#000000" : "#1e3a8a")}; font-weight: bold;">${fullName.split(',').first}</div>'
              : '<div style="height: 50px;"></div>');

      final fontFam = isClassic
          ? "'Times New Roman', Times, serif"
          : (isMinimal ? "Inter, system-ui, -apple-system, sans-serif" : "'Segoe UI', Roboto, Helvetica, sans-serif");
      final headerBorder = isClassic
          ? "3px double #000000"
          : (isMinimal ? "1px solid #cbd5e1" : "2px solid #0284c7");
      final univColor = isClassic
          ? "#000000"
          : (isMinimal ? "#0f172a" : "#0369a1");
      final h2Style = isClassic
          ? "font-size: 11pt; background: #f1f5f9; color: #000000; padding: 5px 8px; border-left: 4px solid #000000; margin: 14px 0 8px 0; text-transform: uppercase;"
          : (isMinimal
              ? "font-size: 11pt; background: transparent; color: #0f172a; padding: 4px 0 6px 0; border: none; border-bottom: 1.5px solid #0f172a; margin: 18px 0 10px 0; text-transform: uppercase; font-weight: 700; letter-spacing: 0.5px;"
              : "font-size: 11pt; background: #e0f2fe; color: #0369a1; padding: 5px 8px; border-left: 4px solid #0284c7; margin: 14px 0 8px 0; text-transform: uppercase;");

      final photoHtml = (includePhoto.value && photoUrl.isNotEmpty)
          ? '<td style="width: 76px; vertical-align: middle; text-align: left; padding-right: 14px;"><img src="$photoUrl" style="width: 74px; height: 98px; object-fit: cover; border-radius: ${isMinimal ? "0" : "4px"}; border: 1px solid #cbd5e1;" alt="Pasfoto" /></td>'
          : '';

      final logoHtml = (includeCampusLogo.value && campusLogoUrl.isNotEmpty)
          ? '<td style="width: 76px; vertical-align: middle; text-align: right; padding-left: 14px;"><img src="$campusLogoUrl" style="width: 74px; height: 74px; object-fit: contain;" alt="Logo Kampus" /></td>'
          : '';

      final htmlContent = '''
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>PORTOFOLIO_${fullName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}.pdf</title>
  <style>
    @page {
      size: A4 portrait;
      margin: 12mm 15mm;
    }
    body {
      font-family: $fontFam;
      color: #1e293b;
      background: #ffffff;
      margin: 0;
      padding: 10px;
      font-size: 10pt;
      line-height: 1.4;
    }
    .no-print {
      display: flex;
      gap: 12px;
      align-items: center;
      padding: 12px 16px;
      background: #f1f5f9;
      border: 1px solid #cbd5e1;
      border-radius: 8px;
      margin-bottom: 24px;
    }
    .btn-print {
      background: ${isMinimal ? '#0f172a' : (isClassic ? '#000000' : '#0284c7')};
      color: #ffffff;
      border: none;
      padding: 10px 22px;
      border-radius: 6px;
      font-size: 14px;
      font-weight: 600;
      cursor: pointer;
    }
    .btn-print:hover { opacity: 0.88; }
    @media print {
      .no-print { display: none !important; }
      body { padding: 0; }
    }
    .header-table {
      width: 100%;
      border-bottom: $headerBorder;
      padding-bottom: 12px;
      margin-bottom: 16px;
    }
    .univ-title {
      font-size: 13pt;
      font-weight: 800;
      color: $univColor;
      text-transform: uppercase;
      letter-spacing: ${isClassic ? '1px' : (isMinimal ? '0.8px' : '0.5px')};
      margin: 0;
    }
    .doc-type {
      font-size: 9.5pt;
      color: #64748b;
      margin: 2px 0 4px 0;
      font-weight: 600;
    }
    .lecturer-name {
      font-size: 16pt;
      font-weight: bold;
      color: #0f172a;
      margin: 0;
    }
    .lecturer-meta {
      font-size: 10pt;
      color: #334155;
      margin: 2px 0 0 0;
    }
    h2 {
      $h2Style
    }
    table.data-table {
      width: 100%;
      border-collapse: collapse;
      margin-bottom: 12px;
      font-size: 9pt;
    }
    table.data-table th, table.data-table td {
      border: 1px solid ${isClassic ? '#000000' : '#cbd5e1'};
      padding: 6px 8px;
      text-align: left;
    }
    table.data-table th {
      background: ${isClassic ? '#e2e8f0' : '#f0f9ff'};
      color: ${isClassic ? '#000000' : '#0369a1'};
      font-weight: bold;
    }
    .badge {
      display: inline-block;
      padding: 2px 6px;
      border-radius: ${isClassic ? '2px' : '4px'};
      font-size: 8pt;
      font-weight: 600;
      background: ${isClassic ? '#f1f5f9' : '#e0f2fe'};
      color: ${isClassic ? '#000000' : '#0284c7'};
      border: ${isClassic ? '1px solid #94a3b8' : 'none'};
    }
    .minimal-list {
      margin-bottom: 14px;
    }
    .minimal-row {
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      padding: 5px 0;
      border-bottom: 1px solid #f1f5f9;
    }
    .minimal-left {
      flex: 1;
      padding-right: 14px;
    }
    .minimal-title {
      font-weight: 600;
      font-size: 9.5pt;
      color: #0f172a;
      line-height: 1.35;
    }
    .minimal-sub {
      font-size: 8.5pt;
      color: #64748b;
      margin-top: 2px;
    }
    .minimal-right {
      font-size: 9pt;
      font-weight: 700;
      color: #0f172a;
      white-space: nowrap;
      text-align: right;
    }
    .sign-container {
      margin-top: 24px;
      float: right;
      width: 280px;
      text-align: center;
      page-break-inside: avoid;
    }
  </style>
  <script>
    window.onload = function() {
      // Buka otomatis print dialog browser
      setTimeout(function() {
        window.print();
      }, 500);
    };
  </script>
</head>
<body>
  <div class="no-print">
    <button class="btn-print" onclick="window.print()">📥 Simpan sebagai PDF / Cetak</button>
    <span style="font-size: 13px; color: #475569;">
      Jendela cetak otomatis terbuka. Pilih opsi <strong>"Save as PDF" / "Simpan sebagai PDF"</strong> pada dialog browser Anda.
    </span>
  </div>

  <table class="header-table">
    <tr>
      $photoHtml
      <td style="vertical-align: middle;">
        <div class="univ-title">$university</div>
        <div class="doc-type">$docTitle</div>
        <div class="lecturer-name">$fullName</div>
        <div class="lecturer-meta">NIDN: $nidn • $rank • Program Studi $studyProgram</div>
      </td>
      $logoHtml
    </tr>
  </table>

  $eduSectionHtml

  $researchSectionHtml

  $pkmSectionHtml

  $pubSectionHtml

  $iprSectionHtml

  $teachingSectionHtml

  <div class="sign-container">
    <div>Makassar, $dateStr</div>
    $sigTitleHtml
    <div style="height: 60px; display: flex; align-items: center; justify-content: center;">
      $sigVisualHtml
    </div>
    <div style="font-weight: bold; ${isMinimal ? '' : 'text-decoration: underline;'} margin-top: 6px;">$fullName</div>
    <div style="color: #64748b; font-size: 9pt;">NIDN: $nidn</div>
  </div>
</body>
</html>
''';

      final filename = 'PORTOFOLIO_${fullName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}.pdf';
      await PdfExportHelper.triggerDownloadOrPrint(
        htmlContent: htmlContent,
        filename: filename,
      );

      Get.snackbar(
        'Dokumen PDF Siap Diunduh',
        'Jendela cetak dokumen resmi A4 telah dibuka. Silakan pilih "Save as PDF" / "Simpan sebagai PDF".',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.9),
        colorText: Colors.white,
        icon: const Icon(Icons.download_done_rounded, color: Colors.white),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Membuka PDF',
        'Kendala saat menyiapkan dokumen: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isPrinting.value = false;
    }
  }

  Future<void> printPdfDocument() async {
    await downloadPdfDocument();
  }
}
