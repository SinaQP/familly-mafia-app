enum RoleFaction {
  city('city'),
  mafia('mafia'),
  independent('independent');

  const RoleFaction(this.value);

  final String value;

  static RoleFaction fromValue(String value) {
    return RoleFaction.values.firstWhere(
      (item) => item.value == value,
      orElse: () => RoleFaction.city,
    );
  }

  String get labelFa {
    switch (this) {
      case RoleFaction.city:
        return 'شهر';
      case RoleFaction.mafia:
        return 'مافیا';
      case RoleFaction.independent:
        return 'مستقل';
    }
  }
}
