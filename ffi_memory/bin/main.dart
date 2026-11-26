import 'dart:ffi';

import 'package:ffi/ffi.dart';

@Native<Size Function(Pointer<Utf8>)>(symbol: 'strlen')
external int strlen(Pointer<Utf8> text);

void main() {
  final name = 'Petak 20:00'.toNativeUtf8(); // C memorija, malloc
  try {
    print('strlen = ${strlen(name)}');
  } finally {
    malloc.free(name); // oslobađa pozivalac
  }

  using((arena) {
    final guest = 'Ana'.toNativeUtf8(allocator: arena);
    print('strlen = ${strlen(guest)}');
  }); // arena oslobađa sve na kraju bloka
}
