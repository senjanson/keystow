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

/// [SyncRecords.kind] 的取值
class SyncKinds {
  static const int item = 0;
  static const int category = 1;
  static const int conflict = 2;
}

/// 每条数据的同步版本。行由触发器维护（见 sync_triggers.dart），业务代码不用管。
///
/// 内容（标题、密码等）和状态（收藏、分类、废纸篓、排序）各有一个版本：一边改密码、
/// 另一边点收藏，两个改动都能保留，不算冲突。
///
/// 数据被彻底删除后这一行还在，[deleted] 为 1，用来告诉其他设备“已经删了”。
/// 只有随机 ID，没有任何内容。
class SyncRecords extends Table {
  IntColumn get kind => integer()();
  TextColumn get id => text()();

  /// 内容的版本向量，JSON：{设备标识: 次数}
  TextColumn get contentVersion => text().withDefault(const Constant('{}'))();

  /// 状态的版本向量
  TextColumn get metaVersion => text().withDefault(const Constant('{}'))();

  /// 上次盖版本号之后本机又改过：1 内容，2 状态，3 都改过
  IntColumn get dirty => integer().withDefault(const Constant(0))();
  IntColumn get deleted => integer().withDefault(const Constant(0))();

  /// 最后修改内容的设备，冲突页用来写“在 MacBook 上修改”
  TextColumn get editor => text().nullable()();

  @override
  Set<Column> get primaryKey => {kind, id};
}

/// 已配对的设备
class SyncPeers extends Table {
  /// 由公钥算出，见 DeviceIdentity
  TextColumn get deviceId => text()();
  TextColumn get name => text()();

  /// macos / ios / android / windows / linux
  TextColumn get platform => text()();
  BlobColumn get publicKey => blob()();
  IntColumn get pairedAt => integer()();
  IntColumn get lastSyncAt => integer().nullable()();

  /// 上次连上时的地址，系统找不到设备时直接试
  TextColumn get lastAddress => text().nullable()();

  @override
  Set<Column> get primaryKey => {deviceId};
}

/// 两边都改过时没被采用的那一份。它自己也会同步：在一台上选完，其他设备也跟着消失。
class SyncConflicts extends Table {
  /// 由条目 ID 和内容算出，两台设备各自合并也得到同一个
  TextColumn get id => text()();
  TextColumn get itemId => text()();

  /// 用 fieldKey 加密的整条内容
  TextColumn get encryptedData => text()();
  IntColumn get updatedAt => integer()();
  TextColumn get editor => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 第一次同步前的本机快照，7 天内可以撤销
class SyncSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get createdAt => integer()();
  TextColumn get peerId => text()();

  /// 用 fieldKey 加密的全部条目和分类
  TextColumn get encryptedData => text()();
}
