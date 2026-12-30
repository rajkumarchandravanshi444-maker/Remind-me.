# Remind Me

Offline reminder app (Flutter, Android).

## Chalane ke steps

1. Flutter aur Android Studio install karo: https://docs.flutter.dev/get-started/install
2. Is folder mein terminal kholo:

       flutter create --platforms=android .
       flutter pub get

3. `android/app/src/main/AndroidManifest.xml` mein `<application` se upar:

       <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
       <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
       <uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
       <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" android:maxSdkVersion="32"/>

   Aur `</application>` se pehle:

       <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
       <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
           <intent-filter>
               <action android:name="android.intent.action.BOOT_COMPLETED"/>
               <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
           </intent-filter>
       </receiver>

4. `android/app/build.gradle.kts` mein:
   - `compileOptions { }` ke andar: `isCoreLibraryDesugaringEnabled = true`
   - file ke end mein: `dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }`

5. Phone mein USB debugging on karke: `flutter run`

APK chahiye: `flutter build apk --debug`
(file `build/app/outputs/flutter-apk/` mein milegi)
