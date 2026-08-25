#!/bin/bash

# Exit on first error
set -e

# Configuration
PROJECT_NAME="TheBaseHomeCoffee"
SCHEME_NAME="TheBaseHomeCoffee"
BUILD_DIR="build"
ARCHIVE_PATH="${BUILD_DIR}/${PROJECT_NAME}.xcarchive"
EXPORT_PATH="${BUILD_DIR}/Export"
PLIST_PATH="ExportOptions.plist"

echo "☕ [The Base Home Coffee] - App Store Paketleme Başlatılıyor..."

# 1. Clean build directory
echo "🧹 [1/4] Derleme klasörleri temizleniyor..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# 2. Archive the project (using iphoneos SDK for real devices/App Store)
echo "📦 [2/4] Xcode arşivi oluşturuluyor (Generic iOS Device)..."
xcodebuild clean archive \
    -project "${PROJECT_NAME}.xcodeproj" \
    -scheme "$SCHEME_NAME" \
    -sdk iphoneos \
    -configuration Release \
    -archivePath "$ARCHIVE_PATH" \
    -allowProvisioningUpdates

# 3. Export the archive to IPA
echo "🚀 [3/4] IPA dosyası ihraç ediliyor (App Store Distribution)..."
xcodebuild -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportOptionsPlist "$PLIST_PATH" \
    -exportPath "$EXPORT_PATH" \
    -allowProvisioningUpdates

# 4. Success summary
IPA_FILE="${EXPORT_PATH}/${PROJECT_NAME}.ipa"
if [ -f "$IPA_FILE" ]; then
    echo "🎉 [4/4] İşlem Başarıyla Tamamlandı!"
    echo "--------------------------------------------------"
    echo "📂 Arşiv Konumu: $ARCHIVE_PATH"
    echo "📱 IPA Dosyası: $IPA_FILE"
    echo "--------------------------------------------------"
    echo "💡 Bu IPA dosyasını Apple'ın 'Transporter' uygulamasını"
    echo "   kullanarak App Store Connect'e kolayca yükleyebilirsiniz."
else
    echo "❌ HATA: IPA dosyası oluşturulamadı."
    exit 1
fi
