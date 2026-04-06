enum ActionType {
  none('none'),
  investigate('investigate'),
  health('health'),
  shot('shot'),
  block('block'),
  silence('silence'),
  recruit('recruit'),
  slaughter('slaughter'),
  giveItem('giveItem'),
  riskWake('riskWake'),
  buffOrCleanse('buffOrCleanse'),
  reviveVotedOut('reviveVotedOut'),
  revengeOnVoteOut('revengeOnVoteOut'),
  armor('armor'),
  alwaysNegative('alwaysNegative'),
  nightImmunityTriggered('nightImmunityTriggered');

  const ActionType(this.value);

  final String value;

  static ActionType fromValue(String value) {
    return ActionType.values.firstWhere(
      (item) => item.value == value,
      orElse: () => ActionType.none,
    );
  }
}
