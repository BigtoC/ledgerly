// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BackupState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BackupState()';
}


}

/// @nodoc
class $BackupStateCopyWith<$Res>  {
$BackupStateCopyWith(BackupState _, $Res Function(BackupState) __);
}


/// Adds pattern-matching-related methods to [BackupState].
extension BackupStatePatterns on BackupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BackupIdle value)?  idle,TResult Function( BackupWorking value)?  working,TResult Function( BackupFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BackupIdle() when idle != null:
return idle(_that);case BackupWorking() when working != null:
return working(_that);case BackupFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BackupIdle value)  idle,required TResult Function( BackupWorking value)  working,required TResult Function( BackupFailed value)  failed,}){
final _that = this;
switch (_that) {
case BackupIdle():
return idle(_that);case BackupWorking():
return working(_that);case BackupFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BackupIdle value)?  idle,TResult? Function( BackupWorking value)?  working,TResult? Function( BackupFailed value)?  failed,}){
final _that = this;
switch (_that) {
case BackupIdle() when idle != null:
return idle(_that);case BackupWorking() when working != null:
return working(_that);case BackupFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( BackupJob job)?  working,TResult Function( BackupFailure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BackupIdle() when idle != null:
return idle();case BackupWorking() when working != null:
return working(_that.job);case BackupFailed() when failed != null:
return failed(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( BackupJob job)  working,required TResult Function( BackupFailure failure)  failed,}) {final _that = this;
switch (_that) {
case BackupIdle():
return idle();case BackupWorking():
return working(_that.job);case BackupFailed():
return failed(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( BackupJob job)?  working,TResult? Function( BackupFailure failure)?  failed,}) {final _that = this;
switch (_that) {
case BackupIdle() when idle != null:
return idle();case BackupWorking() when working != null:
return working(_that.job);case BackupFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class BackupIdle implements BackupState {
  const BackupIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BackupState.idle()';
}


}




/// @nodoc


class BackupWorking implements BackupState {
  const BackupWorking(this.job);
  

 final  BackupJob job;

/// Create a copy of BackupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupWorkingCopyWith<BackupWorking> get copyWith => _$BackupWorkingCopyWithImpl<BackupWorking>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupWorking&&(identical(other.job, job) || other.job == job));
}


@override
int get hashCode {
    return Object.hash(runtimeType,job);
}

@override
String toString() {
    return 'BackupState.working(job: $job)';
}


}

/// @nodoc
abstract mixin class $BackupWorkingCopyWith<$Res> implements $BackupStateCopyWith<$Res> {
  factory $BackupWorkingCopyWith(BackupWorking value, $Res Function(BackupWorking) _then) = _$BackupWorkingCopyWithImpl;
@useResult
$Res call({
 BackupJob job
});




}
/// @nodoc
class _$BackupWorkingCopyWithImpl<$Res>
    implements $BackupWorkingCopyWith<$Res> {
  _$BackupWorkingCopyWithImpl(this._self, this._then);

  final BackupWorking _self;
  final $Res Function(BackupWorking) _then;

/// Create a copy of BackupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? job = null,}) {
  return _then(BackupWorking(
null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as BackupJob,
  ));
}


}

/// @nodoc


class BackupFailed implements BackupState {
  const BackupFailed(this.failure);
  

 final  BackupFailure failure;

/// Create a copy of BackupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupFailedCopyWith<BackupFailed> get copyWith => _$BackupFailedCopyWithImpl<BackupFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'BackupState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $BackupFailedCopyWith<$Res> implements $BackupStateCopyWith<$Res> {
  factory $BackupFailedCopyWith(BackupFailed value, $Res Function(BackupFailed) _then) = _$BackupFailedCopyWithImpl;
@useResult
$Res call({
 BackupFailure failure
});




}
/// @nodoc
class _$BackupFailedCopyWithImpl<$Res>
    implements $BackupFailedCopyWith<$Res> {
  _$BackupFailedCopyWithImpl(this._self, this._then);

  final BackupFailed _self;
  final $Res Function(BackupFailed) _then;

/// Create a copy of BackupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(BackupFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as BackupFailure,
  ));
}


}

// dart format on
