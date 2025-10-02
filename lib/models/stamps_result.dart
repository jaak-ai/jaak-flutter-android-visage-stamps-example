class StampsResult {
  final int typeProcess;
  final String? frontOriginalUri;
  final String? frontCropUri;
  final String? backOriginalUri;
  final String? backCropUri;

  StampsResult({
    required this.typeProcess,
    this.frontOriginalUri,
    this.frontCropUri,
    this.backOriginalUri,
    this.backCropUri,
  });

  factory StampsResult.fromMap(Map<String, dynamic> map) {
    return StampsResult(
      typeProcess: int.parse(map['typeProcess'] ?? '0'),
      frontOriginalUri: map['frontOriginalUri'],
      frontCropUri: map['frontCropUri'],
      backOriginalUri: map['backOriginalUri'],
      backCropUri: map['backCropUri'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'typeProcess': typeProcess.toString(),
      'frontOriginalUri': frontOriginalUri,
      'frontCropUri': frontCropUri,
      'backOriginalUri': backOriginalUri,
      'backCropUri': backCropUri,
    };
  }

  @override
  String toString() {
    return 'StampsResult(typeProcess: $typeProcess, frontCropUri: $frontCropUri, backCropUri: $backCropUri)';
  }
}
