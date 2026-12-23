import 'package:flutter_test_api/utils/text_folding.dart';

const _maxLength = 50;
final _separators = RegExp('[^a-z0-9]+');
final _edges = RegExp(r'^_|_$');
final _validStart = RegExp('^[a-z].');

String roleCodeFrom(String name) {
  final words = foldDiacritics(
    name,
  ).replaceAll(_separators, '_').replaceAll(_edges, '');
  final code = _validStart.hasMatch(words) ? words : 'vai_tro_$words';
  return code.length > _maxLength ? code.substring(0, _maxLength) : code;
}
