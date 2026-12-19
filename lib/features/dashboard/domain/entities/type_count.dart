import 'package:equatable/equatable.dart';

class TypeCount extends Equatable {
  const TypeCount({required this.type, required this.count});

  final String type;
  final int count;

  @override
  List<Object?> get props => [type, count];
}
