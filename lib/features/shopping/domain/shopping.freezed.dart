// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shopping.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShoppingSpace {

 String get id; String get name; bool get isDefault;/// Money left to spend. Negative when more was spent than came in.
 int get balanceMinor;/// Spending, bazar included.
 int get todayMinor; int get monthMinor;/// The name of an accent colour. Null for the usual one.
 String? get color;/// The key of a picture, or [photoPrefix] and a file name. Null for the
/// usual one.
 String? get avatar;
/// Create a copy of ShoppingSpace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingSpaceCopyWith<ShoppingSpace> get copyWith => _$ShoppingSpaceCopyWithImpl<ShoppingSpace>(this as ShoppingSpace, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShoppingSpace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingSpace&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.isDefault, _this.isDefault) || other.isDefault == _this.isDefault)&&(identical(other.balanceMinor, _this.balanceMinor) || other.balanceMinor == _this.balanceMinor)&&(identical(other.todayMinor, _this.todayMinor) || other.todayMinor == _this.todayMinor)&&(identical(other.monthMinor, _this.monthMinor) || other.monthMinor == _this.monthMinor)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar));
}


@override
int get hashCode {
  final _this = this as ShoppingSpace;
  return Object.hash(runtimeType,_this.id,_this.name,_this.isDefault,_this.balanceMinor,_this.todayMinor,_this.monthMinor,_this.color,_this.avatar);
}

@override
String toString() {
  final _this = this as ShoppingSpace;
  return 'ShoppingSpace(id: ${_this.id}, name: ${_this.name}, isDefault: ${_this.isDefault}, balanceMinor: ${_this.balanceMinor}, todayMinor: ${_this.todayMinor}, monthMinor: ${_this.monthMinor}, color: ${_this.color}, avatar: ${_this.avatar})';
}


}

/// @nodoc
abstract mixin class $ShoppingSpaceCopyWith<$Res>  {
  factory $ShoppingSpaceCopyWith(ShoppingSpace value, $Res Function(ShoppingSpace) _then) = _$ShoppingSpaceCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool isDefault, int balanceMinor, int todayMinor, int monthMinor, String? color, String? avatar
});




}
/// @nodoc
class _$ShoppingSpaceCopyWithImpl<$Res>
    implements $ShoppingSpaceCopyWith<$Res> {
  _$ShoppingSpaceCopyWithImpl(this._self, this._then);

  final ShoppingSpace _self;
  final $Res Function(ShoppingSpace) _then;

/// Create a copy of ShoppingSpace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? isDefault = null,Object? balanceMinor = null,Object? todayMinor = null,Object? monthMinor = null,Object? color = freezed,Object? avatar = freezed,}) {
  return _then(ShoppingSpace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,balanceMinor: null == balanceMinor ? _self.balanceMinor : balanceMinor // ignore: cast_nullable_to_non_nullable
as int,todayMinor: null == todayMinor ? _self.todayMinor : todayMinor // ignore: cast_nullable_to_non_nullable
as int,monthMinor: null == monthMinor ? _self.monthMinor : monthMinor // ignore: cast_nullable_to_non_nullable
as int,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingSpace].
extension ShoppingSpacePatterns on ShoppingSpace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingSpace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingSpace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingSpace value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingSpace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingSpace value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingSpace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool isDefault,  int balanceMinor,  int todayMinor,  int monthMinor,  String? color,  String? avatar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingSpace() when $default != null:
return $default(_that.id,_that.name,_that.isDefault,_that.balanceMinor,_that.todayMinor,_that.monthMinor,_that.color,_that.avatar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool isDefault,  int balanceMinor,  int todayMinor,  int monthMinor,  String? color,  String? avatar)  $default,) {final _that = this;
switch (_that) {
case _ShoppingSpace():
return $default(_that.id,_that.name,_that.isDefault,_that.balanceMinor,_that.todayMinor,_that.monthMinor,_that.color,_that.avatar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool isDefault,  int balanceMinor,  int todayMinor,  int monthMinor,  String? color,  String? avatar)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingSpace() when $default != null:
return $default(_that.id,_that.name,_that.isDefault,_that.balanceMinor,_that.todayMinor,_that.monthMinor,_that.color,_that.avatar);case _:
  return null;

}
}

}

