enum MediaCropRatio {
  ratio3x4,  // Pasfoto formal akademik / serdos (3:4)
  ratio1x1,  // Avatar / Logo bulat (1:1)
  ratioFree, // Banner / Sertifikat dokumen
}

class MediaStorageProvider {
  /// Simulasi upload berkas gambar atau dokumen
  Future<String> uploadMedia({
    required String fileName,
    required List<int> bytes,
    MediaCropRatio cropRatio = MediaCropRatio.ratio1x1,
  }) async {
    // Simulasi delay network/storage
    await Future.delayed(const Duration(milliseconds: 400));
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'https://storage.portofoliodosen.id/uploads/$timestamp-$fileName';
  }

  /// Helper penyesuaian dimensi cropping
  Map<String, double> getDimensions(MediaCropRatio ratio) {
    switch (ratio) {
      case MediaCropRatio.ratio3x4:
        return {'width': 300, 'height': 400};
      case MediaCropRatio.ratio1x1:
        return {'width': 400, 'height': 400};
      case MediaCropRatio.ratioFree:
        return {'width': 800, 'height': 600};
    }
  }
}
