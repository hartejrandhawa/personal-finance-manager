enum CategoryType { expense, income, transfer }

class Category {
  final int? categoryId;
  final int? profileId;
  final String categoryName;
  final CategoryType categoryType;

  const Category({
    this.categoryId,
    this.profileId,
    required this.categoryName,
    this.categoryType = CategoryType.expense,
  });

  Category copyWith({
    int? categoryId,
    int? profileId,
    String? categoryName,
    CategoryType? categoryType,
  }) {
    return Category(
      categoryId: categoryId ?? this.categoryId,
      profileId: profileId ?? this.profileId,
      categoryName: categoryName ?? this.categoryName,
      categoryType: categoryType ?? this.categoryType,
    );
  }

  static CategoryType categoryTypeFromDb(String value) {
    switch (value) {
      case 'expense':
        return CategoryType.expense;
      case 'income':
        return CategoryType.income;
      case 'transfer':
        return CategoryType.transfer;
      default:
        throw ArgumentError('Unknown category_type: $value');
    }
  }

  static String categoryTypeToDb(CategoryType value) {
    switch (value) {
      case CategoryType.expense:
        return 'expense';
      case CategoryType.income:
        return 'income';
      case CategoryType.transfer:
        return 'transfer';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'category_id': categoryId,
      'profile_id': profileId,
      'category_name': categoryName,
      'category_type': categoryTypeToDb(categoryType),
    }..removeWhere((key, value) => value == null);
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      categoryId: map['category_id'] as int?,
      profileId: map['profile_id'] as int?,
      categoryName: map['category_name'] as String,
      categoryType: map['category_type'] != null
          ? categoryTypeFromDb(map['category_type'] as String)
          : CategoryType.expense,
    );
  }
}

