/// State of a fake repository, kept separately for every demo account, so a
/// second account never sees the first one's data (NFR-5).
///
/// [accountId] returns the signed-in account. Without it (a repository used
/// on its own in a test) there is a single shared state.
class PerAccount<T> {
  PerAccount(this._create, {this.accountId});

  final T Function() _create;
  final String? Function()? accountId;
  final Map<String?, T> _states = {};

  /// The signed-in account's state, created on first use.
  T get current => _states.putIfAbsent(accountId?.call(), _create);

  /// Forgets the signed-in account's state.
  void clearCurrent() => _states.remove(accountId?.call());
}
