/// "Did you know" tips shown while the Gmail scan runs.
/// TODO: move to the config API so they can change without a release.
class CardTips {
  static const all = [
    (
      'Up to 50 days of free credit',
      'Spend right after your statement date and pay the full bill by the '
          'due date. You pay zero interest.',
    ),
    (
      'Pay in full, every month',
      'Paying only the minimum due adds interest of up to 3.5% a month on '
          'the rest. Rewards never cover that.',
    ),
    (
      'Rewards differ by store',
      'The same card can give 5% on one app and 1% on another. That is why '
          'we check every bill.',
    ),
    (
      'Your friends’ cards count',
      'If a friend at the table has a better card for the bill, they pay '
          'and you split. Everyone earns more.',
    ),
    (
      'Watch the monthly caps',
      'Many cashback cards stop paying after a monthly limit. Past it, '
          'another card is better.',
    ),
    (
      'Fuel and rent are often excluded',
      'Most cards give no rewards on fuel, rent or wallet loads. Check '
          'before you pay.',
    ),
    (
      'Keep usage under 30%',
      'Using less than 30% of your credit limit helps your credit score.',
    ),
    (
      'Lounge access needs a spend',
      'Many cards now unlock free airport lounge visits only after a '
          'minimum spend each quarter.',
    ),
    (
      'Points can expire',
      'Reward points on some cards expire in 2 to 3 years. Redeem them '
          'before they do.',
    ),
  ];
}
