// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TxCategory {

 String get id; String get name; TransactionType get type; String get iconKey;
/// Create a copy of TxCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TxCategoryCopyWith<TxCategory> get copyWith => _$TxCategoryCopyWithImpl<TxCategory>(this as TxCategory, _$identity);

  /// Serializes this TxCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TxCategory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TxCategory&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.iconKey, _this.iconKey) || other.iconKey == _this.iconKey));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TxCategory;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,_this.iconKey);
}

@override
String toString() {
  final _this = this as TxCategory;
  return 'TxCategory(id: ${_this.id}, name: ${_this.name}, type: ${_this.type}, iconKey: ${_this.iconKey})';
}


}

/// @nodoc
abstract mixin class $TxCategoryCopyWith<$Res>  {
  factory $TxCategoryCopyWith(TxCategory value, $Res Function(TxCategory) _then) = _$TxCategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, TransactionType type, String iconKey
});




}
/// @nodoc
class _$TxCategoryCopyWithImpl<$Res>
    implements $TxCategoryCopyWith<$Res> {
  _$TxCategoryCopyWithImpl(this._self, this._then);

  final TxCategory _self;
  final $Res Function(TxCategory) _then;

/// Create a copy of TxCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? iconKey = null,}) {
  return _then(TxCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,iconKey: null == iconKey ? _self.iconKey : iconKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TxCategory].
extension TxCategoryPatterns on TxCategory {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TxCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TxCategory() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TxCategory value)  $default,){
final _that = this;
switch (_that) {
case _TxCategory():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TxCategory value)?  $default,){
final _that = this;
switch (_that) {
case _TxCategory() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  TransactionType type,  String iconKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TxCategory() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.iconKey);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  TransactionType type,  String iconKey)  $default,) {final _that = this;
switch (_that) {
case _TxCategory():
return $default(_that.id,_that.name,_that.type,_that.iconKey);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  TransactionType type,  String iconKey)?  $default,) {final _that = this;
switch (_that) {
case _TxCategory() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.iconKey);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TxCategory implements TxCategory {
  const _TxCategory({required this.id, required this.name, required this.type, required this.iconKey});
  factory _TxCategory.fromJson(Map<String, dynamic> json) => _$TxCategoryFromJson(json);

@override final  String id;
@override final  String name;
@override final  TransactionType type;
@override final  String iconKey;

/// Create a copy of TxCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TxCategoryCopyWith<_TxCategory> get copyWith => __$TxCategoryCopyWithImpl<_TxCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TxCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TxCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.iconKey, iconKey) || other.iconKey == iconKey));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type,iconKey);
}

@override
String toString() {
    return 'TxCategory(id: $id, name: $name, type: $type, iconKey: $iconKey)';
}


}

