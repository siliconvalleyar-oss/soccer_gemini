# 🚀 Guía de Despliegue y Compilación

Este documento detalla los pasos requeridos para compilar y desplegar **Pixel Kick** en tiendas de aplicaciones móviles (Google Play y App Store), plataformas web y sistemas de escritorio.

---

## 🌐 1. Compilación y Despliegue Web

La versión web es ideal para demostraciones en navegador e integraciones rápidas.

### Construir la Versión Web
```bash
flutter build web --release --web-renderer canvaskit
```
*(Se recomienda forzar el uso de `canvaskit` para asegurar un renderizado óptimo y a 60 FPS estables de las primitivas de Canvas).*

### Despliegue en GitHub Pages (Rápido)
1. Instalar la herramienta `gh-pages` en el entorno:
   ```bash
   npm install -g gh-pages
   ```
2. Ejecutar el despliegue del directorio compilado:
   ```bash
   gh-pages -d build/web
   ```

---

## 🤖 2. Compilación para Android (Google Play)

Para subir a la Play Store, debes compilar un archivo firmando en formato App Bundle (`.aab`).

### Paso A: Generar la Clave de Firma (Keystore)
Genera un almacén de claves seguro:
```bash
keytool -genkey -v -keystore android-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias key
```

### Paso B: Configurar la Firma en el Proyecto
Crea o edita [android/key.properties](file:///mnt/disk/src/flutter_src/soccer_gemini/android/key.properties) (fuera de control de versiones):
```properties
storePassword=tu_contraseña_del_keystore
keyPassword=tu_contraseña_del_alias
keyAlias=key
storeFile=/ruta/absoluta/android-release-key.jks
```

### Paso C: Compilar el App Bundle
```bash
flutter build appbundle --release
```
El archivo de producción se ubicará en: `build/app/outputs/bundle/release/app-release.aab`.

---

## 🍏 3. Compilación para iOS (App Store)

Requiere una cuenta de Apple Developer y un entorno macOS con Xcode.

1. Abre el simulador o terminal y ejecuta:
   ```bash
   flutter build ipa --release
   ```
2. Abre Xcode cargando la carpeta `ios/Runner.xcworkspace`.
3. Selecciona **Product > Archive** para subir el paquete a TestFlight o App Store Connect.

---

## 💻 4. Compilación para Escritorio (Desktop)

### Windows
```bash
flutter build windows --release
```
### macOS
```bash
flutter build macos --release
```
### Linux
```bash
flutter build linux --release
```
Los ejecutables optimizados se generarán dentro de la carpeta correspondiente en `build/`.
