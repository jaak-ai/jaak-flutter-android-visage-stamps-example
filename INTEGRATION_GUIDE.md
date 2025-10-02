# Guía de Integración: Stamps y Visage SDK en Flutter

Esta guía documenta cómo integrar las librerías Stamps SDK y Visage SDK de Jaak en un proyecto Flutter.

## Prerrequisitos

1. **Flutter instalado** (versión recomendada: 3.x o superior)
2. **JDK 17** instalado
3. **Android Studio** o herramientas de Android configuradas
4. **Dispositivo Android físico** (los SDKs no funcionan bien en emuladores)

## Crear Proyecto Flutter

Si aún no tienes un proyecto Flutter, créalo:

```bash
flutter create nombre_proyecto
cd nombre_proyecto
```

## Configuración de pubspec.yaml

**Archivo:** `pubspec.yaml`

El `pubspec.yaml` **NO requiere dependencias especiales** para esta integración, ya que usamos Platform Channels nativos.

```yaml
name: nombre_proyecto
description: Proyecto Flutter con Stamps y Visage SDK

environment:
  sdk: ^3.9.2

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
```

**Nota:** No se necesitan plugins de Flutter adicionales porque la integración se hace completamente mediante Platform Channels.

---

## Versiones Requeridas

**IMPORTANTE:** Estas versiones deben coincidir con el proyecto Android de referencia para garantizar compatibilidad.

### Versiones del Proyecto Android Original:
- **Kotlin:** 1.9.22
- **Hilt:** 2.46
- **Java:** VERSION_17 (JDK 17)
- **minSdk:** 24
- **compileSdk:** 35
- **Gradle Plugin:** 8.3.2 (compatible con 8.9.1)
- **Stamps SDK:** 1.0.0-beta.2
- **Visage SDK:** 1.1.0-beta.4

---

## Paso 1: Configurar Repositorios Maven

**Archivo:** `android/build.gradle.kts`

```kotlin
allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
        maven { url = uri("https://us-maven.pkg.dev/jaak-platform/jaak-android") }
        maven { url = uri("https://maven.microblink.com") }
    }
}
```

---

## Paso 2: Configurar Plugins en settings.gradle.kts

**Archivo:** `android/settings.gradle.kts`

```kotlin
plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.9.1" apply false
    id("org.jetbrains.kotlin.android") version "1.9.22" apply false
    id("com.google.dagger.hilt.android") version "2.46" apply false
}
```

---

## Paso 3: Configurar build.gradle.kts de la App

**Archivo:** `android/app/build.gradle.kts`

### Plugins:
```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("kotlin-kapt")
    id("com.google.dagger.hilt.android")
    id("dev.flutter.flutter-gradle-plugin")
}
```

### Configuración Android:
```kotlin
android {
    namespace = "com.example.tu_app"
    compileSdk = 35 // o flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        minSdk = 24
        targetSdk = 33
        // ... resto de configuración
    }
}
```

### Dependencias:
```kotlin
dependencies {
    // AndroidX Core
    implementation("androidx.core:core-ktx:1.12.0")
    implementation("androidx.appcompat:appcompat:1.6.1")
    implementation("androidx.fragment:fragment-ktx:1.6.2")
    implementation("androidx.activity:activity-ktx:1.8.2")

    // Hilt - Inyección de dependencias (REQUERIDO)
    implementation("com.google.dagger:hilt-android:2.46")
    kapt("com.google.dagger:hilt-android-compiler:2.46")

    // SDKs de Jaak
    implementation("com.jaak.stampssdk:jaakstamps-sdk:1.0.0-beta.2")
    implementation("com.jaak.visagesdk:jaakvisage-sdk:1.1.0-beta.4")

    // Google ML Kit
    implementation("com.google.android.gms:play-services-mlkit-face-detection:17.1.0")
    implementation("com.google.android.gms:play-services-location:21.0.1")

    // CameraX
    implementation("androidx.camera:camera-camera2:1.4.1")
    implementation("androidx.camera:camera-lifecycle:1.4.1")
    implementation("androidx.camera:camera-core:1.4.1")
    implementation("androidx.camera:camera-view:1.4.1")
    implementation("androidx.camera:camera-video:1.4.1")

    // Guava
    implementation("com.google.guava:guava:32.1.3-android")
}
```

---

## Paso 4: Configurar AndroidManifest.xml

**Archivo:** `android/app/src/main/AndroidManifest.xml`

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">

    <!-- Permisos -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
        android:maxSdkVersion="28"/>

    <!-- Características de hardware -->
    <uses-feature android:name="android.hardware.camera.any" />
    <uses-feature android:name="android.hardware.camera.autofocus" android:required="false"/>

    <application
        android:name=".MyApplication"
        tools:replace="android:label,android:name"
        ...>

        <!-- MainActivity principal -->
        <activity android:name=".MainActivity" ... />

        <!-- Actividades para SDKs -->
        <activity
            android:name=".StampsActivity"
            android:exported="false"
            android:screenOrientation="portrait" />

        <activity
            android:name=".VisageActivity"
            android:exported="false"
            android:screenOrientation="portrait" />

        <!-- FileProvider -->
        <provider
            android:name="androidx.core.content.FileProvider"
            android:authorities="${applicationId}.provider"
            android:exported="false"
            android:grantUriPermissions="true"
            tools:replace="android:authorities">
            <meta-data
                android:name="android.support.FILE_PROVIDER_PATHS"
                android:resource="@xml/file_paths" />
        </provider>
    </application>
