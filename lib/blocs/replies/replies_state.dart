import 'package:equatable/equatable.dart';
import 'package:forum_repository/forum_repository.dart';

abstract class RepliesState extends Equatable {
  const RepliesState();
  @override
  List<Object?> get props => [];
}

class RepliesInitial extends RepliesState {
  const RepliesInitial();
}

class RepliesLoading extends RepliesState {
  const RepliesLoading();
}

class RepliesLoaded extends RepliesState {
  final List<Reply> replies;
  const RepliesLoaded({required this.replies});
  @override
  List<Object?> get props => [replies];
}

class RepliesFailure extends RepliesState {
  final String message;
  const RepliesFailure({required this.message});
  @override
  List<Object?> get props => [message];
}
