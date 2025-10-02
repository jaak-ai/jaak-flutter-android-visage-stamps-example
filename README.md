# Visage & Stamps SDK - Flutter Example

Proyecto de ejemplo que demuestra la integración de los SDKs de Jaak (Stamps y Visage) en una aplicación Flutter para Android.

## Descripción

Esta aplicación Flutter integra dos SDKs nativos de Android mediante Platform Channels:

- **Stamps SDK**: Captura y validación de documentos de identidad (DNI, pasaportes, etc.)
- **Visage SDK**: Detección y verificación biométrica facial mediante video

## Características

✅ Captura de documentos con detección automática de bordes
✅ Reconocimiento facial con detección de vida (liveness)
✅ Interfaz de usuario moderna con Material Design 3
✅ Manejo de permisos de cámara y ubicación
✅ Integración nativa mediante Platform Channels

## Requisitos Previos

- Flutter SDK 3.9.2 o superior
- Android Studio o herramientas de Android configuradas
- JDK 17
- Dispositivo Android físico (los SDKs no funcionan correctamente en emuladores)
- Android minSdk: 24
- Android compileSdk: 35

## Instalación

1. **Clonar el repositorio:**
   ```bash
   git clone <url-del-repositorio>
   cd example_visage_stamps
   ```

2. **Instalar dependencias de Flutter:**
   ```bash
   flutter pub get
   ```

3. **Conectar dispositivo Android físico:**
   - Habilitar "Depuración USB" en el dispositivo
   - Verificar conexión: `flutter devices`

4. **Ejecutar la aplicación:**
   ```bash
   flutter run
   ```

## Estructura del Proyecto

```
lib/
├── models/
│   ├── stamps_result.dart      # Modelo de resultado de Stamps SDK
│   └── visage_result.dart      # Modelo de resultado de Visage SDK
├── services/
│   ├── stamps_service.dart     # Servicio para captura de documentos
│   └── visage_service.dart     # Servicio para detección facial
└── main.dart                    # Pantalla principal de la app

android/
├── app/src/main/kotlin/
│   ├── MainActivity.kt          # Activity principal con Platform Channels
│   ├── MyApplication.kt         # Application con Hilt
│   ├── StampsActivity.kt        # Activity para Stamps SDK
│   └── VisageActivity.kt        # Activity para Visage SDK
```

## Uso

La aplicación tiene dos funcionalidades principales:

### 1. Capturar Documento (Stamps)
```dart
final result = await StampsService.startStampsCapture(documentType: 1);
final stampsResult = StampsResult.fromMap(result);
// Acceder a las URIs de las imágenes capturadas
print(stampsResult.frontCropUri);
print(stampsResult.backCropUri);
```

### 2. Detección Facial (Visage)
```dart
final result = await VisageService.startVisageDetection();
final visageResult = VisageResult.fromMap(result);
// Acceder a la URI del video capturado
print(visageResult.videoUri);
```

## Tecnologías Utilizadas

- **Flutter 3.9.2**: Framework de UI multiplataforma
- **Kotlin 1.9.22**: Código nativo Android
- **Hilt 2.46**: Inyección de dependencias (requerido por los SDKs)
- **Stamps SDK 1.0.0-beta.2**: Captura de documentos
- **Visage SDK 1.1.0-beta.4**: Detección facial
- **CameraX**: Biblioteca de cámara de Android
- **ML Kit**: Detección facial de Google

## Documentación Adicional

Para una guía detallada de integración, consulta [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md)

## Permisos Requeridos

La aplicación solicita los siguientes permisos:
- Cámara (obligatorio)
- Ubicación (requerido por los SDKs)
- Almacenamiento (Android < 10)

## Notas Importantes

⚠️ **Dispositivo físico requerido**: Los SDKs no funcionan correctamente en emuladores debido a la necesidad de cámara real.

⚠️ **Hilt obligatorio**: Los SDKs de Jaak requieren Hilt para inyección de dependencias.

⚠️ **JDK 17**: Asegúrate de tener JDK 17 instalado en tu sistema.

## Licencia

Este es un proyecto de ejemplo para demostración de integración de SDKs.
