// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Debt {

 String get id; String get person; DebtDirection get direction; int get principalMinor; int get repaidMinor; String get note; DateTime? get dueAt;
/// Create a copy of Debt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtCopyWith<Debt> get copyWith => _$DebtCopyWithImpl<Debt>(this as Debt, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Debt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Debt&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.person, _this.person) || other.person == _this.person)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.principalMinor, _this.principalMinor) || other.principalMinor == _this.principalMinor)&&(identical(other.repaidMinor, _this.repaidMinor) || other.repaidMinor == _this.repaidMinor)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.dueAt, _this.dueAt) || other.dueAt == _this.dueAt));
}


@override
int get hashCode {
  final _this = this as Debt;
  return Object.hash(runtimeType,_this.id,_this.person,_this.direction,_this.principalMinor,_this.repaidMinor,_this.note,_this.dueAt);
}

@override
String toString() {
  final _this = this as Debt;
  return 'Debt(id: ${_this.id}, person: ${_this.person}, direction: ${_this.direction}, principalMinor: ${_this.principalMinor}, repaidMinor: ${_this.repaidMinor}, note: ${_this.note}, dueAt: ${_this.dueAt})';
}


}

/// @nodoc
abstract mixin class $DebtCopyWith<$Res>  {
  factory $DebtCopyWith(Debt value, $Res Function(Debt) _then) = _$DebtCopyWithImpl;
@useResult
$Res call({
 String id, String person, DebtDirection direction, int principalMinor, int repaidMinor, String note, DateTime? dueAt
});




}
/// @nodoc
class _$DebtCopyWithImpl<$Res>
    implements $DebtCopyWith<$Res> {
  _$DebtCopyWithImpl(this._self, this._then);

  final Debt _self;
  final $Res Function(Debt) _then;

/// Create a copy of Debt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? person = null,Object? direction = null,Object? principalMinor = null,Object? repaidMinor = null,Object? note = null,Object? dueAt = freezed,}) {
  return _then(Debt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as DebtDirection,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,repaidMinor: null == repaidMinor ? _self.repaidMinor : repaidMinor // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Debt].
extension DebtPatterns on Debt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Debt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Debt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Debt value)  $default,){
final _that = this;
switch (_that) {
case _Debt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Debt value)?  $default,){
final _that = this;
switch (_that) {
case _Debt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String person,  DebtDirection direction,  int principalMinor,  int repaidMinor,  String note,  DateTime? dueAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Debt() when $default != null:
return $default(_that.id,_that.person,_that.direction,_that.principalMinor,_that.repaidMinor,_that.note,_that.dueAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String person,  DebtDirection direction,  int principalMinor,  int repaidMinor,  String note,  DateTime? dueAt)  $default,) {final _that = this;
switch (_that) {
case _Debt():
return $default(_that.id,_that.person,_that.direction,_that.principalMinor,_that.repaidMinor,_that.note,_that.dueAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String person,  DebtDirection direction,  int principalMinor,  int repaidMinor,  String note,  DateTime? dueAt)?  $default,) {final _that = this;
switch (_that) {
case _Debt() when $default != null:
return $default(_that.id,_that.person,_that.direction,_that.principalMinor,_that.repaidMinor,_that.note,_that.dueAt);case _:
  return null;

}
}

}

/// @nodoc


class _Debt extends Debt {
  const _Debt({required this.id, required this.person, required this.direction, required this.principalMinor, required this.repaidMinor, required this.note, this.dueAt}): super._();
  

@override final  String id;
@override final  String person;
@override final  DebtDirection direction;
@override final  int principalMinor;
@override final  int repaidMinor;
@override final  String note;
@override final  DateTime? dueAt;

/// Create a copy of Debt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtCopyWith<_Debt> get copyWith => __$DebtCopyWithImpl<_Debt>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Debt&&(identical(other.id, id) || other.id == id)&&(identical(other.person, person) || other.person == person)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.repaidMinor, repaidMinor) || other.repaidMinor == repaidMinor)&&(identical(other.note, note) || other.note == note)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,person,direction,principalMinor,repaidMinor,note,dueAt);
}

@override
String toString() {
    return 'Debt(id: $id, person: $person, direction: $direction, principalMinor: $principalMinor, repaidMinor: $repaidMinor, note: $note, dueAt: $dueAt)';
}


}

/// @nodoc
abstract mixin class _$DebtCopyWith<$Res> implements $DebtCopyWith<$Res> {
  factory _$DebtCopyWith(_Debt value, $Res Function(_Debt) _then) = __$DebtCopyWithImpl;
@override @useResult
$Res call({
 String id, String person, DebtDirection direction, int principalMinor, int repaidMinor, String note, DateTime? dueAt
});




}
/// @nodoc
class __$DebtCopyWithImpl<$Res>
    implements _$DebtCopyWith<$Res> {
  __$DebtCopyWithImpl(this._self, this._then);

  final _Debt _self;
  final $Res Function(_Debt) _then;

/// Create a copy of Debt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? person = null,Object? direction = null,Object? principalMinor = null,Object? repaidMinor = null,Object? note = null,Object? dueAt = freezed,}) {
  return _then(_Debt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as DebtDirection,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,repaidMinor: null == repaidMinor ? _self.repaidMinor : repaidMinor // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
