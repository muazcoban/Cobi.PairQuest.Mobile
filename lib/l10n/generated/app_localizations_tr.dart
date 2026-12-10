// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Memoko';

  @override
  String get appSubtitle => 'Hafıza Kartı Oyunu';

  @override
  String get classicMode => 'Klasik Mod';

  @override
  String get classicModeDesc => 'Zamansız oyna';

  @override
  String get timedMode => 'Zamanlı Mod';

  @override
  String get timedModeDesc => 'Süreye karşı yarış';

  @override
  String get selectLevel => 'Seviye Seç';

  @override
  String get selectLevelDesc => 'İstediğin seviyeyi seç';

  @override
  String get settings => 'Ayarlar';

  @override
  String get level => 'Seviye';

  @override
  String levelNumber(int number) {
    return 'Seviye $number';
  }

  @override
  String get score => 'Skor';

  @override
  String get moves => 'Hamle';

  @override
  String get pairs => 'Eşleşme';

  @override
  String get remaining => 'Kalan';

  @override
  String get time => 'Süre';

  @override
  String get combo => 'Combo';

  @override
  String get maxCombo => 'Maks Combo';

  @override
  String get pause => 'Duraklat';

  @override
  String get resume => 'Devam Et';

  @override
  String get restart => 'Yeniden Başla';

  @override
  String get quit => 'Çıkış';

  @override
  String get mainMenu => 'Ana Menü';

  @override
  String get gamePaused => 'Oyun Duraklatıldı';

  @override
  String get continueQuestion => 'Devam etmek istiyor musunuz?';

  @override
  String get congratulations => 'Tebrikler!';

  @override
  String levelCompleted(int level) {
    return 'Seviye $level tamamlandı!';
  }

  @override
  String get perfectGame => 'Mükemmel Oyun!';

  @override
  String get playAgain => 'Tekrar Oyna';

  @override
  String get nextLevel => 'Sonraki Seviye';

  @override
  String get timeUp => 'Süre Doldu!';

  @override
  String get timeUpMessage => 'Maalesef süren doldu.';

  @override
  String get tryAgain => 'Tekrar Dene';

  @override
  String get matched => 'Eşleşen';

  @override
  String get tutorial => 'Başlangıç';

  @override
  String get veryEasy => 'Çok Kolay';

  @override
  String get easy => 'Kolay';

  @override
  String get medium => 'Orta';

  @override
  String get hard => 'Zor';

  @override
  String get veryHard => 'Çok Zor';

  @override
  String get expert => 'Uzman';

  @override
  String get legendary => 'Efsanevi';

  @override
  String get master => 'Usta';

  @override
  String get language => 'Dil';

  @override
  String get turkish => 'Türkçe';

  @override
  String get english => 'English';

  @override
  String get sound => 'Ses';

  @override
  String get music => 'Müzik';

  @override
  String get musicDesc => 'Arka plan müziği';

  @override
  String get soundEffects => 'Ses Efektleri';

  @override
  String get soundEffectsDesc => 'Oyun sesleri ve geri bildirim';

  @override
  String get vibration => 'Titreşim';

  @override
  String get theme => 'Tema';

  @override
  String get darkMode => 'Karanlık Mod';

  @override
  String get lightMode => 'Aydınlık Mod';

  @override
  String get systemDefault => 'Sistem Varsayılanı';

  @override
  String get cardTheme => 'Kart Teması';

  @override
  String get randomTheme => 'Rastgele';

  @override
  String get animals => 'Hayvanlar';

  @override
  String get fruits => 'Meyveler';

  @override
  String get flags => 'Bayraklar';

  @override
  String get sports => 'Sporlar';

  @override
  String get nature => 'Doğa';

  @override
  String get travel => 'Ulaşım';

  @override
  String get food => 'Yiyecekler';

  @override
  String get objects => 'Objeler';

  @override
  String get stars => 'Yıldız';

  @override
  String get bestScore => 'En İyi Skor';

  @override
  String get bestTime => 'En İyi Süre';

  @override
  String get statistics => 'İstatistikler';

  @override
  String get totalGames => 'Toplam Oyun';

  @override
  String get gamesWon => 'Kazanılan';

  @override
  String get totalPlayTime => 'Toplam Süre';

  @override
  String get locked => 'Kilitli';

  @override
  String get unlocked => 'Açık';

  @override
  String get overview => 'Genel Bakış';

  @override
  String get performance => 'Performans';

  @override
  String get records => 'Rekorlar';

  @override
  String get progress => 'İlerleme';

  @override
  String get playTime => 'Oynama Süresi';

  @override
  String get winRate => 'Kazanma Oranı';

  @override
  String get avgMoves => 'Ort. Hamle';

  @override
  String get totalMatches => 'Toplam Eşleşme';

  @override
  String get starsEarned => 'Kazanılan Yıldız';

  @override
  String get highestCombo => 'En İyi Combo';

  @override
  String get longestStreak => 'En Uzun Seri';

  @override
  String get perfectGames => 'Mükemmel Oyun';

  @override
  String get threeStarLevels => '3 Yıldızlı Seviye';

  @override
  String get levelProgress => 'Seviye İlerlemesi';

  @override
  String get achievements => 'Başarımlar';

  @override
  String get achievementUnlocked => 'Başarım Kazanıldı!';

  @override
  String achievementsEarned(Object count, Object total) {
    return '$count / $total Kazanıldı';
  }

  @override
  String get locked_achievement => 'Oynamaya devam et';

  @override
  String get dailyQuests => 'Günlük Görevler';

  @override
  String questsCompleted(Object count, Object total) {
    return '$count / $total Tamamlandı';
  }

  @override
  String get claimReward => 'Al';

  @override
  String get claimed => 'Alındı';

  @override
  String questRefresh(Object hours, Object minutes) {
    return 'Yeni görevler: $hours sa $minutes dk';
  }

  @override
  String get leaderboard => 'Liderlik Tablosu';

  @override
  String get yourRank => 'Sıralamanız';

  @override
  String get topPlayers => 'En İyi Oyuncular';

  @override
  String get noScoresYet => 'Henüz skor yok';

  @override
  String get playGamesToSeeScores => 'Skorlarını görmek için oyna!';

  @override
  String get allLevels => 'Tüm Seviyeler';

  @override
  String get you => 'Sen';

  @override
  String get playerName => 'Oyuncu Adı';

  @override
  String get tapToChange => 'Değiştirmek için dokun';

  @override
  String get enterYourName => 'Adınızı girin';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'İptal';

  @override
  String get dailyReward => 'Günlük Ödül';

  @override
  String get dailyRewardClaimed => 'Yarın tekrar gel!';

  @override
  String get claimDailyReward => 'Ödülünü Al';

  @override
  String streakBonus(Object day) {
    return 'Seri Bonusu: Gün $day';
  }

  @override
  String get memorize => 'Ezberle!';

  @override
  String get localMultiplayer => 'Yerel Çok Oyunculu';

  @override
  String get localMultiplayerDesc => 'Arkadaşlarınla oyna';

  @override
  String get playerCount => 'Oyuncu Sayısı';

  @override
  String get players => 'Oyuncular';

  @override
  String get startGame => 'Oyunu Başlat';

  @override
  String get yourTurn => 'Senin Sıran';

  @override
  String get gameOver => 'Oyun Bitti';

  @override
  String get wins => 'kazandı';

  @override
  String get player => 'Oyuncu';

  @override
  String get signIn => 'Giriş Yap';

  @override
  String get signOut => 'Çıkış Yap';

  @override
  String get signInWithGoogle => 'Google ile Giriş';

  @override
  String get continueAsGuest => 'Misafir Olarak Devam Et';

  @override
  String get signInToSaveProgress =>
      'İlerlemenizi kaydetmek ve skor tablosunda yarışmak için giriş yapın';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get account => 'Hesap';

  @override
  String get guest => 'Misafir';

  @override
  String get linkAccount => 'Hesap Bağla';

  @override
  String get linkAccountDesc =>
      'İlerlemenizi kaydetmek için hesabınızı bağlayın';

  @override
  String get deleteAccount => 'Hesabı Sil';

  @override
  String get deleteAccountConfirm =>
      'Hesabınızı silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.';

  @override
  String get accountLinked => 'Hesap başarıyla bağlandı!';

  @override
  String get signInRequired => 'Giriş gerekli';

  @override
  String get signInToSubmitScore =>
      'Skorunuzu global skor tablosuna göndermek için giriş yapın';

  @override
  String get globalLeaderboard => 'Global Skor Tablosu';

  @override
  String get localLeaderboard => 'Yerel Skorlar';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get dailyReminder => 'Günlük Hatırlatıcı';

  @override
  String get dailyReminderDesc => 'Oynamam için hatırlat';

  @override
  String get achievementAlerts => 'Başarım Uyarıları';

  @override
  String get achievementAlertsDesc => 'Başarımlar açıldığında bildir';

  @override
  String get questAlerts => 'Görev Uyarıları';

  @override
  String get questAlertsDesc => 'Görevler tamamlandığında bildir';

  @override
  String get reminderTime => 'Hatırlatma Saati';

  @override
  String get coins => 'Altın';

  @override
  String get gems => 'Elmas';

  @override
  String get wallet => 'Cüzdan';

  @override
  String get notEnoughCoins => 'Yeterli altın yok';

  @override
  String get notEnoughGems => 'Yeterli elmas yok';

  @override
  String get purchase => 'Satın Al';

  @override
  String get purchaseSuccess => 'Satın alma başarılı!';

  @override
  String get powerUps => 'Güç-Uplar';

  @override
  String get powerUpPeek => 'Göz At';

  @override
  String get powerUpPeekDesc => 'Tüm kartları birkaç saniye göster';

  @override
  String get powerUpFreeze => 'Dondur';

  @override
  String get powerUpFreezeDesc => 'Zamanlayıcıyı 10 saniye durdur';

  @override
  String get powerUpHint => 'İpucu';

  @override
  String get powerUpHintDesc => 'Eşleşen bir çifti vurgula';

  @override
  String get powerUpShuffle => 'Karıştır';

  @override
  String get powerUpShuffleDesc => 'Eşleşmemiş kartları yeniden karıştır';

  @override
  String get powerUpTimeBonus => 'Süre Bonusu';

  @override
  String get powerUpTimeBonusDesc => 'Ekstra süre ekle';

  @override
  String get powerUpMagnet => 'Mıknatıs';

  @override
  String get powerUpMagnetDesc => 'Sonraki kart otomatik eşini bulur';

  @override
  String get powerUpUsed => 'Güç-up kullanıldı!';

  @override
  String powerUpActive(Object seconds) {
    return 'Aktif: ${seconds}sn';
  }

  @override
  String get powerUpLimitReached => 'Bu oyun için limit doldu';

  @override
  String get timedModeOnly => 'Sadece Zamanlı Modda';

  @override
  String get buyPowerUp => 'Güç-Up Satın Al';

  @override
  String get usePowerUp => 'Kullan';

  @override
  String owned(Object count) {
    return 'Sahip: $count';
  }

  @override
  String get shop => 'Mağaza';

  @override
  String get inventory => 'Envanter';

  @override
  String get emptyInventory => 'Henüz güç-up yok';

  @override
  String get timeFrozen => 'SÜRE DONDURULDU';

  @override
  String get tapAnyCard => 'HERHANGİ BİR KARTA DOKUN';

  @override
  String get onlineMultiplayer => 'Online 1v1';

  @override
  String get onlineMultiplayerDesc => 'Gerçek oyunculara karşı oyna';

  @override
  String get loginRequired => 'Giriş Gerekli';

  @override
  String get loginToPlayOnline => 'Online maçlara katılmak için giriş yapın';

  @override
  String get login => 'Giriş';

  @override
  String get errorOccurred => 'Bir hata oluştu';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get quickPlay => 'Hızlı Oyun';

  @override
  String get quickPlayDesc => 'Rahat bir maç bul';

  @override
  String get rankedPlay => 'Dereceli';

  @override
  String get rankedPlayDesc => 'ELO puanı için yarış';

  @override
  String get ranked => 'Dereceli';

  @override
  String get casual => 'Rahat';

  @override
  String get moreOptions => 'Diğer Seçenekler';

  @override
  String get playWithFriend => 'Arkadaşla Oyna';

  @override
  String get comingSoon => 'Yakında';

  @override
  String get findingMatch => 'Maç Aranıyor';

  @override
  String get searchingForOpponent => 'Rakip aranıyor...';

  @override
  String get matchFound => 'Rakip Bulundu!';

  @override
  String get searchTimeout => 'Arama Zaman Aşımı';

  @override
  String get noOpponentFound => 'Rakip bulunamadı. Tekrar deneyelim mi?';

  @override
  String get preparingMatch => 'Maç hazırlanıyor...';

  @override
  String get searchTime => 'Süre';

  @override
  String get ratingRange => 'ELO aralığı';

  @override
  String get ok => 'Tamam';

  @override
  String get gameNotFound => 'Oyun bulunamadı';

  @override
  String get goBack => 'Geri Dön';

  @override
  String get opponentTurn => 'Rakibin Sırası';

  @override
  String get pairsRemaining => 'çift kaldı';

  @override
  String get draw => 'Berabere!';

  @override
  String get youWin => 'Kazandın!';

  @override
  String get youLose => 'Kaybettin';

  @override
  String get opponentLeft => 'Rakip Ayrıldı';

  @override
  String get youLeftGame => 'Oyundan ayrıldın';

  @override
  String get leaveGame => 'Oyundan Çık?';

  @override
  String get leaveGameConfirm => 'Ayrılmak yenilgi sayılacak. Emin misin?';

  @override
  String get leave => 'Ayrıl';

  @override
  String get losses => 'Mağlubiyet';

  @override
  String get friends => 'Arkadaşlar';

  @override
  String get friendsList => 'Arkadaş Listesi';

  @override
  String get friendRequests => 'Arkadaşlık İstekleri';

  @override
  String get noFriendsYet => 'Henüz Arkadaş Yok';

  @override
  String get addFriendsToPlay => 'Birlikte oynamak için arkadaş ekle!';

  @override
  String get addFriend => 'Arkadaş Ekle';

  @override
  String get noFriendRequests => 'Arkadaşlık isteği yok';

  @override
  String get offline => 'Çevrimdışı';

  @override
  String get online => 'Çevrimiçi';

  @override
  String get inviteToGame => 'Oyuna Davet Et';

  @override
  String get removeFriend => 'Arkadaşı Kaldır';

  @override
  String get invitationSent => 'Davet gönderildi!';

  @override
  String get invitationFailed => 'Davet gönderilemedi';

  @override
  String get removeFriendConfirm =>
      'Bu arkadaşı kaldırmak istediğinizden emin misiniz?';

  @override
  String get remove => 'Kaldır';

  @override
  String get friendRemoved => 'Arkadaş kaldırıldı';

  @override
  String get wantsToBeYourFriend => 'arkadaşın olmak istiyor';

  @override
  String get accept => 'Kabul Et';

  @override
  String get decline => 'Reddet';

  @override
  String get friendRequestAccepted => 'Arkadaşlık isteği kabul edildi!';

  @override
  String get friendRequestDeclined => 'Arkadaşlık isteği reddedildi';

  @override
  String get searchByName => 'İsme göre ara...';

  @override
  String get noUsersFound => 'Kullanıcı bulunamadı';

  @override
  String get searchForFriends => 'Arkadaş ara';

  @override
  String get enterAtLeast3Chars => 'En az 3 karakter girin';

  @override
  String get pending => 'Beklemede';

  @override
  String get friendRequestSent => 'Arkadaşlık isteği gönderildi!';

  @override
  String get gameInvitation => 'Oyun Daveti';

  @override
  String get wantsToPlayWithYou => 'seninle oynamak istiyor';

  @override
  String get waitingForResponse => 'Yanıt Bekleniyor';

  @override
  String get invitationSentTo => 'Davet gönderildi:';

  @override
  String get invitationDeclined => 'Davet reddedildi';

  @override
  String get invitationExpired => 'Davet süresi doldu';

  @override
  String get onlineLeaderboard => 'Online Skor Tablosu';

  @override
  String get global => 'Global';

  @override
  String get pointsToNext => 'puan sonraki lige';

  @override
  String get onlineNow => 'Çevrimiçi';

  @override
  String get noFriendsOnLeaderboard => 'Henüz skor tablosunda arkadaş yok';

  @override
  String get noPlayersYet => 'Henüz oyuncu yok';

  @override
  String get noRankedPlayersYet =>
      'Henüz dereceli maç oynayan yok. İlk dereceli maçını oyna, listeye gir.';

  @override
  String get unranked => 'Sıralamasız';

  @override
  String get matchEndedNoResult => 'Maç sonuçsuz bitti';

  @override
  String get opponentNeverPlayed =>
      'Rakip hiç hamle yapmadı. Bu maç sıralamana ve istatistiklerine işlenmedi.';

  @override
  String winsShort(int count) {
    return '${count}G';
  }

  @override
  String lossesShort(int count) {
    return '${count}M';
  }

  @override
  String rankedRecord(int wins, int losses) {
    return '${wins}G - ${losses}M';
  }

  @override
  String get tierBronze => 'Bronz';

  @override
  String get tierSilver => 'Gümüş';

  @override
  String get tierGold => 'Altın';

  @override
  String get tierPlatinum => 'Platin';

  @override
  String get tierDiamond => 'Elmas';

  @override
  String get tierMaster => 'Usta';

  @override
  String get rating => 'ELO';

  @override
  String get turnTimedOut => 'Süren doldu, sıra rakibe geçti';

  @override
  String get opponentNotResponding => 'Rakip yanıt vermiyor';

  @override
  String get claimWin => 'Galibiyeti al';

  @override
  String get deleteAccountDetails =>
      'Profiliniz, puanınız ve sıralamanız, arkadaşlarınız, davetleriniz, buluttaki cüzdanınız ve global skorlarınız kalıcı olarak silinir. Bu cihazdaki tek oyunculu ilerleme silinmez.';

  @override
  String get deleteAccountReauth =>
      'Devam etmek için Google hesabınızla yeniden giriş yapmanız istenecek.';

  @override
  String get accountDeleted => 'Hesabınız silindi';

  @override
  String get accountDeletionFailed =>
      'Hesap silinemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get accountDeletionWrongAccount =>
      'Silmek istediğiniz hesapla giriş yapın';

  @override
  String cardPosition(int row, int column) {
    return 'Satır $row, sütun $column';
  }

  @override
  String get cardFaceDown => 'kapalı';

  @override
  String cardFaceUp(String image) {
    return 'açık, $image';
  }

  @override
  String cardMatchedState(String image) {
    return 'eşleşti, $image';
  }

  @override
  String get pairFoundAnnouncement => 'Eşleşti';

  @override
  String get pairMissedAnnouncement => 'Eşleşmedi';

  @override
  String powerUpButtonLabel(String name, int count) {
    return '$name, $count adet';
  }

  @override
  String get timerFrozen => 'DONDU';

  @override
  String get comboAmazing => 'MUHTEŞEM!';

  @override
  String get comboFantastic => 'FANTASTİK!';

  @override
  String get comboGreat => 'HARİKA!';

  @override
  String get comboTitle => 'COMBO!';

  @override
  String get signInWithApple => 'Apple ile Giriş Yap';

  @override
  String get signedInWithApple => 'Apple ile giriş yapıldı';

  @override
  String get deleteAccountReauthApple =>
      'Devam etmek için Apple ile yeniden giriş yapmanız istenecek.';

  @override
  String get reportPlayer => 'Bildir';

  @override
  String get blockPlayer => 'Engelle';

  @override
  String reportPlayerTitle(String name) {
    return '$name adlı oyuncuyu bildir';
  }

  @override
  String get reportReasonOffensiveName => 'Uygunsuz ad';

  @override
  String get reportReasonOffensivePhoto => 'Uygunsuz profil fotoğrafı';

  @override
  String get reportReasonHarassment => 'Taciz ya da istenmeyen davet';

  @override
  String get reportReasonCheating => 'Hile';

  @override
  String get reportReasonOther => 'Diğer';

  @override
  String get reportAlsoBlock => 'Bu oyuncuyu engelle';

  @override
  String get reportSend => 'Gönder';

  @override
  String get reportSent =>
      'Bildiriminiz bize ulaştı. İnceleyip gerekirse oyuncunun adını ya da hesabını kaldıracağız.';

  @override
  String get reportFailed =>
      'Bildirim gönderilemedi. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String blockPlayerTitle(String name) {
    return '$name engellensin mi?';
  }

  @override
  String get blockPlayerDesc =>
      'Bu oyuncu size arkadaşlık isteği ve oyun daveti gönderemez, rastgele eşleşmede karşınıza çıkmaz. Arkadaşsanız arkadaşlığınız sona erer. Engeli Ayarlar\'dan kaldırabilirsiniz.';

  @override
  String playerBlocked(String name) {
    return '$name engellendi';
  }

  @override
  String get blockFailed => 'Oyuncu engellenemedi. Tekrar deneyin.';

  @override
  String get playerOptions => 'Oyuncu seçenekleri';

  @override
  String get blockedPlayers => 'Engellenen oyuncular';

  @override
  String get noBlockedPlayers => 'Engellediğiniz oyuncu yok';

  @override
  String get unblock => 'Engeli kaldır';

  @override
  String get contactUs => 'Bize ulaşın';

  @override
  String get nameNotAllowed => 'Bu ad kullanılamaz. Başka bir ad seçin.';

  @override
  String get signInPromptTitle => 'Skorun dünya tablosuna girsin';

  @override
  String get signInPromptBody =>
      'Giriş yap; online oyna, altın ve güç-up\'ların her cihazında seninle olsun.';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String pairsCount(int count) {
    return '$count çift';
  }

  @override
  String bestScoreValue(int score) {
    return 'En iyi: $score';
  }

  @override
  String dayNumber(int day) {
    return '$day. gün';
  }

  @override
  String rewardClaimed(String items) {
    return '$items alındı!';
  }

  @override
  String rewardCoins(int count) {
    return '+$count altın';
  }

  @override
  String rewardGems(int count) {
    return '+$count elmas';
  }

  @override
  String get rewardPowerUp => '+1 güç-up';

  @override
  String get reminderRewardTitle => 'Günlük ödülün hazır';

  @override
  String get reminderRewardBody => 'Bugünkü altınlarını almak için uğra.';

  @override
  String get reminderStreakBody => 'Seriyi bozma, bugünkü ödülünü al.';

  @override
  String get reminderQuestsTitle => 'Yeni günlük görevler';

  @override
  String get reminderQuestsBody =>
      'Bugünün görevlerini tamamla, ödülleri topla.';

  @override
  String get reminderLevelTitle => 'Sıradaki seviye seni bekliyor';

  @override
  String get reminderLevelBody => 'Bir tur oyna, hafızanı tazele.';

  @override
  String get reminderRankTitle => 'Dünya tablosundaki yerin';

  @override
  String get reminderRankBody => 'Bir tur at, skorunu yükselt.';

  @override
  String get reminderSignInBody =>
      'Giriş yap, skorunu diğer oyuncularla karşılaştır.';

  @override
  String get reminderFriendTitle => 'Bir arkadaşınla yarış';

  @override
  String get reminderFriendBody =>
      'Yerel çok oyunculu modda aynı cihazda oynayın.';

  @override
  String get settingsDesc => 'Hesap, ses, tema ve bildirimler';

  @override
  String get questCompleted => 'Görev tamamlandı';

  @override
  String durationMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String get chooseAccountName => 'Oyuncu adını seç';

  @override
  String get chooseAccountNameDesc =>
      'Bu ad online oyunlarda, liderlik tablosunda ve arkadaş isteklerinde görünür.';

  @override
  String get watchAdDoubleCoins => 'Reklam izle: 2× altın';

  @override
  String get coinsDoubled => 'Altınlar ikiye katlandı';

  @override
  String watchAdContinue(int seconds) {
    return 'Reklam izle: +$seconds sn';
  }

  @override
  String get watchAdDoubleReward => 'Reklam izle: 2× altın';

  @override
  String get watchAdHint => 'Reklam izleyene bedava ipucu';

  @override
  String get adNotAvailable => 'Şu an reklam yok. Biraz sonra tekrar dene.';

  @override
  String get adsSection => 'Reklamlar';

  @override
  String get removeAds => 'Reklamları kaldır';

  @override
  String get removeAdsDesc =>
      'Tek seferlik satın alma. Seviye aralarındaki reklamlar kalkar; isteğe bağlı ödüllü videolar kalır.';

  @override
  String get adsRemoved => 'Reklamlar kaldırıldı. Teşekkürler!';

  @override
  String get restorePurchases => 'Satın alımları geri yükle';

  @override
  String get restoreNothing => 'Daha önce yapılmış bir satın alma bulunamadı.';

  @override
  String get restoreDone => 'Satın alma geri yüklendi, reklamlar kapalı.';

  @override
  String get purchaseFailed => 'Satın alma tamamlanamadı. Ücret alınmadı.';

  @override
  String get storeUnavailable => 'Mağaza şu an kullanılamıyor.';

  @override
  String get reportAd => 'Uygunsuz reklamı bildir';

  @override
  String get reportAdDesc => 'Ne gördüğünü yaz, o reklamı engelleyelim.';

  @override
  String get adPrivacyOptions => 'Reklam gizlilik tercihleri';

  @override
  String get ageScreenTitle => 'Seni tanıyalım!';

  @override
  String get ageScreenBody =>
      'Hangi yıl doğdun? Oyunu sana göre ayarlamak için soruyoruz; yalnız sonuç bu cihazda kalır.';

  @override
  String get ageScreenContinue => 'Devam';

  @override
  String get significantUpdateAds =>
      'Bu güncelleme reklam ve seviye aralarındaki reklamları kaldıran isteğe bağlı, tek seferlik bir satın alma ekliyor.';

  @override
  String get ageScreenPickYear => 'Yılını seç';

  @override
  String get termsOfUse => 'Kullanım Şartları';

  @override
  String get shopBuy => 'Satın al';

  @override
  String get shopUsedInSolo => 'Tek oyunculu oyunlarda kullanılır.';

  @override
  String get shopQuantity => 'Adet';

  @override
  String get shopPayWith => 'Ödeme';

  @override
  String shopBuyForCoins(Object amount) {
    return 'Satın al · $amount altın';
  }

  @override
  String shopBuyForGems(Object amount) {
    return 'Satın al · $amount elmas';
  }

  @override
  String get shopGemConfirmTitle => 'Elmasla satın alınsın mı?';

  @override
  String shopGemConfirmBody(Object amount, Object count, Object item) {
    return '$item ×$count için $amount elmas harcanacak.';
  }

  @override
  String shopPurchased(Object count, Object item) {
    return '$item ×$count alındı';
  }

  @override
  String get cardMotion => 'Kart animasyonu';

  @override
  String get cardMotionSystem => 'Cihaz ayarına uy';

  @override
  String get cardMotionFlip => 'Kartlar dönsün';

  @override
  String get cardMotionFade => 'Yumuşak geçiş';

  @override
  String get shopUndo => 'Geri al';

  @override
  String get shopUndone => 'Satın alma geri alındı';

  @override
  String get shopUndoFailed => 'Geri alınamadı: bir kısmı kullanılmış';

  @override
  String get ageScreenPickDecade => 'Hangi yıllar arasında doğdun?';

  @override
  String get ageScreenChangeDecade => 'Değiştir';

  @override
  String get tabletopSeatingTitle => 'Oturma düzeni';

  @override
  String get tabletopSeatingFaceToFace => 'Karşılıklı';

  @override
  String get tabletopSeatingFaceToFaceHint =>
      'Telefonu masaya koyun. 1. oyuncu alt kenarda, 2. oyuncu üst kenarda oturur.';

  @override
  String get tabletopSeatingPass => 'Elden ele';

  @override
  String get tabletopSeatingPassHint => 'Sırası gelen telefonu eline alır.';

  @override
  String get tabletopSeatingGroupNote =>
      '3 ve 4 oyuncuda telefon elden ele dolaşır.';

  @override
  String get tabletopTurnBanner => 'Sıra sende';

  @override
  String tabletopTurnFor(String name) {
    return '$name, sıra sende';
  }

  @override
  String get tabletopHandoffPass => 'Telefonu ver';

  @override
  String get tabletopHandoffBody =>
      'Hazır olunca düğmeye dokun. Tahta o zamana kadar kapalı kalır.';

  @override
  String get tabletopHandoffReady => 'Hazırım';

  @override
  String get tabletopExtraTurn => '+1 sıra';

  @override
  String get tabletopExtraTurnLabel => 'eşleşme buldu, bir sıra daha oynar';

  @override
  String tabletopScoreLabel(String name, int score, int matches) {
    return '$name: $score puan, $matches eşleşme';
  }

  @override
  String get tabletopTurnState => 'sıra bu oyuncuda';

  @override
  String get onlineYourTurnBanner => 'Sıra sende';

  @override
  String threeStarGoal(int moves) {
    return '3 yıldız: en çok $moves hamle';
  }

  @override
  String get dailyRewardReady => 'Günlük ödül hazır';

  @override
  String rewardsReady(int count) {
    return '$count ödül hazır';
  }

  @override
  String get dailyRewardGraceUsed =>
      'Bir gün ara verdin, serin sürüyor. Haftada bir gün ara vermek seriyi bozmaz.';

  @override
  String get previewOverAnnouncement => 'Kartlar kapandı, oyun başladı';

  @override
  String opponentCardAnnouncement(String card) {
    return 'Rakip açtı: $card';
  }

  @override
  String get opponentPairFoundAnnouncement => 'Rakip eşleştirdi';

  @override
  String get opponentPairMissedAnnouncement => 'Rakip eşleştiremedi';

  @override
  String starsEarnedLabel(int count) {
    return '3 yıldızdan $count';
  }

  @override
  String walletButtonLabel(int coins, int gems) {
    return '$coins altın, $gems elmas. Mağazayı açar';
  }

  @override
  String powerUpConfirmStock(int count) {
    return 'Elinde $count adet var, biri harcanır.';
  }

  @override
  String get errorNetwork =>
      'Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene.';

  @override
  String get errorGeneric => 'Bir şeyler ters gitti. Biraz sonra tekrar dene.';
}
