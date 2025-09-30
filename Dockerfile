# Android SDK + cmdline-tools (API 35 image)
FROM ghcr.io/cirruslabs/android-sdk:35

ENV DEBIAN_FRONTEND=noninteractive

# Basic tools Flutter/Gradle like to have
RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl unzip zip xz-utils ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# --- PATHS (match the Cirrus image) ---
ENV ANDROID_SDK_ROOT=/opt/android-sdk-linux
ENV ANDROID_HOME=/opt/android-sdk-linux
ENV FLUTTER_HOME=/opt/flutter
ENV PATH="$FLUTTER_HOME/bin:$FLUTTER_HOME/bin/cache/dart-sdk/bin:$ANDROID_SDK_ROOT/platform-tools:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$PATH"

# --- Install Flutter (stable) and warm caches ---
RUN git clone -b stable https://github.com/flutter/flutter.git "$FLUTTER_HOME" \
 && flutter --version \
 && yes | sdkmanager --licenses \
 && flutter precache --android

WORKDIR /app

# (Optional) cache pub deps at build-time:
# COPY pubspec.yaml pubspec.lock ./
# RUN flutter pub get

# Default build command:
#  - Clean stale metadata that might point to a host Flutter SDK
#  - Fresh pub get
#  - Build release APK
CMD ["bash","-lc","flutter clean && rm -rf .dart_tool pubspec.lock && flutter pub get && flutter build apk --release"]
