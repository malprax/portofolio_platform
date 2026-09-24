-- =============================================================================
-- Seeder Data: Platform Portofolio Dosen & Akreditasi Prodi B2B (PostGetX)
-- =============================================================================

-- 1. Seeder Dosen Utama & Anggota Taskforce Prodi (Kode Prodi: 55201 - Teknik Informatika)
INSERT INTO lecturers (
    id, full_name, email, nidn, university_name, faculty, study_program,
    academic_rank, selected_template, profile_photo_url, campus_logo_url,
    custom_brand_logo_url, pddikti_code_prodi, pricing_tier, bio, is_pro
) VALUES 
(
    'lecturer-001',
    'Aulia Sabril, M.Kom.',
    'aulia.sabril@politanisamarinda.ac.id',
    '0012089401',
    'Politeknik Pertanian Negeri Samarinda',
    'Teknologi Pertanian',
    'Teknologi Rekayasa Perangkat Lunak',
    'Asisten Ahli',
    'cyber_dark',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
    'https://images.unsplash.com/photo-1592280771190-3e2e4d571952?w=200',
    'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=200',
    '55201',
    'yuniorPro',
    'Dosen Vokasi dan Software Architect berfokus pada Cross-Platform Mobile Engineering (Flutter), Robotics, IoT, dan AI Computer Vision.',
    TRUE
),
(
    'lecturer-002',
    'Dr. Eng. Ahmad Subagja, M.T.',
    'ahmad.subagja@univ.ac.id',
    '0015068202',
    'Politeknik Pertanian Negeri Samarinda',
    'Teknologi Pertanian',
    'Teknologi Rekayasa Perangkat Lunak',
    'Lektor Kepala',
    'executive_modern',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
    'https://images.unsplash.com/photo-1592280771190-3e2e4d571952?w=200',
    NULL,
    '55201',
    'seniorPro',
    'Peneliti Utama Smart Precision Agriculture & Autonomous Drone Systems.',
    TRUE
),
(
    'lecturer-003',
    'Siti Rahmawati, S.Kom., M.Cs.',
    'siti.rahmawati@univ.ac.id',
    '0023049103',
    'Politeknik Pertanian Negeri Samarinda',
    'Teknologi Pertanian',
    'Teknologi Rekayasa Perangkat Lunak',
    'Lektor',
    'classic_academic',
    'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400',
    'https://images.unsplash.com/photo-1592280771190-3e2e4d571952?w=200',
    NULL,
    '55201',
    'gratis',
    'Pengampu Mata Kuliah Rekayasa Perangkat Lunak & Basis Data Terdistribusi.',
    FALSE
),
(
    'lecturer-004',
    'Budi Pratama, M.T.',
    'budi.pratama@univ.ac.id',
    '0008118804',
    'Politeknik Pertanian Negeri Samarinda',
    'Teknologi Pertanian',
    'Teknologi Rekayasa Perangkat Lunak',
    'Lektor',
    'cyber_dark',
    NULL,
    'https://images.unsplash.com/photo-1592280771190-3e2e4d571952?w=200',
    NULL,
    '55201',
    'yuniorPro',
    'Spesialis Embedded System, LoRaWAN Gateway, dan Wireless Sensor Networks.',
    TRUE
),
(
    'lecturer-005',
    'Dr. Ir. Dian Kusuma, M.Sc.',
    'dian.kusuma@univ.ac.id',
    '0019027505',
    'Politeknik Pertanian Negeri Samarinda',
    'Teknologi Pertanian',
    'Teknologi Rekayasa Perangkat Lunak',
    'Guru Besar',
    'executive_modern',
    NULL,
    'https://images.unsplash.com/photo-1592280771190-3e2e4d571952?w=200',
    NULL,
    '55201',
    'seniorPro',
    'Pakar Kecerdasan Buatan dan Bioinformatika Terapan Pertanian Tropis.',
    TRUE
)
ON CONFLICT (id) DO NOTHING;

