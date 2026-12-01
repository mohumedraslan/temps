import 'package:flutter_test/flutter_test.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/favorites_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('accounts and favourites are kept separate by username', () async {
    final preferences = await SharedPreferences.getInstance();
    final auth = AuthService(preferences);
    final favorites = FavoritesService(preferences);

    expect(await auth.createAccount('alice', 'secret1'), isTrue);
    expect(await auth.createAccount('alice', 'secret2'), isFalse);
    expect(await auth.createAccount('bob', 'secret2'), isTrue);
    expect(await auth.logIn('alice', 'secret1'), isTrue);

    await favorites.add(auth.username!, '42');
    expect(favorites.getIds('alice'), ['42']);
    expect(favorites.getIds('bob'), isEmpty);

    await auth.logOut();
    expect(auth.isLoggedIn, isFalse);
  });
}
