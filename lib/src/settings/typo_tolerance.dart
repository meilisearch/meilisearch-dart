import 'min_word_size_for_typos.dart';

class TypoTolerance {
  ///Enable the typo tolerance feature.
  bool? enabled;

  ///Disable the typo tolerance feature on the specified attributes.
  List<String>? disableOnAttributes;

  ///Disable the typo tolerance feature for a set of query terms given for a search query.
  List<String>? disableOnWords;

  ///Disable the typo tolerance feature on numbers.
  bool? disableOnNumbers;

  ///Customize the minimum size for a typo in a word
  MinWordSizeForTypos? minWordSizeForTypos;

  TypoTolerance({
    this.enabled,
    this.disableOnAttributes,
    this.disableOnWords,
    this.disableOnNumbers,
    this.minWordSizeForTypos,
  });

  // Unset fields are not sent: the update is a PATCH, so they keep their current value.
  Map<String, dynamic> toMap() {
    return {
      if (enabled != null) 'enabled': enabled,
      if (disableOnAttributes != null)
        'disableOnAttributes': disableOnAttributes,
      if (disableOnWords != null) 'disableOnWords': disableOnWords,
      if (disableOnNumbers != null) 'disableOnNumbers': disableOnNumbers,
      if (minWordSizeForTypos != null)
        'minWordSizeForTypos': minWordSizeForTypos?.toMap(),
    };
  }

  factory TypoTolerance.fromMap(Map<String, dynamic> map) {
    final minWordSizeForTypos = map['minWordSizeForTypos'];
    return TypoTolerance(
      enabled: map['enabled'] as bool?,
      disableOnAttributes:
          (map['disableOnAttributes'] as List?)?.cast<String>(),
      disableOnWords: (map['disableOnWords'] as List?)?.cast<String>(),
      disableOnNumbers: map['disableOnNumbers'] as bool?,
      minWordSizeForTypos: minWordSizeForTypos is Map<String, Object?>
          ? MinWordSizeForTypos.fromMap(minWordSizeForTypos)
          : null,
    );
  }
}
