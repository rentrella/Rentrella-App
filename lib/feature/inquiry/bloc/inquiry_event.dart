part of 'inquiry_bloc.dart';

sealed class InquiryEvent extends Equatable {
  const InquiryEvent();

  @override
  List<Object?> get props => [];
}

final class InquiryTypeChanged extends InquiryEvent {
  const InquiryTypeChanged(this.type);

  final InquiryType type;

  @override
  List<Object?> get props => [type];
}

final class InquiryContentChanged extends InquiryEvent {
  const InquiryContentChanged(this.content);

  final String content;

  @override
  List<Object?> get props => [content];
}

final class InquirySubmitted extends InquiryEvent {
  const InquirySubmitted();
}
