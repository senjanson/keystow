import 'package:drift/drift.dart';

/// 分类表
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text().nullable()();
  IntColumn get colorValue => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get parentId => text().nullable().references(Categories, #id)();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 密码条目类型
class VaultItemTypes {
  static const int login = 0;
  static const int card = 1;
  static const int identity = 2;
  static const int secureNote = 3;
}

/// 密码条目表
class VaultItems extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  IntColumn get type =>
      integer().withDefault(const Constant(VaultItemTypes.login))();
  TextColumn get title => text()();

  /// 明文摘要（用于列表展示，如用户名）
  TextColumn get subtitle => text().nullable()();

  IntColumn get isFavorite => integer().withDefault(const Constant(0))();

  /// AES-256-GCM 加密的 JSON 字段
  TextColumn get encryptedData => text()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get lastUsedAt => integer().nullable()();
  IntColumn get useCount => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// 软删除时间戳（ms），null 表示未删除，非 null 表示在废纸篓中
  IntColumn get deletedAt => integer().nullable()();

  /// 图标类型：0=自动(按条目类型), 1=内置品牌, 2=自定义图片
  IntColumn get iconType => integer().withDefault(const Constant(0))();

  /// 图标值：内置品牌名称（如 "google"）或自定义图片文件名（如 "uuid.png"）
  TextColumn get iconValue => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 应用设置表（key-value）
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