</manifest>
```

---

## Paso 5: Crear MyApplication.kt con Hilt

**Archivo:** `android/app/src/main/kotlin/com/example/tu_app/MyApplication.kt`

```kotlin
package com.example.tu_app

import android.app.Application
import dagger.hilt.android.HiltAndroidApp

@HiltAndroidApp
class MyApplication : Application()
```

---

## Paso 6: Crear Actividades para SDKs

### StampsActivity.kt
**Archivo:** `android/app/src/main/kotlin/com/example/tu_app/StampsActivity.kt`

```kotlin
package com.example.tu_app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import com.jaak.stampssdk.sdk.StampsSDK
import com.jaak.stampssdk.ui.adapter.StampsListener
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class StampsActivity : AppCompatActivity(), StampsListener {
    private lateinit var stampsSDK: StampsSDK

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        stampsSDK = StampsSDK(this, this)
        val documentType = intent.getIntExtra("documentType", 1)
        stampsSDK.startStamps(documentType)
    }

    override fun onErrorStamps(text: String) {
        val resultIntent = Intent()
        resultIntent.putExtra("error", text)
        setResult(Activity.RESULT_CANCELED, resultIntent)
        finish()
    }

    override fun onSuccessStamps(
        typeProcess: Int,
        frontOriginalUri: Uri?,
        frontCropUri: Uri?,
        backOriginalUri: Uri?,
        backCropUri: Uri?
    ) {
        val resultIntent = Intent()
        resultIntent.putExtra("typeProcess", typeProcess.toString())
        resultIntent.putExtra("frontOriginalUri", frontOriginalUri?.toString())
        resultIntent.putExtra("frontCropUri", frontCropUri?.toString())
        resultIntent.putExtra("backOriginalUri", backOriginalUri?.toString())
        resultIntent.putExtra("backCropUri", backCropUri?.toString())
        setResult(Activity.RESULT_OK, resultIntent)
        finish()
    }
}
```

### VisageActivity.kt
**Archivo:** `android/app/src/main/kotlin/com/example/tu_app/VisageActivity.kt`

```kotlin
package com.example.tu_app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import com.jaak.visagesdk.ui.view.VisageSDK
import com.jaak.visagesdk.ui.adapter.VisageListener
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class VisageActivity : AppCompatActivity(), VisageListener {
    private lateinit var visageSDK: VisageSDK

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        visageSDK = VisageSDK(this, this)
        visageSDK.startVisage()
    }

    override fun onErrorVisage(text: String) {
        val resultIntent = Intent()
        resultIntent.putExtra("error", text)
        setResult(Activity.RESULT_CANCELED, resultIntent)
        finish()
    }

    override fun onSuccessVisage(typeProcess: Int, uri: Uri?) {
        val resultIntent = Intent()
        resultIntent.putExtra("typeProcess", typeProcess.toString())
        resultIntent.putExtra("videoUri", uri?.toString())
        setResult(Activity.RESULT_OK, resultIntent)
        finish()
    }
}
```

---

## Paso 7: Modificar MainActivity.kt

**Archivo:** `android/app/src/main/kotlin/com/example/tu_app/MainActivity.kt`

Ver archivo completo en el proyecto de ejemplo.

---

## Paso 8: Crear file_paths.xml

**Archivo:** `android/app/src/main/res/xml/file_paths.xml`

```xml
<?xml version="1.0" encoding="utf-8"?>
<paths xmlns:android="http://schemas.android.com/apk/res/android">
    <cache-path name="cache" path="." />
    <files-path name="files" path="." />
    <external-path name="external" path="." />
    <external-cache-path name="external_cache" path="." />
    <external-files-path name="external_files" path="." />
</paths>
```

---

## Paso 9: Crear Servicios Dart

### StampsService
**Archivo:** `lib/services/stamps_service.dart`

```dart
import 'package:flutter/services.dart';

class StampsService {
  static const MethodChannel _channel = MethodChannel('com.example.stamps/channel');

  static Future<Map<String, dynamic>> startStampsCapture({int documentType = 1}) async {
    try {
      final result = await _channel.invokeMethod('startStampsCapture', {
        'documentType': documentType,
      });
      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }
      throw Exception('Formato de respuesta inválido');
    } on PlatformException catch (e) {
      throw Exception('Error en Stamps: ${e.message}');
    }
  }
}
```

### VisageService
**Archivo:** `lib/services/visage_service.dart`

```dart
import 'package:flutter/services.dart';

class VisageService {
  static const MethodChannel _channel = MethodChannel('com.example.visage/channel');

