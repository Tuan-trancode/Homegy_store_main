final _foldings = {
  'a': RegExp('[àáạảãâầấậẩẫăằắặẳẵ]'),
  'd': RegExp('đ'),
  'e': RegExp('[èéẹẻẽêềếệểễ]'),
  'i': RegExp('[ìíịỉĩ]'),
  'o': RegExp('[òóọỏõôồốộổỗơờớợởỡ]'),
  'u': RegExp('[ùúụủũưừứựửữ]'),
  'y': RegExp('[ỳýỵỷỹ]'),
  '': RegExp('[\u0300-\u036f]'),
};

String foldDiacritics(String text) => _foldings.entries.fold(
  text.toLowerCase(),
  (folded, folding) => folded.replaceAll(folding.value, folding.key),
);
