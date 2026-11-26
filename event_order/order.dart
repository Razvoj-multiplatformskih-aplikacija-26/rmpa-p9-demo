import 'dart:async';
import 'dart:isolate';

Future<void> main() async {
  final reply = Completer<void>();
  final port = RawReceivePort();
  port.handler = (Object? message) {
    print('dogadjaj: $message');
    if (message == 'odgovor') reply.complete();
    if (message == 'sledeci') port.close();
  };
  port.sendPort.send('odgovor');
  port.sendPort.send('sledeci');
  await reply.future;
  print('await nastavlja');
}
