import 'package:equatable/equatable.dart';

class QuoteCategory extends Equatable {
  const QuoteCategory({required this.name});

  final String name;

  @override
  List<Object?> get props => [name];
}
