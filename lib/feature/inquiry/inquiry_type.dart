/// 문의 유형
enum InquiryType {
  rental(value: 'RENTAL', label: '대여·반납'),
  umbrella(value: 'UMBRELLA', label: '우산 상태'),
  account(value: 'ACCOUNT', label: '계정'),
  etc(value: 'ETC', label: '기타');

  const InquiryType({required this.value, required this.label});

  final String value;
  final String label;
}