-- 2. Seeder Tri Dharma Perguruan Tinggi
INSERT INTO tri_dharma_activities (
    id, user_id, nidn, category, title, description, year,
    organizer, is_synced_pddikti, proof_url, organizer_logo_url
) VALUES
(
    'td-001',
    'lecturer-001',
    '0012089401',
    'pendidikan',
    'Pemrograman Perangkat Bergerak Lanjut (Cross-Platform Flutter)',
    'Pengampu mata kuliah praktikum 3 SKS perancangan Clean Architecture dengan GetX.',
    2026,
    'Politeknik Pertanian Negeri Samarinda',
    TRUE,
    'https://siakad.politanisamarinda.ac.id/rps/flutter_advanced.pdf',
    NULL
),
(
    'td-002',
    'lecturer-001',
    '0012089401',
    'penelitian',
    'Autonomous Swarm Drone Architecture with Edge AI for Palm Oil Canopy Monitoring',
    'Publikasi internasional bereputasi terindeks Scopus Q2 pada IEEE Access.',
    2025,
    'IEEE Access (Scopus Q2)',
    TRUE,
    'https://doi.org/10.1109/ACCESS.2025.1098231',
    'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=200'
),
(
    'td-003',
    'lecturer-001',
    '0012089401',
    'pengabdian',
    'Digitalisasi POS Kasir Offline-First untuk UMKM Sentra Pertanian Desa Sukamaju',
    'Pelatihan dan implementasi sistem kasir POS gratis berbasis Flutter & SQLite.',
    2025,
    'LPPM Politani Samarinda (Hibah Pengabdian Kemdikbud)',
    TRUE,
    'https://lppm.politanisamarinda.ac.id/laporan/pkm-pos-2025.pdf',
    NULL
),
(
    'td-004',
    'lecturer-001',
    '0012089401',
    'penunjang',
    'Reviewer Ahli Jurnal Nasional Terakreditasi SINTA 2',
    'Mitra Bestari pada Jurnal Teknologi Informasi dan Rekayasa Komputer (JTIRK).',
    2026,
    'Kemdikbudristek DIKTI',
    FALSE,
    'https://sinta.kemdikbud.go.id/journals/profile/2026',
    NULL
),
(
    'td-005',
    'lecturer-002',
    '0015068202',
    'penelitian',
    'Carbon Footprint Emission Verification via LoRaWAN IoT Soil Probe Sensors',
    'Riset multi-tahun didanai oleh Matching Fund Kedaireka Kemdikbud.',
    2026,
    'Kedaireka Kemdikbudristek',
    TRUE,
    'https://kedaireka.id/proposal/veripalm-2026',
    'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=200'
)
ON CONFLICT (id) DO NOTHING;

-- 3. Seeder Gugus Tugas Akreditasi Prodi B2B
INSERT INTO prodi_taskforces (
    id, pddikti_code_prodi, study_program_name, faculty,
    university_name, coordinator_name, coordinator_email,
    active_until, max_lecturers
) VALUES (
    'tf-55201',
    '55201',
    'Teknologi Rekayasa Perangkat Lunak',
    'Teknologi Pertanian',
    'Politeknik Pertanian Negeri Samarinda',
    'Dr. Eng. Ahmad Subagja, M.T.',
    'kaprodi.trpl@politanisamarinda.ac.id',
    CURRENT_TIMESTAMP + INTERVAL '6 months',
    15
)
ON CONFLICT (pddikti_code_prodi) DO NOTHING;

-- 4. Seeder Transaksi Pembayaran QRIS & Audit Log Legal
INSERT INTO legal_audit_logs (
    id, transaction_id, terms_accepted_at, terms_version, user_ip_address, disclaimer_accepted
) VALUES (
    'audit-tx-001',
    'TX-1774200001',
    CURRENT_TIMESTAMP - INTERVAL '2 days',
    'v1.0-2026',
    '180.252.164.21',
    TRUE
)
ON CONFLICT (id) DO NOTHING;

INSERT INTO transactions (
    id, user_id, invoice_number, base_amount, unique_code,
    total_amount, status, payment_method, qr_payload, pricing_tier,
    pddikti_code_prodi, legal_audit_log_id, expires_at, settled_at
) VALUES (
    'TX-1774200001',
    'lecturer-001',
    'INV-20260921-001',
    49000.00,
    342,
    49342.00,
    'settled',
    'gopay_qris',
    '00020101021226580014ID.LINKAJA.WWW0118936009180000000001520458125303360540849342.005802ID5914PORTOFOLIO_PRO6007JAKARTA6304ABCD',
    'yuniorPro',
    '55201',
    'audit-tx-001',
    CURRENT_TIMESTAMP - INTERVAL '2 days' + INTERVAL '15 minutes',
    CURRENT_TIMESTAMP - INTERVAL '2 days' + INTERVAL '4 minutes'
)
ON CONFLICT (id) DO NOTHING;
