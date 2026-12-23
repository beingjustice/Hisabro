// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CategoryBudget {

 TxCategory get category; int get spentMinor; int? get limitMinor;
/// Create a copy of CategoryBudget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryBudgetCopyWith<CategoryBudget> get copyWith => _$CategoryBudgetCopyWithImpl<CategoryBudget>(this as CategoryBudget, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CategoryBudget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryBudget&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.spentMinor, _this.spentMinor) || other.spentMinor == _this.spentMinor)&&(identical(other.limitMinor, _this.limitMinor) || other.limitMinor == _this.limitMinor));
}


@override
int get hashCode {
  final _this = this as CategoryBudget;
  return Object.hash(runtimeType,_this.category,_this.spentMinor,_this.limitMinor);
}

@override
String toString() {
  final _this = this as CategoryBudget;
  return 'CategoryBudget(category: ${_this.category}, spentMinor: ${_this.spentMinor}, limitMinor: ${_this.limitMinor})';
}


}

/// @nodoc
abstract mixin class $CategoryBudgetCopyWith<$Res>  {
  factory $CategoryBudgetCopyWith(CategoryBudget value, $Res Function(CategoryBudget) _then) = _$CategoryBudgetCopyWithImpl;
@useResult
$Res call({
 TxCategory category, int spentMinor, int? limitMinor
});


$TxCategoryCopyWith<$Res> get category;

}
/// @nodoc
class _$CategoryBudgetCopyWithImpl<$Res>
    implements $CategoryBudgetCopyWith<$Res> {
  _$CategoryBudgetCopyWithImpl(this._self, this._then);

  final CategoryBudget _self;
  final $Res Function(CategoryBudget) _then;

/// Create a copy of CategoryBudget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = null,Object? spentMinor = null,Object? limitMinor = freezed,}) {
  return _then(CategoryBudget(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TxCategory,spentMinor: null == spentMinor ? _self.spentMinor : spentMinor // ignore: cast_nullable_to_non_nullable
as int,limitMinor: freezed == limitMinor ? _self.limitMinor : limitMinor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of CategoryBudget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TxCategoryCopyWith<$Res> get category {
  
  return $TxCategoryCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// Adds pattern-matching-related methods to [CategoryBudget].
extension CategoryBudgetPatterns on CategoryBudget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryBudget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryBudget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryBudget value)  $default,){
final _that = this;
switch (_that) {
case _CategoryBudget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryBudget value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryBudget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TxCategory category,  int spentMinor,  int? limitMinor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryBudget() when $default != null:
return $default(_that.category,_that.spentMinor,_that.limitMinor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TxCategory category,  int spentMinor,  int? limitMinor)  $default,) {final _that = this;
switch (_that) {
case _CategoryBudget():
return $default(_that.category,_that.spentMinor,_that.limitMinor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TxCategory category,  int spentMinor,  int? limitMinor)?  $default,) {final _that = this;
switch (_that) {
case _CategoryBudget() when $default != null:
return $default(_that.category,_that.spentMinor,_that.limitMinor);case _:
  return null;

}
}

}

/// @nodoc


class _CategoryBudget implements CategoryBudget {
  const _CategoryBudget({required this.category, required this.spentMinor, this.limitMinor});
  

@override final  TxCategory category;
@override final  int spentMinor;
@override final  int? limitMinor;

/// Create a copy of CategoryBudget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryBudgetCopyWith<_CategoryBudget> get copyWith => __$CategoryBudgetCopyWithImpl<_CategoryBudget>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryBudget&&(identical(other.category, category) || other.category == category)&&(identical(other.spentMinor, spentMinor) || other.spentMinor == spentMinor)&&(identical(other.limitMinor, limitMinor) || other.limitMinor == limitMinor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,category,spentMinor,limitMinor);
}

@override
String toString() {
    return 'CategoryBudget(category: $category, spentMinor: $spentMinor, limitMinor: $limitMinor)';
}


}

/// @nodoc
abstract mixin class _$CategoryBudgetCopyWith<$Res> implements $CategoryBudgetCopyWith<$Res> {
  factory _$CategoryBudgetCopyWith(_CategoryBudget value, $Res Function(_CategoryBudget) _then) = __$CategoryBudgetCopyWithImpl;
@override @useResult
$Res call({
 TxCategory category, int spentMinor, int? limitMinor
});


@override $TxCategoryCopyWith<$Res> get category;

}
/// @nodoc
class __$CategoryBudgetCopyWithImpl<$Res>
    implements _$CategoryBudgetCopyWith<$Res> {
  __$CategoryBudgetCopyWithImpl(this._self, this._then);

  final _CategoryBudget _self;
  final $Res Function(_CategoryBudget) _then;

/// Create a copy of CategoryBudget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = null,Object? spentMinor = null,Object? limitMinor = freezed,}) {
  return _then(_CategoryBudget(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TxCategory,spentMinor: null == spentMinor ? _self.spentMinor : spentMinor // ignore: cast_nullable_to_non_nullable
as int,limitMinor: freezed == limitMinor ? _self.limitMinor : limitMinor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of CategoryBudget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TxCategoryCopyWith<$Res> get category {
  
  return $TxCategoryCopyWith<$Res>(_self.category, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}

// dart format on
