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

class Books {
  final String name;
  final String description;
  final String author;
  final int year;
  final String pictureUrl;
  
  Books({
    required this.name,
    required this.description,
    required this.author,
    required this.year,
    required this.pictureUrl,
  });

  factory Books.fromJson(Map<String, dynamic> json) {
    final releaseDate = json['release_date']?.toString() ?? '';
    final yearText = RegExp(r'\d{4}').firstMatch(releaseDate)?.group(0);
    if (yearText == null) {
      throw FormatException('Invalid book release_date: $releaseDate');
    }

    return Books(
      name: json['Bname'],
      description: json['description'],
      author: json['author'],
      year: int.parse(yearText),
      pictureUrl: json['picture'],
    );
  }
}

class TVShow {
  final String name;
  final String description; 
  final String company;
  final int year;
  final String pictureUrl;

  TVShow({
    required this.name,
    required this.description,
    required this.company,
    required this.year,
    required this.pictureUrl,
  });

  factory TVShow.fromJson(Map<String, dynamic> json) {
    final releaseDate = json['release_date']?.toString() ?? '';
    final yearText = RegExp(r'\d{4}').firstMatch(releaseDate)?.group(0);
    if (yearText == null) {
      throw FormatException('Invalid TV show release_date: $releaseDate');
    }

    return TVShow(
      name: json['Tname'],
      description: json['description'],
      company: json['company'],
      year: int.parse(yearText),
      pictureUrl: json['picture'],
    );
  }
}