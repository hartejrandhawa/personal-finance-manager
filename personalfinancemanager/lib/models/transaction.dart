enum TransactionType { debit, credit, withdrawal, deposit, transfer }

enum TransactionSourceType { statement, receipt, manual, cash }

class TransactionModel {
  final int? transactionId;
  final int accountId;
  final DateTime transactionDate;
  final String transactionName;
  /// Always positive. Direction is given by [transactionType].
  final double amount;
  final TransactionType transactionType;
  final int? categoryId;
  final String? categoryName;
  final String? description;
  final TransactionSourceType? sourceType;
  final bool isInterAccount;
  final int? linkedTransactionId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TransactionModel({
    this.transactionId,
    required this.accountId,
    required this.transactionDate,
    required this.transactionName,
    required this.amount,
    required this.transactionType,
    this.categoryId,
    this.categoryName,
    this.description,
    this.sourceType,
    this.isInterAccount = false,
    this.linkedTransactionId,
    this.createdAt,
    this.updatedAt,
  });

  TransactionModel copyWith({
    int? transactionId,
    int? accountId,
    DateTime? transactionDate,
    String? transactionName,
    double? amount,
    TransactionType? transactionType,
    int? categoryId,
    String? categoryName,
    String? description,
    TransactionSourceType? sourceType,
    bool? isInterAccount,
    int? linkedTransactionId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      transactionId: transactionId ?? this.transactionId,
      accountId: accountId ?? this.accountId,
      transactionDate: transactionDate ?? this.transactionDate,
      transactionName: transactionName ?? this.transactionName,
      amount: amount ?? this.amount,
      transactionType: transactionType ?? this.transactionType,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      description: description ?? this.description,
      sourceType: sourceType ?? this.sourceType,
      isInterAccount: isInterAccount ?? this.isInterAccount,
      linkedTransactionId: linkedTransactionId ?? this.linkedTransactionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get displayType {
    switch (transactionType) {
      case TransactionType.debit:
        return 'Expense';
      case TransactionType.credit:
        return 'Income';
      case TransactionType.withdrawal:
        return 'Withdrawal';
      case TransactionType.deposit:
        return 'Deposit';
      case TransactionType.transfer:
        return 'Transfer';
    }
  }

  String get displayCategory => categoryName ?? 'Uncategorized';

  static TransactionType transactionTypeFromDb(String value) {
    switch (value) {
      case 'debit':
        return TransactionType.debit;
      case 'credit':
        return TransactionType.credit;
      case 'withdrawal':
        return TransactionType.withdrawal;
      case 'deposit':
        return TransactionType.deposit;
      case 'transfer':
        return TransactionType.transfer;
      default:
        throw ArgumentError('Unknown transaction_type: $value');
    }
  }

  static String transactionTypeToDb(TransactionType value) {
    switch (value) {
      case TransactionType.debit:
        return 'debit';
      case TransactionType.credit:
        return 'credit';
      case TransactionType.withdrawal:
        return 'withdrawal';
      case TransactionType.deposit:
        return 'deposit';
      case TransactionType.transfer:
        return 'transfer';
    }
  }

  static TransactionSourceType sourceTypeFromDb(String value) {
    switch (value) {
      case 'statement':
        return TransactionSourceType.statement;
      case 'receipt':
        return TransactionSourceType.receipt;
      case 'manual':
        return TransactionSourceType.manual;
      case 'cash':
        return TransactionSourceType.cash;
      default:
        throw ArgumentError('Unknown source_type: $value');
    }
  }

  static String sourceTypeToDb(TransactionSourceType value) {
    switch (value) {
      case TransactionSourceType.statement:
        return 'statement';
      case TransactionSourceType.receipt:
        return 'receipt';
      case TransactionSourceType.manual:
        return 'manual';
      case TransactionSourceType.cash:
        return 'cash';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'transaction_id': transactionId,
      'account_id': accountId,
      'transaction_date': transactionDate.toIso8601String(),
      'transaction_name': transactionName,
      'amount': amount,
      'transaction_type': transactionTypeToDb(transactionType),
      'category_id': categoryId,
      'description': description,
      'source_type': sourceType != null ? sourceTypeToDb(sourceType!) : null,
      'is_inter_account': isInterAccount,
      'linked_transaction_id': linkedTransactionId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    }..removeWhere((key, value) => value == null);
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      transactionId: map['transaction_id'] as int?,
      accountId: map['account_id'] as int,
      transactionDate: DateTime.parse(map['transaction_date'] as String),
      transactionName: map['transaction_name'] as String,
      amount: (map['amount'] as num).toDouble(),
      transactionType: transactionTypeFromDb(map['transaction_type'] as String),
      categoryId: map['category_id'] as int?,
      description: map['description'] as String?,
      sourceType: map['source_type'] != null
          ? sourceTypeFromDb(map['source_type'] as String)
          : null,
      isInterAccount: (map['is_inter_account'] as bool?) ?? false,
      linkedTransactionId: map['linked_transaction_id'] as int?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }
}
