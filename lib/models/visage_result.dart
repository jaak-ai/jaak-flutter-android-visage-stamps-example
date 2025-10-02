class VisageResult {
  final int typeProcess;
  final String? videoUri;

  VisageResult({
    required this.typeProcess,
    this.videoUri,
  });

  factory VisageResult.fromMap(Map<String, dynamic> map) {
    return VisageResult(
      typeProcess: int.parse(map['typeProcess'] ?? '0'),
      videoUri: map['videoUri'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'typeProcess': typeProcess.toString(),
      'videoUri': videoUri,
    };
  }

  @override
  String toString() {
    return 'VisageResult(typeProcess: $typeProcess, videoUri: $videoUri)';
  }
}
