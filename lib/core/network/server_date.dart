/// 서버 시각 문자열을 기기 현지 시각으로 바꾼다. 값이 없거나 형식이 틀리면 null.
///
/// 서버는 UTC로 돌면서 대부분의 시각(`LocalDateTime`)을 시간대 표시 없이 보낸다.
/// 표시가 없으면 UTC로 읽는다. `Z`나 `+09:00`이 붙어 있으면 그 시간대를 따른다.
DateTime? parseServerDate(Object? value) {
  if (value is! String) return null;
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return null;
  if (parsed.isUtc) return parsed.toLocal();
  return DateTime.utc(
    parsed.year,
    parsed.month,
    parsed.day,
    parsed.hour,
    parsed.minute,
    parsed.second,
    parsed.millisecond,
    parsed.microsecond,
  ).toLocal();
}
