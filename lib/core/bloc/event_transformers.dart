import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';

/// Waits until events stop arriving for [duration], then handles only the
/// latest one and cancels a handler that is still running.
///
/// Used for search as you type: typing "pikachu" sends one request,
/// not seven, and an older search can never overwrite a newer one.
EventTransformer<E> debounceRestartable<E>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}