  static Future<Map<String, dynamic>> startVisageDetection() async {
    try {
      final result = await _channel.invokeMethod('startVisageDetection');
      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }
      throw Exception('Formato de respuesta inválido');
    } on PlatformException catch (e) {
      throw Exception('Error en Visage: ${e.message}');
    }
  }
}
```

---

## Checklist de Integración

- [ ] Versiones de Kotlin (1.9.22), Hilt (2.46) y Java (17) coinciden
- [ ] Repositorios Maven configurados
- [ ] Plugins de Hilt agregados
- [ ] Dependencias agregadas en build.gradle.kts
- [ ] Permisos agregados en AndroidManifest.xml
- [ ] MyApplication.kt creado con @HiltAndroidApp
- [ ] StampsActivity.kt y VisageActivity.kt creados con @AndroidEntryPoint
- [ ] file_paths.xml creado
- [ ] MainActivity.kt actualizado con Platform Channels
- [ ] Servicios Dart creados (StampsService, VisageService)
- [ ] Modelos Dart creados (StampsResult, VisageResult)

---

## Notas Importantes

1. **Hilt es OBLIGATORIO**: Los SDKs de Stamps y Visage requieren Hilt para inyección de dependencias.

2. **Versiones deben coincidir**: Para evitar conflictos, usa las mismas versiones que el proyecto Android de referencia.

3. **Dispositivo físico requerido**: Los SDKs requieren cámara real, no funcionan bien en emuladores.

4. **Java 17**: Asegúrate de tener JDK 17 instalado en tu sistema.

---

## Problemas Comunes

### Error: "Hilt Activity must be attached to @HiltAndroidApp Application"
**Solución:** Verifica que:
- MyApplication.kt tenga `@HiltAndroidApp`
- AndroidManifest.xml use `android:name=".MyApplication"`
- StampsActivity y VisageActivity tengan `@AndroidEntryPoint`

### Error: "Cannot access AppCompatActivity"
**Solución:** Verifica que las dependencias de AndroidX estén agregadas en build.gradle.kts

### Error de compilación con Kotlin
**Solución:** Asegúrate de usar Kotlin 1.9.22 exactamente

---

## Estructura de Archivos del Proyecto Flutter

Después de completar la integración, tu proyecto debería tener esta estructura:

```
nombre_proyecto/
├── android/
│   ├── app/
│   │   ├── src/main/
│   │   │   ├── kotlin/com/example/tu_app/
│   │   │   │   ├── MainActivity.kt
│   │   │   │   ├── MyApplication.kt
│   │   │   │   ├── StampsActivity.kt
│   │   │   │   └── VisageActivity.kt
│   │   │   ├── res/xml/
│   │   │   │   └── file_paths.xml
│   │   │   └── AndroidManifest.xml
│   │   └── build.gradle.kts
│   ├── build.gradle.kts
│   └── settings.gradle.kts
├── lib/
│   ├── models/
│   │   ├── stamps_result.dart
│   │   └── visage_result.dart
│   ├── services/
│   │   ├── stamps_service.dart
│   │   └── visage_service.dart
│   └── main.dart
└── pubspec.yaml
```

---

## Ejecutar el Proyecto

### 1. Instalar dependencias de Flutter:
```bash
flutter pub get
```

### 2. Conectar dispositivo Android físico con USB Debug activado

### 3. Verificar que el dispositivo sea detectado:
```bash
flutter devices
```

### 4. Ejecutar la aplicación:
```bash
flutter run
```

O desde Android Studio:
- Abre el proyecto Flutter
- Selecciona el dispositivo
- Presiona Run ▶️

---

## Uso en el Código Flutter

### Ejemplo básico de uso:

```dart
import 'package:flutter/material.dart';
import 'services/stamps_service.dart';
import 'services/visage_service.dart';
import 'models/stamps_result.dart';
import 'models/visage_result.dart';

// Capturar documento con Stamps
void capturarDocumento() async {
  try {
    final result = await StampsService.startStampsCapture(documentType: 1);
    final stampsResult = StampsResult.fromMap(result);
    print('Documento capturado: ${stampsResult.frontCropUri}');
  } catch (e) {
    print('Error: $e');
  }
}

// Detección facial con Visage
void deteccionFacial() async {
  try {
    final result = await VisageService.startVisageDetection();
    final visageResult = VisageResult.fromMap(result);
    print('Video capturado: ${visageResult.videoUri}');
  } catch (e) {
    print('Error: $e');
  }
}
```

---

## Resumen

Esta integración permite usar los SDKs nativos de Android (Stamps y Visage) desde Flutter usando Platform Channels. Las versiones deben coincidir con el proyecto Android original para garantizar compatibilidad.

**Puntos clave:**
- ✅ No requiere plugins de Flutter adicionales
- ✅ Usa Platform Channels nativos
- ✅ Requiere Hilt (inyección de dependencias)
- ✅ Requiere dispositivo Android físico
- ✅ Las versiones deben coincidir con el proyecto Android de referencia
