export 'picked_file_data.dart';
export 'file_picker_stub.dart'
    if (dart.library.js_interop) 'file_picker_web.dart'
    show pickDocumentFile;
