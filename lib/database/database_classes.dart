class Movie {
  final String name;
  final String description;
  final String director;
  final int year;
  final String pictureUrl;

  Movie({
    required this.name,
    required this.description,
    required this.director,
    required this.year,
    required this.pictureUrl,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    final releaseDate = json['release_date']?.toString() ?? '';
    final yearText = RegExp(r'\d{4}').firstMatch(releaseDate)?.group(0);
    if (yearText == null) {
      throw FormatException('Invalid movie release_date: $releaseDate');
    }

    return Movie(
      name: json['Mname'],
      description: json['description'],
      director: json['company'],
      year: int.parse(yearText),
      pictureUrl: json['picture'],
    );
  }
}