/// @nodoc


class _ShoppingSpace extends ShoppingSpace {
  const _ShoppingSpace({required this.id, required this.name, required this.isDefault, required this.balanceMinor, required this.todayMinor, required this.monthMinor, this.color, this.avatar}): super._();
  

@override final  String id;
@override final  String name;
@override final  bool isDefault;
/// Money left to spend. Negative when more was spent than came in.
@override final  int balanceMinor;
/// Spending, bazar included.
@override final  int todayMinor;
@override final  int monthMinor;
/// The name of an accent colour. Null for the usual one.
@override final  String? color;
/// The key of a picture, or [photoPrefix] and a file name. Null for the
/// usual one.
@override final  String? avatar;

/// Create a copy of ShoppingSpace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingSpaceCopyWith<_ShoppingSpace> get copyWith => __$ShoppingSpaceCopyWithImpl<_ShoppingSpace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingSpace&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.balanceMinor, balanceMinor) || other.balanceMinor == balanceMinor)&&(identical(other.todayMinor, todayMinor) || other.todayMinor == todayMinor)&&(identical(other.monthMinor, monthMinor) || other.monthMinor == monthMinor)&&(identical(other.color, color) || other.color == color)&&(identical(other.avatar, avatar) || other.avatar == avatar));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,isDefault,balanceMinor,todayMinor,monthMinor,color,avatar);
}

@override
String toString() {
    return 'ShoppingSpace(id: $id, name: $name, isDefault: $isDefault, balanceMinor: $balanceMinor, todayMinor: $todayMinor, monthMinor: $monthMinor, color: $color, avatar: $avatar)';
}


}

/// @nodoc
abstract mixin class _$ShoppingSpaceCopyWith<$Res> implements $ShoppingSpaceCopyWith<$Res> {
  factory _$ShoppingSpaceCopyWith(_ShoppingSpace value, $Res Function(_ShoppingSpace) _then) = __$ShoppingSpaceCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool isDefault, int balanceMinor, int todayMinor, int monthMinor, String? color, String? avatar
});




}
/// @nodoc
class __$ShoppingSpaceCopyWithImpl<$Res>
    implements _$ShoppingSpaceCopyWith<$Res> {
  __$ShoppingSpaceCopyWithImpl(this._self, this._then);

  final _ShoppingSpace _self;
  final $Res Function(_ShoppingSpace) _then;

/// Create a copy of ShoppingSpace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? isDefault = null,Object? balanceMinor = null,Object? todayMinor = null,Object? monthMinor = null,Object? color = freezed,Object? avatar = freezed,}) {
  return _then(_ShoppingSpace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,balanceMinor: null == balanceMinor ? _self.balanceMinor : balanceMinor // ignore: cast_nullable_to_non_nullable
as int,todayMinor: null == todayMinor ? _self.todayMinor : todayMinor // ignore: cast_nullable_to_non_nullable
as int,monthMinor: null == monthMinor ? _self.monthMinor : monthMinor // ignore: cast_nullable_to_non_nullable
as int,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ShoppingList {

 String get id; String get spaceId; String get spaceName; DateTime get day; int get totalMinor; int get itemCount; int get boughtCount;/// Account the bought items were paid from; null while nothing is bought.
 String? get accountId;/// Tells apart the lists of one day. The usual list of a day has none.
 String? get name;
/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingListCopyWith<ShoppingList> get copyWith => _$ShoppingListCopyWithImpl<ShoppingList>(this as ShoppingList, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShoppingList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingList&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.spaceId, _this.spaceId) || other.spaceId == _this.spaceId)&&(identical(other.spaceName, _this.spaceName) || other.spaceName == _this.spaceName)&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.totalMinor, _this.totalMinor) || other.totalMinor == _this.totalMinor)&&(identical(other.itemCount, _this.itemCount) || other.itemCount == _this.itemCount)&&(identical(other.boughtCount, _this.boughtCount) || other.boughtCount == _this.boughtCount)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.name, _this.name) || other.name == _this.name));
}


