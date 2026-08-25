# The Base Home Coffee iOS ☕📱

[English](#english) | [Türkçe](#türkçe)

---

## English

This is the **iOS version** of the modern coffee shop application **The Base Home Coffee**, built with **Swift**, **SwiftUI**, and **Firebase**. The project features a loyalty/rewards system, menu browsing, ordering, and a comprehensive admin control panel.

### 🚀 Key Features

* **User Panel:**
  * **Interactive Menu:** Browse products, filter by categories, and add items to the cart.
  * **Order System:** Safe ordering flow with cart checkout.
  * **Loyalty Rewards:** Spin the Wheel of Fortune or open Mystery Boxes to earn points and rewards.
  * **Feedback Form:** Submit feedback/suggestions to the shop management.
  * **Notification History:** Keep track of campaigns and push alerts.

* **Admin Panel:**
  * **Dashboard:** Manage products, campaigns, users, and feedback.
  * **Product Management:** Add or edit products with description and pricing.
  * **QR Code Scanner:** Scan and validate user reward QR codes at the shop.
  * **Push Notification Sender:** Broadcast alerts or target notifications to specific groups or individual users.
  * **Feedback Viewer:** Read and update the status of user feedback submissions.

### 🛠️ Technology Stack

* **Platform:** iOS 16+ (Swift, SwiftUI)
* **Dependency Injection:** Manual clean DI
* **Database & Auth:** Firebase Firestore, Firebase Authentication
* **Storage:** Firebase Cloud Storage (For product images)
* **Push Notifications:** Firebase Cloud Messaging (FCM) & Apple Push Notification service (APNs)
* **Remote Configuration:** Firebase Remote Config (For forcing app updates)

### 📁 Project Structure

* `TheBaseHomeCoffee/`: Swift source code and Xcode project files.
* `ExportOptions.plist`: Archive and export configuration for App Store deployment.
* `archive_and_export.sh`: Bash script to automate building and archiving the iOS application.

### ⚙️ Local Setup

1. **Prerequisites:**
   * Xcode installed.
   * Active Apple Developer account.

2. **Firebase Setup:**
   * Create a Firebase project in the console.
   * Register the iOS app Bundle ID and download `GoogleService-Info.plist`.
   * Place `GoogleService-Info.plist` inside the Xcode project directory.
   * Enable **Authentication** (Email/Password), **Firestore Database**, and **Storage**.

3. **Run the App:**
   * Open the `.xcodeproj` file inside Xcode and run on a Simulator or connected iPhone.

### 📄 License

This project is licensed under the **MIT License**.

---

## Türkçe

Bu proje, **The Base Home Coffee** kahve dükkanı uygulamasının **iOS sürümüdür**. **Swift**, **SwiftUI** ve **Firebase** kullanılarak geliştirilmiştir. Proje; sadakat/ödül sistemi, menü inceleme, sipariş yönetimi ve kapsamlı bir yönetici (admin) kontrol paneli içerir.

### 🚀 Öne Çıkan Özellikler

* **Kullanıcı Paneli:**
  * **İnteraktif Menü:** Ürünleri inceleme, kategorilere göre filtreleme ve sepete ekleme.
  * **Sipariş Sistemi:** Sepet adımları ile güvenli sipariş oluşturma akışı.
  * **Sadakat ve Ödüller:** Çarkıfelek çevirerek veya Gizemli Kutu açarak puan ve ödüller kazanma.
  * **Geri Bildirim Formu:** İşletme yönetimine şikayet ve öneri gönderme.
  * **Bildirim Geçmişi:** Kampanyaları ve gelen bildirimleri takip etme ekranı.

* **Yönetici (Admin) Paneli:**
  * **Yönetim Paneli:** Ürünlerin, kampanyaların, kullanıcıların ve geri bildirimlerin yönetimi.
  * **Ürün Yönetimi:** Yeni ürün ekleme, açıklama ve fiyat güncelleme.
  * **QR Kod Tarayıcı:** Müşterilerin kazandığı ödül QR kodlarını dükkanda tarayıp doğrulama.
  * **Push Bildirim Gönderici:** Tüm kullanıcılara, belirli gruplara veya tek bir kullanıcıya özel anlık bildirim gönderme paneli.
  * **Geri Bildirim Takibi:** Kullanıcılardan gelen şikayet ve önerileri okuma ve durumunu güncelleme.

### 🛠️ Kullanılan Teknolojiler

* **Platform:** iOS 16+ (Swift, SwiftUI)
* **Bağımlılık Enjeksiyonu (DI):** Manuel temiz kurulum (Clean DI)
* **Veritabanı ve Yetkilendirme:** Firebase Firestore, Firebase Authentication
* **Depolama (Storage):** Firebase Cloud Storage (Ürün görselleri için)
* **Anlık Bildirimler:** Firebase Cloud Messaging (FCM) & Apple Push Notification service (APNs)
* **Uzaktan Yapılandırma:** Firebase Remote Config (Uygulamayı güncel tutmak/zorunlu güncelleme için)

### 📁 Proje Yapısı

* `TheBaseHomeCoffee/`: Swift kaynak kodları ve Xcode proje dosyaları.
* `ExportOptions.plist`: App Store dağıtımı için arşivleme ve dışa aktarma ayarları.
* `archive_and_export.sh`: iOS uygulamasını derlemek ve arşivlemek için otomasyon betiği.

### ⚙️ Kurulum ve Çalıştırma

1. **Gereksinimler:**
   * Xcode.
   * Aktif bir Apple Developer hesabı.

2. **Firebase Kurulumu:**
   * Firebase konsolunda bir proje oluşturun.
   * iOS uygulamasını Bundle ID ile kaydedip `GoogleService-Info.plist` dosyasını indirin.
   * `GoogleService-Info.plist` dosyasını Xcode projesinin içine yerleştirin.
   * **Authentication** (E-posta/Şifre), **Firestore Database** ve **Storage** servislerini aktif edin.

3. **Uygulamayı Çalıştırma:**
   * `.xcodeproj` dosyasını Xcode ile açın ve simülatörde veya gerçek cihazda çalıştırın.

### 📄 Lisans

Bu proje **MIT Lisansı** altında lisanslanmıştır.
