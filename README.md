# Puxam: Contador de billetes

Aplicacion Android que cuenta billetes y monedas en el telefono, sin servidor propio.

## Comandos

```
flutter pub get
flutter test
flutter run
```

## Release

Para compilar el bundle de release con los IDs de AdMob propios hacen falta dos valores, y ambos deben estar presentes en el mismo comando. Sin ellos se usan los IDs de prueba de Google.

- El ID de banner se pasa con `--dart-define=ADMOB_BANNER_ID=<id de banner>`.
- El ID de la aplicacion de AdMob se entrega a Gradle como la propiedad `admobAppId` (equivale a `-PadmobAppId=<id de app>` en android). Para que `flutter build` la reciba, define la variable de entorno `ORG_GRADLE_PROJECT_admobAppId=<id de app>` antes de compilar, o agrega la linea `admobAppId=<id de app>` en `~/.gradle/gradle.properties`.

```
export ORG_GRADLE_PROJECT_admobAppId=<id de app>
flutter build appbundle --release --dart-define=ADMOB_BANNER_ID=<id de banner>
```

En PowerShell la variable se define con `$env:ORG_GRADLE_PROJECT_admobAppId = "<id de app>"`.

La compra unica para quitar anuncios usa el producto `quitar_anuncios` de Google Play.