@override
int get hashCode {
  final _this = this as ShoppingList;
  return Object.hash(runtimeType,_this.id,_this.spaceId,_this.spaceName,_this.day,_this.totalMinor,_this.itemCount,_this.boughtCount,_this.accountId,_this.name);
}

@override
String toString() {
  final _this = this as ShoppingList;
  return 'ShoppingList(id: ${_this.id}, spaceId: ${_this.spaceId}, spaceName: ${_this.spaceName}, day: ${_this.day}, totalMinor: ${_this.totalMinor}, itemCount: ${_this.itemCount}, boughtCount: ${_this.boughtCount}, accountId: ${_this.accountId}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $ShoppingListCopyWith<$Res>  {
  factory $ShoppingListCopyWith(ShoppingList value, $Res Function(ShoppingList) _then) = _$ShoppingListCopyWithImpl;
@useResult
$Res call({
 String id, String spaceId, String spaceName, DateTime day, int totalMinor, int itemCount, int boughtCount, String? accountId, String? name
});




}
/// @nodoc
class _$ShoppingListCopyWithImpl<$Res>
    implements $ShoppingListCopyWith<$Res> {
  _$ShoppingListCopyWithImpl(this._self, this._then);

  final ShoppingList _self;
  final $Res Function(ShoppingList) _then;

/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? spaceId = null,Object? spaceName = null,Object? day = null,Object? totalMinor = null,Object? itemCount = null,Object? boughtCount = null,Object? accountId = freezed,Object? name = freezed,}) {
  return _then(ShoppingList(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,spaceId: null == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String,spaceName: null == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,totalMinor: null == totalMinor ? _self.totalMinor : totalMinor // ignore: cast_nullable_to_non_nullable
as int,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,boughtCount: null == boughtCount ? _self.boughtCount : boughtCount // ignore: cast_nullable_to_non_nullable
as int,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingList].
extension ShoppingListPatterns on ShoppingList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingList value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingList value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String spaceId,  String spaceName,  DateTime day,  int totalMinor,  int itemCount,  int boughtCount,  String? accountId,  String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
return $default(_that.id,_that.spaceId,_that.spaceName,_that.day,_that.totalMinor,_that.itemCount,_that.boughtCount,_that.accountId,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String spaceId,  String spaceName,  DateTime day,  int totalMinor,  int itemCount,  int boughtCount,  String? accountId,  String? name)  $default,) {final _that = this;
switch (_that) {
case _ShoppingList():
return $default(_that.id,_that.spaceId,_that.spaceName,_that.day,_that.totalMinor,_that.itemCount,_that.boughtCount,_that.accountId,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String spaceId,  String spaceName,  DateTime day,  int totalMinor,  int itemCount,  int boughtCount,  String? accountId,  String? name)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingList() when $default != null:
return $default(_that.id,_that.spaceId,_that.spaceName,_that.day,_that.totalMinor,_that.itemCount,_that.boughtCount,_that.accountId,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _ShoppingList extends ShoppingList {
  const _ShoppingList({required this.id, required this.spaceId, required this.spaceName, required this.day, required this.totalMinor, required this.itemCount, required this.boughtCount, this.accountId, this.name}): super._();
  

@override final  String id;
@override final  String spaceId;
@override final  String spaceName;
@override final  DateTime day;
@override final  int totalMinor;
@override final  int itemCount;
@override final  int boughtCount;
/// Account the bought items were paid from; null while nothing is bought.
@override final  String? accountId;
/// Tells apart the lists of one day. The usual list of a day has none.
@override final  String? name;

/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingListCopyWith<_ShoppingList> get copyWith => __$ShoppingListCopyWithImpl<_ShoppingList>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingList&&(identical(other.id, id) || other.id == id)&&(identical(other.spaceId, spaceId) || other.spaceId == spaceId)&&(identical(other.spaceName, spaceName) || other.spaceName == spaceName)&&(identical(other.day, day) || other.day == day)&&(identical(other.totalMinor, totalMinor) || other.totalMinor == totalMinor)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.boughtCount, boughtCount) || other.boughtCount == boughtCount)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,spaceId,spaceName,day,totalMinor,itemCount,boughtCount,accountId,name);
}

@override
String toString() {
    return 'ShoppingList(id: $id, spaceId: $spaceId, spaceName: $spaceName, day: $day, totalMinor: $totalMinor, itemCount: $itemCount, boughtCount: $boughtCount, accountId: $accountId, name: $name)';
}


}

