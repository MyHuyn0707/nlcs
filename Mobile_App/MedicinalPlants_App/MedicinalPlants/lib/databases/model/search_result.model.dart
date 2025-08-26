class SearchResult {
  final String name;
  final String scientificName;
  final String description;
  final String medicalInfo;
  final String image;
  final String className;

  SearchResult({
    required this.name,
    required this.scientificName,
    required this.description,
    required this.medicalInfo,
    required this.image,
    required this.className,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      name: json['name'] ?? '',
      scientificName: json['scientificName'] ?? '',
      description: json['description'] ?? '',
      medicalInfo: json['medicalInfo'] ?? '',
      image: json['image'] ?? '',
      className: json['className'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'scientificName': scientificName,
      'description': description,
      'medicalInfo': medicalInfo,
      'image': image,
      'className': className,
    };
  }
}
