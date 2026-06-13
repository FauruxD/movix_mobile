class MovieGenre {
  const MovieGenre({
    required this.slug,
    required this.name,
    required this.description,
    required this.imagePath,
    required this.total,
  });

  final String slug;
  final String name;
  final String description;
  final String imagePath;
  final int total;
}