/// @nodoc
abstract mixin class _$ShoppingListCopyWith<$Res> implements $ShoppingListCopyWith<$Res> {
  factory _$ShoppingListCopyWith(_ShoppingList value, $Res Function(_ShoppingList) _then) = __$ShoppingListCopyWithImpl;
@override @useResult
$Res call({
 String id, String spaceId, String spaceName, DateTime day, int totalMinor, int itemCount, int boughtCount, String? accountId, String? name
});




}
/// @nodoc
class __$ShoppingListCopyWithImpl<$Res>
    implements _$ShoppingListCopyWith<$Res> {
  __$ShoppingListCopyWithImpl(this._self, this._then);

  final _ShoppingList _self;
  final $Res Function(_ShoppingList) _then;

/// Create a copy of ShoppingList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? spaceId = null,Object? spaceName = null,Object? day = null,Object? totalMinor = null,Object? itemCount = null,Object? boughtCount = null,Object? accountId = freezed,Object? name = freezed,}) {
  return _then(_ShoppingList(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,spaceId: null == spaceId ? _self.spaceId : spaceId // ignore: cast_nullable_to_non_nullable
as String,spaceName: null == spaceName ? _self.spaceName : spaceName // ignore: cast_nullable_to_non_nullable
as String,day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,totalMinor: null == totalMinor ? _self.totalMinor : totalMinor // ignore: cast_nullable_to_non_nullable
as int,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,boughtCount: null == boughtCount ? _self.boughtCount : boughtCount // ignore: cast_nullable_to_non_nullable
as int,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ShoppingItem {

 String? get id; String get name; int get quantityMilli; ShoppingUnit get unit;/// Null until the item is bought.
 int? get unitPriceMinor;
/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShoppingItemCopyWith<ShoppingItem> get copyWith => _$ShoppingItemCopyWithImpl<ShoppingItem>(this as ShoppingItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShoppingItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShoppingItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.quantityMilli, _this.quantityMilli) || other.quantityMilli == _this.quantityMilli)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.unitPriceMinor, _this.unitPriceMinor) || other.unitPriceMinor == _this.unitPriceMinor));
}


@override
int get hashCode {
  final _this = this as ShoppingItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.quantityMilli,_this.unit,_this.unitPriceMinor);
}

@override
String toString() {
  final _this = this as ShoppingItem;
  return 'ShoppingItem(id: ${_this.id}, name: ${_this.name}, quantityMilli: ${_this.quantityMilli}, unit: ${_this.unit}, unitPriceMinor: ${_this.unitPriceMinor})';
}


}

