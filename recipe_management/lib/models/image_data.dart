class ImageData {
  final int? id;
  final String? name;
  final String? data;

  ImageData({this.id, this.name, this.data});

  factory ImageData.fromJson(Map<String, dynamic> json) {
    return ImageData(id: json['id'], name: json['name'], data: json['data']);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id ?? 0, // Default to 0 for new images
      'name': name ?? 'Generated Image', // Default name if null
      'data': data,
    };
  }
}