/// @nodoc
abstract mixin class _$TxCategoryCopyWith<$Res> implements $TxCategoryCopyWith<$Res> {
  factory _$TxCategoryCopyWith(_TxCategory value, $Res Function(_TxCategory) _then) = __$TxCategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, TransactionType type, String iconKey
});




}
/// @nodoc
class __$TxCategoryCopyWithImpl<$Res>
    implements _$TxCategoryCopyWith<$Res> {
  __$TxCategoryCopyWithImpl(this._self, this._then);

  final _TxCategory _self;
  final $Res Function(_TxCategory) _then;

/// Create a copy of TxCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? iconKey = null,}) {
  return _then(_TxCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,iconKey: null == iconKey ? _self.iconKey : iconKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TransactionEntry {

 String get id; TransactionType get type; int get amountMinor; String get accountId; String get accountName; String? get toAccountId; String? get toAccountName; String? get categoryId; String? get categoryName; String? get categoryIconKey; String? get debtId; String? get spaceId; String? get spaceName; String? get person;/// The bazar list this expense was recorded from.
 String? get shoppingListId; String? get receiptName; String get note; DateTime get occurredAt;
/// Create a copy of TransactionEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionEntryCopyWith<TransactionEntry> get copyWith => _$TransactionEntryCopyWithImpl<TransactionEntry>(this as TransactionEntry, _$identity);

  /// Serializes this TransactionEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransactionEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amountMinor, _this.amountMinor) || other.amountMinor == _this.amountMinor)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.accountName, _this.accountName) || other.accountName == _this.accountName)&&(identical(other.toAccountId, _this.toAccountId) || other.toAccountId == _this.toAccountId)&&(identical(other.toAccountName, _this.toAccountName) || other.toAccountName == _this.toAccountName)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.categoryIconKey, _this.categoryIconKey) || other.categoryIconKey == _this.categoryIconKey)&&(identical(other.debtId, _this.debtId) || other.debtId == _this.debtId)&&(identical(other.spaceId, _this.spaceId) || other.spaceId == _this.spaceId)&&(identical(other.spaceName, _this.spaceName) || other.spaceName == _this.spaceName)&&(identical(other.person, _this.person) || other.person == _this.person)&&(identical(other.shoppingListId, _this.shoppingListId) || other.shoppingListId == _this.shoppingListId)&&(identical(other.receiptName, _this.receiptName) || other.receiptName == _this.receiptName)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransactionEntry;
  return Object.hash(runtimeType,_this.id,_this.type,_this.amountMinor,_this.accountId,_this.accountName,_this.toAccountId,_this.toAccountName,_this.categoryId,_this.categoryName,_this.categoryIconKey,_this.debtId,_this.spaceId,_this.spaceName,_this.person,_this.shoppingListId,_this.receiptName,_this.note,_this.occurredAt);
}

@override
String toString() {
  final _this = this as TransactionEntry;
  return 'TransactionEntry(id: ${_this.id}, type: ${_this.type}, amountMinor: ${_this.amountMinor}, accountId: ${_this.accountId}, accountName: ${_this.accountName}, toAccountId: ${_this.toAccountId}, toAccountName: ${_this.toAccountName}, categoryId: ${_this.categoryId}, categoryName: ${_this.categoryName}, categoryIconKey: ${_this.categoryIconKey}, debtId: ${_this.debtId}, spaceId: ${_this.spaceId}, spaceName: ${_this.spaceName}, person: ${_this.person}, shoppingListId: ${_this.shoppingListId}, receiptName: ${_this.receiptName}, note: ${_this.note}, occurredAt: ${_this.occurredAt})';
}


}

/// @nodoc
abstract mixin class $TransactionEntryCopyWith<$Res>  {
  factory $TransactionEntryCopyWith(TransactionEntry value, $Res Function(TransactionEntry) _then) = _$TransactionEntryCopyWithImpl;
@useResult
$Res call({
 String id, TransactionType type, int amountMinor, String accountId, String accountName, String? toAccountId, String? toAccountName, String? categoryId, String? categoryName, String? categoryIconKey, String? debtId, String? spaceId, String? spaceName, String? person, String? shoppingListId, String? receiptName, String note, DateTime occurredAt
});




}
/// @nodoc
class _$TransactionEntryCopyWithImpl<$Res>
    implements $TransactionEntryCopyWith<$Res> {
  _$TransactionEntryCopyWithImpl(this._self, this._then);

  final TransactionEntry _self;
  final $Res Function(TransactionEntry) _then;

/// Create a copy of TransactionEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? amountMinor = null,Object? accountId = null,Object? accountName = null,Object? toAccountId = freezed,Object? toAccountName = freezed,Object? categoryId = freezed,Object? categoryName = freezed,Object? categoryIconKey = freezed,Object? debtId = freezed,Object? spaceId = freezed,Object? spaceName = freezed,Object? person = freezed,Object? shoppingListId = freezed,Object? receiptName = freezed,Object? note = null,Object? occurredAt = null,}) {
  return _then(TransactionEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,accountName: null == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,toAccountName: freezed == toAccountName ? _self.toAccountName : toAccountName // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,categoryIconKey: freezed == categoryIconKey ? _self.categoryIconKey : categoryIconKey // ignore: cast_nullable_to_non_nullable
as String?,debtId: freezed == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String?,spaceId: freezed == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String?,spaceName: freezed == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String?,person: freezed == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as String?,shoppingListId: freezed == shoppingListId ? _self.shoppingListId : shoppingListId // ignore: cast_nullable_to_non_nullable
as String?,receiptName: freezed == receiptName ? _self.receiptName : receiptName // ignore: cast_nullable_to_non_nullable
as String?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionEntry].
extension TransactionEntryPatterns on TransactionEntry {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionEntry() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionEntry value)  $default,){
final _that = this;
switch (_that) {
case _TransactionEntry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionEntry value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionEntry() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  TransactionType type,  int amountMinor,  String accountId,  String accountName,  String? toAccountId,  String? toAccountName,  String? categoryId,  String? categoryName,  String? categoryIconKey,  String? debtId,  String? spaceId,  String? spaceName,  String? person,  String? shoppingListId,  String? receiptName,  String note,  DateTime occurredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionEntry() when $default != null:
return $default(_that.id,_that.type,_that.amountMinor,_that.accountId,_that.accountName,_that.toAccountId,_that.toAccountName,_that.categoryId,_that.categoryName,_that.categoryIconKey,_that.debtId,_that.spaceId,_that.spaceName,_that.person,_that.shoppingListId,_that.receiptName,_that.note,_that.occurredAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  TransactionType type,  int amountMinor,  String accountId,  String accountName,  String? toAccountId,  String? toAccountName,  String? categoryId,  String? categoryName,  String? categoryIconKey,  String? debtId,  String? spaceId,  String? spaceName,  String? person,  String? shoppingListId,  String? receiptName,  String note,  DateTime occurredAt)  $default,) {final _that = this;
switch (_that) {
case _TransactionEntry():
return $default(_that.id,_that.type,_that.amountMinor,_that.accountId,_that.accountName,_that.toAccountId,_that.toAccountName,_that.categoryId,_that.categoryName,_that.categoryIconKey,_that.debtId,_that.spaceId,_that.spaceName,_that.person,_that.shoppingListId,_that.receiptName,_that.note,_that.occurredAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  TransactionType type,  int amountMinor,  String accountId,  String accountName,  String? toAccountId,  String? toAccountName,  String? categoryId,  String? categoryName,  String? categoryIconKey,  String? debtId,  String? spaceId,  String? spaceName,  String? person,  String? shoppingListId,  String? receiptName,  String note,  DateTime occurredAt)?  $default,) {final _that = this;
switch (_that) {
case _TransactionEntry() when $default != null:
return $default(_that.id,_that.type,_that.amountMinor,_that.accountId,_that.accountName,_that.toAccountId,_that.toAccountName,_that.categoryId,_that.categoryName,_that.categoryIconKey,_that.debtId,_that.spaceId,_that.spaceName,_that.person,_that.shoppingListId,_that.receiptName,_that.note,_that.occurredAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransactionEntry implements TransactionEntry {
  const _TransactionEntry({required this.id, required this.type, required this.amountMinor, required this.accountId, required this.accountName, this.toAccountId, this.toAccountName, this.categoryId, this.categoryName, this.categoryIconKey, this.debtId, this.spaceId, this.spaceName, this.person, this.shoppingListId, this.receiptName, required this.note, required this.occurredAt});
  factory _TransactionEntry.fromJson(Map<String, dynamic> json) => _$TransactionEntryFromJson(json);

@override final  String id;
@override final  TransactionType type;
@override final  int amountMinor;
@override final  String accountId;
@override final  String accountName;
@override final  String? toAccountId;
@override final  String? toAccountName;
@override final  String? categoryId;
@override final  String? categoryName;
@override final  String? categoryIconKey;
@override final  String? debtId;
@override final  String? spaceId;
@override final  String? spaceName;
@override final  String? person;
/// The bazar list this expense was recorded from.
@override final  String? shoppingListId;
@override final  String? receiptName;
@override final  String note;
@override final  DateTime occurredAt;

/// Create a copy of TransactionEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionEntryCopyWith<_TransactionEntry> get copyWith => __$TransactionEntryCopyWithImpl<_TransactionEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransactionEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.toAccountId, toAccountId) || other.toAccountId == toAccountId)&&(identical(other.toAccountName, toAccountName) || other.toAccountName == toAccountName)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryIconKey, categoryIconKey) || other.categoryIconKey == categoryIconKey)&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.spaceName, spaceName) || other.spaceName == spaceName)&&(identical(other.person, person) || other.person == person)&&(identical(other.shoppingListId, shoppingListId) || other.shoppingListId == shoppingListId)&&(identical(other.receiptName, receiptName) || other.receiptName == receiptName)&&(identical(other.note, note) || other.note == note)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,amountMinor,accountId,accountName,toAccountId,toAccountName,categoryId,categoryName,categoryIconKey,debtId,spaceId,spaceName,person,shoppingListId,receiptName,note,occurredAt);
}

@override
String toString() {
    return 'TransactionEntry(id: $id, type: $type, amountMinor: $amountMinor, accountId: $accountId, accountName: $accountName, toAccountId: $toAccountId, toAccountName: $toAccountName, categoryId: $categoryId, categoryName: $categoryName, categoryIconKey: $categoryIconKey, debtId: $debtId, spaceId: $spaceId, spaceName: $spaceName, person: $person, shoppingListId: $shoppingListId, receiptName: $receiptName, note: $note, occurredAt: $occurredAt)';
}


}

/// @nodoc
abstract mixin class _$TransactionEntryCopyWith<$Res> implements $TransactionEntryCopyWith<$Res> {
  factory _$TransactionEntryCopyWith(_TransactionEntry value, $Res Function(_TransactionEntry) _then) = __$TransactionEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, TransactionType type, int amountMinor, String accountId, String accountName, String? toAccountId, String? toAccountName, String? categoryId, String? categoryName, String? categoryIconKey, String? debtId, String? spaceId, String? spaceName, String? person, String? shoppingListId, String? receiptName, String note, DateTime occurredAt
});




}
/// @nodoc
class __$TransactionEntryCopyWithImpl<$Res>
    implements _$TransactionEntryCopyWith<$Res> {
  __$TransactionEntryCopyWithImpl(this._self, this._then);

  final _TransactionEntry _self;
  final $Res Function(_TransactionEntry) _then;

/// Create a copy of TransactionEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? amountMinor = null,Object? accountId = null,Object? accountName = null,Object? toAccountId = freezed,Object? toAccountName = freezed,Object? categoryId = freezed,Object? categoryName = freezed,Object? categoryIconKey = freezed,Object? debtId = freezed,Object? spaceId = freezed,Object? spaceName = freezed,Object? person = freezed,Object? shoppingListId = freezed,Object? receiptName = freezed,Object? note = null,Object? occurredAt = null,}) {
  return _then(_TransactionEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,accountName: null == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,toAccountName: freezed == toAccountName ? _self.toAccountName : toAccountName // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,categoryIconKey: freezed == categoryIconKey ? _self.categoryIconKey : categoryIconKey // ignore: cast_nullable_to_non_nullable
as String?,debtId: freezed == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String?,spaceId: freezed == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String?,spaceName: freezed == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String?,person: freezed == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as String?,shoppingListId: freezed == shoppingListId ? _self.shoppingListId : shoppingListId // ignore: cast_nullable_to_non_nullable
as String?,receiptName: freezed == receiptName ? _self.receiptName : receiptName // ignore: cast_nullable_to_non_nullable
as String?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$TransactionDraft {

 String? get id; TransactionType get type; int get amountMinor; String get accountId; String? get toAccountId; String? get categoryId;/// The default space when null. Ignored for transfers.
 String? get spaceId; String get note; String? get receiptName; DateTime get occurredAt;
/// Create a copy of TransactionDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionDraftCopyWith<TransactionDraft> get copyWith => _$TransactionDraftCopyWithImpl<TransactionDraft>(this as TransactionDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransactionDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionDraft&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amountMinor, _this.amountMinor) || other.amountMinor == _this.amountMinor)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.toAccountId, _this.toAccountId) || other.toAccountId == _this.toAccountId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.spaceId, _this.spaceId) || other.spaceId == _this.spaceId)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.receiptName, _this.receiptName) || other.receiptName == _this.receiptName)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt));
}


@override
int get hashCode {
  final _this = this as TransactionDraft;
  return Object.hash(runtimeType,_this.id,_this.type,_this.amountMinor,_this.accountId,_this.toAccountId,_this.categoryId,_this.spaceId,_this.note,_this.receiptName,_this.occurredAt);
}

@override
String toString() {
  final _this = this as TransactionDraft;
  return 'TransactionDraft(id: ${_this.id}, type: ${_this.type}, amountMinor: ${_this.amountMinor}, accountId: ${_this.accountId}, toAccountId: ${_this.toAccountId}, categoryId: ${_this.categoryId}, spaceId: ${_this.spaceId}, note: ${_this.note}, receiptName: ${_this.receiptName}, occurredAt: ${_this.occurredAt})';
}


}

/// @nodoc
abstract mixin class $TransactionDraftCopyWith<$Res>  {
  factory $TransactionDraftCopyWith(TransactionDraft value, $Res Function(TransactionDraft) _then) = _$TransactionDraftCopyWithImpl;
@useResult
$Res call({
 String? id, TransactionType type, int amountMinor, String accountId, String? toAccountId, String? categoryId, String? spaceId, String note, String? receiptName, DateTime occurredAt
});




}
/// @nodoc
class _$TransactionDraftCopyWithImpl<$Res>
    implements $TransactionDraftCopyWith<$Res> {
  _$TransactionDraftCopyWithImpl(this._self, this._then);

  final TransactionDraft _self;
  final $Res Function(TransactionDraft) _then;

/// Create a copy of TransactionDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? type = null,Object? amountMinor = null,Object? accountId = null,Object? toAccountId = freezed,Object? categoryId = freezed,Object? spaceId = freezed,Object? note = null,Object? receiptName = freezed,Object? occurredAt = null,}) {
  return _then(TransactionDraft(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,spaceId: freezed == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,receiptName: freezed == receiptName ? _self.receiptName : receiptName // ignore: cast_nullable_to_non_nullable
as String?,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionDraft].
extension TransactionDraftPatterns on TransactionDraft {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionDraft() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionDraft value)  $default,){
final _that = this;
switch (_that) {
case _TransactionDraft():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionDraft value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionDraft() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  TransactionType type,  int amountMinor,  String accountId,  String? toAccountId,  String? categoryId,  String? spaceId,  String note,  String? receiptName,  DateTime occurredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionDraft() when $default != null:
return $default(_that.id,_that.type,_that.amountMinor,_that.accountId,_that.toAccountId,_that.categoryId,_that.spaceId,_that.note,_that.receiptName,_that.occurredAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  TransactionType type,  int amountMinor,  String accountId,  String? toAccountId,  String? categoryId,  String? spaceId,  String note,  String? receiptName,  DateTime occurredAt)  $default,) {final _that = this;
switch (_that) {
case _TransactionDraft():
return $default(_that.id,_that.type,_that.amountMinor,_that.accountId,_that.toAccountId,_that.categoryId,_that.spaceId,_that.note,_that.receiptName,_that.occurredAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  TransactionType type,  int amountMinor,  String accountId,  String? toAccountId,  String? categoryId,  String? spaceId,  String note,  String? receiptName,  DateTime occurredAt)?  $default,) {final _that = this;
switch (_that) {
case _TransactionDraft() when $default != null:
return $default(_that.id,_that.type,_that.amountMinor,_that.accountId,_that.toAccountId,_that.categoryId,_that.spaceId,_that.note,_that.receiptName,_that.occurredAt);case _:
  return null;

}
}

}

/// @nodoc


class _TransactionDraft extends TransactionDraft {
  const _TransactionDraft({this.id, required this.type, required this.amountMinor, required this.accountId, this.toAccountId, this.categoryId, this.spaceId, this.note = '', this.receiptName, required this.occurredAt}): super._();
  

@override final  String? id;
@override final  TransactionType type;
@override final  int amountMinor;
@override final  String accountId;
@override final  String? toAccountId;
@override final  String? categoryId;
/// The default space when null. Ignored for transfers.
@override final  String? spaceId;
@override@JsonKey() final  String note;
@override final  String? receiptName;
@override final  DateTime occurredAt;

/// Create a copy of TransactionDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionDraftCopyWith<_TransactionDraft> get copyWith => __$TransactionDraftCopyWithImpl<_TransactionDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.toAccountId, toAccountId) || other.toAccountId == toAccountId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.note, note) || other.note == note)&&(identical(other.receiptName, receiptName) || other.receiptName == receiptName)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,type,amountMinor,accountId,toAccountId,categoryId,spaceId,note,receiptName,occurredAt);
}

@override
String toString() {
    return 'TransactionDraft(id: $id, type: $type, amountMinor: $amountMinor, accountId: $accountId, toAccountId: $toAccountId, categoryId: $categoryId, spaceId: $spaceId, note: $note, receiptName: $receiptName, occurredAt: $occurredAt)';
}


}

/// @nodoc
abstract mixin class _$TransactionDraftCopyWith<$Res> implements $TransactionDraftCopyWith<$Res> {
  factory _$TransactionDraftCopyWith(_TransactionDraft value, $Res Function(_TransactionDraft) _then) = __$TransactionDraftCopyWithImpl;
@override @useResult
$Res call({
 String? id, TransactionType type, int amountMinor, String accountId, String? toAccountId, String? categoryId, String? spaceId, String note, String? receiptName, DateTime occurredAt
});




}
/// @nodoc
class __$TransactionDraftCopyWithImpl<$Res>
    implements _$TransactionDraftCopyWith<$Res> {
  __$TransactionDraftCopyWithImpl(this._self, this._then);

  final _TransactionDraft _self;
  final $Res Function(_TransactionDraft) _then;

/// Create a copy of TransactionDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? type = null,Object? amountMinor = null,Object? accountId = null,Object? toAccountId = freezed,Object? categoryId = freezed,Object? spaceId = freezed,Object? note = null,Object? receiptName = freezed,Object? occurredAt = null,}) {
  return _then(_TransactionDraft(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,spaceId: freezed == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,receiptName: freezed == receiptName ? _self.receiptName : receiptName // ignore: cast_nullable_to_non_nullable
as String?,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$MonthSummary {

 int get incomeMinor; int get expenseMinor;
/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthSummaryCopyWith<MonthSummary> get copyWith => _$MonthSummaryCopyWithImpl<MonthSummary>(this as MonthSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MonthSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthSummary&&(identical(other.incomeMinor, _this.incomeMinor) || other.incomeMinor == _this.incomeMinor)&&(identical(other.expenseMinor, _this.expenseMinor) || other.expenseMinor == _this.expenseMinor));
}


@override
int get hashCode {
  final _this = this as MonthSummary;
  return Object.hash(runtimeType,_this.incomeMinor,_this.expenseMinor);
}

@override
String toString() {
  final _this = this as MonthSummary;
  return 'MonthSummary(incomeMinor: ${_this.incomeMinor}, expenseMinor: ${_this.expenseMinor})';
}


}

/// @nodoc
abstract mixin class $MonthSummaryCopyWith<$Res>  {
  factory $MonthSummaryCopyWith(MonthSummary value, $Res Function(MonthSummary) _then) = _$MonthSummaryCopyWithImpl;
@useResult
$Res call({
 int incomeMinor, int expenseMinor
});




}
/// @nodoc
class _$MonthSummaryCopyWithImpl<$Res>
    implements $MonthSummaryCopyWith<$Res> {
  _$MonthSummaryCopyWithImpl(this._self, this._then);

  final MonthSummary _self;
  final $Res Function(MonthSummary) _then;

/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? incomeMinor = null,Object? expenseMinor = null,}) {
  return _then(MonthSummary(
incomeMinor: null == incomeMinor ? _self.incomeMinor : incomeMinor // ignore: cast_nullable_to_non_nullable
as int,expenseMinor: null == expenseMinor ? _self.expenseMinor : expenseMinor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthSummary].
extension MonthSummaryPatterns on MonthSummary {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthSummary value)  $default,){
final _that = this;
switch (_that) {
case _MonthSummary():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthSummary value)?  $default,){
final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int incomeMinor,  int expenseMinor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
return $default(_that.incomeMinor,_that.expenseMinor);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int incomeMinor,  int expenseMinor)  $default,) {final _that = this;
switch (_that) {
case _MonthSummary():
return $default(_that.incomeMinor,_that.expenseMinor);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int incomeMinor,  int expenseMinor)?  $default,) {final _that = this;
switch (_that) {
case _MonthSummary() when $default != null:
return $default(_that.incomeMinor,_that.expenseMinor);case _:
  return null;

}
}

}

/// @nodoc


class _MonthSummary implements MonthSummary {
  const _MonthSummary({required this.incomeMinor, required this.expenseMinor});
  

@override final  int incomeMinor;
@override final  int expenseMinor;

/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthSummaryCopyWith<_MonthSummary> get copyWith => __$MonthSummaryCopyWithImpl<_MonthSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthSummary&&(identical(other.incomeMinor, incomeMinor) || other.incomeMinor == incomeMinor)&&(identical(other.expenseMinor, expenseMinor) || other.expenseMinor == expenseMinor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,incomeMinor,expenseMinor);
}

@override
String toString() {
    return 'MonthSummary(incomeMinor: $incomeMinor, expenseMinor: $expenseMinor)';
}


}

/// @nodoc
abstract mixin class _$MonthSummaryCopyWith<$Res> implements $MonthSummaryCopyWith<$Res> {
  factory _$MonthSummaryCopyWith(_MonthSummary value, $Res Function(_MonthSummary) _then) = __$MonthSummaryCopyWithImpl;
@override @useResult
$Res call({
 int incomeMinor, int expenseMinor
});




}
/// @nodoc
class __$MonthSummaryCopyWithImpl<$Res>
    implements _$MonthSummaryCopyWith<$Res> {
  __$MonthSummaryCopyWithImpl(this._self, this._then);

  final _MonthSummary _self;
  final $Res Function(_MonthSummary) _then;

/// Create a copy of MonthSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? incomeMinor = null,Object? expenseMinor = null,}) {
  return _then(_MonthSummary(
incomeMinor: null == incomeMinor ? _self.incomeMinor : incomeMinor // ignore: cast_nullable_to_non_nullable
as int,expenseMinor: null == expenseMinor ? _self.expenseMinor : expenseMinor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
