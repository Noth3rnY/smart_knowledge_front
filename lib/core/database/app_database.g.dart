// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _embeddingMeta = const VerificationMeta(
    'embedding',
  );
  @override
  late final GeneratedColumn<Uint8List> embedding = GeneratedColumn<Uint8List>(
    'embedding',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _embeddingBackendMeta = const VerificationMeta(
    'embeddingBackend',
  );
  @override
  late final GeneratedColumn<String> embeddingBackend = GeneratedColumn<String>(
    'embedding_backend',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    content,
    embedding,
    embeddingBackend,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Note> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('embedding')) {
      context.handle(
        _embeddingMeta,
        embedding.isAcceptableOrUnknown(data['embedding']!, _embeddingMeta),
      );
    }
    if (data.containsKey('embedding_backend')) {
      context.handle(
        _embeddingBackendMeta,
        embeddingBackend.isAcceptableOrUnknown(
          data['embedding_backend']!,
          _embeddingBackendMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      embedding: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}embedding'],
      ),
      embeddingBackend: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}embedding_backend'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Note extends DataClass implements Insertable<Note> {
  final int id;
  final String title;
  final String content;
  final Uint8List? embedding;
  final String? embeddingBackend;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Note({
    required this.id,
    required this.title,
    required this.content,
    this.embedding,
    this.embeddingBackend,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || embedding != null) {
      map['embedding'] = Variable<Uint8List>(embedding);
    }
    if (!nullToAbsent || embeddingBackend != null) {
      map['embedding_backend'] = Variable<String>(embeddingBackend);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      title: Value(title),
      content: Value(content),
      embedding: embedding == null && nullToAbsent
          ? const Value.absent()
          : Value(embedding),
      embeddingBackend: embeddingBackend == null && nullToAbsent
          ? const Value.absent()
          : Value(embeddingBackend),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Note.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      embedding: serializer.fromJson<Uint8List?>(json['embedding']),
      embeddingBackend: serializer.fromJson<String?>(json['embeddingBackend']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'embedding': serializer.toJson<Uint8List?>(embedding),
      'embeddingBackend': serializer.toJson<String?>(embeddingBackend),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Note copyWith({
    int? id,
    String? title,
    String? content,
    Value<Uint8List?> embedding = const Value.absent(),
    Value<String?> embeddingBackend = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Note(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    embedding: embedding.present ? embedding.value : this.embedding,
    embeddingBackend: embeddingBackend.present
        ? embeddingBackend.value
        : this.embeddingBackend,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      embedding: data.embedding.present ? data.embedding.value : this.embedding,
      embeddingBackend: data.embeddingBackend.present
          ? data.embeddingBackend.value
          : this.embeddingBackend,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('embedding: $embedding, ')
          ..write('embeddingBackend: $embeddingBackend, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    content,
    $driftBlobEquality.hash(embedding),
    embeddingBackend,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          $driftBlobEquality.equals(other.embedding, this.embedding) &&
          other.embeddingBackend == this.embeddingBackend &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> content;
  final Value<Uint8List?> embedding;
  final Value<String?> embeddingBackend;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.embedding = const Value.absent(),
    this.embeddingBackend = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  NotesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String content,
    this.embedding = const Value.absent(),
    this.embeddingBackend = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : title = Value(title),
       content = Value(content);
  static Insertable<Note> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<Uint8List>? embedding,
    Expression<String>? embeddingBackend,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (embedding != null) 'embedding': embedding,
      if (embeddingBackend != null) 'embedding_backend': embeddingBackend,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  NotesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? content,
    Value<Uint8List?>? embedding,
    Value<String?>? embeddingBackend,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      embedding: embedding ?? this.embedding,
      embeddingBackend: embeddingBackend ?? this.embeddingBackend,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (embedding.present) {
      map['embedding'] = Variable<Uint8List>(embedding.value);
    }
    if (embeddingBackend.present) {
      map['embedding_backend'] = Variable<String>(embeddingBackend.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('embedding: $embedding, ')
          ..write('embeddingBackend: $embeddingBackend, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, noteId, name, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final int id;
  final int noteId;
  final String name;
  final String source;
  const Tag({
    required this.id,
    required this.noteId,
    required this.name,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['note_id'] = Variable<int>(noteId);
    map['name'] = Variable<String>(name);
    map['source'] = Variable<String>(source);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      name: Value(name),
      source: Value(source),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<int>(json['id']),
      noteId: serializer.fromJson<int>(json['noteId']),
      name: serializer.fromJson<String>(json['name']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'noteId': serializer.toJson<int>(noteId),
      'name': serializer.toJson<String>(name),
      'source': serializer.toJson<String>(source),
    };
  }

  Tag copyWith({int? id, int? noteId, String? name, String? source}) => Tag(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    name: name ?? this.name,
    source: source ?? this.source,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      name: data.name.present ? data.name.value : this.name,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('name: $name, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, noteId, name, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.name == this.name &&
          other.source == this.source);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<int> id;
  final Value<int> noteId;
  final Value<String> name;
  final Value<String> source;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.name = const Value.absent(),
    this.source = const Value.absent(),
  });
  TagsCompanion.insert({
    this.id = const Value.absent(),
    required int noteId,
    required String name,
    this.source = const Value.absent(),
  }) : noteId = Value(noteId),
       name = Value(name);
  static Insertable<Tag> custom({
    Expression<int>? id,
    Expression<int>? noteId,
    Expression<String>? name,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (name != null) 'name': name,
      if (source != null) 'source': source,
    });
  }

  TagsCompanion copyWith({
    Value<int>? id,
    Value<int>? noteId,
    Value<String>? name,
    Value<String>? source,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      name: name ?? this.name,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('name: $name, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $FoldersTable extends Folders with TableInfo<$FoldersTable, Folder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#6366F1'),
  );
  static const VerificationMeta _iconNameMeta = const VerificationMeta(
    'iconName',
  );
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
    'icon_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('folder'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    colorHex,
    iconName,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Folder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('icon_name')) {
      context.handle(
        _iconNameMeta,
        iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Folder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Folder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      iconName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FoldersTable createAlias(String alias) {
    return $FoldersTable(attachedDatabase, alias);
  }
}

class Folder extends DataClass implements Insertable<Folder> {
  /// 文件夹自增主键。
  final int id;

  /// 文件夹名称（唯一、非空，1-50 字符）。
  final String name;

  /// 文件夹简介说明。
  final String description;

  /// 标识颜色（十六进制色值，如 #6366F1）。
  final String colorHex;

  /// 图标标识名（映射 Lucide 图标）。
  final String iconName;

  /// 排序权重（非负整数，值越小越靠前）。
  final int sortOrder;

  /// 创建时间。
  final DateTime createdAt;
  const Folder({
    required this.id,
    required this.name,
    required this.description,
    required this.colorHex,
    required this.iconName,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['color_hex'] = Variable<String>(colorHex);
    map['icon_name'] = Variable<String>(iconName);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FoldersCompanion toCompanion(bool nullToAbsent) {
    return FoldersCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      colorHex: Value(colorHex),
      iconName: Value(iconName),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory Folder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Folder(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      iconName: serializer.fromJson<String>(json['iconName']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'colorHex': serializer.toJson<String>(colorHex),
      'iconName': serializer.toJson<String>(iconName),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Folder copyWith({
    int? id,
    String? name,
    String? description,
    String? colorHex,
    String? iconName,
    int? sortOrder,
    DateTime? createdAt,
  }) => Folder(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    colorHex: colorHex ?? this.colorHex,
    iconName: iconName ?? this.iconName,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  Folder copyWithCompanion(FoldersCompanion data) {
    return Folder(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Folder(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('colorHex: $colorHex, ')
          ..write('iconName: $iconName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    colorHex,
    iconName,
    sortOrder,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Folder &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.colorHex == this.colorHex &&
          other.iconName == this.iconName &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class FoldersCompanion extends UpdateCompanion<Folder> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> colorHex;
  final Value<String> iconName;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  const FoldersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.iconName = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FoldersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.iconName = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Folder> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? colorHex,
    Expression<String>? iconName,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (colorHex != null) 'color_hex': colorHex,
      if (iconName != null) 'icon_name': iconName,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FoldersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? colorHex,
    Value<String>? iconName,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
  }) {
    return FoldersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoldersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('colorHex: $colorHex, ')
          ..write('iconName: $iconName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $NoteMarksTable extends NoteMarks
    with TableInfo<$NoteMarksTable, NoteMark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteMarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<int> folderId = GeneratedColumn<int>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES folders (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pinnedAtMeta = const VerificationMeta(
    'pinnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pinnedAt = GeneratedColumn<DateTime>(
    'pinned_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    noteId,
    folderId,
    isPinned,
    isFavorite,
    pinnedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteMark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('pinned_at')) {
      context.handle(
        _pinnedAtMeta,
        pinnedAt.isAcceptableOrUnknown(data['pinned_at']!, _pinnedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteMark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteMark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}folder_id'],
      ),
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      pinnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}pinned_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NoteMarksTable createAlias(String alias) {
    return $NoteMarksTable(attachedDatabase, alias);
  }
}

class NoteMark extends DataClass implements Insertable<NoteMark> {
  /// 自增主键。
  final int id;

  /// 关联笔记 ID（唯一外键，删除笔记时自动级联删除本记录）。
  final int noteId;

  /// 所属文件夹 ID（可空外键；删除文件夹时自动置空，不丢失笔记）。
  final int? folderId;

  /// 是否置顶显示在列表最上方。
  final bool isPinned;

  /// 是否加入收藏夹。
  final bool isFavorite;

  /// 置顶时间（用于多条置顶笔记按最新置顶排序，未置顶时为空）。
  final DateTime? pinnedAt;

  /// 标记更新时间。
  final DateTime updatedAt;
  const NoteMark({
    required this.id,
    required this.noteId,
    this.folderId,
    required this.isPinned,
    required this.isFavorite,
    this.pinnedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['note_id'] = Variable<int>(noteId);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<int>(folderId);
    }
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_favorite'] = Variable<bool>(isFavorite);
    if (!nullToAbsent || pinnedAt != null) {
      map['pinned_at'] = Variable<DateTime>(pinnedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NoteMarksCompanion toCompanion(bool nullToAbsent) {
    return NoteMarksCompanion(
      id: Value(id),
      noteId: Value(noteId),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      isPinned: Value(isPinned),
      isFavorite: Value(isFavorite),
      pinnedAt: pinnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pinnedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NoteMark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteMark(
      id: serializer.fromJson<int>(json['id']),
      noteId: serializer.fromJson<int>(json['noteId']),
      folderId: serializer.fromJson<int?>(json['folderId']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      pinnedAt: serializer.fromJson<DateTime?>(json['pinnedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'noteId': serializer.toJson<int>(noteId),
      'folderId': serializer.toJson<int?>(folderId),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'pinnedAt': serializer.toJson<DateTime?>(pinnedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NoteMark copyWith({
    int? id,
    int? noteId,
    Value<int?> folderId = const Value.absent(),
    bool? isPinned,
    bool? isFavorite,
    Value<DateTime?> pinnedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => NoteMark(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    folderId: folderId.present ? folderId.value : this.folderId,
    isPinned: isPinned ?? this.isPinned,
    isFavorite: isFavorite ?? this.isFavorite,
    pinnedAt: pinnedAt.present ? pinnedAt.value : this.pinnedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NoteMark copyWithCompanion(NoteMarksCompanion data) {
    return NoteMark(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      pinnedAt: data.pinnedAt.present ? data.pinnedAt.value : this.pinnedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteMark(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('folderId: $folderId, ')
          ..write('isPinned: $isPinned, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    folderId,
    isPinned,
    isFavorite,
    pinnedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteMark &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.folderId == this.folderId &&
          other.isPinned == this.isPinned &&
          other.isFavorite == this.isFavorite &&
          other.pinnedAt == this.pinnedAt &&
          other.updatedAt == this.updatedAt);
}

class NoteMarksCompanion extends UpdateCompanion<NoteMark> {
  final Value<int> id;
  final Value<int> noteId;
  final Value<int?> folderId;
  final Value<bool> isPinned;
  final Value<bool> isFavorite;
  final Value<DateTime?> pinnedAt;
  final Value<DateTime> updatedAt;
  const NoteMarksCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.folderId = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  NoteMarksCompanion.insert({
    this.id = const Value.absent(),
    required int noteId,
    this.folderId = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : noteId = Value(noteId);
  static Insertable<NoteMark> custom({
    Expression<int>? id,
    Expression<int>? noteId,
    Expression<int>? folderId,
    Expression<bool>? isPinned,
    Expression<bool>? isFavorite,
    Expression<DateTime>? pinnedAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (folderId != null) 'folder_id': folderId,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (pinnedAt != null) 'pinned_at': pinnedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  NoteMarksCompanion copyWith({
    Value<int>? id,
    Value<int>? noteId,
    Value<int?>? folderId,
    Value<bool>? isPinned,
    Value<bool>? isFavorite,
    Value<DateTime?>? pinnedAt,
    Value<DateTime>? updatedAt,
  }) {
    return NoteMarksCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      folderId: folderId ?? this.folderId,
      isPinned: isPinned ?? this.isPinned,
      isFavorite: isFavorite ?? this.isFavorite,
      pinnedAt: pinnedAt ?? this.pinnedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<int>(folderId.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (pinnedAt.present) {
      map['pinned_at'] = Variable<DateTime>(pinnedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteMarksCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('folderId: $folderId, ')
          ..write('isPinned: $isPinned, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TrashNotesTable extends TrashNotes
    with TableInfo<$TrashNotesTable, TrashNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrashNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _originalNoteIdMeta = const VerificationMeta(
    'originalNoteId',
  );
  @override
  late final GeneratedColumn<int> originalNoteId = GeneratedColumn<int>(
    'original_note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _embeddingMeta = const VerificationMeta(
    'embedding',
  );
  @override
  late final GeneratedColumn<Uint8List> embedding = GeneratedColumn<Uint8List>(
    'embedding',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _embeddingBackendMeta = const VerificationMeta(
    'embeddingBackend',
  );
  @override
  late final GeneratedColumn<String> embeddingBackend = GeneratedColumn<String>(
    'embedding_backend',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsSnapshotMeta = const VerificationMeta(
    'tagsSnapshot',
  );
  @override
  late final GeneratedColumn<String> tagsSnapshot = GeneratedColumn<String>(
    'tags_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _markSnapshotMeta = const VerificationMeta(
    'markSnapshot',
  );
  @override
  late final GeneratedColumn<String> markSnapshot = GeneratedColumn<String>(
    'mark_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalCreatedAtMeta = const VerificationMeta(
    'originalCreatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> originalCreatedAt =
      GeneratedColumn<DateTime>(
        'original_created_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _originalUpdatedAtMeta = const VerificationMeta(
    'originalUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> originalUpdatedAt =
      GeneratedColumn<DateTime>(
        'original_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _expireAtMeta = const VerificationMeta(
    'expireAt',
  );
  @override
  late final GeneratedColumn<DateTime> expireAt = GeneratedColumn<DateTime>(
    'expire_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    originalNoteId,
    title,
    content,
    embedding,
    embeddingBackend,
    tagsSnapshot,
    markSnapshot,
    originalCreatedAt,
    originalUpdatedAt,
    deletedAt,
    expireAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trash_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrashNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('original_note_id')) {
      context.handle(
        _originalNoteIdMeta,
        originalNoteId.isAcceptableOrUnknown(
          data['original_note_id']!,
          _originalNoteIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalNoteIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('embedding')) {
      context.handle(
        _embeddingMeta,
        embedding.isAcceptableOrUnknown(data['embedding']!, _embeddingMeta),
      );
    }
    if (data.containsKey('embedding_backend')) {
      context.handle(
        _embeddingBackendMeta,
        embeddingBackend.isAcceptableOrUnknown(
          data['embedding_backend']!,
          _embeddingBackendMeta,
        ),
      );
    }
    if (data.containsKey('tags_snapshot')) {
      context.handle(
        _tagsSnapshotMeta,
        tagsSnapshot.isAcceptableOrUnknown(
          data['tags_snapshot']!,
          _tagsSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('mark_snapshot')) {
      context.handle(
        _markSnapshotMeta,
        markSnapshot.isAcceptableOrUnknown(
          data['mark_snapshot']!,
          _markSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('original_created_at')) {
      context.handle(
        _originalCreatedAtMeta,
        originalCreatedAt.isAcceptableOrUnknown(
          data['original_created_at']!,
          _originalCreatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalCreatedAtMeta);
    }
    if (data.containsKey('original_updated_at')) {
      context.handle(
        _originalUpdatedAtMeta,
        originalUpdatedAt.isAcceptableOrUnknown(
          data['original_updated_at']!,
          _originalUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalUpdatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('expire_at')) {
      context.handle(
        _expireAtMeta,
        expireAt.isAcceptableOrUnknown(data['expire_at']!, _expireAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expireAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrashNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrashNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      originalNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_note_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      embedding: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}embedding'],
      ),
      embeddingBackend: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}embedding_backend'],
      ),
      tagsSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_snapshot'],
      )!,
      markSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mark_snapshot'],
      ),
      originalCreatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}original_created_at'],
      )!,
      originalUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}original_updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      )!,
      expireAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expire_at'],
      )!,
    );
  }

  @override
  $TrashNotesTable createAlias(String alias) {
    return $TrashNotesTable(attachedDatabase, alias);
  }
}

class TrashNote extends DataClass implements Insertable<TrashNote> {
  /// 回收站记录自增主键。
  final int id;

  /// 原笔记 ID（追溯用，不建外键因为原记录已移出 notes 表）。
  final int originalNoteId;

  /// 删除前笔记标题快照。
  final String title;

  /// 删除前笔记 Markdown 正文快照。
  final String content;

  /// 删除前语义嵌入向量 BLOB 快照（恢复后可立即继续语义检索）。
  final Uint8List? embedding;

  /// 删除前语义嵌入后端标识快照（litert / api）。
  final String? embeddingBackend;

  /// 删除前关联标签快照 JSON（包含 name 与 source，兼容纯字符串旧格式）。
  final String tagsSnapshot;

  /// 删除前笔记归属与标记快照 JSON（folderId / isPinned / isFavorite / pinnedAt）。
  final String? markSnapshot;

  /// 原笔记创建时间（恢复时原样还原，避免时间线错乱）。
  final DateTime originalCreatedAt;

  /// 原笔记最后编辑时间（恢复时原样还原，避免跳到「今天」分组）。
  final DateTime originalUpdatedAt;

  /// 移入回收站的时间。
  final DateTime deletedAt;

  /// 计划过期清理时间（默认移入后 30 天，必须晚于 deletedAt）。
  final DateTime expireAt;
  const TrashNote({
    required this.id,
    required this.originalNoteId,
    required this.title,
    required this.content,
    this.embedding,
    this.embeddingBackend,
    required this.tagsSnapshot,
    this.markSnapshot,
    required this.originalCreatedAt,
    required this.originalUpdatedAt,
    required this.deletedAt,
    required this.expireAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['original_note_id'] = Variable<int>(originalNoteId);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || embedding != null) {
      map['embedding'] = Variable<Uint8List>(embedding);
    }
    if (!nullToAbsent || embeddingBackend != null) {
      map['embedding_backend'] = Variable<String>(embeddingBackend);
    }
    map['tags_snapshot'] = Variable<String>(tagsSnapshot);
    if (!nullToAbsent || markSnapshot != null) {
      map['mark_snapshot'] = Variable<String>(markSnapshot);
    }
    map['original_created_at'] = Variable<DateTime>(originalCreatedAt);
    map['original_updated_at'] = Variable<DateTime>(originalUpdatedAt);
    map['deleted_at'] = Variable<DateTime>(deletedAt);
    map['expire_at'] = Variable<DateTime>(expireAt);
    return map;
  }

  TrashNotesCompanion toCompanion(bool nullToAbsent) {
    return TrashNotesCompanion(
      id: Value(id),
      originalNoteId: Value(originalNoteId),
      title: Value(title),
      content: Value(content),
      embedding: embedding == null && nullToAbsent
          ? const Value.absent()
          : Value(embedding),
      embeddingBackend: embeddingBackend == null && nullToAbsent
          ? const Value.absent()
          : Value(embeddingBackend),
      tagsSnapshot: Value(tagsSnapshot),
      markSnapshot: markSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(markSnapshot),
      originalCreatedAt: Value(originalCreatedAt),
      originalUpdatedAt: Value(originalUpdatedAt),
      deletedAt: Value(deletedAt),
      expireAt: Value(expireAt),
    );
  }

  factory TrashNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrashNote(
      id: serializer.fromJson<int>(json['id']),
      originalNoteId: serializer.fromJson<int>(json['originalNoteId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      embedding: serializer.fromJson<Uint8List?>(json['embedding']),
      embeddingBackend: serializer.fromJson<String?>(json['embeddingBackend']),
      tagsSnapshot: serializer.fromJson<String>(json['tagsSnapshot']),
      markSnapshot: serializer.fromJson<String?>(json['markSnapshot']),
      originalCreatedAt: serializer.fromJson<DateTime>(
        json['originalCreatedAt'],
      ),
      originalUpdatedAt: serializer.fromJson<DateTime>(
        json['originalUpdatedAt'],
      ),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
      expireAt: serializer.fromJson<DateTime>(json['expireAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'originalNoteId': serializer.toJson<int>(originalNoteId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'embedding': serializer.toJson<Uint8List?>(embedding),
      'embeddingBackend': serializer.toJson<String?>(embeddingBackend),
      'tagsSnapshot': serializer.toJson<String>(tagsSnapshot),
      'markSnapshot': serializer.toJson<String?>(markSnapshot),
      'originalCreatedAt': serializer.toJson<DateTime>(originalCreatedAt),
      'originalUpdatedAt': serializer.toJson<DateTime>(originalUpdatedAt),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
      'expireAt': serializer.toJson<DateTime>(expireAt),
    };
  }

  TrashNote copyWith({
    int? id,
    int? originalNoteId,
    String? title,
    String? content,
    Value<Uint8List?> embedding = const Value.absent(),
    Value<String?> embeddingBackend = const Value.absent(),
    String? tagsSnapshot,
    Value<String?> markSnapshot = const Value.absent(),
    DateTime? originalCreatedAt,
    DateTime? originalUpdatedAt,
    DateTime? deletedAt,
    DateTime? expireAt,
  }) => TrashNote(
    id: id ?? this.id,
    originalNoteId: originalNoteId ?? this.originalNoteId,
    title: title ?? this.title,
    content: content ?? this.content,
    embedding: embedding.present ? embedding.value : this.embedding,
    embeddingBackend: embeddingBackend.present
        ? embeddingBackend.value
        : this.embeddingBackend,
    tagsSnapshot: tagsSnapshot ?? this.tagsSnapshot,
    markSnapshot: markSnapshot.present ? markSnapshot.value : this.markSnapshot,
    originalCreatedAt: originalCreatedAt ?? this.originalCreatedAt,
    originalUpdatedAt: originalUpdatedAt ?? this.originalUpdatedAt,
    deletedAt: deletedAt ?? this.deletedAt,
    expireAt: expireAt ?? this.expireAt,
  );
  TrashNote copyWithCompanion(TrashNotesCompanion data) {
    return TrashNote(
      id: data.id.present ? data.id.value : this.id,
      originalNoteId: data.originalNoteId.present
          ? data.originalNoteId.value
          : this.originalNoteId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      embedding: data.embedding.present ? data.embedding.value : this.embedding,
      embeddingBackend: data.embeddingBackend.present
          ? data.embeddingBackend.value
          : this.embeddingBackend,
      tagsSnapshot: data.tagsSnapshot.present
          ? data.tagsSnapshot.value
          : this.tagsSnapshot,
      markSnapshot: data.markSnapshot.present
          ? data.markSnapshot.value
          : this.markSnapshot,
      originalCreatedAt: data.originalCreatedAt.present
          ? data.originalCreatedAt.value
          : this.originalCreatedAt,
      originalUpdatedAt: data.originalUpdatedAt.present
          ? data.originalUpdatedAt.value
          : this.originalUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      expireAt: data.expireAt.present ? data.expireAt.value : this.expireAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrashNote(')
          ..write('id: $id, ')
          ..write('originalNoteId: $originalNoteId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('embedding: $embedding, ')
          ..write('embeddingBackend: $embeddingBackend, ')
          ..write('tagsSnapshot: $tagsSnapshot, ')
          ..write('markSnapshot: $markSnapshot, ')
          ..write('originalCreatedAt: $originalCreatedAt, ')
          ..write('originalUpdatedAt: $originalUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('expireAt: $expireAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    originalNoteId,
    title,
    content,
    $driftBlobEquality.hash(embedding),
    embeddingBackend,
    tagsSnapshot,
    markSnapshot,
    originalCreatedAt,
    originalUpdatedAt,
    deletedAt,
    expireAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrashNote &&
          other.id == this.id &&
          other.originalNoteId == this.originalNoteId &&
          other.title == this.title &&
          other.content == this.content &&
          $driftBlobEquality.equals(other.embedding, this.embedding) &&
          other.embeddingBackend == this.embeddingBackend &&
          other.tagsSnapshot == this.tagsSnapshot &&
          other.markSnapshot == this.markSnapshot &&
          other.originalCreatedAt == this.originalCreatedAt &&
          other.originalUpdatedAt == this.originalUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.expireAt == this.expireAt);
}

class TrashNotesCompanion extends UpdateCompanion<TrashNote> {
  final Value<int> id;
  final Value<int> originalNoteId;
  final Value<String> title;
  final Value<String> content;
  final Value<Uint8List?> embedding;
  final Value<String?> embeddingBackend;
  final Value<String> tagsSnapshot;
  final Value<String?> markSnapshot;
  final Value<DateTime> originalCreatedAt;
  final Value<DateTime> originalUpdatedAt;
  final Value<DateTime> deletedAt;
  final Value<DateTime> expireAt;
  const TrashNotesCompanion({
    this.id = const Value.absent(),
    this.originalNoteId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.embedding = const Value.absent(),
    this.embeddingBackend = const Value.absent(),
    this.tagsSnapshot = const Value.absent(),
    this.markSnapshot = const Value.absent(),
    this.originalCreatedAt = const Value.absent(),
    this.originalUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.expireAt = const Value.absent(),
  });
  TrashNotesCompanion.insert({
    this.id = const Value.absent(),
    required int originalNoteId,
    required String title,
    required String content,
    this.embedding = const Value.absent(),
    this.embeddingBackend = const Value.absent(),
    this.tagsSnapshot = const Value.absent(),
    this.markSnapshot = const Value.absent(),
    required DateTime originalCreatedAt,
    required DateTime originalUpdatedAt,
    this.deletedAt = const Value.absent(),
    required DateTime expireAt,
  }) : originalNoteId = Value(originalNoteId),
       title = Value(title),
       content = Value(content),
       originalCreatedAt = Value(originalCreatedAt),
       originalUpdatedAt = Value(originalUpdatedAt),
       expireAt = Value(expireAt);
  static Insertable<TrashNote> custom({
    Expression<int>? id,
    Expression<int>? originalNoteId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<Uint8List>? embedding,
    Expression<String>? embeddingBackend,
    Expression<String>? tagsSnapshot,
    Expression<String>? markSnapshot,
    Expression<DateTime>? originalCreatedAt,
    Expression<DateTime>? originalUpdatedAt,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? expireAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (originalNoteId != null) 'original_note_id': originalNoteId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (embedding != null) 'embedding': embedding,
      if (embeddingBackend != null) 'embedding_backend': embeddingBackend,
      if (tagsSnapshot != null) 'tags_snapshot': tagsSnapshot,
      if (markSnapshot != null) 'mark_snapshot': markSnapshot,
      if (originalCreatedAt != null) 'original_created_at': originalCreatedAt,
      if (originalUpdatedAt != null) 'original_updated_at': originalUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (expireAt != null) 'expire_at': expireAt,
    });
  }

  TrashNotesCompanion copyWith({
    Value<int>? id,
    Value<int>? originalNoteId,
    Value<String>? title,
    Value<String>? content,
    Value<Uint8List?>? embedding,
    Value<String?>? embeddingBackend,
    Value<String>? tagsSnapshot,
    Value<String?>? markSnapshot,
    Value<DateTime>? originalCreatedAt,
    Value<DateTime>? originalUpdatedAt,
    Value<DateTime>? deletedAt,
    Value<DateTime>? expireAt,
  }) {
    return TrashNotesCompanion(
      id: id ?? this.id,
      originalNoteId: originalNoteId ?? this.originalNoteId,
      title: title ?? this.title,
      content: content ?? this.content,
      embedding: embedding ?? this.embedding,
      embeddingBackend: embeddingBackend ?? this.embeddingBackend,
      tagsSnapshot: tagsSnapshot ?? this.tagsSnapshot,
      markSnapshot: markSnapshot ?? this.markSnapshot,
      originalCreatedAt: originalCreatedAt ?? this.originalCreatedAt,
      originalUpdatedAt: originalUpdatedAt ?? this.originalUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      expireAt: expireAt ?? this.expireAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (originalNoteId.present) {
      map['original_note_id'] = Variable<int>(originalNoteId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (embedding.present) {
      map['embedding'] = Variable<Uint8List>(embedding.value);
    }
    if (embeddingBackend.present) {
      map['embedding_backend'] = Variable<String>(embeddingBackend.value);
    }
    if (tagsSnapshot.present) {
      map['tags_snapshot'] = Variable<String>(tagsSnapshot.value);
    }
    if (markSnapshot.present) {
      map['mark_snapshot'] = Variable<String>(markSnapshot.value);
    }
    if (originalCreatedAt.present) {
      map['original_created_at'] = Variable<DateTime>(originalCreatedAt.value);
    }
    if (originalUpdatedAt.present) {
      map['original_updated_at'] = Variable<DateTime>(originalUpdatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (expireAt.present) {
      map['expire_at'] = Variable<DateTime>(expireAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrashNotesCompanion(')
          ..write('id: $id, ')
          ..write('originalNoteId: $originalNoteId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('embedding: $embedding, ')
          ..write('embeddingBackend: $embeddingBackend, ')
          ..write('tagsSnapshot: $tagsSnapshot, ')
          ..write('markSnapshot: $markSnapshot, ')
          ..write('originalCreatedAt: $originalCreatedAt, ')
          ..write('originalUpdatedAt: $originalUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('expireAt: $expireAt')
          ..write(')'))
        .toString();
  }
}

class $NoteRevisionsTable extends NoteRevisions
    with TableInfo<$NoteRevisionsTable, NoteRevision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteRevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _revisionNoMeta = const VerificationMeta(
    'revisionNo',
  );
  @override
  late final GeneratedColumn<int> revisionNo = GeneratedColumn<int>(
    'revision_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleSnapshotMeta = const VerificationMeta(
    'titleSnapshot',
  );
  @override
  late final GeneratedColumn<String> titleSnapshot = GeneratedColumn<String>(
    'title_snapshot',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentSnapshotMeta = const VerificationMeta(
    'contentSnapshot',
  );
  @override
  late final GeneratedColumn<String> contentSnapshot = GeneratedColumn<String>(
    'content_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _changeSummaryMeta = const VerificationMeta(
    'changeSummary',
  );
  @override
  late final GeneratedColumn<String> changeSummary = GeneratedColumn<String>(
    'change_summary',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('编辑更新'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    noteId,
    revisionNo,
    titleSnapshot,
    contentSnapshot,
    wordCount,
    changeSummary,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRevision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('revision_no')) {
      context.handle(
        _revisionNoMeta,
        revisionNo.isAcceptableOrUnknown(data['revision_no']!, _revisionNoMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionNoMeta);
    }
    if (data.containsKey('title_snapshot')) {
      context.handle(
        _titleSnapshotMeta,
        titleSnapshot.isAcceptableOrUnknown(
          data['title_snapshot']!,
          _titleSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_titleSnapshotMeta);
    }
    if (data.containsKey('content_snapshot')) {
      context.handle(
        _contentSnapshotMeta,
        contentSnapshot.isAcceptableOrUnknown(
          data['content_snapshot']!,
          _contentSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentSnapshotMeta);
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    if (data.containsKey('change_summary')) {
      context.handle(
        _changeSummaryMeta,
        changeSummary.isAcceptableOrUnknown(
          data['change_summary']!,
          _changeSummaryMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRevision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRevision(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      revisionNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision_no'],
      )!,
      titleSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_snapshot'],
      )!,
      contentSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_snapshot'],
      )!,
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      )!,
      changeSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change_summary'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $NoteRevisionsTable createAlias(String alias) {
    return $NoteRevisionsTable(attachedDatabase, alias);
  }
}

class NoteRevision extends DataClass implements Insertable<NoteRevision> {
  final int id;
  final int noteId;
  final int revisionNo;
  final String titleSnapshot;
  final String contentSnapshot;
  final int wordCount;
  final String changeSummary;
  final DateTime createdAt;
  const NoteRevision({
    required this.id,
    required this.noteId,
    required this.revisionNo,
    required this.titleSnapshot,
    required this.contentSnapshot,
    required this.wordCount,
    required this.changeSummary,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['note_id'] = Variable<int>(noteId);
    map['revision_no'] = Variable<int>(revisionNo);
    map['title_snapshot'] = Variable<String>(titleSnapshot);
    map['content_snapshot'] = Variable<String>(contentSnapshot);
    map['word_count'] = Variable<int>(wordCount);
    map['change_summary'] = Variable<String>(changeSummary);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  NoteRevisionsCompanion toCompanion(bool nullToAbsent) {
    return NoteRevisionsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      revisionNo: Value(revisionNo),
      titleSnapshot: Value(titleSnapshot),
      contentSnapshot: Value(contentSnapshot),
      wordCount: Value(wordCount),
      changeSummary: Value(changeSummary),
      createdAt: Value(createdAt),
    );
  }

  factory NoteRevision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRevision(
      id: serializer.fromJson<int>(json['id']),
      noteId: serializer.fromJson<int>(json['noteId']),
      revisionNo: serializer.fromJson<int>(json['revisionNo']),
      titleSnapshot: serializer.fromJson<String>(json['titleSnapshot']),
      contentSnapshot: serializer.fromJson<String>(json['contentSnapshot']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      changeSummary: serializer.fromJson<String>(json['changeSummary']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'noteId': serializer.toJson<int>(noteId),
      'revisionNo': serializer.toJson<int>(revisionNo),
      'titleSnapshot': serializer.toJson<String>(titleSnapshot),
      'contentSnapshot': serializer.toJson<String>(contentSnapshot),
      'wordCount': serializer.toJson<int>(wordCount),
      'changeSummary': serializer.toJson<String>(changeSummary),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  NoteRevision copyWith({
    int? id,
    int? noteId,
    int? revisionNo,
    String? titleSnapshot,
    String? contentSnapshot,
    int? wordCount,
    String? changeSummary,
    DateTime? createdAt,
  }) => NoteRevision(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    revisionNo: revisionNo ?? this.revisionNo,
    titleSnapshot: titleSnapshot ?? this.titleSnapshot,
    contentSnapshot: contentSnapshot ?? this.contentSnapshot,
    wordCount: wordCount ?? this.wordCount,
    changeSummary: changeSummary ?? this.changeSummary,
    createdAt: createdAt ?? this.createdAt,
  );
  NoteRevision copyWithCompanion(NoteRevisionsCompanion data) {
    return NoteRevision(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      revisionNo: data.revisionNo.present
          ? data.revisionNo.value
          : this.revisionNo,
      titleSnapshot: data.titleSnapshot.present
          ? data.titleSnapshot.value
          : this.titleSnapshot,
      contentSnapshot: data.contentSnapshot.present
          ? data.contentSnapshot.value
          : this.contentSnapshot,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      changeSummary: data.changeSummary.present
          ? data.changeSummary.value
          : this.changeSummary,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRevision(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('revisionNo: $revisionNo, ')
          ..write('titleSnapshot: $titleSnapshot, ')
          ..write('contentSnapshot: $contentSnapshot, ')
          ..write('wordCount: $wordCount, ')
          ..write('changeSummary: $changeSummary, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    revisionNo,
    titleSnapshot,
    contentSnapshot,
    wordCount,
    changeSummary,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRevision &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.revisionNo == this.revisionNo &&
          other.titleSnapshot == this.titleSnapshot &&
          other.contentSnapshot == this.contentSnapshot &&
          other.wordCount == this.wordCount &&
          other.changeSummary == this.changeSummary &&
          other.createdAt == this.createdAt);
}

class NoteRevisionsCompanion extends UpdateCompanion<NoteRevision> {
  final Value<int> id;
  final Value<int> noteId;
  final Value<int> revisionNo;
  final Value<String> titleSnapshot;
  final Value<String> contentSnapshot;
  final Value<int> wordCount;
  final Value<String> changeSummary;
  final Value<DateTime> createdAt;
  const NoteRevisionsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.revisionNo = const Value.absent(),
    this.titleSnapshot = const Value.absent(),
    this.contentSnapshot = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.changeSummary = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  NoteRevisionsCompanion.insert({
    this.id = const Value.absent(),
    required int noteId,
    required int revisionNo,
    required String titleSnapshot,
    required String contentSnapshot,
    this.wordCount = const Value.absent(),
    this.changeSummary = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : noteId = Value(noteId),
       revisionNo = Value(revisionNo),
       titleSnapshot = Value(titleSnapshot),
       contentSnapshot = Value(contentSnapshot);
  static Insertable<NoteRevision> custom({
    Expression<int>? id,
    Expression<int>? noteId,
    Expression<int>? revisionNo,
    Expression<String>? titleSnapshot,
    Expression<String>? contentSnapshot,
    Expression<int>? wordCount,
    Expression<String>? changeSummary,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (revisionNo != null) 'revision_no': revisionNo,
      if (titleSnapshot != null) 'title_snapshot': titleSnapshot,
      if (contentSnapshot != null) 'content_snapshot': contentSnapshot,
      if (wordCount != null) 'word_count': wordCount,
      if (changeSummary != null) 'change_summary': changeSummary,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  NoteRevisionsCompanion copyWith({
    Value<int>? id,
    Value<int>? noteId,
    Value<int>? revisionNo,
    Value<String>? titleSnapshot,
    Value<String>? contentSnapshot,
    Value<int>? wordCount,
    Value<String>? changeSummary,
    Value<DateTime>? createdAt,
  }) {
    return NoteRevisionsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      revisionNo: revisionNo ?? this.revisionNo,
      titleSnapshot: titleSnapshot ?? this.titleSnapshot,
      contentSnapshot: contentSnapshot ?? this.contentSnapshot,
      wordCount: wordCount ?? this.wordCount,
      changeSummary: changeSummary ?? this.changeSummary,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (revisionNo.present) {
      map['revision_no'] = Variable<int>(revisionNo.value);
    }
    if (titleSnapshot.present) {
      map['title_snapshot'] = Variable<String>(titleSnapshot.value);
    }
    if (contentSnapshot.present) {
      map['content_snapshot'] = Variable<String>(contentSnapshot.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (changeSummary.present) {
      map['change_summary'] = Variable<String>(changeSummary.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('revisionNo: $revisionNo, ')
          ..write('titleSnapshot: $titleSnapshot, ')
          ..write('contentSnapshot: $contentSnapshot, ')
          ..write('wordCount: $wordCount, ')
          ..write('changeSummary: $changeSummary, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ExportRecordsTable extends ExportRecords
    with TableInfo<$ExportRecordsTable, ExportRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExportRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _exportScopeMeta = const VerificationMeta(
    'exportScope',
  );
  @override
  late final GeneratedColumn<String> exportScope = GeneratedColumn<String>(
    'export_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exportFormatMeta = const VerificationMeta(
    'exportFormat',
  );
  @override
  late final GeneratedColumn<String> exportFormat = GeneratedColumn<String>(
    'export_format',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('markdown'),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteCountMeta = const VerificationMeta(
    'noteCount',
  );
  @override
  late final GeneratedColumn<int> noteCount = GeneratedColumn<int>(
    'note_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _exportedAtMeta = const VerificationMeta(
    'exportedAt',
  );
  @override
  late final GeneratedColumn<DateTime> exportedAt = GeneratedColumn<DateTime>(
    'exported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exportScope,
    exportFormat,
    fileName,
    noteCount,
    fileSizeBytes,
    exportedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'export_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExportRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('export_scope')) {
      context.handle(
        _exportScopeMeta,
        exportScope.isAcceptableOrUnknown(
          data['export_scope']!,
          _exportScopeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exportScopeMeta);
    }
    if (data.containsKey('export_format')) {
      context.handle(
        _exportFormatMeta,
        exportFormat.isAcceptableOrUnknown(
          data['export_format']!,
          _exportFormatMeta,
        ),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('note_count')) {
      context.handle(
        _noteCountMeta,
        noteCount.isAcceptableOrUnknown(data['note_count']!, _noteCountMeta),
      );
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('exported_at')) {
      context.handle(
        _exportedAtMeta,
        exportedAt.isAcceptableOrUnknown(data['exported_at']!, _exportedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExportRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExportRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      exportScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}export_scope'],
      )!,
      exportFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}export_format'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      noteCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_count'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      exportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}exported_at'],
      )!,
    );
  }

  @override
  $ExportRecordsTable createAlias(String alias) {
    return $ExportRecordsTable(attachedDatabase, alias);
  }
}

class ExportRecord extends DataClass implements Insertable<ExportRecord> {
  final int id;
  final String exportScope;
  final String exportFormat;
  final String fileName;
  final int noteCount;
  final int fileSizeBytes;
  final DateTime exportedAt;
  const ExportRecord({
    required this.id,
    required this.exportScope,
    required this.exportFormat,
    required this.fileName,
    required this.noteCount,
    required this.fileSizeBytes,
    required this.exportedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['export_scope'] = Variable<String>(exportScope);
    map['export_format'] = Variable<String>(exportFormat);
    map['file_name'] = Variable<String>(fileName);
    map['note_count'] = Variable<int>(noteCount);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['exported_at'] = Variable<DateTime>(exportedAt);
    return map;
  }

  ExportRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExportRecordsCompanion(
      id: Value(id),
      exportScope: Value(exportScope),
      exportFormat: Value(exportFormat),
      fileName: Value(fileName),
      noteCount: Value(noteCount),
      fileSizeBytes: Value(fileSizeBytes),
      exportedAt: Value(exportedAt),
    );
  }

  factory ExportRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExportRecord(
      id: serializer.fromJson<int>(json['id']),
      exportScope: serializer.fromJson<String>(json['exportScope']),
      exportFormat: serializer.fromJson<String>(json['exportFormat']),
      fileName: serializer.fromJson<String>(json['fileName']),
      noteCount: serializer.fromJson<int>(json['noteCount']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      exportedAt: serializer.fromJson<DateTime>(json['exportedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'exportScope': serializer.toJson<String>(exportScope),
      'exportFormat': serializer.toJson<String>(exportFormat),
      'fileName': serializer.toJson<String>(fileName),
      'noteCount': serializer.toJson<int>(noteCount),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'exportedAt': serializer.toJson<DateTime>(exportedAt),
    };
  }

  ExportRecord copyWith({
    int? id,
    String? exportScope,
    String? exportFormat,
    String? fileName,
    int? noteCount,
    int? fileSizeBytes,
    DateTime? exportedAt,
  }) => ExportRecord(
    id: id ?? this.id,
    exportScope: exportScope ?? this.exportScope,
    exportFormat: exportFormat ?? this.exportFormat,
    fileName: fileName ?? this.fileName,
    noteCount: noteCount ?? this.noteCount,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    exportedAt: exportedAt ?? this.exportedAt,
  );
  ExportRecord copyWithCompanion(ExportRecordsCompanion data) {
    return ExportRecord(
      id: data.id.present ? data.id.value : this.id,
      exportScope: data.exportScope.present
          ? data.exportScope.value
          : this.exportScope,
      exportFormat: data.exportFormat.present
          ? data.exportFormat.value
          : this.exportFormat,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      noteCount: data.noteCount.present ? data.noteCount.value : this.noteCount,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      exportedAt: data.exportedAt.present
          ? data.exportedAt.value
          : this.exportedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExportRecord(')
          ..write('id: $id, ')
          ..write('exportScope: $exportScope, ')
          ..write('exportFormat: $exportFormat, ')
          ..write('fileName: $fileName, ')
          ..write('noteCount: $noteCount, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('exportedAt: $exportedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    exportScope,
    exportFormat,
    fileName,
    noteCount,
    fileSizeBytes,
    exportedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExportRecord &&
          other.id == this.id &&
          other.exportScope == this.exportScope &&
          other.exportFormat == this.exportFormat &&
          other.fileName == this.fileName &&
          other.noteCount == this.noteCount &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.exportedAt == this.exportedAt);
}

class ExportRecordsCompanion extends UpdateCompanion<ExportRecord> {
  final Value<int> id;
  final Value<String> exportScope;
  final Value<String> exportFormat;
  final Value<String> fileName;
  final Value<int> noteCount;
  final Value<int> fileSizeBytes;
  final Value<DateTime> exportedAt;
  const ExportRecordsCompanion({
    this.id = const Value.absent(),
    this.exportScope = const Value.absent(),
    this.exportFormat = const Value.absent(),
    this.fileName = const Value.absent(),
    this.noteCount = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.exportedAt = const Value.absent(),
  });
  ExportRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String exportScope,
    this.exportFormat = const Value.absent(),
    required String fileName,
    this.noteCount = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.exportedAt = const Value.absent(),
  }) : exportScope = Value(exportScope),
       fileName = Value(fileName);
  static Insertable<ExportRecord> custom({
    Expression<int>? id,
    Expression<String>? exportScope,
    Expression<String>? exportFormat,
    Expression<String>? fileName,
    Expression<int>? noteCount,
    Expression<int>? fileSizeBytes,
    Expression<DateTime>? exportedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exportScope != null) 'export_scope': exportScope,
      if (exportFormat != null) 'export_format': exportFormat,
      if (fileName != null) 'file_name': fileName,
      if (noteCount != null) 'note_count': noteCount,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (exportedAt != null) 'exported_at': exportedAt,
    });
  }

  ExportRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? exportScope,
    Value<String>? exportFormat,
    Value<String>? fileName,
    Value<int>? noteCount,
    Value<int>? fileSizeBytes,
    Value<DateTime>? exportedAt,
  }) {
    return ExportRecordsCompanion(
      id: id ?? this.id,
      exportScope: exportScope ?? this.exportScope,
      exportFormat: exportFormat ?? this.exportFormat,
      fileName: fileName ?? this.fileName,
      noteCount: noteCount ?? this.noteCount,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      exportedAt: exportedAt ?? this.exportedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (exportScope.present) {
      map['export_scope'] = Variable<String>(exportScope.value);
    }
    if (exportFormat.present) {
      map['export_format'] = Variable<String>(exportFormat.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (noteCount.present) {
      map['note_count'] = Variable<int>(noteCount.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (exportedAt.present) {
      map['exported_at'] = Variable<DateTime>(exportedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExportRecordsCompanion(')
          ..write('id: $id, ')
          ..write('exportScope: $exportScope, ')
          ..write('exportFormat: $exportFormat, ')
          ..write('fileName: $fileName, ')
          ..write('noteCount: $noteCount, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('exportedAt: $exportedAt')
          ..write(')'))
        .toString();
  }
}

class $SearchHistoriesTable extends SearchHistories
    with TableInfo<$SearchHistoriesTable, SearchHistory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchHistoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _queryTextMeta = const VerificationMeta(
    'queryText',
  );
  @override
  late final GeneratedColumn<String> queryText = GeneratedColumn<String>(
    'query_text',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _searchModeMeta = const VerificationMeta(
    'searchMode',
  );
  @override
  late final GeneratedColumn<String> searchMode = GeneratedColumn<String>(
    'search_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('semantic'),
  );
  static const VerificationMeta _resultCountMeta = const VerificationMeta(
    'resultCount',
  );
  @override
  late final GeneratedColumn<int> resultCount = GeneratedColumn<int>(
    'result_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _searchCountMeta = const VerificationMeta(
    'searchCount',
  );
  @override
  late final GeneratedColumn<int> searchCount = GeneratedColumn<int>(
    'search_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastSearchedAtMeta = const VerificationMeta(
    'lastSearchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSearchedAt =
      GeneratedColumn<DateTime>(
        'last_searched_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    queryText,
    searchMode,
    resultCount,
    searchCount,
    lastSearchedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_histories';
  @override
  VerificationContext validateIntegrity(
    Insertable<SearchHistory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('query_text')) {
      context.handle(
        _queryTextMeta,
        queryText.isAcceptableOrUnknown(data['query_text']!, _queryTextMeta),
      );
    } else if (isInserting) {
      context.missing(_queryTextMeta);
    }
    if (data.containsKey('search_mode')) {
      context.handle(
        _searchModeMeta,
        searchMode.isAcceptableOrUnknown(data['search_mode']!, _searchModeMeta),
      );
    }
    if (data.containsKey('result_count')) {
      context.handle(
        _resultCountMeta,
        resultCount.isAcceptableOrUnknown(
          data['result_count']!,
          _resultCountMeta,
        ),
      );
    }
    if (data.containsKey('search_count')) {
      context.handle(
        _searchCountMeta,
        searchCount.isAcceptableOrUnknown(
          data['search_count']!,
          _searchCountMeta,
        ),
      );
    }
    if (data.containsKey('last_searched_at')) {
      context.handle(
        _lastSearchedAtMeta,
        lastSearchedAt.isAcceptableOrUnknown(
          data['last_searched_at']!,
          _lastSearchedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SearchHistory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchHistory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      queryText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query_text'],
      )!,
      searchMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_mode'],
      )!,
      resultCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}result_count'],
      )!,
      searchCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}search_count'],
      )!,
      lastSearchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_searched_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SearchHistoriesTable createAlias(String alias) {
    return $SearchHistoriesTable(attachedDatabase, alias);
  }
}

class SearchHistory extends DataClass implements Insertable<SearchHistory> {
  final int id;
  final String queryText;
  final String searchMode;
  final int resultCount;
  final int searchCount;
  final DateTime lastSearchedAt;
  final DateTime createdAt;
  const SearchHistory({
    required this.id,
    required this.queryText,
    required this.searchMode,
    required this.resultCount,
    required this.searchCount,
    required this.lastSearchedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['query_text'] = Variable<String>(queryText);
    map['search_mode'] = Variable<String>(searchMode);
    map['result_count'] = Variable<int>(resultCount);
    map['search_count'] = Variable<int>(searchCount);
    map['last_searched_at'] = Variable<DateTime>(lastSearchedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SearchHistoriesCompanion toCompanion(bool nullToAbsent) {
    return SearchHistoriesCompanion(
      id: Value(id),
      queryText: Value(queryText),
      searchMode: Value(searchMode),
      resultCount: Value(resultCount),
      searchCount: Value(searchCount),
      lastSearchedAt: Value(lastSearchedAt),
      createdAt: Value(createdAt),
    );
  }

  factory SearchHistory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchHistory(
      id: serializer.fromJson<int>(json['id']),
      queryText: serializer.fromJson<String>(json['queryText']),
      searchMode: serializer.fromJson<String>(json['searchMode']),
      resultCount: serializer.fromJson<int>(json['resultCount']),
      searchCount: serializer.fromJson<int>(json['searchCount']),
      lastSearchedAt: serializer.fromJson<DateTime>(json['lastSearchedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'queryText': serializer.toJson<String>(queryText),
      'searchMode': serializer.toJson<String>(searchMode),
      'resultCount': serializer.toJson<int>(resultCount),
      'searchCount': serializer.toJson<int>(searchCount),
      'lastSearchedAt': serializer.toJson<DateTime>(lastSearchedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SearchHistory copyWith({
    int? id,
    String? queryText,
    String? searchMode,
    int? resultCount,
    int? searchCount,
    DateTime? lastSearchedAt,
    DateTime? createdAt,
  }) => SearchHistory(
    id: id ?? this.id,
    queryText: queryText ?? this.queryText,
    searchMode: searchMode ?? this.searchMode,
    resultCount: resultCount ?? this.resultCount,
    searchCount: searchCount ?? this.searchCount,
    lastSearchedAt: lastSearchedAt ?? this.lastSearchedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  SearchHistory copyWithCompanion(SearchHistoriesCompanion data) {
    return SearchHistory(
      id: data.id.present ? data.id.value : this.id,
      queryText: data.queryText.present ? data.queryText.value : this.queryText,
      searchMode: data.searchMode.present
          ? data.searchMode.value
          : this.searchMode,
      resultCount: data.resultCount.present
          ? data.resultCount.value
          : this.resultCount,
      searchCount: data.searchCount.present
          ? data.searchCount.value
          : this.searchCount,
      lastSearchedAt: data.lastSearchedAt.present
          ? data.lastSearchedAt.value
          : this.lastSearchedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistory(')
          ..write('id: $id, ')
          ..write('queryText: $queryText, ')
          ..write('searchMode: $searchMode, ')
          ..write('resultCount: $resultCount, ')
          ..write('searchCount: $searchCount, ')
          ..write('lastSearchedAt: $lastSearchedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    queryText,
    searchMode,
    resultCount,
    searchCount,
    lastSearchedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchHistory &&
          other.id == this.id &&
          other.queryText == this.queryText &&
          other.searchMode == this.searchMode &&
          other.resultCount == this.resultCount &&
          other.searchCount == this.searchCount &&
          other.lastSearchedAt == this.lastSearchedAt &&
          other.createdAt == this.createdAt);
}

class SearchHistoriesCompanion extends UpdateCompanion<SearchHistory> {
  final Value<int> id;
  final Value<String> queryText;
  final Value<String> searchMode;
  final Value<int> resultCount;
  final Value<int> searchCount;
  final Value<DateTime> lastSearchedAt;
  final Value<DateTime> createdAt;
  const SearchHistoriesCompanion({
    this.id = const Value.absent(),
    this.queryText = const Value.absent(),
    this.searchMode = const Value.absent(),
    this.resultCount = const Value.absent(),
    this.searchCount = const Value.absent(),
    this.lastSearchedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SearchHistoriesCompanion.insert({
    this.id = const Value.absent(),
    required String queryText,
    this.searchMode = const Value.absent(),
    this.resultCount = const Value.absent(),
    this.searchCount = const Value.absent(),
    this.lastSearchedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : queryText = Value(queryText);
  static Insertable<SearchHistory> custom({
    Expression<int>? id,
    Expression<String>? queryText,
    Expression<String>? searchMode,
    Expression<int>? resultCount,
    Expression<int>? searchCount,
    Expression<DateTime>? lastSearchedAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (queryText != null) 'query_text': queryText,
      if (searchMode != null) 'search_mode': searchMode,
      if (resultCount != null) 'result_count': resultCount,
      if (searchCount != null) 'search_count': searchCount,
      if (lastSearchedAt != null) 'last_searched_at': lastSearchedAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SearchHistoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? queryText,
    Value<String>? searchMode,
    Value<int>? resultCount,
    Value<int>? searchCount,
    Value<DateTime>? lastSearchedAt,
    Value<DateTime>? createdAt,
  }) {
    return SearchHistoriesCompanion(
      id: id ?? this.id,
      queryText: queryText ?? this.queryText,
      searchMode: searchMode ?? this.searchMode,
      resultCount: resultCount ?? this.resultCount,
      searchCount: searchCount ?? this.searchCount,
      lastSearchedAt: lastSearchedAt ?? this.lastSearchedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (queryText.present) {
      map['query_text'] = Variable<String>(queryText.value);
    }
    if (searchMode.present) {
      map['search_mode'] = Variable<String>(searchMode.value);
    }
    if (resultCount.present) {
      map['result_count'] = Variable<int>(resultCount.value);
    }
    if (searchCount.present) {
      map['search_count'] = Variable<int>(searchCount.value);
    }
    if (lastSearchedAt.present) {
      map['last_searched_at'] = Variable<DateTime>(lastSearchedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoriesCompanion(')
          ..write('id: $id, ')
          ..write('queryText: $queryText, ')
          ..write('searchMode: $searchMode, ')
          ..write('resultCount: $resultCount, ')
          ..write('searchCount: $searchCount, ')
          ..write('lastSearchedAt: $lastSearchedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $FoldersTable folders = $FoldersTable(this);
  late final $NoteMarksTable noteMarks = $NoteMarksTable(this);
  late final $TrashNotesTable trashNotes = $TrashNotesTable(this);
  late final $NoteRevisionsTable noteRevisions = $NoteRevisionsTable(this);
  late final $ExportRecordsTable exportRecords = $ExportRecordsTable(this);
  late final $SearchHistoriesTable searchHistories = $SearchHistoriesTable(
    this,
  );
  late final Index idxFoldersSort = Index(
    'idx_folders_sort',
    'CREATE INDEX idx_folders_sort ON folders (sort_order, created_at)',
  );
  late final Index idxNoteMarksFolderPin = Index(
    'idx_note_marks_folder_pin',
    'CREATE INDEX idx_note_marks_folder_pin ON note_marks (folder_id, is_pinned, is_favorite)',
  );
  late final Index idxTrashNotesDeletedAt = Index(
    'idx_trash_notes_deleted_at',
    'CREATE INDEX idx_trash_notes_deleted_at ON trash_notes (deleted_at)',
  );
  late final Index idxTrashNotesExpireAt = Index(
    'idx_trash_notes_expire_at',
    'CREATE INDEX idx_trash_notes_expire_at ON trash_notes (expire_at)',
  );
  late final Index idxNoteRevisionsNoteRev = Index(
    'idx_note_revisions_note_rev',
    'CREATE INDEX idx_note_revisions_note_rev ON note_revisions (note_id, revision_no)',
  );
  late final Index idxExportRecordsTime = Index(
    'idx_export_records_time',
    'CREATE INDEX idx_export_records_time ON export_records (exported_at)',
  );
  late final Index idxSearchHistoriesLastAt = Index(
    'idx_search_histories_last_at',
    'CREATE INDEX idx_search_histories_last_at ON search_histories (last_searched_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    notes,
    tags,
    folders,
    noteMarks,
    trashNotes,
    noteRevisions,
    exportRecords,
    searchHistories,
    idxFoldersSort,
    idxNoteMarksFolderPin,
    idxTrashNotesDeletedAt,
    idxTrashNotesExpireAt,
    idxNoteRevisionsNoteRev,
    idxExportRecordsTime,
    idxSearchHistoriesLastAt,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_marks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_marks', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_revisions', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$NotesTableCreateCompanionBuilder =
    NotesCompanion Function({
      Value<int> id,
      required String title,
      required String content,
      Value<Uint8List?> embedding,
      Value<String?> embeddingBackend,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$NotesTableUpdateCompanionBuilder =
    NotesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> content,
      Value<Uint8List?> embedding,
      Value<String?> embeddingBackend,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$NotesTableReferences
    extends BaseReferences<_$AppDatabase, $NotesTable, Note> {
  $$NotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TagsTable, List<Tag>> _tagsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tags,
    aliasName: 'notes__id__tags__note_id',
  );

  $$TagsTableProcessedTableManager get tagsRefs {
    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NoteMarksTable, List<NoteMark>>
  _noteMarksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteMarks,
    aliasName: 'notes__id__note_marks__note_id',
  );

  $$NoteMarksTableProcessedTableManager get noteMarksRefs {
    final manager = $$NoteMarksTableTableManager(
      $_db,
      $_db.noteMarks,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteMarksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NoteRevisionsTable, List<NoteRevision>>
  _noteRevisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteRevisions,
    aliasName: 'notes__id__note_revisions__note_id',
  );

  $$NoteRevisionsTableProcessedTableManager get noteRevisionsRefs {
    final manager = $$NoteRevisionsTableTableManager(
      $_db,
      $_db.noteRevisions,
    ).filter((f) => f.noteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteRevisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get embeddingBackend => $composableBuilder(
    column: $table.embeddingBackend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tagsRefs(
    Expression<bool> Function($$TagsTableFilterComposer f) f,
  ) {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> noteMarksRefs(
    Expression<bool> Function($$NoteMarksTableFilterComposer f) f,
  ) {
    final $$NoteMarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteMarks,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteMarksTableFilterComposer(
            $db: $db,
            $table: $db.noteMarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> noteRevisionsRefs(
    Expression<bool> Function($$NoteRevisionsTableFilterComposer f) f,
  ) {
    final $$NoteRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteRevisions,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.noteRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get embeddingBackend => $composableBuilder(
    column: $table.embeddingBackend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<Uint8List> get embedding =>
      $composableBuilder(column: $table.embedding, builder: (column) => column);

  GeneratedColumn<String> get embeddingBackend => $composableBuilder(
    column: $table.embeddingBackend,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> tagsRefs<T extends Object>(
    Expression<T> Function($$TagsTableAnnotationComposer a) f,
  ) {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> noteMarksRefs<T extends Object>(
    Expression<T> Function($$NoteMarksTableAnnotationComposer a) f,
  ) {
    final $$NoteMarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteMarks,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteMarksTableAnnotationComposer(
            $db: $db,
            $table: $db.noteMarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> noteRevisionsRefs<T extends Object>(
    Expression<T> Function($$NoteRevisionsTableAnnotationComposer a) f,
  ) {
    final $$NoteRevisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteRevisions,
      getReferencedColumn: (t) => t.noteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteRevisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.noteRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, $$NotesTableReferences),
          Note,
          PrefetchHooks Function({
            bool tagsRefs,
            bool noteMarksRefs,
            bool noteRevisionsRefs,
          })
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<Uint8List?> embedding = const Value.absent(),
                Value<String?> embeddingBackend = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                title: title,
                content: content,
                embedding: embedding,
                embeddingBackend: embeddingBackend,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String content,
                Value<Uint8List?> embedding = const Value.absent(),
                Value<String?> embeddingBackend = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                title: title,
                content: content,
                embedding: embedding,
                embeddingBackend: embeddingBackend,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, Note>(table),
                  $$NotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                tagsRefs = false,
                noteMarksRefs = false,
                noteRevisionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (tagsRefs) db.tags,
                    if (noteMarksRefs) db.noteMarks,
                    if (noteRevisionsRefs) db.noteRevisions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tagsRefs)
                        await $_getPrefetchedDataByColumns<
                          Note,
                          $NotesTable,
                          Tag,
                          $TagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NotesTableReferences
                              ._tagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotesTableReferences(db, table, p0).tagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                      if (noteMarksRefs)
                        await $_getPrefetchedDataByColumns<
                          Note,
                          $NotesTable,
                          NoteMark,
                          $NoteMarksTable
                        >(
                          currentTable: table,
                          referencedTable: $$NotesTableReferences
                              ._noteMarksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotesTableReferences(
                                db,
                                table,
                                p0,
                              ).noteMarksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                      if (noteRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Note,
                          $NotesTable,
                          NoteRevision,
                          $NoteRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$NotesTableReferences
                              ._noteRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotesTableReferences(
                                db,
                                table,
                                p0,
                              ).noteRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'note_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, $$NotesTableReferences),
      Note,
      PrefetchHooks Function({
        bool tagsRefs,
        bool noteMarksRefs,
        bool noteRevisionsRefs,
      })
    >;
typedef $$TagsTableCreateCompanionBuilder =
    TagsCompanion Function({
      Value<int> id,
      required int noteId,
      required String name,
      Value<String> source,
    });
typedef $$TagsTableUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<int> id,
      Value<int> noteId,
      Value<String> name,
      Value<String> source,
    });

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, Tag> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NotesTable _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('tags__note_id__notes__id');

  $$NotesTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<int>('note_id')!;

    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$NotesTableFilterComposer get noteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$NotesTableOrderingComposer get noteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$NotesTableAnnotationComposer get noteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, $$TagsTableReferences),
          Tag,
          PrefetchHooks Function({bool noteId})
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> noteId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                noteId: noteId,
                name: name,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int noteId,
                required String name,
                Value<String> source = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                noteId: noteId,
                name: name,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, Tag>(table),
                  $$TagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (noteId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.noteId,
                                referencedTable: $$TagsTableReferences
                                    ._noteIdTable(db),
                                referencedColumn: $$TagsTableReferences
                                    ._noteIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, $$TagsTableReferences),
      Tag,
      PrefetchHooks Function({bool noteId})
    >;
typedef $$FoldersTableCreateCompanionBuilder =
    FoldersCompanion Function({
      Value<int> id,
      required String name,
      Value<String> description,
      Value<String> colorHex,
      Value<String> iconName,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
    });
typedef $$FoldersTableUpdateCompanionBuilder =
    FoldersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<String> colorHex,
      Value<String> iconName,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
    });

final class $$FoldersTableReferences
    extends BaseReferences<_$AppDatabase, $FoldersTable, Folder> {
  $$FoldersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NoteMarksTable, List<NoteMark>>
  _noteMarksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteMarks,
    aliasName: 'folders__id__note_marks__folder_id',
  );

  $$NoteMarksTableProcessedTableManager get noteMarksRefs {
    final manager = $$NoteMarksTableTableManager(
      $_db,
      $_db.noteMarks,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_noteMarksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FoldersTableFilterComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> noteMarksRefs(
    Expression<bool> Function($$NoteMarksTableFilterComposer f) f,
  ) {
    final $$NoteMarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteMarks,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteMarksTableFilterComposer(
            $db: $db,
            $table: $db.noteMarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> noteMarksRefs<T extends Object>(
    Expression<T> Function($$NoteMarksTableAnnotationComposer a) f,
  ) {
    final $$NoteMarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteMarks,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteMarksTableAnnotationComposer(
            $db: $db,
            $table: $db.noteMarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoldersTable,
          Folder,
          $$FoldersTableFilterComposer,
          $$FoldersTableOrderingComposer,
          $$FoldersTableAnnotationComposer,
          $$FoldersTableCreateCompanionBuilder,
          $$FoldersTableUpdateCompanionBuilder,
          (Folder, $$FoldersTableReferences),
          Folder,
          PrefetchHooks Function({bool noteMarksRefs})
        > {
  $$FoldersTableTableManager(_$AppDatabase db, $FoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<String> iconName = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FoldersCompanion(
                id: id,
                name: name,
                description: description,
                colorHex: colorHex,
                iconName: iconName,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<String> iconName = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FoldersCompanion.insert(
                id: id,
                name: name,
                description: description,
                colorHex: colorHex,
                iconName: iconName,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoldersTable, Folder>(table),
                  $$FoldersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteMarksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (noteMarksRefs) db.noteMarks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (noteMarksRefs)
                    await $_getPrefetchedDataByColumns<
                      Folder,
                      $FoldersTable,
                      NoteMark,
                      $NoteMarksTable
                    >(
                      currentTable: table,
                      referencedTable: $$FoldersTableReferences
                          ._noteMarksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FoldersTableReferences(db, table, p0).noteMarksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'folder_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoldersTable,
      Folder,
      $$FoldersTableFilterComposer,
      $$FoldersTableOrderingComposer,
      $$FoldersTableAnnotationComposer,
      $$FoldersTableCreateCompanionBuilder,
      $$FoldersTableUpdateCompanionBuilder,
      (Folder, $$FoldersTableReferences),
      Folder,
      PrefetchHooks Function({bool noteMarksRefs})
    >;
typedef $$NoteMarksTableCreateCompanionBuilder =
    NoteMarksCompanion Function({
      Value<int> id,
      required int noteId,
      Value<int?> folderId,
      Value<bool> isPinned,
      Value<bool> isFavorite,
      Value<DateTime?> pinnedAt,
      Value<DateTime> updatedAt,
    });
typedef $$NoteMarksTableUpdateCompanionBuilder =
    NoteMarksCompanion Function({
      Value<int> id,
      Value<int> noteId,
      Value<int?> folderId,
      Value<bool> isPinned,
      Value<bool> isFavorite,
      Value<DateTime?> pinnedAt,
      Value<DateTime> updatedAt,
    });

final class $$NoteMarksTableReferences
    extends BaseReferences<_$AppDatabase, $NoteMarksTable, NoteMark> {
  $$NoteMarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NotesTable _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('note_marks__note_id__notes__id');

  $$NotesTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<int>('note_id')!;

    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoldersTable _folderIdTable(_$AppDatabase db) =>
      db.folders.createAlias('note_marks__folder_id__folders__id');

  $$FoldersTableProcessedTableManager? get folderId {
    final $_column = $_itemColumn<int>('folder_id');
    if ($_column == null) return null;
    final manager = $$FoldersTableTableManager(
      $_db,
      $_db.folders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteMarksTableFilterComposer
    extends Composer<_$AppDatabase, $NoteMarksTable> {
  $$NoteMarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pinnedAt => $composableBuilder(
    column: $table.pinnedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NotesTableFilterComposer get noteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoldersTableFilterComposer get folderId {
    final $$FoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.folders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoldersTableFilterComposer(
            $db: $db,
            $table: $db.folders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteMarksTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteMarksTable> {
  $$NoteMarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pinnedAt => $composableBuilder(
    column: $table.pinnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NotesTableOrderingComposer get noteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoldersTableOrderingComposer get folderId {
    final $$FoldersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.folders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoldersTableOrderingComposer(
            $db: $db,
            $table: $db.folders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteMarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteMarksTable> {
  $$NoteMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pinnedAt =>
      $composableBuilder(column: $table.pinnedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$NotesTableAnnotationComposer get noteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoldersTableAnnotationComposer get folderId {
    final $$FoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.folders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.folders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteMarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteMarksTable,
          NoteMark,
          $$NoteMarksTableFilterComposer,
          $$NoteMarksTableOrderingComposer,
          $$NoteMarksTableAnnotationComposer,
          $$NoteMarksTableCreateCompanionBuilder,
          $$NoteMarksTableUpdateCompanionBuilder,
          (NoteMark, $$NoteMarksTableReferences),
          NoteMark,
          PrefetchHooks Function({bool noteId, bool folderId})
        > {
  $$NoteMarksTableTableManager(_$AppDatabase db, $NoteMarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> noteId = const Value.absent(),
                Value<int?> folderId = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime?> pinnedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => NoteMarksCompanion(
                id: id,
                noteId: noteId,
                folderId: folderId,
                isPinned: isPinned,
                isFavorite: isFavorite,
                pinnedAt: pinnedAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int noteId,
                Value<int?> folderId = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime?> pinnedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => NoteMarksCompanion.insert(
                id: id,
                noteId: noteId,
                folderId: folderId,
                isPinned: isPinned,
                isFavorite: isFavorite,
                pinnedAt: pinnedAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteMarksTable, NoteMark>(table),
                  $$NoteMarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false, folderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (noteId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.noteId,
                                referencedTable: $$NoteMarksTableReferences
                                    ._noteIdTable(db),
                                referencedColumn: $$NoteMarksTableReferences
                                    ._noteIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (folderId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.folderId,
                                referencedTable: $$NoteMarksTableReferences
                                    ._folderIdTable(db),
                                referencedColumn: $$NoteMarksTableReferences
                                    ._folderIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NoteMarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteMarksTable,
      NoteMark,
      $$NoteMarksTableFilterComposer,
      $$NoteMarksTableOrderingComposer,
      $$NoteMarksTableAnnotationComposer,
      $$NoteMarksTableCreateCompanionBuilder,
      $$NoteMarksTableUpdateCompanionBuilder,
      (NoteMark, $$NoteMarksTableReferences),
      NoteMark,
      PrefetchHooks Function({bool noteId, bool folderId})
    >;
typedef $$TrashNotesTableCreateCompanionBuilder =
    TrashNotesCompanion Function({
      Value<int> id,
      required int originalNoteId,
      required String title,
      required String content,
      Value<Uint8List?> embedding,
      Value<String?> embeddingBackend,
      Value<String> tagsSnapshot,
      Value<String?> markSnapshot,
      required DateTime originalCreatedAt,
      required DateTime originalUpdatedAt,
      Value<DateTime> deletedAt,
      required DateTime expireAt,
    });
typedef $$TrashNotesTableUpdateCompanionBuilder =
    TrashNotesCompanion Function({
      Value<int> id,
      Value<int> originalNoteId,
      Value<String> title,
      Value<String> content,
      Value<Uint8List?> embedding,
      Value<String?> embeddingBackend,
      Value<String> tagsSnapshot,
      Value<String?> markSnapshot,
      Value<DateTime> originalCreatedAt,
      Value<DateTime> originalUpdatedAt,
      Value<DateTime> deletedAt,
      Value<DateTime> expireAt,
    });

class $$TrashNotesTableFilterComposer
    extends Composer<_$AppDatabase, $TrashNotesTable> {
  $$TrashNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalNoteId => $composableBuilder(
    column: $table.originalNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get embeddingBackend => $composableBuilder(
    column: $table.embeddingBackend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsSnapshot => $composableBuilder(
    column: $table.tagsSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get markSnapshot => $composableBuilder(
    column: $table.markSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get originalCreatedAt => $composableBuilder(
    column: $table.originalCreatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get originalUpdatedAt => $composableBuilder(
    column: $table.originalUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expireAt => $composableBuilder(
    column: $table.expireAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrashNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $TrashNotesTable> {
  $$TrashNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalNoteId => $composableBuilder(
    column: $table.originalNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get embeddingBackend => $composableBuilder(
    column: $table.embeddingBackend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsSnapshot => $composableBuilder(
    column: $table.tagsSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get markSnapshot => $composableBuilder(
    column: $table.markSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get originalCreatedAt => $composableBuilder(
    column: $table.originalCreatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get originalUpdatedAt => $composableBuilder(
    column: $table.originalUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expireAt => $composableBuilder(
    column: $table.expireAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrashNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrashNotesTable> {
  $$TrashNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get originalNoteId => $composableBuilder(
    column: $table.originalNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<Uint8List> get embedding =>
      $composableBuilder(column: $table.embedding, builder: (column) => column);

  GeneratedColumn<String> get embeddingBackend => $composableBuilder(
    column: $table.embeddingBackend,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsSnapshot => $composableBuilder(
    column: $table.tagsSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get markSnapshot => $composableBuilder(
    column: $table.markSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get originalCreatedAt => $composableBuilder(
    column: $table.originalCreatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get originalUpdatedAt => $composableBuilder(
    column: $table.originalUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expireAt =>
      $composableBuilder(column: $table.expireAt, builder: (column) => column);
}

class $$TrashNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrashNotesTable,
          TrashNote,
          $$TrashNotesTableFilterComposer,
          $$TrashNotesTableOrderingComposer,
          $$TrashNotesTableAnnotationComposer,
          $$TrashNotesTableCreateCompanionBuilder,
          $$TrashNotesTableUpdateCompanionBuilder,
          (
            TrashNote,
            BaseReferences<_$AppDatabase, $TrashNotesTable, TrashNote>,
          ),
          TrashNote,
          PrefetchHooks Function()
        > {
  $$TrashNotesTableTableManager(_$AppDatabase db, $TrashNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrashNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrashNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrashNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> originalNoteId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<Uint8List?> embedding = const Value.absent(),
                Value<String?> embeddingBackend = const Value.absent(),
                Value<String> tagsSnapshot = const Value.absent(),
                Value<String?> markSnapshot = const Value.absent(),
                Value<DateTime> originalCreatedAt = const Value.absent(),
                Value<DateTime> originalUpdatedAt = const Value.absent(),
                Value<DateTime> deletedAt = const Value.absent(),
                Value<DateTime> expireAt = const Value.absent(),
              }) => TrashNotesCompanion(
                id: id,
                originalNoteId: originalNoteId,
                title: title,
                content: content,
                embedding: embedding,
                embeddingBackend: embeddingBackend,
                tagsSnapshot: tagsSnapshot,
                markSnapshot: markSnapshot,
                originalCreatedAt: originalCreatedAt,
                originalUpdatedAt: originalUpdatedAt,
                deletedAt: deletedAt,
                expireAt: expireAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int originalNoteId,
                required String title,
                required String content,
                Value<Uint8List?> embedding = const Value.absent(),
                Value<String?> embeddingBackend = const Value.absent(),
                Value<String> tagsSnapshot = const Value.absent(),
                Value<String?> markSnapshot = const Value.absent(),
                required DateTime originalCreatedAt,
                required DateTime originalUpdatedAt,
                Value<DateTime> deletedAt = const Value.absent(),
                required DateTime expireAt,
              }) => TrashNotesCompanion.insert(
                id: id,
                originalNoteId: originalNoteId,
                title: title,
                content: content,
                embedding: embedding,
                embeddingBackend: embeddingBackend,
                tagsSnapshot: tagsSnapshot,
                markSnapshot: markSnapshot,
                originalCreatedAt: originalCreatedAt,
                originalUpdatedAt: originalUpdatedAt,
                deletedAt: deletedAt,
                expireAt: expireAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrashNotesTable, TrashNote>(table),
                  BaseReferences<_$AppDatabase, $TrashNotesTable, TrashNote>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrashNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrashNotesTable,
      TrashNote,
      $$TrashNotesTableFilterComposer,
      $$TrashNotesTableOrderingComposer,
      $$TrashNotesTableAnnotationComposer,
      $$TrashNotesTableCreateCompanionBuilder,
      $$TrashNotesTableUpdateCompanionBuilder,
      (TrashNote, BaseReferences<_$AppDatabase, $TrashNotesTable, TrashNote>),
      TrashNote,
      PrefetchHooks Function()
    >;
typedef $$NoteRevisionsTableCreateCompanionBuilder =
    NoteRevisionsCompanion Function({
      Value<int> id,
      required int noteId,
      required int revisionNo,
      required String titleSnapshot,
      required String contentSnapshot,
      Value<int> wordCount,
      Value<String> changeSummary,
      Value<DateTime> createdAt,
    });
typedef $$NoteRevisionsTableUpdateCompanionBuilder =
    NoteRevisionsCompanion Function({
      Value<int> id,
      Value<int> noteId,
      Value<int> revisionNo,
      Value<String> titleSnapshot,
      Value<String> contentSnapshot,
      Value<int> wordCount,
      Value<String> changeSummary,
      Value<DateTime> createdAt,
    });

final class $$NoteRevisionsTableReferences
    extends BaseReferences<_$AppDatabase, $NoteRevisionsTable, NoteRevision> {
  $$NoteRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $NotesTable _noteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('note_revisions__note_id__notes__id');

  $$NotesTableProcessedTableManager get noteId {
    final $_column = $_itemColumn<int>('note_id')!;

    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteRevisionsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteRevisionsTable> {
  $$NoteRevisionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revisionNo => $composableBuilder(
    column: $table.revisionNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleSnapshot => $composableBuilder(
    column: $table.titleSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentSnapshot => $composableBuilder(
    column: $table.contentSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changeSummary => $composableBuilder(
    column: $table.changeSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NotesTableFilterComposer get noteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteRevisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteRevisionsTable> {
  $$NoteRevisionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revisionNo => $composableBuilder(
    column: $table.revisionNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleSnapshot => $composableBuilder(
    column: $table.titleSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentSnapshot => $composableBuilder(
    column: $table.contentSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changeSummary => $composableBuilder(
    column: $table.changeSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NotesTableOrderingComposer get noteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteRevisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteRevisionsTable> {
  $$NoteRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revisionNo => $composableBuilder(
    column: $table.revisionNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleSnapshot => $composableBuilder(
    column: $table.titleSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentSnapshot => $composableBuilder(
    column: $table.contentSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get changeSummary => $composableBuilder(
    column: $table.changeSummary,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$NotesTableAnnotationComposer get noteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteRevisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteRevisionsTable,
          NoteRevision,
          $$NoteRevisionsTableFilterComposer,
          $$NoteRevisionsTableOrderingComposer,
          $$NoteRevisionsTableAnnotationComposer,
          $$NoteRevisionsTableCreateCompanionBuilder,
          $$NoteRevisionsTableUpdateCompanionBuilder,
          (NoteRevision, $$NoteRevisionsTableReferences),
          NoteRevision,
          PrefetchHooks Function({bool noteId})
        > {
  $$NoteRevisionsTableTableManager(_$AppDatabase db, $NoteRevisionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> noteId = const Value.absent(),
                Value<int> revisionNo = const Value.absent(),
                Value<String> titleSnapshot = const Value.absent(),
                Value<String> contentSnapshot = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<String> changeSummary = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => NoteRevisionsCompanion(
                id: id,
                noteId: noteId,
                revisionNo: revisionNo,
                titleSnapshot: titleSnapshot,
                contentSnapshot: contentSnapshot,
                wordCount: wordCount,
                changeSummary: changeSummary,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int noteId,
                required int revisionNo,
                required String titleSnapshot,
                required String contentSnapshot,
                Value<int> wordCount = const Value.absent(),
                Value<String> changeSummary = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => NoteRevisionsCompanion.insert(
                id: id,
                noteId: noteId,
                revisionNo: revisionNo,
                titleSnapshot: titleSnapshot,
                contentSnapshot: contentSnapshot,
                wordCount: wordCount,
                changeSummary: changeSummary,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteRevisionsTable, NoteRevision>(table),
                  $$NoteRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noteId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (noteId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.noteId,
                                referencedTable: $$NoteRevisionsTableReferences
                                    ._noteIdTable(db),
                                referencedColumn: $$NoteRevisionsTableReferences
                                    ._noteIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NoteRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteRevisionsTable,
      NoteRevision,
      $$NoteRevisionsTableFilterComposer,
      $$NoteRevisionsTableOrderingComposer,
      $$NoteRevisionsTableAnnotationComposer,
      $$NoteRevisionsTableCreateCompanionBuilder,
      $$NoteRevisionsTableUpdateCompanionBuilder,
      (NoteRevision, $$NoteRevisionsTableReferences),
      NoteRevision,
      PrefetchHooks Function({bool noteId})
    >;
typedef $$ExportRecordsTableCreateCompanionBuilder =
    ExportRecordsCompanion Function({
      Value<int> id,
      required String exportScope,
      Value<String> exportFormat,
      required String fileName,
      Value<int> noteCount,
      Value<int> fileSizeBytes,
      Value<DateTime> exportedAt,
    });
typedef $$ExportRecordsTableUpdateCompanionBuilder =
    ExportRecordsCompanion Function({
      Value<int> id,
      Value<String> exportScope,
      Value<String> exportFormat,
      Value<String> fileName,
      Value<int> noteCount,
      Value<int> fileSizeBytes,
      Value<DateTime> exportedAt,
    });

class $$ExportRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ExportRecordsTable> {
  $$ExportRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exportScope => $composableBuilder(
    column: $table.exportScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exportFormat => $composableBuilder(
    column: $table.exportFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noteCount => $composableBuilder(
    column: $table.noteCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExportRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExportRecordsTable> {
  $$ExportRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exportScope => $composableBuilder(
    column: $table.exportScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exportFormat => $composableBuilder(
    column: $table.exportFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noteCount => $composableBuilder(
    column: $table.noteCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExportRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExportRecordsTable> {
  $$ExportRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exportScope => $composableBuilder(
    column: $table.exportScope,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exportFormat => $composableBuilder(
    column: $table.exportFormat,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get noteCount =>
      $composableBuilder(column: $table.noteCount, builder: (column) => column);

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => column,
  );
}

class $$ExportRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExportRecordsTable,
          ExportRecord,
          $$ExportRecordsTableFilterComposer,
          $$ExportRecordsTableOrderingComposer,
          $$ExportRecordsTableAnnotationComposer,
          $$ExportRecordsTableCreateCompanionBuilder,
          $$ExportRecordsTableUpdateCompanionBuilder,
          (
            ExportRecord,
            BaseReferences<_$AppDatabase, $ExportRecordsTable, ExportRecord>,
          ),
          ExportRecord,
          PrefetchHooks Function()
        > {
  $$ExportRecordsTableTableManager(_$AppDatabase db, $ExportRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExportRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExportRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExportRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> exportScope = const Value.absent(),
                Value<String> exportFormat = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> noteCount = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<DateTime> exportedAt = const Value.absent(),
              }) => ExportRecordsCompanion(
                id: id,
                exportScope: exportScope,
                exportFormat: exportFormat,
                fileName: fileName,
                noteCount: noteCount,
                fileSizeBytes: fileSizeBytes,
                exportedAt: exportedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String exportScope,
                Value<String> exportFormat = const Value.absent(),
                required String fileName,
                Value<int> noteCount = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<DateTime> exportedAt = const Value.absent(),
              }) => ExportRecordsCompanion.insert(
                id: id,
                exportScope: exportScope,
                exportFormat: exportFormat,
                fileName: fileName,
                noteCount: noteCount,
                fileSizeBytes: fileSizeBytes,
                exportedAt: exportedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExportRecordsTable, ExportRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExportRecordsTable,
                    ExportRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExportRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExportRecordsTable,
      ExportRecord,
      $$ExportRecordsTableFilterComposer,
      $$ExportRecordsTableOrderingComposer,
      $$ExportRecordsTableAnnotationComposer,
      $$ExportRecordsTableCreateCompanionBuilder,
      $$ExportRecordsTableUpdateCompanionBuilder,
      (
        ExportRecord,
        BaseReferences<_$AppDatabase, $ExportRecordsTable, ExportRecord>,
      ),
      ExportRecord,
      PrefetchHooks Function()
    >;
typedef $$SearchHistoriesTableCreateCompanionBuilder =
    SearchHistoriesCompanion Function({
      Value<int> id,
      required String queryText,
      Value<String> searchMode,
      Value<int> resultCount,
      Value<int> searchCount,
      Value<DateTime> lastSearchedAt,
      Value<DateTime> createdAt,
    });
typedef $$SearchHistoriesTableUpdateCompanionBuilder =
    SearchHistoriesCompanion Function({
      Value<int> id,
      Value<String> queryText,
      Value<String> searchMode,
      Value<int> resultCount,
      Value<int> searchCount,
      Value<DateTime> lastSearchedAt,
      Value<DateTime> createdAt,
    });

class $$SearchHistoriesTableFilterComposer
    extends Composer<_$AppDatabase, $SearchHistoriesTable> {
  $$SearchHistoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get queryText => $composableBuilder(
    column: $table.queryText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchMode => $composableBuilder(
    column: $table.searchMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resultCount => $composableBuilder(
    column: $table.resultCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get searchCount => $composableBuilder(
    column: $table.searchCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSearchedAt => $composableBuilder(
    column: $table.lastSearchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SearchHistoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SearchHistoriesTable> {
  $$SearchHistoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queryText => $composableBuilder(
    column: $table.queryText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchMode => $composableBuilder(
    column: $table.searchMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resultCount => $composableBuilder(
    column: $table.resultCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get searchCount => $composableBuilder(
    column: $table.searchCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSearchedAt => $composableBuilder(
    column: $table.lastSearchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SearchHistoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SearchHistoriesTable> {
  $$SearchHistoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get queryText =>
      $composableBuilder(column: $table.queryText, builder: (column) => column);

  GeneratedColumn<String> get searchMode => $composableBuilder(
    column: $table.searchMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resultCount => $composableBuilder(
    column: $table.resultCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get searchCount => $composableBuilder(
    column: $table.searchCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSearchedAt => $composableBuilder(
    column: $table.lastSearchedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SearchHistoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SearchHistoriesTable,
          SearchHistory,
          $$SearchHistoriesTableFilterComposer,
          $$SearchHistoriesTableOrderingComposer,
          $$SearchHistoriesTableAnnotationComposer,
          $$SearchHistoriesTableCreateCompanionBuilder,
          $$SearchHistoriesTableUpdateCompanionBuilder,
          (
            SearchHistory,
            BaseReferences<_$AppDatabase, $SearchHistoriesTable, SearchHistory>,
          ),
          SearchHistory,
          PrefetchHooks Function()
        > {
  $$SearchHistoriesTableTableManager(
    _$AppDatabase db,
    $SearchHistoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SearchHistoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SearchHistoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SearchHistoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> queryText = const Value.absent(),
                Value<String> searchMode = const Value.absent(),
                Value<int> resultCount = const Value.absent(),
                Value<int> searchCount = const Value.absent(),
                Value<DateTime> lastSearchedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SearchHistoriesCompanion(
                id: id,
                queryText: queryText,
                searchMode: searchMode,
                resultCount: resultCount,
                searchCount: searchCount,
                lastSearchedAt: lastSearchedAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String queryText,
                Value<String> searchMode = const Value.absent(),
                Value<int> resultCount = const Value.absent(),
                Value<int> searchCount = const Value.absent(),
                Value<DateTime> lastSearchedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SearchHistoriesCompanion.insert(
                id: id,
                queryText: queryText,
                searchMode: searchMode,
                resultCount: resultCount,
                searchCount: searchCount,
                lastSearchedAt: lastSearchedAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SearchHistoriesTable, SearchHistory>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SearchHistoriesTable,
                    SearchHistory
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchHistoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SearchHistoriesTable,
      SearchHistory,
      $$SearchHistoriesTableFilterComposer,
      $$SearchHistoriesTableOrderingComposer,
      $$SearchHistoriesTableAnnotationComposer,
      $$SearchHistoriesTableCreateCompanionBuilder,
      $$SearchHistoriesTableUpdateCompanionBuilder,
      (
        SearchHistory,
        BaseReferences<_$AppDatabase, $SearchHistoriesTable, SearchHistory>,
      ),
      SearchHistory,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$FoldersTableTableManager get folders =>
      $$FoldersTableTableManager(_db, _db.folders);
  $$NoteMarksTableTableManager get noteMarks =>
      $$NoteMarksTableTableManager(_db, _db.noteMarks);
  $$TrashNotesTableTableManager get trashNotes =>
      $$TrashNotesTableTableManager(_db, _db.trashNotes);
  $$NoteRevisionsTableTableManager get noteRevisions =>
      $$NoteRevisionsTableTableManager(_db, _db.noteRevisions);
  $$ExportRecordsTableTableManager get exportRecords =>
      $$ExportRecordsTableTableManager(_db, _db.exportRecords);
  $$SearchHistoriesTableTableManager get searchHistories =>
      $$SearchHistoriesTableTableManager(_db, _db.searchHistories);
}
