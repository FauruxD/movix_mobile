class MovieFormData {
  const MovieFormData({
    required this.title,
    required this.description,
    required this.genre,
    required this.year,
    required this.videoPath,
    required this.posterPath,
    required this.rating,
    this.posterFilePath,
  });

  final String title;
  final String description;
  final String genre;
  final int year;
  final String videoPath;
  final String posterPath;
  final double rating;
  final String? posterFilePath;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'genre': genre,
      'year': year,
      'video_path': videoPath,
      'poster_path': posterPath,
      'rating': rating,
    };
  }
}

class UserFormData {
  const UserFormData({required this.email, required this.role, this.password});

  final String email;
  final String role;
  final String? password;

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'role': role,
      if (password != null && password!.isNotEmpty) 'password': password,
    };
  }
}
