class Photo {
  int id;
  String title;
  String? description;
  String imageUrl;  // tampil (Supabase / URL)
  String imagePath; // hapus file / path lokal
  DateTime createdAt;

  Photo({
    required this.id,
    required this.title,
    this.description,
    required this.imageUrl,
    required this.imagePath,
    required this.createdAt,
  });
}