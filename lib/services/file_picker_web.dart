import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'picked_file_data.dart';

@JS('document')
external JSObject get _document;

@JS('FileReader')
extension type _FileReaderJS._(JSObject _) implements JSObject {
  external factory _FileReaderJS();
  external void readAsDataURL(JSObject blob);
  external JSAny? get result;
  external set onload(JSFunction? fn);
  external set onerror(JSFunction? fn);
}

Future<PickedFileData?> pickDocumentFile({
  required List<String> allowedExtensions,
  int maxBytes = 10 * 1024 * 1024,
}) {
  final completer = Completer<PickedFileData?>();
  final input = _document.callMethod('createElement'.toJS, 'input'.toJS) as JSObject;
  input.setProperty('type'.toJS, 'file'.toJS);
  input.setProperty('accept'.toJS, allowedExtensions.join(',').toJS);

  input.setProperty(
    'onchange'.toJS,
    ((JSObject event) {
      final files = input.getProperty('files'.toJS) as JSObject?;
      final length = (files?.getProperty('length'.toJS) as JSNumber?)?.toDartInt ?? 0;
      if (files == null || length == 0) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }
      final file = files.callMethod('item'.toJS, 0.toJS) as JSObject?;
      if (file == null) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }
      final name = (file.getProperty('name'.toJS) as JSString?)?.toDart ?? 'document';
      final size = (file.getProperty('size'.toJS) as JSNumber?)?.toDartInt ?? 0;
      final mime = (file.getProperty('type'.toJS) as JSString?)?.toDart ?? 'application/octet-stream';

      if (size > maxBytes) {
        if (!completer.isCompleted) completer.complete(null);
        return;
      }

      final reader = _FileReaderJS();
      reader.onload = ((JSObject _) {
        final dataUrl = (reader.result as JSString?)?.toDart ?? '';
        final commaIdx = dataUrl.indexOf(',');
        final b64 = commaIdx >= 0 ? dataUrl.substring(commaIdx + 1) : dataUrl;
        if (!completer.isCompleted) {
          completer.complete(
            PickedFileData(
              filename: name,
              mimeType: mime.isNotEmpty ? mime : 'application/octet-stream',
              base64: b64,
              sizeBytes: size,
            ),
          );
        }
      }).toJS;
      reader.onerror = ((JSObject _) {
        if (!completer.isCompleted) completer.complete(null);
      }).toJS;
      reader.readAsDataURL(file);
    }).toJS,
  );

  input.callMethod('click'.toJS);
  return completer.future;
}
