import 'package:equatable/equatable.dart';
import '../error/failures.dart';

// Base States
abstract class BaseState extends Equatable {
  const BaseState();
}

class InitialState extends BaseState {
  const InitialState();
  @override
  List<Object?> get props => [];
}

class LoadingState extends BaseState {
  const LoadingState();
  @override
  List<Object?> get props => [];
}

class SuccessState<T> extends BaseState {
  final T data;
  const SuccessState(this.data);
  @override
  List<Object?> get props => [data];
}

class FailureState extends BaseState {
  final Failure failure;
  const FailureState(this.failure);
  @override
  List<Object?> get props => [failure];
}

class EmptyState extends BaseState {
  const EmptyState();
  @override
  List<Object?> get props => [];
}

// Base Event
abstract class BaseEvent extends Equatable {
  const BaseEvent();
  @override
  List<Object?> get props => [];
}
