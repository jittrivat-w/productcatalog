import 'package:equatable/equatable.dart';

class ReviewModel extends Equatable {
  const ReviewModel({
    required this.rating,
    required this.comment,
    required this.date,
    required this.reviewerName,
  });

  final int rating;
  final String comment;
  final DateTime? date;
  final String reviewerName;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? ''),
      reviewerName: json['reviewerName'] as String? ?? 'Anonymous',
    );
  }

  @override
  List<Object?> get props => [rating, comment, date, reviewerName];
}
