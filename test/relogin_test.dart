import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:probelune_mobile/app.dart';
import 'package:probelune_mobile/models.dart';
import 'package:probelune_mobile/services/instances.dart';
import 'package:probelune_mobile/services/locale.dart';

const url = 'http://192.168.1.10:8080';

Instance saved(String name, {String deviceId = ''}) => Instance(
  url: url,
  username: name,
  role: 'admin',
  token: 'old',
  expires: 1,
  deviceId: deviceId,
  id: 'instance-1',
);

http.Response reply(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response login(http.Request request) => reply({
  'token': 'new',
  'expires': 4102444800,
  'user': {
    'username': (jsonDecode(request.body) as Map)['username'],
    'role': 'admin',
  },
  'instance_id': 'instance-1',
});

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    preferredLocale.value = const Locale('zh');
  });
  tearDown(() => preferredLocale.value = null);

  Future<void> start(WidgetTester tester, Instances instances) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProbeluneApp(instances: instances));
    await tester.pumpAndSettle();
  }

  testWidgets('An expired session can be renewed from the home screen', (
    tester,
  ) async {
    final instances = Instances()
      ..items.add(saved('admin', deviceId: 'device-1'));
    final logins = <Map>[];
    await http.runWithClient(
      () async {
        await start(tester, instances);
        expect(find.text('请重新登录'), findsOneWidget);
        expect(find.text('重试'), findsNothing);

        await tester.tap(find.widgetWithText(TextButton, '重新登录'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(TextField, url), findsOneWidget);
        expect(find.widgetWithText(TextField, 'admin'), findsOneWidget);
        await tester.enterText(find.widgetWithText(TextField, '密码'), 'secret');
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        expect(find.byType(MaterialBanner), findsNothing);
        expect(find.byType(NavigationBar), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
      () => MockClient((request) async {
        if (request.url.path.endsWith('/auth/login')) {
          logins.add(jsonDecode(request.body) as Map);
          return login(request);
        }
        if (request.headers['Authorization'] != 'Bearer new') {
          return reply({'error': '请重新登录'}, 401);
        }
        return reply(
          request.url.path.endsWith('/incidents')
              ? <Object>[]
              : <String, Object>{},
        );
      }),
    );
    expect(logins, [
      {'username': 'admin', 'password': 'secret'},
    ]);
    expect(instances.items.single.token, 'new');
    expect(instances.items.single.deviceId, 'device-1');
  });

  testWidgets('A network failure still offers retry', (tester) async {
    final instances = Instances()..items.add(saved('admin'));
    await http.runWithClient(() async {
      await start(tester, instances);
      expect(find.widgetWithText(TextButton, '重试'), findsOneWidget);
      expect(find.text('重新登录'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }, () => MockClient((_) async => throw http.ClientException('offline')));
  });

  test('Logging in again keeps the position of the saved instance', () async {
    final instances = Instances()
      ..items.addAll([saved('admin'), saved('viewer')]);
    await http.runWithClient(
      () => instances.connect(url, 'admin', 'secret', allowHttp: true),
      () => MockClient((request) async => login(request)),
    );
    expect(instances.items.map((i) => i.username), ['admin', 'viewer']);
    expect(instances.current!.token, 'new');
  });
}
