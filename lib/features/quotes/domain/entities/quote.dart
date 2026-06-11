import 'package:equatable/equatable.dart';

class Quote extends Equatable {
  const Quote({
    required this.id,
    required this.text,
    required this.author,
    required this.category,
  });

  final int id;
  final String text;
  final String author;
  final String category;

  @override
  List<Object?> get props => [id, text, author, category];
}
