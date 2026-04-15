enum RoleId {
  angel('angel'),
  chaplin('chaplin'),
  citizen('citizen'),
  detective('detective'),
  doctor('doctor'),
  doctorLecto('doctorLecto'),
  general('general'),
  godFather('godFather'),
  hardHealth('hardHealth'),
  joker('joker'),
  mafia('mafia'),
  moreno('moreno'),
  negotiator('negotiator'),
  priest('priest'),
  silencer('silencer'),
  sniper('sniper'),
  terrorist('terrorist'),
  wizard('wizard'),
  citizenKane('citizenKane');

  const RoleId(this.value);

  final String value;

  static RoleId fromValue(String value) {
    return RoleId.values.firstWhere(
      (item) => item.value == value,
      orElse: () => RoleId.citizen,
    );
  }
}

