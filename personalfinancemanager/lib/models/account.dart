enum AccountType { debit, credit, cash }

class Account {
  final int? accountId;
  final int profileId;
  final String accountName;
  final AccountType accountType;
  final String? accountNumberLast4;
  final double currentBalance;
  final DateTime? createdAt;
  final bool isActive;

  const Account({
    this.accountId,
    required this.profileId,
    required this.accountName,
    required this.accountType,
    this.accountNumberLast4,
    required this.currentBalance,
    this.createdAt,
    this.isActive = true,
  });

  Account copyWith({
    int? accountId,
    int? profileId,
    String? accountName,
    AccountType? accountType,
    String? accountNumberLast4,
    double? currentBalance,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Account(
      accountId: accountId ?? this.accountId,
      profileId: profileId ?? this.profileId,
      accountName: accountName ?? this.accountName,
      accountType: accountType ?? this.accountType,
      accountNumberLast4: accountNumberLast4 ?? this.accountNumberLast4,
      currentBalance: currentBalance ?? this.currentBalance,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  static AccountType accountTypeFromDb(String value) {
    switch (value) {
      case 'debit':
        return AccountType.debit;
      case 'credit':
        return AccountType.credit;
      case 'cash':
        return AccountType.cash;
      default:
        throw ArgumentError('Unknown account_type: $value');
    }
  }

  static String accountTypeToDb(AccountType value) {
    switch (value) {
      case AccountType.debit:
        return 'debit';
      case AccountType.credit:
        return 'credit';
      case AccountType.cash:
        return 'cash';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'account_id': accountId,
      'profile_id': profileId,
      'account_name': accountName,
      'account_type': accountTypeToDb(accountType),
      'account_number_last4': accountNumberLast4,
      'current_balance': currentBalance,
      'created_at': createdAt?.toIso8601String(),
      'is_active': isActive,
    }..removeWhere((key, value) => value == null);
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      accountId: map['account_id'] as int?,
      profileId: map['profile_id'] as int,
      accountName: map['account_name'] as String,
      accountType: accountTypeFromDb(map['account_type'] as String),
      accountNumberLast4: map['account_number_last4'] as String?,
      currentBalance: (map['current_balance'] as num).toDouble(),
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      isActive: (map['is_active'] as bool?) ?? true,
    );
  }
}