/// @nodoc
abstract mixin class $ShoppingItemCopyWith<$Res>  {
  factory $ShoppingItemCopyWith(ShoppingItem value, $Res Function(ShoppingItem) _then) = _$ShoppingItemCopyWithImpl;
@useResult
$Res call({
 String? id, String name, int quantityMilli, ShoppingUnit unit, int? unitPriceMinor
});




}
/// @nodoc
class _$ShoppingItemCopyWithImpl<$Res>
    implements $ShoppingItemCopyWith<$Res> {
  _$ShoppingItemCopyWithImpl(this._self, this._then);

  final ShoppingItem _self;
  final $Res Function(ShoppingItem) _then;

/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = null,Object? quantityMilli = null,Object? unit = null,Object? unitPriceMinor = freezed,}) {
  return _then(ShoppingItem(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantityMilli: null == quantityMilli ? _self.quantityMilli : quantityMilli // ignore: cast_nullable_to_non_nullable
as int,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as ShoppingUnit,unitPriceMinor: freezed == unitPriceMinor ? _self.unitPriceMinor : unitPriceMinor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShoppingItem].
extension ShoppingItemPatterns on ShoppingItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShoppingItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShoppingItem value)  $default,){
final _that = this;
switch (_that) {
case _ShoppingItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShoppingItem value)?  $default,){
final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String name,  int quantityMilli,  ShoppingUnit unit,  int? unitPriceMinor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
return $default(_that.id,_that.name,_that.quantityMilli,_that.unit,_that.unitPriceMinor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String name,  int quantityMilli,  ShoppingUnit unit,  int? unitPriceMinor)  $default,) {final _that = this;
switch (_that) {
case _ShoppingItem():
return $default(_that.id,_that.name,_that.quantityMilli,_that.unit,_that.unitPriceMinor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String name,  int quantityMilli,  ShoppingUnit unit,  int? unitPriceMinor)?  $default,) {final _that = this;
switch (_that) {
case _ShoppingItem() when $default != null:
return $default(_that.id,_that.name,_that.quantityMilli,_that.unit,_that.unitPriceMinor);case _:
  return null;

}
}

}

/// @nodoc


class _ShoppingItem extends ShoppingItem {
  const _ShoppingItem({this.id, required this.name, required this.quantityMilli, required this.unit, this.unitPriceMinor}): super._();
  

@override final  String? id;
@override final  String name;
@override final  int quantityMilli;
@override final  ShoppingUnit unit;
/// Null until the item is bought.
@override final  int? unitPriceMinor;

/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShoppingItemCopyWith<_ShoppingItem> get copyWith => __$ShoppingItemCopyWithImpl<_ShoppingItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShoppingItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.quantityMilli, quantityMilli) || other.quantityMilli == quantityMilli)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPriceMinor, unitPriceMinor) || other.unitPriceMinor == unitPriceMinor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,quantityMilli,unit,unitPriceMinor);
}

@override
String toString() {
    return 'ShoppingItem(id: $id, name: $name, quantityMilli: $quantityMilli, unit: $unit, unitPriceMinor: $unitPriceMinor)';
}


}

/// @nodoc
abstract mixin class _$ShoppingItemCopyWith<$Res> implements $ShoppingItemCopyWith<$Res> {
  factory _$ShoppingItemCopyWith(_ShoppingItem value, $Res Function(_ShoppingItem) _then) = __$ShoppingItemCopyWithImpl;
@override @useResult
$Res call({
 String? id, String name, int quantityMilli, ShoppingUnit unit, int? unitPriceMinor
});




}
/// @nodoc
class __$ShoppingItemCopyWithImpl<$Res>
    implements _$ShoppingItemCopyWith<$Res> {
  __$ShoppingItemCopyWithImpl(this._self, this._then);

  final _ShoppingItem _self;
  final $Res Function(_ShoppingItem) _then;

/// Create a copy of ShoppingItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = null,Object? quantityMilli = null,Object? unit = null,Object? unitPriceMinor = freezed,}) {
  return _then(_ShoppingItem(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,quantityMilli: null == quantityMilli ? _self.quantityMilli : quantityMilli // ignore: cast_nullable_to_non_nullable
as int,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as ShoppingUnit,unitPriceMinor: freezed == unitPriceMinor ? _self.unitPriceMinor : unitPriceMinor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
