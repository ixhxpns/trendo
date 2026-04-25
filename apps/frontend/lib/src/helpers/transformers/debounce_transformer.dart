import 'dart:async';

final class DebounceTransformer<T> implements StreamTransformer<T, T> {
  final Duration duration;

  DebounceTransformer(this.duration);

  @override
  Stream<T> bind(Stream<T> stream) {
    late StreamController<T> controller;
    Timer? timer;
    bool isDone = false;

    void emit(T value) {
      if (!controller.isClosed) {
        controller.add(value);
      }
    }

    void onData(T value) {
      timer?.cancel();
      timer = Timer(duration, () {
        emit(value);
        if (isDone) {
          controller.close();
        }
      });
    }

    void onDone() {
      isDone = true;
      if (timer == null || !timer!.isActive) {
        controller.close();
      }
    }

    controller = StreamController<T>(
      onListen: () {
        stream.listen(
          onData,
          onError: controller.addError,
          onDone: onDone,
          cancelOnError: true,
        );
      },
      onCancel: () {
        timer?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  StreamTransformer<RS, RT> cast<RS, RT>() => StreamTransformer.castFrom(this);
}
