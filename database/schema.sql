-- =============================================================================
-- Schema Database: Platform Portofolio Dosen & Akreditasi Prodi B2B (PostGetX)
-- Engine: PostgreSQL 14+ / Compatible SQLite
-- =============================================================================

-- 1. Tabel Dosen (Lecturers)
CREATE TABLE IF NOT EXISTS lecturers (
    id VARCHAR(64) PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(128) NOT NULL UNIQUE,
    nidn VARCHAR(20) UNIQUE,
    university_name VARCHAR(255) NOT NULL,
    faculty VARCHAR(128) DEFAULT '',
    study_program VARCHAR(128) NOT NULL,
    academic_rank VARCHAR(64) NOT NULL,
    selected_template VARCHAR(64) DEFAULT 'cyber_dark',
    profile_photo_url TEXT,
    campus_logo_url TEXT,
    custom_brand_logo_url TEXT,
    pddikti_code_prodi VARCHAR(20),
    pricing_tier VARCHAR(32) DEFAULT 'yuniorPro',
    bio TEXT,
    is_pro BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_lecturers_nidn ON lecturers(nidn);
CREATE INDEX IF NOT EXISTS idx_lecturers_prodi ON lecturers(pddikti_code_prodi);

-- 2. Tabel Tri Dharma Perguruan Tinggi
CREATE TABLE IF NOT EXISTS tri_dharma_activities (
    id VARCHAR(64) PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL REFERENCES lecturers(id) ON DELETE CASCADE,
    nidn VARCHAR(20),
    category VARCHAR(32) NOT NULL CHECK (category IN ('pendidikan', 'penelitian', 'pengabdian', 'penunjang')),
    title VARCHAR(500) NOT NULL,
    description TEXT,
    year INT NOT NULL,
    organizer VARCHAR(255),
    is_synced_pddikti BOOLEAN DEFAULT FALSE,
    proof_url TEXT,
    organizer_logo_url TEXT,
    certificate_document_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_tri_dharma_user ON tri_dharma_activities(user_id);
CREATE INDEX IF NOT EXISTS idx_tri_dharma_category ON tri_dharma_activities(category);
CREATE INDEX IF NOT EXISTS idx_tri_dharma_year ON tri_dharma_activities(year);

-- 3. Tabel Log Audit Legalitas (Legal Audit Log)
CREATE TABLE IF NOT EXISTS legal_audit_logs (
    id VARCHAR(64) PRIMARY KEY,
    transaction_id VARCHAR(64) NOT NULL,
    terms_accepted_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    terms_version VARCHAR(32) NOT NULL DEFAULT 'v1.0-2026',
    user_ip_address VARCHAR(45) NOT NULL,
    disclaimer_accepted BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_legal_audit_tx ON legal_audit_logs(transaction_id);

-- 4. Tabel Transaksi & Pembayaran QRIS Zero-Fee
CREATE TABLE IF NOT EXISTS transactions (
    id VARCHAR(64) PRIMARY KEY,
    user_id VARCHAR(64) REFERENCES lecturers(id) ON DELETE SET NULL,
    invoice_number VARCHAR(64) NOT NULL UNIQUE,
    base_amount NUMERIC(12, 2) NOT NULL,
    unique_code INT NOT NULL,
    total_amount NUMERIC(12, 2) NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'settled', 'success', 'expired', 'failed')),
    payment_method VARCHAR(64) DEFAULT 'gopay_qris',
    qr_payload TEXT,
    pricing_tier VARCHAR(32) NOT NULL CHECK (pricing_tier IN ('gratis', 'yuniorPro', 'seniorPro', 'taskforceProdi3M', 'taskforceProdi6M')),
    pddikti_code_prodi VARCHAR(20),
    legal_audit_log_id VARCHAR(64) REFERENCES legal_audit_logs(id) ON DELETE SET NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    settled_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_transactions_invoice ON transactions(invoice_number);
CREATE INDEX IF NOT EXISTS idx_transactions_status ON transactions(status);
CREATE INDEX IF NOT EXISTS idx_transactions_unique_code ON transactions(unique_code, status);

-- 5. Tabel Gugus Tugas Akreditasi Prodi (B2B Taskforce)
CREATE TABLE IF NOT EXISTS prodi_taskforces (
    id VARCHAR(64) PRIMARY KEY,
    pddikti_code_prodi VARCHAR(20) NOT NULL UNIQUE,
    study_program_name VARCHAR(255) NOT NULL,
    faculty VARCHAR(128) NOT NULL,
    university_name VARCHAR(255) NOT NULL,
    coordinator_name VARCHAR(255) NOT NULL,
    coordinator_email VARCHAR(128) NOT NULL,
    active_until TIMESTAMP WITH TIME ZONE NOT NULL,
    max_lecturers INT DEFAULT 15,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
