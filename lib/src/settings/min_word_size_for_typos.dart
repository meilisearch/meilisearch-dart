class MinWordSizeForTypos {
  ///Customize the minimum size for a word to tolerate 1 typo.
  int? oneTypo;

  ///Customize the minimum size for a word to tolerate 2 typo.
  int? twoTypos;

  MinWordSizeForTypos({
    this.oneTypo,
    this.twoTypos,
  });

  Map<String, dynamic> toMap() {
    return {
      if (oneTypo != null) 'oneTypo': oneTypo,
      if (twoTypos != null) 'twoTypos': twoTypos,
    };
  }

  factory MinWordSizeForTypos.fromMap(Map<String, dynamic> map) {
    return MinWordSizeForTypos(
      oneTypo: map['oneTypo'] as int?,
      twoTypos: map['twoTypos'] as int?,
    );
  }
}
