# Puxam: Contador de billetes

Aplicacion Android que cuenta billetes y monedas en el telefono, sin servidor propio.

## Comandos

```
flutter pub get
flutter test
flutter run
```

## Release

Para compilar el bundle de release con los IDs de AdMob propios, el ID de banner se pasa con `--dart-define` y el ID de la aplicacion de AdMob se pasa a Gradle con `-PadmobAppId`. Sin estos valores se usan los IDs de prueba de Google.

```
flutter build appbundle --release --dart-define=ADMOB_BANNER_ID=<id de banner>
```

El ID de aplicacion se define en `android/` con la propiedad `admobAppId`, por ejemplo al invocar Gradle desde esa carpeta:

```
cd android
./gradlew bundleRelease -PadmobAppId=<id de app>
```

La compra unica para quitar anuncios usa el producto `quitar_anuncios` de Google Play.
