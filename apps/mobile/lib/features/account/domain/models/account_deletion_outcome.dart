sealed class AccountDeletionOutcome {
  const AccountDeletionOutcome();
}

/// `202`: every device is signed out; the sign-in screen shows a notice.
class AccountDeletionRequested extends AccountDeletionOutcome {
  const AccountDeletionRequested();
}

/// `403 RECENT_SIGN_IN_REQUIRED`: the player must sign in again first (DEC-50).
class ReauthenticationRequired extends AccountDeletionOutcome {
  const ReauthenticationRequired();
}

/// The player closed the provider's sign-in. Nothing changed.
class ReauthenticationCancelled extends AccountDeletionOutcome {
  const ReauthenticationCancelled();
}

/// The re-authentication was another account: nothing was deleted, the current session stays.
class ReauthenticatedAsDifferentAccount extends AccountDeletionOutcome {
  const ReauthenticatedAsDifferentAccount();
}
