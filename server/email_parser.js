/**
 * Node.js Service: Email Mutation & QRIS Payment Parser
 * Portofolio Dosen Platform (Zero-Fee Unique Code Engine)
 * 
 * Mendeteksi notifikasi mutasi masuk dari BCA, Mandiri, BRI, atau GoPay QRIS.
 * Melakukan ekstraksi nominal + 3 digit kode unik (misal: Rp 49.342 -> nominal 49000 + unik 342).
 */

const fs = require('fs');
const path = require('path');

class EmailMutationParser {
  constructor(options = {}) {
    this.logger = options.logger || console;
  }

  /**
   * Parse teks email mentah atau payload webhook notifikasi mutasi
   * @param {string} rawBody Konten email masuk
   * @returns {{ parsed: boolean, amount?: number, uniqueCode?: number, senderName?: string, rawDate?: string }}
   */
  parseIncomingNotification(rawBody) {
    if (!rawBody || typeof rawBody !== 'string') {
      return { parsed: false, error: 'Empty or invalid email payload' };
    }

    // Pola Regex Deteksi Nominal Rupiah (misal: "Rp 49.342", "IDR 49,342.00", "Rp49.342")
    const rupiahPattern = /(?:Rp|IDR)\.?\s*([\d\.,]+)/i;
    const match = rawBody.match(rupiahPattern);

    if (!match) {
      return { parsed: false, error: 'No transaction amount found in message' };
    }

    // Normalisasi angka (hapus titik pemisah ribuan)
    const rawNumberStr = match[1].replace(/\./g, '').replace(/,/g, '.');
    const totalAmount = parseFloat(rawNumberStr);

    if (isNaN(totalAmount) || totalAmount <= 0) {
      return { parsed: false, error: 'Failed to parse numeric total amount' };
    }

    // Ekstraksi 3 digit terakhir sebagai kode unik
    const uniqueCode = Math.floor(totalAmount) % 1000;
    const baseAmount = Math.floor(totalAmount) - uniqueCode;

    // Deteksi tanggal & pengirim jika ada
    const senderMatch = rawBody.match(/(?:DARI|FROM|Diterima dari)\s*:\s*([^\n\r]+)/i);
    const senderName = senderMatch ? senderMatch[1].trim() : 'Unknown Sender';

    this.logger.log(`[EmailMutationParser] Berhasil parse mutasi: Total=Rp ${totalAmount}, Base=Rp ${baseAmount}, Unik=${uniqueCode}`);

    return {
      parsed: true,
      totalAmount,
      baseAmount,
      uniqueCode,
      senderName,
      parsedAt: new Date().toISOString()
    };
  }

  /**
   * Render template invoice HTML untuk konfirmasi pembayaran
   */
  renderInvoiceEmail(data) {
    const templatePath = path.join(__dirname, 'templates', 'invoice_email.html');
    if (!fs.existsSync(templatePath)) {
      throw new Error(`Template not found: ${templatePath}`);
    }

    let template = fs.readFileSync(templatePath, 'utf8');
    const replacements = {
      '{{INVOICE_NUMBER}}': data.invoiceNumber || 'INV-000000',
      '{{LECTURER_NAME}}': data.lecturerName || 'Dosen Indonesia',
      '{{NIDN}}': data.nidn || '-',
      '{{TIER_NAME}}': data.tierName || 'Yunior Pro',
      '{{BASE_AMOUNT}}': new Intl.NumberFormat('id-ID').format(data.baseAmount || 49000),
      '{{UNIQUE_CODE}}': data.uniqueCode || '000',
      '{{TOTAL_AMOUNT}}': new Intl.NumberFormat('id-ID').format(data.totalAmount || 49000),
      '{{SETTLED_DATE}}': data.settledDate || new Date().toLocaleDateString('id-ID'),
      '{{PORTFOLIO_URL}}': data.portfolioUrl || 'https://auliasabril.com'
    };

    for (const [key, value] of Object.entries(replacements)) {
      template = template.replaceAll(key, String(value));
    }

    return template;
  }
}

module.exports = { EmailMutationParser };

// Contoh CLI Run jika dipanggil langsung
if (require.main === module) {
  const parser = new EmailMutationParser();
  const sampleEmail = `
    BANK TRANSFER NOTIFICATION
    Tanggal: 21/09/2026 17:30:15
    Diterima dari: Aulia Sabril
    Jumlah: Rp 49.342,00
    Keterangan: Portofolio Dosen Pro
    Status: Transaksi Sukses
  `;

  const res = parser.parseIncomingNotification(sampleEmail);
  console.log('Result:', res);
}
