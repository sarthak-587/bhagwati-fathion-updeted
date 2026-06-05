class ProductionItem {
  int stitches;
  int frames;

  ProductionItem({
    required this.stitches,
    required this.frames,
  });

  factory ProductionItem.fromJson(Map<String, dynamic> json) {
    return ProductionItem(
      stitches: json['stitches'] as int? ?? 0,
      frames: json['frames'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stitches': stitches,
      'frames': frames,
    };
  }
}

class ProductionModel {
  final String id;
  final String date;
  final String operatorName;
  final String shift;
  final int brokenThread;
  final List<ProductionItem> production;
  final int totalStitches;
  final int totalFrames;
  final String remarks;
  final String createdAt;
  final String updatedAt;

  ProductionModel({
    required this.id,
    required this.date,
    required this.operatorName,
    required this.shift,
    required this.brokenThread,
    required this.production,
    required this.totalStitches,
    required this.totalFrames,
    required this.remarks,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductionModel.fromJson(Map<String, dynamic> json) {
    var list = json['production'] as List? ?? [];
    List<ProductionItem> productionList = list.map((i) => ProductionItem.fromJson(i)).toList();

    return ProductionModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      operatorName: json['operator_name']?.toString() ?? '',
      shift: json['shift']?.toString() ?? '',
      brokenThread: json['broken_thread'] as int? ?? 0,
      production: productionList,
      totalStitches: json['total_stitches'] as int? ?? 0,
      totalFrames: json['total_frames'] as int? ?? 0,
      remarks: json['remarks']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'operator_name': operatorName,
      'shift': shift,
      'broken_thread': brokenThread,
      'production': production.map((item) => item.toJson()).toList(),
      'total_stitches': totalStitches,
      'total_frames': totalFrames,
      'remarks': remarks,
    };
  }
}
