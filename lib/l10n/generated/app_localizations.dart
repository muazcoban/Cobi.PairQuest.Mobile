import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// Uygulama başlığı
  ///
  /// In tr, this message translates to:
  /// **'Memoko'**
  String get appTitle;

  /// Uygulama alt başlığı
  ///
  /// In tr, this message translates to:
  /// **'Hafıza Kartı Oyunu'**
  String get appSubtitle;

  /// Klasik mod butonu
  ///
  /// In tr, this message translates to:
  /// **'Klasik Mod'**
  String get classicMode;

  /// Klasik mod açıklaması
  ///
  /// In tr, this message translates to:
  /// **'Zamansız oyna'**
  String get classicModeDesc;

  /// Zamanlı mod butonu
  ///
  /// In tr, this message translates to:
  /// **'Zamanlı Mod'**
  String get timedMode;

  /// Zamanlı mod açıklaması
  ///
  /// In tr, this message translates to:
  /// **'Süreye karşı yarış'**
  String get timedModeDesc;

  /// Seviye seçim butonu
  ///
  /// In tr, this message translates to:
  /// **'Seviye Seç'**
  String get selectLevel;

  /// Seviye seçim açıklaması
  ///
  /// In tr, this message translates to:
  /// **'İstediğin seviyeyi seç'**
  String get selectLevelDesc;

  /// Ayarlar butonu
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// Seviye etiketi
  ///
  /// In tr, this message translates to:
  /// **'Seviye'**
  String get level;

  /// Numaralı seviye
  ///
  /// In tr, this message translates to:
  /// **'Seviye {number}'**
  String levelNumber(int number);

  /// Skor etiketi
  ///
  /// In tr, this message translates to:
  /// **'Skor'**
  String get score;

  /// Hamle etiketi
  ///
  /// In tr, this message translates to:
  /// **'Hamle'**
  String get moves;

  /// Eşleşme etiketi
  ///
  /// In tr, this message translates to:
  /// **'Eşleşme'**
  String get pairs;

  /// Kalan çift etiketi
  ///
  /// In tr, this message translates to:
  /// **'Kalan'**
  String get remaining;

  /// Süre etiketi
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get time;

  /// Combo etiketi
  ///
  /// In tr, this message translates to:
  /// **'Combo'**
  String get combo;

  /// Maksimum combo etiketi
  ///
  /// In tr, this message translates to:
  /// **'Maks Combo'**
  String get maxCombo;

  /// Duraklat butonu
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get pause;

  /// Devam et butonu
  ///
  /// In tr, this message translates to:
  /// **'Devam Et'**
  String get resume;

  /// Yeniden başla butonu
  ///
  /// In tr, this message translates to:
  /// **'Yeniden Başla'**
  String get restart;

  /// Çıkış butonu
  ///
  /// In tr, this message translates to:
  /// **'Çıkış'**
  String get quit;

  /// Ana menü butonu
  ///
  /// In tr, this message translates to:
  /// **'Ana Menü'**
  String get mainMenu;

  /// Oyun duraklatıldı başlığı
  ///
  /// In tr, this message translates to:
  /// **'Oyun Duraklatıldı'**
  String get gamePaused;

  /// Devam sorusu
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek istiyor musunuz?'**
  String get continueQuestion;

  /// Tebrikler başlığı
  ///
  /// In tr, this message translates to:
  /// **'Tebrikler!'**
  String get congratulations;

  /// Seviye tamamlandı mesajı
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level} tamamlandı!'**
  String levelCompleted(int level);

  /// Mükemmel oyun mesajı
  ///
  /// In tr, this message translates to:
  /// **'Mükemmel Oyun!'**
  String get perfectGame;

  /// Tekrar oyna butonu
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Oyna'**
  String get playAgain;

  /// Sonraki seviye butonu
  ///
  /// In tr, this message translates to:
  /// **'Sonraki Seviye'**
  String get nextLevel;

  /// Süre doldu başlığı
  ///
  /// In tr, this message translates to:
  /// **'Süre Doldu!'**
  String get timeUp;

  /// Süre doldu mesajı
  ///
  /// In tr, this message translates to:
  /// **'Maalesef süren doldu.'**
  String get timeUpMessage;

  /// Tekrar dene butonu
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Dene'**
  String get tryAgain;

  /// Eşleşen çift etiketi
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen'**
  String get matched;

  /// Tutorial zorluk
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get tutorial;

  /// Çok kolay zorluk
  ///
  /// In tr, this message translates to:
  /// **'Çok Kolay'**
  String get veryEasy;

  /// Kolay zorluk
  ///
  /// In tr, this message translates to:
  /// **'Kolay'**
  String get easy;

  /// Orta zorluk
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get medium;

  /// Zor zorluk
  ///
  /// In tr, this message translates to:
  /// **'Zor'**
  String get hard;

  /// Çok zor zorluk
  ///
  /// In tr, this message translates to:
  /// **'Çok Zor'**
  String get veryHard;

  /// Uzman zorluk
  ///
  /// In tr, this message translates to:
  /// **'Uzman'**
  String get expert;

  /// Efsanevi zorluk
  ///
  /// In tr, this message translates to:
  /// **'Efsanevi'**
  String get legendary;

  /// Usta zorluk
  ///
  /// In tr, this message translates to:
  /// **'Usta'**
  String get master;

  /// Dil ayarı
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// Türkçe dil seçeneği
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get turkish;

  /// İngilizce dil seçeneği
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get english;

  /// Ses ayarı
  ///
  /// In tr, this message translates to:
  /// **'Ses'**
  String get sound;

  /// Müzik ayarı
  ///
  /// In tr, this message translates to:
  /// **'Müzik'**
  String get music;

  /// Müzik açıklaması
  ///
  /// In tr, this message translates to:
  /// **'Arka plan müziği'**
  String get musicDesc;

  /// Ses efektleri ayarı
  ///
  /// In tr, this message translates to:
  /// **'Ses Efektleri'**
  String get soundEffects;

  /// Ses efektleri açıklaması
  ///
  /// In tr, this message translates to:
  /// **'Oyun sesleri ve geri bildirim'**
  String get soundEffectsDesc;

  /// Titreşim ayarı
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get vibration;

  /// Tema ayarı
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get theme;

  /// Karanlık mod ayarı
  ///
  /// In tr, this message translates to:
  /// **'Karanlık Mod'**
  String get darkMode;

  /// Aydınlık mod ayarı
  ///
  /// In tr, this message translates to:
  /// **'Aydınlık Mod'**
  String get lightMode;

  /// Sistem varsayılanı
  ///
  /// In tr, this message translates to:
  /// **'Sistem Varsayılanı'**
  String get systemDefault;

  /// Kart teması ayarı
  ///
  /// In tr, this message translates to:
  /// **'Kart Teması'**
  String get cardTheme;

  /// Rastgele tema seçeneği
  ///
  /// In tr, this message translates to:
  /// **'Rastgele'**
  String get randomTheme;

  /// Hayvanlar teması
  ///
  /// In tr, this message translates to:
  /// **'Hayvanlar'**
  String get animals;

  /// Meyveler teması
  ///
  /// In tr, this message translates to:
  /// **'Meyveler'**
  String get fruits;

  /// Bayraklar teması
  ///
  /// In tr, this message translates to:
  /// **'Bayraklar'**
  String get flags;

  /// Sporlar teması
  ///
  /// In tr, this message translates to:
  /// **'Sporlar'**
  String get sports;

  /// Doğa teması
  ///
  /// In tr, this message translates to:
  /// **'Doğa'**
  String get nature;

  /// Ulaşım teması
  ///
  /// In tr, this message translates to:
  /// **'Ulaşım'**
  String get travel;

  /// Yiyecekler teması
  ///
  /// In tr, this message translates to:
  /// **'Yiyecekler'**
  String get food;

  /// Objeler teması
  ///
  /// In tr, this message translates to:
  /// **'Objeler'**
  String get objects;

  /// Yıldız etiketi
  ///
  /// In tr, this message translates to:
  /// **'Yıldız'**
  String get stars;

  /// En iyi skor etiketi
  ///
  /// In tr, this message translates to:
  /// **'En İyi Skor'**
  String get bestScore;

  /// En iyi süre etiketi
  ///
  /// In tr, this message translates to:
  /// **'En İyi Süre'**
  String get bestTime;

  /// İstatistikler başlığı
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler'**
  String get statistics;

  /// Toplam oyun etiketi
  ///
  /// In tr, this message translates to:
  /// **'Toplam Oyun'**
  String get totalGames;

  /// Kazanılan oyun etiketi
  ///
  /// In tr, this message translates to:
  /// **'Kazanılan'**
  String get gamesWon;

  /// Toplam oynama süresi
  ///
  /// In tr, this message translates to:
  /// **'Toplam Süre'**
  String get totalPlayTime;

  /// Kilitli seviye
  ///
  /// In tr, this message translates to:
  /// **'Kilitli'**
  String get locked;

  /// Açık seviye
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get unlocked;

  /// No description provided for @overview.
  ///
  /// In tr, this message translates to:
  /// **'Genel Bakış'**
  String get overview;

  /// No description provided for @performance.
  ///
  /// In tr, this message translates to:
  /// **'Performans'**
  String get performance;

  /// No description provided for @records.
  ///
  /// In tr, this message translates to:
  /// **'Rekorlar'**
  String get records;

  /// No description provided for @progress.
  ///
  /// In tr, this message translates to:
  /// **'İlerleme'**
  String get progress;

  /// No description provided for @playTime.
  ///
  /// In tr, this message translates to:
  /// **'Oynama Süresi'**
  String get playTime;

  /// No description provided for @winRate.
  ///
  /// In tr, this message translates to:
  /// **'Kazanma Oranı'**
  String get winRate;

  /// No description provided for @avgMoves.
  ///
  /// In tr, this message translates to:
  /// **'Ort. Hamle'**
  String get avgMoves;

  /// No description provided for @totalMatches.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Eşleşme'**
  String get totalMatches;

  /// No description provided for @starsEarned.
  ///
  /// In tr, this message translates to:
  /// **'Kazanılan Yıldız'**
  String get starsEarned;

  /// No description provided for @highestCombo.
  ///
  /// In tr, this message translates to:
  /// **'En İyi Combo'**
  String get highestCombo;

  /// No description provided for @longestStreak.
  ///
  /// In tr, this message translates to:
  /// **'En Uzun Seri'**
  String get longestStreak;

  /// No description provided for @perfectGames.
  ///
  /// In tr, this message translates to:
  /// **'Mükemmel Oyun'**
  String get perfectGames;

  /// No description provided for @threeStarLevels.
  ///
  /// In tr, this message translates to:
  /// **'3 Yıldızlı Seviye'**
  String get threeStarLevels;

  /// No description provided for @levelProgress.
  ///
  /// In tr, this message translates to:
  /// **'Seviye İlerlemesi'**
  String get levelProgress;

  /// No description provided for @achievements.
  ///
  /// In tr, this message translates to:
  /// **'Başarımlar'**
  String get achievements;

  /// No description provided for @achievementUnlocked.
  ///
  /// In tr, this message translates to:
  /// **'Başarım Kazanıldı!'**
  String get achievementUnlocked;

  /// No description provided for @achievementsEarned.
  ///
  /// In tr, this message translates to:
  /// **'{count} / {total} Kazanıldı'**
  String achievementsEarned(Object count, Object total);

  /// No description provided for @locked_achievement.
  ///
  /// In tr, this message translates to:
  /// **'Oynamaya devam et'**
  String get locked_achievement;

  /// No description provided for @dailyQuests.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Görevler'**
  String get dailyQuests;

  /// No description provided for @questsCompleted.
  ///
  /// In tr, this message translates to:
  /// **'{count} / {total} Tamamlandı'**
  String questsCompleted(Object count, Object total);

  /// No description provided for @claimReward.
  ///
  /// In tr, this message translates to:
  /// **'Al'**
  String get claimReward;

  /// No description provided for @claimed.
  ///
  /// In tr, this message translates to:
  /// **'Alındı'**
  String get claimed;

  /// No description provided for @questRefresh.
  ///
  /// In tr, this message translates to:
  /// **'Yeni görevler: {hours} sa {minutes} dk'**
  String questRefresh(Object hours, Object minutes);

  /// No description provided for @leaderboard.
  ///
  /// In tr, this message translates to:
  /// **'Liderlik Tablosu'**
  String get leaderboard;

  /// No description provided for @yourRank.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamanız'**
  String get yourRank;

  /// No description provided for @topPlayers.
  ///
  /// In tr, this message translates to:
  /// **'En İyi Oyuncular'**
  String get topPlayers;

  /// No description provided for @noScoresYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz skor yok'**
  String get noScoresYet;

  /// No description provided for @playGamesToSeeScores.
  ///
  /// In tr, this message translates to:
  /// **'Skorlarını görmek için oyna!'**
  String get playGamesToSeeScores;

  /// No description provided for @allLevels.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Seviyeler'**
  String get allLevels;

  /// No description provided for @you.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get you;

  /// No description provided for @playerName.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu Adı'**
  String get playerName;

  /// No description provided for @tapToChange.
  ///
  /// In tr, this message translates to:
  /// **'Değiştirmek için dokun'**
  String get tapToChange;

  /// No description provided for @enterYourName.
  ///
  /// In tr, this message translates to:
  /// **'Adınızı girin'**
  String get enterYourName;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancel;

  /// No description provided for @dailyReward.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Ödül'**
  String get dailyReward;

  /// No description provided for @dailyRewardClaimed.
  ///
  /// In tr, this message translates to:
  /// **'Yarın tekrar gel!'**
  String get dailyRewardClaimed;

  /// No description provided for @claimDailyReward.
  ///
  /// In tr, this message translates to:
  /// **'Ödülünü Al'**
  String get claimDailyReward;

  /// No description provided for @streakBonus.
  ///
  /// In tr, this message translates to:
  /// **'Seri Bonusu: Gün {day}'**
  String streakBonus(Object day);

  /// No description provided for @memorize.
  ///
  /// In tr, this message translates to:
  /// **'Ezberle!'**
  String get memorize;

  /// No description provided for @localMultiplayer.
  ///
  /// In tr, this message translates to:
  /// **'Yerel Çok Oyunculu'**
  String get localMultiplayer;

  /// No description provided for @localMultiplayerDesc.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlarınla oyna'**
  String get localMultiplayerDesc;

  /// No description provided for @playerCount.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu Sayısı'**
  String get playerCount;

  /// No description provided for @players.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncular'**
  String get players;

  /// No description provided for @startGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyunu Başlat'**
  String get startGame;

  /// No description provided for @yourTurn.
  ///
  /// In tr, this message translates to:
  /// **'Senin Sıran'**
  String get yourTurn;

  /// No description provided for @gameOver.
  ///
  /// In tr, this message translates to:
  /// **'Oyun Bitti'**
  String get gameOver;

  /// No description provided for @wins.
  ///
  /// In tr, this message translates to:
  /// **'kazandı'**
  String get wins;

  /// No description provided for @player.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu'**
  String get player;

  /// No description provided for @signIn.
  ///
  /// In tr, this message translates to:
  /// **'Giriş Yap'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış Yap'**
  String get signOut;

  /// No description provided for @signInWithGoogle.
  ///
  /// In tr, this message translates to:
  /// **'Google ile Giriş'**
  String get signInWithGoogle;

  /// No description provided for @continueAsGuest.
  ///
  /// In tr, this message translates to:
  /// **'Misafir Olarak Devam Et'**
  String get continueAsGuest;

  /// No description provided for @signInToSaveProgress.
  ///
  /// In tr, this message translates to:
  /// **'İlerlemenizi kaydetmek ve skor tablosunda yarışmak için giriş yapın'**
  String get signInToSaveProgress;

  /// No description provided for @privacyPolicy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikası'**
  String get privacyPolicy;

  /// No description provided for @account.
  ///
  /// In tr, this message translates to:
  /// **'Hesap'**
  String get account;

  /// No description provided for @guest.
  ///
  /// In tr, this message translates to:
  /// **'Misafir'**
  String get guest;

  /// No description provided for @linkAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap Bağla'**
  String get linkAccount;

  /// No description provided for @linkAccountDesc.
  ///
  /// In tr, this message translates to:
  /// **'İlerlemenizi kaydetmek için hesabınızı bağlayın'**
  String get linkAccountDesc;

  /// No description provided for @deleteAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı Sil'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınızı silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.'**
  String get deleteAccountConfirm;

  /// No description provided for @accountLinked.
  ///
  /// In tr, this message translates to:
  /// **'Hesap başarıyla bağlandı!'**
  String get accountLinked;

  /// No description provided for @signInRequired.
  ///
  /// In tr, this message translates to:
  /// **'Giriş gerekli'**
  String get signInRequired;

  /// No description provided for @signInToSubmitScore.
  ///
  /// In tr, this message translates to:
  /// **'Skorunuzu global skor tablosuna göndermek için giriş yapın'**
  String get signInToSubmitScore;

  /// No description provided for @globalLeaderboard.
  ///
  /// In tr, this message translates to:
  /// **'Global Skor Tablosu'**
  String get globalLeaderboard;

  /// No description provided for @localLeaderboard.
  ///
  /// In tr, this message translates to:
  /// **'Yerel Skorlar'**
  String get localLeaderboard;

  /// No description provided for @notifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notifications;

  /// No description provided for @dailyReminder.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Hatırlatıcı'**
  String get dailyReminder;

  /// No description provided for @dailyReminderDesc.
  ///
  /// In tr, this message translates to:
  /// **'Oynamam için hatırlat'**
  String get dailyReminderDesc;

  /// No description provided for @achievementAlerts.
  ///
  /// In tr, this message translates to:
  /// **'Başarım Uyarıları'**
  String get achievementAlerts;

  /// No description provided for @achievementAlertsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Başarımlar açıldığında bildir'**
  String get achievementAlertsDesc;

  /// No description provided for @questAlerts.
  ///
  /// In tr, this message translates to:
  /// **'Görev Uyarıları'**
  String get questAlerts;

  /// No description provided for @questAlertsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Görevler tamamlandığında bildir'**
  String get questAlertsDesc;

  /// No description provided for @reminderTime.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma Saati'**
  String get reminderTime;

  /// No description provided for @coins.
  ///
  /// In tr, this message translates to:
  /// **'Altın'**
  String get coins;

  /// No description provided for @gems.
  ///
  /// In tr, this message translates to:
  /// **'Elmas'**
  String get gems;

  /// No description provided for @wallet.
  ///
  /// In tr, this message translates to:
  /// **'Cüzdan'**
  String get wallet;

  /// No description provided for @notEnoughCoins.
  ///
  /// In tr, this message translates to:
  /// **'Yeterli altın yok'**
  String get notEnoughCoins;

  /// No description provided for @notEnoughGems.
  ///
  /// In tr, this message translates to:
  /// **'Yeterli elmas yok'**
  String get notEnoughGems;

  /// No description provided for @purchase.
  ///
  /// In tr, this message translates to:
  /// **'Satın Al'**
  String get purchase;

  /// No description provided for @purchaseSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma başarılı!'**
  String get purchaseSuccess;

  /// No description provided for @powerUps.
  ///
  /// In tr, this message translates to:
  /// **'Güç-Uplar'**
  String get powerUps;

  /// No description provided for @powerUpPeek.
  ///
  /// In tr, this message translates to:
  /// **'Göz At'**
  String get powerUpPeek;

  /// No description provided for @powerUpPeekDesc.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kartları birkaç saniye göster'**
  String get powerUpPeekDesc;

  /// No description provided for @powerUpFreeze.
  ///
  /// In tr, this message translates to:
  /// **'Dondur'**
  String get powerUpFreeze;

  /// No description provided for @powerUpFreezeDesc.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlayıcıyı 10 saniye durdur'**
  String get powerUpFreezeDesc;

  /// No description provided for @powerUpHint.
  ///
  /// In tr, this message translates to:
  /// **'İpucu'**
  String get powerUpHint;

  /// No description provided for @powerUpHintDesc.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen bir çifti vurgula'**
  String get powerUpHintDesc;

  /// No description provided for @powerUpShuffle.
  ///
  /// In tr, this message translates to:
  /// **'Karıştır'**
  String get powerUpShuffle;

  /// No description provided for @powerUpShuffleDesc.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmemiş kartları yeniden karıştır'**
  String get powerUpShuffleDesc;

  /// No description provided for @powerUpTimeBonus.
  ///
  /// In tr, this message translates to:
  /// **'Süre Bonusu'**
  String get powerUpTimeBonus;

  /// No description provided for @powerUpTimeBonusDesc.
  ///
  /// In tr, this message translates to:
  /// **'Ekstra süre ekle'**
  String get powerUpTimeBonusDesc;

  /// No description provided for @powerUpMagnet.
  ///
  /// In tr, this message translates to:
  /// **'Mıknatıs'**
  String get powerUpMagnet;

  /// No description provided for @powerUpMagnetDesc.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki kart otomatik eşini bulur'**
  String get powerUpMagnetDesc;

  /// No description provided for @powerUpUsed.
  ///
  /// In tr, this message translates to:
  /// **'Güç-up kullanıldı!'**
  String get powerUpUsed;

  /// No description provided for @powerUpActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif: {seconds}sn'**
  String powerUpActive(Object seconds);

  /// No description provided for @powerUpLimitReached.
  ///
  /// In tr, this message translates to:
  /// **'Bu oyun için limit doldu'**
  String get powerUpLimitReached;

  /// No description provided for @timedModeOnly.
  ///
  /// In tr, this message translates to:
  /// **'Sadece Zamanlı Modda'**
  String get timedModeOnly;

  /// No description provided for @buyPowerUp.
  ///
  /// In tr, this message translates to:
  /// **'Güç-Up Satın Al'**
  String get buyPowerUp;

  /// No description provided for @usePowerUp.
  ///
  /// In tr, this message translates to:
  /// **'Kullan'**
  String get usePowerUp;

  /// No description provided for @owned.
  ///
  /// In tr, this message translates to:
  /// **'Sahip: {count}'**
  String owned(Object count);

  /// No description provided for @shop.
  ///
  /// In tr, this message translates to:
  /// **'Mağaza'**
  String get shop;

  /// No description provided for @inventory.
  ///
  /// In tr, this message translates to:
  /// **'Envanter'**
  String get inventory;

  /// No description provided for @emptyInventory.
  ///
  /// In tr, this message translates to:
  /// **'Henüz güç-up yok'**
  String get emptyInventory;

  /// No description provided for @timeFrozen.
  ///
  /// In tr, this message translates to:
  /// **'SÜRE DONDURULDU'**
  String get timeFrozen;

  /// No description provided for @tapAnyCard.
  ///
  /// In tr, this message translates to:
  /// **'HERHANGİ BİR KARTA DOKUN'**
  String get tapAnyCard;

  /// No description provided for @onlineMultiplayer.
  ///
  /// In tr, this message translates to:
  /// **'Online 1v1'**
  String get onlineMultiplayer;

  /// No description provided for @onlineMultiplayerDesc.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek oyunculara karşı oyna'**
  String get onlineMultiplayerDesc;

  /// No description provided for @loginRequired.
  ///
  /// In tr, this message translates to:
  /// **'Giriş Gerekli'**
  String get loginRequired;

  /// No description provided for @loginToPlayOnline.
  ///
  /// In tr, this message translates to:
  /// **'Online maçlara katılmak için giriş yapın'**
  String get loginToPlayOnline;

  /// No description provided for @login.
  ///
  /// In tr, this message translates to:
  /// **'Giriş'**
  String get login;

  /// No description provided for @errorOccurred.
  ///
  /// In tr, this message translates to:
  /// **'Bir hata oluştu'**
  String get errorOccurred;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Dene'**
  String get retry;

  /// No description provided for @quickPlay.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı Oyun'**
  String get quickPlay;

  /// No description provided for @quickPlayDesc.
  ///
  /// In tr, this message translates to:
  /// **'Rahat bir maç bul'**
  String get quickPlayDesc;

  /// No description provided for @rankedPlay.
  ///
  /// In tr, this message translates to:
  /// **'Dereceli'**
  String get rankedPlay;

  /// No description provided for @rankedPlayDesc.
  ///
  /// In tr, this message translates to:
  /// **'ELO puanı için yarış'**
  String get rankedPlayDesc;

  /// No description provided for @ranked.
  ///
  /// In tr, this message translates to:
  /// **'Dereceli'**
  String get ranked;

  /// No description provided for @casual.
  ///
  /// In tr, this message translates to:
  /// **'Rahat'**
  String get casual;

  /// No description provided for @moreOptions.
  ///
  /// In tr, this message translates to:
  /// **'Diğer Seçenekler'**
  String get moreOptions;

  /// No description provided for @playWithFriend.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşla Oyna'**
  String get playWithFriend;

  /// No description provided for @comingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Yakında'**
  String get comingSoon;

  /// No description provided for @findingMatch.
  ///
  /// In tr, this message translates to:
  /// **'Maç Aranıyor'**
  String get findingMatch;

  /// No description provided for @searchingForOpponent.
  ///
  /// In tr, this message translates to:
  /// **'Rakip aranıyor...'**
  String get searchingForOpponent;

  /// No description provided for @matchFound.
  ///
  /// In tr, this message translates to:
  /// **'Rakip Bulundu!'**
  String get matchFound;

  /// No description provided for @searchTimeout.
  ///
  /// In tr, this message translates to:
  /// **'Arama Zaman Aşımı'**
  String get searchTimeout;

  /// No description provided for @noOpponentFound.
  ///
  /// In tr, this message translates to:
  /// **'Rakip bulunamadı. Tekrar deneyelim mi?'**
  String get noOpponentFound;

  /// No description provided for @preparingMatch.
  ///
  /// In tr, this message translates to:
  /// **'Maç hazırlanıyor...'**
  String get preparingMatch;

  /// No description provided for @searchTime.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get searchTime;

  /// No description provided for @ratingRange.
  ///
  /// In tr, this message translates to:
  /// **'ELO aralığı'**
  String get ratingRange;

  /// No description provided for @ok.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get ok;

  /// No description provided for @gameNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Oyun bulunamadı'**
  String get gameNotFound;

  /// No description provided for @goBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri Dön'**
  String get goBack;

  /// No description provided for @opponentTurn.
  ///
  /// In tr, this message translates to:
  /// **'Rakibin Sırası'**
  String get opponentTurn;

  /// No description provided for @pairsRemaining.
  ///
  /// In tr, this message translates to:
  /// **'çift kaldı'**
  String get pairsRemaining;

  /// No description provided for @draw.
  ///
  /// In tr, this message translates to:
  /// **'Berabere!'**
  String get draw;

  /// No description provided for @youWin.
  ///
  /// In tr, this message translates to:
  /// **'Kazandın!'**
  String get youWin;

  /// No description provided for @youLose.
  ///
  /// In tr, this message translates to:
  /// **'Kaybettin'**
  String get youLose;

  /// No description provided for @opponentLeft.
  ///
  /// In tr, this message translates to:
  /// **'Rakip Ayrıldı'**
  String get opponentLeft;

  /// No description provided for @youLeftGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyundan ayrıldın'**
  String get youLeftGame;

  /// No description provided for @leaveGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyundan Çık?'**
  String get leaveGame;

  /// No description provided for @leaveGameConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Ayrılmak yenilgi sayılacak. Emin misin?'**
  String get leaveGameConfirm;

  /// No description provided for @leave.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıl'**
  String get leave;

  /// No description provided for @losses.
  ///
  /// In tr, this message translates to:
  /// **'Mağlubiyet'**
  String get losses;

  /// No description provided for @friends.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlar'**
  String get friends;

  /// No description provided for @friendsList.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaş Listesi'**
  String get friendsList;

  /// No description provided for @friendRequests.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlık İstekleri'**
  String get friendRequests;

  /// No description provided for @noFriendsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz Arkadaş Yok'**
  String get noFriendsYet;

  /// No description provided for @addFriendsToPlay.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte oynamak için arkadaş ekle!'**
  String get addFriendsToPlay;

  /// No description provided for @addFriend.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaş Ekle'**
  String get addFriend;

  /// No description provided for @noFriendRequests.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlık isteği yok'**
  String get noFriendRequests;

  /// No description provided for @offline.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışı'**
  String get offline;

  /// No description provided for @online.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimiçi'**
  String get online;

  /// No description provided for @inviteToGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyuna Davet Et'**
  String get inviteToGame;

  /// No description provided for @removeFriend.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşı Kaldır'**
  String get removeFriend;

  /// No description provided for @invitationSent.
  ///
  /// In tr, this message translates to:
  /// **'Davet gönderildi!'**
  String get invitationSent;

  /// No description provided for @invitationFailed.
  ///
  /// In tr, this message translates to:
  /// **'Davet gönderilemedi'**
  String get invitationFailed;

  /// No description provided for @removeFriendConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu arkadaşı kaldırmak istediğinizden emin misiniz?'**
  String get removeFriendConfirm;

  /// No description provided for @remove.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get remove;

  /// No description provided for @friendRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaş kaldırıldı'**
  String get friendRemoved;

  /// No description provided for @wantsToBeYourFriend.
  ///
  /// In tr, this message translates to:
  /// **'arkadaşın olmak istiyor'**
  String get wantsToBeYourFriend;

  /// No description provided for @accept.
  ///
  /// In tr, this message translates to:
  /// **'Kabul Et'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get decline;

  /// No description provided for @friendRequestAccepted.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlık isteği kabul edildi!'**
  String get friendRequestAccepted;

  /// No description provided for @friendRequestDeclined.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlık isteği reddedildi'**
  String get friendRequestDeclined;

  /// No description provided for @searchByName.
  ///
  /// In tr, this message translates to:
  /// **'İsme göre ara...'**
  String get searchByName;

  /// No description provided for @noUsersFound.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı bulunamadı'**
  String get noUsersFound;

  /// No description provided for @searchForFriends.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaş ara'**
  String get searchForFriends;

  /// No description provided for @enterAtLeast3Chars.
  ///
  /// In tr, this message translates to:
  /// **'En az 3 karakter girin'**
  String get enterAtLeast3Chars;

  /// No description provided for @pending.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get pending;

  /// No description provided for @friendRequestSent.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlık isteği gönderildi!'**
  String get friendRequestSent;

  /// No description provided for @gameInvitation.
  ///
  /// In tr, this message translates to:
  /// **'Oyun Daveti'**
  String get gameInvitation;

  /// No description provided for @wantsToPlayWithYou.
  ///
  /// In tr, this message translates to:
  /// **'seninle oynamak istiyor'**
  String get wantsToPlayWithYou;

  /// No description provided for @waitingForResponse.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt Bekleniyor'**
  String get waitingForResponse;

  /// No description provided for @invitationSentTo.
  ///
  /// In tr, this message translates to:
  /// **'Davet gönderildi:'**
  String get invitationSentTo;

  /// No description provided for @invitationDeclined.
  ///
  /// In tr, this message translates to:
  /// **'Davet reddedildi'**
  String get invitationDeclined;

  /// No description provided for @invitationExpired.
  ///
  /// In tr, this message translates to:
  /// **'Davet süresi doldu'**
  String get invitationExpired;

  /// No description provided for @onlineLeaderboard.
  ///
  /// In tr, this message translates to:
  /// **'Online Skor Tablosu'**
  String get onlineLeaderboard;

  /// No description provided for @global.
  ///
  /// In tr, this message translates to:
  /// **'Global'**
  String get global;

  /// No description provided for @pointsToNext.
  ///
  /// In tr, this message translates to:
  /// **'puan sonraki lige'**
  String get pointsToNext;

  /// No description provided for @onlineNow.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimiçi'**
  String get onlineNow;

  /// No description provided for @noFriendsOnLeaderboard.
  ///
  /// In tr, this message translates to:
  /// **'Henüz skor tablosunda arkadaş yok'**
  String get noFriendsOnLeaderboard;

  /// No description provided for @noPlayersYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz oyuncu yok'**
  String get noPlayersYet;

  /// No description provided for @noRankedPlayersYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz dereceli maç oynayan yok. İlk dereceli maçını oyna, listeye gir.'**
  String get noRankedPlayersYet;

  /// No description provided for @unranked.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamasız'**
  String get unranked;

  /// No description provided for @matchEndedNoResult.
  ///
  /// In tr, this message translates to:
  /// **'Maç sonuçsuz bitti'**
  String get matchEndedNoResult;

  /// No description provided for @opponentNeverPlayed.
  ///
  /// In tr, this message translates to:
  /// **'Rakip hiç hamle yapmadı. Bu maç sıralamana ve istatistiklerine işlenmedi.'**
  String get opponentNeverPlayed;

  /// Win count on the online lobby card (G = galibiyet)
  ///
  /// In tr, this message translates to:
  /// **'{count}G'**
  String winsShort(int count);

  /// Loss count on the online lobby card (M = mağlubiyet)
  ///
  /// In tr, this message translates to:
  /// **'{count}M'**
  String lossesShort(int count);

  /// Ranked wins and losses on a leaderboard row (G = galibiyet, M = mağlubiyet)
  ///
  /// In tr, this message translates to:
  /// **'{wins}G - {losses}M'**
  String rankedRecord(int wins, int losses);

  /// No description provided for @tierBronze.
  ///
  /// In tr, this message translates to:
  /// **'Bronz'**
  String get tierBronze;

  /// No description provided for @tierSilver.
  ///
  /// In tr, this message translates to:
  /// **'Gümüş'**
  String get tierSilver;

  /// No description provided for @tierGold.
  ///
  /// In tr, this message translates to:
  /// **'Altın'**
  String get tierGold;

  /// No description provided for @tierPlatinum.
  ///
  /// In tr, this message translates to:
  /// **'Platin'**
  String get tierPlatinum;

  /// No description provided for @tierDiamond.
  ///
  /// In tr, this message translates to:
  /// **'Elmas'**
  String get tierDiamond;

  /// No description provided for @tierMaster.
  ///
  /// In tr, this message translates to:
  /// **'Usta'**
  String get tierMaster;

  /// No description provided for @rating.
  ///
  /// In tr, this message translates to:
  /// **'ELO'**
  String get rating;

  /// No description provided for @turnTimedOut.
  ///
  /// In tr, this message translates to:
  /// **'Süren doldu, sıra rakibe geçti'**
  String get turnTimedOut;

  /// No description provided for @opponentNotResponding.
  ///
  /// In tr, this message translates to:
  /// **'Rakip yanıt vermiyor'**
  String get opponentNotResponding;

  /// No description provided for @claimWin.
  ///
  /// In tr, this message translates to:
  /// **'Galibiyeti al'**
  String get claimWin;

  /// No description provided for @deleteAccountDetails.
  ///
  /// In tr, this message translates to:
  /// **'Profiliniz, puanınız ve sıralamanız, arkadaşlarınız, davetleriniz, buluttaki cüzdanınız ve global skorlarınız kalıcı olarak silinir. Bu cihazdaki tek oyunculu ilerleme silinmez.'**
  String get deleteAccountDetails;

  /// No description provided for @deleteAccountReauth.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için Google hesabınızla yeniden giriş yapmanız istenecek.'**
  String get deleteAccountReauth;

  /// No description provided for @accountDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınız silindi'**
  String get accountDeleted;

  /// No description provided for @accountDeletionFailed.
  ///
  /// In tr, this message translates to:
  /// **'Hesap silinemedi. Bağlantınızı kontrol edip tekrar deneyin.'**
  String get accountDeletionFailed;

  /// No description provided for @accountDeletionWrongAccount.
  ///
  /// In tr, this message translates to:
  /// **'Silmek istediğiniz hesapla giriş yapın'**
  String get accountDeletionWrongAccount;

  /// VoiceOver label of a card's place on the board
  ///
  /// In tr, this message translates to:
  /// **'Satır {row}, sütun {column}'**
  String cardPosition(int row, int column);

  /// No description provided for @cardFaceDown.
  ///
  /// In tr, this message translates to:
  /// **'kapalı'**
  String get cardFaceDown;

  /// No description provided for @cardFaceUp.
  ///
  /// In tr, this message translates to:
  /// **'açık, {image}'**
  String cardFaceUp(String image);

  /// No description provided for @cardMatchedState.
  ///
  /// In tr, this message translates to:
  /// **'eşleşti, {image}'**
  String cardMatchedState(String image);

  /// No description provided for @pairFoundAnnouncement.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşti'**
  String get pairFoundAnnouncement;

  /// No description provided for @pairMissedAnnouncement.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmedi'**
  String get pairMissedAnnouncement;

  /// VoiceOver label of a power-up button
  ///
  /// In tr, this message translates to:
  /// **'{name}, {count} adet'**
  String powerUpButtonLabel(String name, int count);

  /// No description provided for @timerFrozen.
  ///
  /// In tr, this message translates to:
  /// **'DONDU'**
  String get timerFrozen;

  /// No description provided for @comboAmazing.
  ///
  /// In tr, this message translates to:
  /// **'MUHTEŞEM!'**
  String get comboAmazing;

  /// No description provided for @comboFantastic.
  ///
  /// In tr, this message translates to:
  /// **'FANTASTİK!'**
  String get comboFantastic;

  /// No description provided for @comboGreat.
  ///
  /// In tr, this message translates to:
  /// **'HARİKA!'**
  String get comboGreat;

  /// No description provided for @comboTitle.
  ///
  /// In tr, this message translates to:
  /// **'COMBO!'**
  String get comboTitle;

  /// No description provided for @signInWithApple.
  ///
  /// In tr, this message translates to:
  /// **'Apple ile Giriş Yap'**
  String get signInWithApple;

  /// No description provided for @signedInWithApple.
  ///
  /// In tr, this message translates to:
  /// **'Apple ile giriş yapıldı'**
  String get signedInWithApple;

  /// No description provided for @deleteAccountReauthApple.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için Apple ile yeniden giriş yapmanız istenecek.'**
  String get deleteAccountReauthApple;

  /// No description provided for @reportPlayer.
  ///
  /// In tr, this message translates to:
  /// **'Bildir'**
  String get reportPlayer;

  /// No description provided for @blockPlayer.
  ///
  /// In tr, this message translates to:
  /// **'Engelle'**
  String get blockPlayer;

  /// No description provided for @reportPlayerTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name} adlı oyuncuyu bildir'**
  String reportPlayerTitle(String name);

  /// No description provided for @reportReasonOffensiveName.
  ///
  /// In tr, this message translates to:
  /// **'Uygunsuz ad'**
  String get reportReasonOffensiveName;

  /// No description provided for @reportReasonOffensivePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Uygunsuz profil fotoğrafı'**
  String get reportReasonOffensivePhoto;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In tr, this message translates to:
  /// **'Taciz ya da istenmeyen davet'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonCheating.
  ///
  /// In tr, this message translates to:
  /// **'Hile'**
  String get reportReasonCheating;

  /// No description provided for @reportReasonOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get reportReasonOther;

  /// No description provided for @reportAlsoBlock.
  ///
  /// In tr, this message translates to:
  /// **'Bu oyuncuyu engelle'**
  String get reportAlsoBlock;

  /// No description provided for @reportSend.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get reportSend;

  /// No description provided for @reportSent.
  ///
  /// In tr, this message translates to:
  /// **'Bildiriminiz bize ulaştı. İnceleyip gerekirse oyuncunun adını ya da hesabını kaldıracağız.'**
  String get reportSent;

  /// No description provided for @reportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim gönderilemedi. Bağlantınızı kontrol edip tekrar deneyin.'**
  String get reportFailed;

  /// No description provided for @blockPlayerTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name} engellensin mi?'**
  String blockPlayerTitle(String name);

  /// No description provided for @blockPlayerDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bu oyuncu size arkadaşlık isteği ve oyun daveti gönderemez, rastgele eşleşmede karşınıza çıkmaz. Arkadaşsanız arkadaşlığınız sona erer. Engeli Ayarlar\'dan kaldırabilirsiniz.'**
  String get blockPlayerDesc;

  /// No description provided for @playerBlocked.
  ///
  /// In tr, this message translates to:
  /// **'{name} engellendi'**
  String playerBlocked(String name);

  /// No description provided for @blockFailed.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu engellenemedi. Tekrar deneyin.'**
  String get blockFailed;

  /// No description provided for @playerOptions.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu seçenekleri'**
  String get playerOptions;

  /// No description provided for @blockedPlayers.
  ///
  /// In tr, this message translates to:
  /// **'Engellenen oyuncular'**
  String get blockedPlayers;

  /// No description provided for @noBlockedPlayers.
  ///
  /// In tr, this message translates to:
  /// **'Engellediğiniz oyuncu yok'**
  String get noBlockedPlayers;

  /// No description provided for @unblock.
  ///
  /// In tr, this message translates to:
  /// **'Engeli kaldır'**
  String get unblock;

  /// No description provided for @contactUs.
  ///
  /// In tr, this message translates to:
  /// **'Bize ulaşın'**
  String get contactUs;

  /// No description provided for @nameNotAllowed.
  ///
  /// In tr, this message translates to:
  /// **'Bu ad kullanılamaz. Başka bir ad seçin.'**
  String get nameNotAllowed;

  /// No description provided for @signInPromptTitle.
  ///
  /// In tr, this message translates to:
  /// **'Skorun dünya tablosuna girsin'**
  String get signInPromptTitle;

  /// No description provided for @signInPromptBody.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap; online oyna, altın ve güç-up\'ların her cihazında seninle olsun.'**
  String get signInPromptBody;

  /// No description provided for @notNow.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get notNow;

  /// No description provided for @pairsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} çift'**
  String pairsCount(int count);

  /// No description provided for @bestScoreValue.
  ///
  /// In tr, this message translates to:
  /// **'En iyi: {score}'**
  String bestScoreValue(int score);

  /// No description provided for @dayNumber.
  ///
  /// In tr, this message translates to:
  /// **'{day}. gün'**
  String dayNumber(int day);

  /// No description provided for @rewardClaimed.
  ///
  /// In tr, this message translates to:
  /// **'{items} alındı!'**
  String rewardClaimed(String items);

  /// No description provided for @rewardCoins.
  ///
  /// In tr, this message translates to:
  /// **'+{count} altın'**
  String rewardCoins(int count);

  /// No description provided for @rewardGems.
  ///
  /// In tr, this message translates to:
  /// **'+{count} elmas'**
  String rewardGems(int count);

  /// No description provided for @rewardPowerUp.
  ///
  /// In tr, this message translates to:
  /// **'+1 güç-up'**
  String get rewardPowerUp;

  /// No description provided for @reminderRewardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük ödülün hazır'**
  String get reminderRewardTitle;

  /// No description provided for @reminderRewardBody.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü altınlarını almak için uğra.'**
  String get reminderRewardBody;

  /// No description provided for @reminderStreakBody.
  ///
  /// In tr, this message translates to:
  /// **'Seriyi bozma, bugünkü ödülünü al.'**
  String get reminderStreakBody;

  /// No description provided for @reminderQuestsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni günlük görevler'**
  String get reminderQuestsTitle;

  /// No description provided for @reminderQuestsBody.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün görevlerini tamamla, ödülleri topla.'**
  String get reminderQuestsBody;

  /// No description provided for @reminderLevelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki seviye seni bekliyor'**
  String get reminderLevelTitle;

  /// No description provided for @reminderLevelBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir tur oyna, hafızanı tazele.'**
  String get reminderLevelBody;

  /// No description provided for @reminderRankTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dünya tablosundaki yerin'**
  String get reminderRankTitle;

  /// No description provided for @reminderRankBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir tur at, skorunu yükselt.'**
  String get reminderRankBody;

  /// No description provided for @reminderSignInBody.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap, skorunu diğer oyuncularla karşılaştır.'**
  String get reminderSignInBody;

  /// No description provided for @reminderFriendTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir arkadaşınla yarış'**
  String get reminderFriendTitle;

  /// No description provided for @reminderFriendBody.
  ///
  /// In tr, this message translates to:
  /// **'Yerel çok oyunculu modda aynı cihazda oynayın.'**
  String get reminderFriendBody;

  /// No description provided for @settingsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Hesap, ses, tema ve bildirimler'**
  String get settingsDesc;

  /// No description provided for @questCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Görev tamamlandı'**
  String get questCompleted;

  /// No description provided for @durationMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{hours} sa {minutes} dk'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @chooseAccountName.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu adını seç'**
  String get chooseAccountName;

  /// No description provided for @chooseAccountNameDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bu ad online oyunlarda, liderlik tablosunda ve arkadaş isteklerinde görünür.'**
  String get chooseAccountNameDesc;

  /// No description provided for @watchAdDoubleCoins.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izle: 2× altın'**
  String get watchAdDoubleCoins;

  /// No description provided for @coinsDoubled.
  ///
  /// In tr, this message translates to:
  /// **'Altınlar ikiye katlandı'**
  String get coinsDoubled;

  /// No description provided for @watchAdContinue.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izle: +{seconds} sn'**
  String watchAdContinue(int seconds);

  /// No description provided for @watchAdDoubleReward.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izle: 2× altın'**
  String get watchAdDoubleReward;

  /// No description provided for @watchAdHint.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izleyene bedava ipucu'**
  String get watchAdHint;

  /// No description provided for @adNotAvailable.
  ///
  /// In tr, this message translates to:
  /// **'Şu an reklam yok. Biraz sonra tekrar dene.'**
  String get adNotAvailable;

  /// No description provided for @adsSection.
  ///
  /// In tr, this message translates to:
  /// **'Reklamlar'**
  String get adsSection;

  /// No description provided for @removeAds.
  ///
  /// In tr, this message translates to:
  /// **'Reklamları kaldır'**
  String get removeAds;

  /// No description provided for @removeAdsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Tek seferlik satın alma. Seviye aralarındaki reklamlar kalkar; isteğe bağlı ödüllü videolar kalır.'**
  String get removeAdsDesc;

  /// No description provided for @adsRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Reklamlar kaldırıldı. Teşekkürler!'**
  String get adsRemoved;

  /// No description provided for @restorePurchases.
  ///
  /// In tr, this message translates to:
  /// **'Satın alımları geri yükle'**
  String get restorePurchases;

  /// No description provided for @restoreNothing.
  ///
  /// In tr, this message translates to:
  /// **'Daha önce yapılmış bir satın alma bulunamadı.'**
  String get restoreNothing;

  /// No description provided for @restoreDone.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma geri yüklendi, reklamlar kapalı.'**
  String get restoreDone;

  /// No description provided for @purchaseFailed.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma tamamlanamadı. Ücret alınmadı.'**
  String get purchaseFailed;

  /// No description provided for @storeUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Mağaza şu an kullanılamıyor.'**
  String get storeUnavailable;

  /// No description provided for @reportAd.
  ///
  /// In tr, this message translates to:
  /// **'Uygunsuz reklamı bildir'**
  String get reportAd;

  /// No description provided for @reportAdDesc.
  ///
  /// In tr, this message translates to:
  /// **'Ne gördüğünü yaz, o reklamı engelleyelim.'**
  String get reportAdDesc;

  /// No description provided for @adPrivacyOptions.
  ///
  /// In tr, this message translates to:
  /// **'Reklam gizlilik tercihleri'**
  String get adPrivacyOptions;

  /// No description provided for @ageScreenTitle.
  ///
  /// In tr, this message translates to:
  /// **'Seni tanıyalım!'**
  String get ageScreenTitle;

  /// No description provided for @ageScreenBody.
  ///
  /// In tr, this message translates to:
  /// **'Hangi yıl doğdun? Oyunu sana göre ayarlamak için soruyoruz; yalnız sonuç bu cihazda kalır.'**
  String get ageScreenBody;

  /// No description provided for @ageScreenContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get ageScreenContinue;

  /// No description provided for @significantUpdateAds.
  ///
  /// In tr, this message translates to:
  /// **'Bu güncelleme reklam ve seviye aralarındaki reklamları kaldıran isteğe bağlı, tek seferlik bir satın alma ekliyor.'**
  String get significantUpdateAds;

  /// No description provided for @ageScreenPickYear.
  ///
  /// In tr, this message translates to:
  /// **'Yılını seç'**
  String get ageScreenPickYear;

  /// No description provided for @termsOfUse.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım Şartları'**
  String get termsOfUse;

  /// No description provided for @shopBuy.
  ///
  /// In tr, this message translates to:
  /// **'Satın al'**
  String get shopBuy;

  /// No description provided for @shopUsedInSolo.
  ///
  /// In tr, this message translates to:
  /// **'Tek oyunculu oyunlarda kullanılır.'**
  String get shopUsedInSolo;

  /// No description provided for @shopQuantity.
  ///
  /// In tr, this message translates to:
  /// **'Adet'**
  String get shopQuantity;

  /// No description provided for @shopPayWith.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme'**
  String get shopPayWith;

  /// No description provided for @shopBuyForCoins.
  ///
  /// In tr, this message translates to:
  /// **'Satın al · {amount} altın'**
  String shopBuyForCoins(Object amount);

  /// No description provided for @shopBuyForGems.
  ///
  /// In tr, this message translates to:
  /// **'Satın al · {amount} elmas'**
  String shopBuyForGems(Object amount);

  /// No description provided for @shopGemConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Elmasla satın alınsın mı?'**
  String get shopGemConfirmTitle;

  /// No description provided for @shopGemConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'{item} ×{count} için {amount} elmas harcanacak.'**
  String shopGemConfirmBody(Object amount, Object count, Object item);

  /// No description provided for @shopPurchased.
  ///
  /// In tr, this message translates to:
  /// **'{item} ×{count} alındı'**
  String shopPurchased(Object count, Object item);

  /// No description provided for @cardMotion.
  ///
  /// In tr, this message translates to:
  /// **'Kart animasyonu'**
  String get cardMotion;

  /// No description provided for @cardMotionSystem.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz ayarına uy'**
  String get cardMotionSystem;

  /// No description provided for @cardMotionFlip.
  ///
  /// In tr, this message translates to:
  /// **'Kartlar dönsün'**
  String get cardMotionFlip;

  /// No description provided for @cardMotionFade.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak geçiş'**
  String get cardMotionFade;

  /// No description provided for @shopUndo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get shopUndo;

  /// No description provided for @shopUndone.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma geri alındı'**
  String get shopUndone;

  /// No description provided for @shopUndoFailed.
  ///
  /// In tr, this message translates to:
  /// **'Geri alınamadı: bir kısmı kullanılmış'**
  String get shopUndoFailed;

  /// No description provided for @ageScreenPickDecade.
  ///
  /// In tr, this message translates to:
  /// **'Hangi yıllar arasında doğdun?'**
  String get ageScreenPickDecade;

  /// No description provided for @ageScreenChangeDecade.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get ageScreenChangeDecade;

  /// No description provided for @tabletopSeatingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oturma düzeni'**
  String get tabletopSeatingTitle;

  /// No description provided for @tabletopSeatingFaceToFace.
  ///
  /// In tr, this message translates to:
  /// **'Karşılıklı'**
  String get tabletopSeatingFaceToFace;

  /// No description provided for @tabletopSeatingFaceToFaceHint.
  ///
  /// In tr, this message translates to:
  /// **'Telefonu masaya koyun. 1. oyuncu alt kenarda, 2. oyuncu üst kenarda oturur.'**
  String get tabletopSeatingFaceToFaceHint;

  /// No description provided for @tabletopSeatingPass.
  ///
  /// In tr, this message translates to:
  /// **'Elden ele'**
  String get tabletopSeatingPass;

  /// No description provided for @tabletopSeatingPassHint.
  ///
  /// In tr, this message translates to:
  /// **'Sırası gelen telefonu eline alır.'**
  String get tabletopSeatingPassHint;

  /// No description provided for @tabletopSeatingGroupNote.
  ///
  /// In tr, this message translates to:
  /// **'3 ve 4 oyuncuda telefon elden ele dolaşır.'**
  String get tabletopSeatingGroupNote;

  /// Banner on the edge of the player whose turn starts, local face-to-face game
  ///
  /// In tr, this message translates to:
  /// **'Sıra sende'**
  String get tabletopTurnBanner;

  /// Turn change: banner label for VoiceOver and title of the pass-the-phone screen
  ///
  /// In tr, this message translates to:
  /// **'{name}, sıra sende'**
  String tabletopTurnFor(String name);

  /// No description provided for @tabletopHandoffPass.
  ///
  /// In tr, this message translates to:
  /// **'Telefonu ver'**
  String get tabletopHandoffPass;

  /// No description provided for @tabletopHandoffBody.
  ///
  /// In tr, this message translates to:
  /// **'Hazır olunca düğmeye dokun. Tahta o zamana kadar kapalı kalır.'**
  String get tabletopHandoffBody;

  /// No description provided for @tabletopHandoffReady.
  ///
  /// In tr, this message translates to:
  /// **'Hazırım'**
  String get tabletopHandoffReady;

  /// Chip next to the score of a player who found a pair and plays again
  ///
  /// In tr, this message translates to:
  /// **'+1 sıra'**
  String get tabletopExtraTurn;

  /// VoiceOver text of the +1 turn chip, appended to the score label
  ///
  /// In tr, this message translates to:
  /// **'eşleşme buldu, bir sıra daha oynar'**
  String get tabletopExtraTurnLabel;

  /// VoiceOver label of a player score card in local multiplayer
  ///
  /// In tr, this message translates to:
  /// **'{name}: {score} puan, {matches} eşleşme'**
  String tabletopScoreLabel(String name, int score, int matches);

  /// VoiceOver text appended to the score label of the player whose turn it is
  ///
  /// In tr, this message translates to:
  /// **'sıra bu oyuncuda'**
  String get tabletopTurnState;

  /// No description provided for @onlineYourTurnBanner.
  ///
  /// In tr, this message translates to:
  /// **'Sıra sende'**
  String get onlineYourTurnBanner;

  /// Game complete dialog, shown while the level has fewer than three stars
  ///
  /// In tr, this message translates to:
  /// **'3 yıldız: en çok {moves} hamle'**
  String threeStarGoal(int moves);

  /// Home screen gift button, shown while today's daily reward can be claimed
  ///
  /// In tr, this message translates to:
  /// **'Günlük ödül hazır'**
  String get dailyRewardReady;

  /// VoiceOver text of the badge on the Daily Quests button
  ///
  /// In tr, this message translates to:
  /// **'{count} ödül hazır'**
  String rewardsReady(int count);

  /// Daily reward window, when a missed day was forgiven
  ///
  /// In tr, this message translates to:
  /// **'Bir gün ara verdin, serin sürüyor. Haftada bir gün ara vermek seriyi bozmaz.'**
  String get dailyRewardGraceUsed;

  /// VoiceOver announcement when the preview ends
  ///
  /// In tr, this message translates to:
  /// **'Kartlar kapandı, oyun başladı'**
  String get previewOverAnnouncement;

  /// VoiceOver announcement in an online game when the opponent turns a card over
  ///
  /// In tr, this message translates to:
  /// **'Rakip açtı: {card}'**
  String opponentCardAnnouncement(String card);

  /// VoiceOver announcement in an online game when the opponent's pair matches
  ///
  /// In tr, this message translates to:
  /// **'Rakip eşleştirdi'**
  String get opponentPairFoundAnnouncement;

  /// VoiceOver announcement in an online game when the opponent's pair does not match
  ///
  /// In tr, this message translates to:
  /// **'Rakip eşleştiremedi'**
  String get opponentPairMissedAnnouncement;

  /// VoiceOver label of the stars on a level card
  ///
  /// In tr, this message translates to:
  /// **'3 yıldızdan {count}'**
  String starsEarnedLabel(int count);

  /// VoiceOver label of the wallet button on the home screen
  ///
  /// In tr, this message translates to:
  /// **'{coins} altın, {gems} elmas. Mağazayı açar'**
  String walletButtonLabel(int coins, int gems);

  /// Power-up confirmation: how many the player has and that one is spent
  ///
  /// In tr, this message translates to:
  /// **'Elinde {count} adet var, biri harcanır.'**
  String powerUpConfirmStock(int count);

  /// Shown instead of the exception text when the server could not be reached
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene.'**
  String get errorNetwork;

  /// Shown instead of the exception text for any other failure
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti. Biraz sonra tekrar dene.'**
  String get errorGeneric;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
