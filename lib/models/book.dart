class Book {
  const Book({
    this.id,
    required this.title,
    required this.author,
    required this.year,
    this.isRead = false,
  });

  /// Null until the server creates the book.
  final String? id;
  final String title;
  final String author;
  final int year;
  final bool isRead;

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id']?.toString(),
      title: json['title'] as String,
      author: json['author'] as String,
      year: json['year'] as int,
      isRead: json['isRead'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'author': author,
      'year': year,
      'isRead': isRead,
    };
  }
}
