// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get browserLink => 'Browserverbindung';

  @override
  String get browserHint => 'Chrome oder Edge für diese Sitzung koppeln.';

  @override
  String get browserHelp =>
      'Aktiviere die Verbindung und füge den Kopplungscode in die Erweiterung ein. Der Code erlaubt Zugriff auf passende Logins. Nicht weitergeben. Beim Sperren oder nach 15 Minuten endet die Verbindung.';

  @override
  String get pairCode => 'Kopplungscode dieser Sitzung';

  @override
  String get copyPairCode => 'Kopplungscode kopieren';

  @override
  String get browserStart => 'Verbindung aktivieren';

  @override
  String get browserStop => 'Trennen';

  @override
  String get useNewMaster =>
      'Passwort geändert. Verwenden Sie Ihr neues Master-Passwort.';

  @override
  String get useOriginalMaster =>
      'Änderung nicht abgeschlossen. Verwenden Sie Ihr bisheriges Master-Passwort.';

  @override
  String get recoverLocalCopy =>
      'Lokale Kopie mit dem eingegebenen Passwort wiederherstellen';

  @override
  String get recoverLocalWarning =>
      'Letzte Änderungen können fehlen. Nach erfolgreicher Prüfung wird die Kopie wiederhergestellt und die aktuelle verschlüsselte Datei separat aufbewahrt.';

  @override
  String get amountFormat =>
      'Betrag ohne Tausendertrennzeichen eingeben, zum Beispiel 9,99.';

  @override
  String get clearDate => 'Datum entfernen';

  @override
  String get appName => 'Lokale Kontoverwaltung';

  @override
  String get vaultTag => 'Verschlüsselter Offline-Tresor';

  @override
  String get language => 'Sprache';

  @override
  String get system => 'Systemsprache';

  @override
  String get overview => 'Übersicht';

  @override
  String get search => 'Suche';

  @override
  String get security => 'Sicherheit & Sicherung';

  @override
  String get accounts => 'Zugangsdaten';

  @override
  String get account => 'Zugang';

  @override
  String get cards => 'Bankkarten';

  @override
  String get card => 'Bankkarte';

  @override
  String get subscriptions => 'KI-Abos';

  @override
  String get subscription => 'Abo';

  @override
  String get servers => 'VPS-Server';

  @override
  String get server => 'VPS';

  @override
  String get reminders => 'Erinnerungen';

  @override
  String get reminder => 'Erinnerung';

  @override
  String createKind(String kind) {
    return '$kind anlegen';
  }

  @override
  String editKind(String kind) {
    return '$kind bearbeiten';
  }

  @override
  String deleteKind(String kind) {
    return '$kind löschen';
  }

  @override
  String emptyKind(String kind) {
    return 'Noch keine Einträge: $kind';
  }

  @override
  String noKind(String kind) {
    return 'Keine Treffer: $kind';
  }

  @override
  String get addHint => 'Mit + einen Eintrag anlegen.';

  @override
  String findKind(String kind) {
    return '$kind durchsuchen';
  }

  @override
  String groupCount(String kind, int n) {
    return '$kind ($n)';
  }

  @override
  String created(String kind) {
    return 'Erstellt: $kind';
  }

  @override
  String saved(String kind) {
    return 'Gespeichert: $kind';
  }

  @override
  String synced(String result) {
    return '$result. Erinnerung in der App aktualisiert.';
  }

  @override
  String moveTrash(String name) {
    return '„$name“ in den Papierkorb verschieben? Der Eintrag lässt sich wiederherstellen.';
  }

  @override
  String get trashMoved => 'In den Papierkorb verschoben';

  @override
  String get favorite => 'Favorisieren';

  @override
  String get unfavorite => 'Favorit entfernen';

  @override
  String get complete => 'Erledigen und fortschreiben';

  @override
  String get more => 'Weitere Aktionen';

  @override
  String get details => 'Details anzeigen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get delete => 'Löschen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get save => 'Speichern';

  @override
  String get saving => 'Speichert…';

  @override
  String get ok => 'OK';

  @override
  String get reminderUpdated => 'Erinnerung aktualisiert';

  @override
  String get overdue => 'Überfällig';

  @override
  String get dueToday => 'Heute fällig';

  @override
  String get weekAhead => 'Nächste 7 Tage';

  @override
  String get renewMonth => 'Verlängerung · 30 Tage';

  @override
  String get recordCounts => 'Bestand';

  @override
  String get upcoming => 'Demnächst';

  @override
  String get noOpen => 'Keine offenen Erinnerungen';

  @override
  String daysLate(String date, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'seit $n Tagen überfällig',
      one: 'seit einem Tag überfällig',
    );
    return '$date · $_temp0';
  }

  @override
  String todayDate(String date) {
    return '$date · heute fällig';
  }

  @override
  String daysUntil(String date, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n Tagen',
      one: 'in einem Tag',
    );
    return '$date · $_temp0';
  }

  @override
  String get anySearch => 'Alle Kategorien durchsuchen';

  @override
  String get searchHint => 'Alle Kategorien durchsuchen, ohne geheime Felder.';

  @override
  String get noResults => 'Keine passenden Einträge';

  @override
  String get clearSearch => 'Suche leeren';

  @override
  String get setup => 'Lokalen Tresor erstellen';

  @override
  String get unlockTitle => 'Tresor entsperren';

  @override
  String get localOnly =>
      'Ihre Daten bleiben auf diesem Gerät, mit Ihrem Hauptpasswort verschlüsselt.';

  @override
  String get master => 'Hauptpasswort';

  @override
  String get passHint => 'Mindestens 8 druckbare ASCII-Zeichen; 12 empfohlen';

  @override
  String get pasteOriginal => 'Ursprüngliches Passwort kann eingefügt werden';

  @override
  String get confirmMaster => 'Hauptpasswort bestätigen';

  @override
  String get working => 'In Arbeit…';

  @override
  String get createEnter => 'Tresor erstellen';

  @override
  String get unlock => 'Entsperren';

  @override
  String get restoreBackup => 'Verschlüsselte Sicherung wiederherstellen';

  @override
  String get lostWarning =>
      'Kein Zurücksetzen möglich. Verwenden Sie ein langes Passwort und sichern Sie regelmäßig.';

  @override
  String get backupPassDialog => 'Sicherungspasswort eingeben';

  @override
  String get backupPass => 'Sicherungspasswort';

  @override
  String get chooseBackup => 'Verschlüsselte Sicherung wählen';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get lock => 'Jetzt sperren';

  @override
  String get tools => 'Sicherheitswerkzeuge';

  @override
  String get audit => 'Passwortprüfung';

  @override
  String get auditHint =>
      'Schwache oder mehrfach genutzte Passwörter lokal finden';

  @override
  String get trash => 'Papierkorb';

  @override
  String get trashHint => 'Gelöschte Einträge wiederherstellen';

  @override
  String get changeMaster => 'Hauptpasswort ändern';

  @override
  String get changeHint =>
      'Entsperrpasswort ändern. Kein Zurücksetzen bei Verlust.';

  @override
  String get encryptedBackup => 'Verschlüsselte Sicherungen';

  @override
  String get exportBackup => 'Sicherung exportieren';

  @override
  String get exportHint => 'Verschlüsselte Kopie am gewählten Ort speichern';

  @override
  String get importBackup => 'Sicherung importieren';

  @override
  String get importHint =>
      'Mit Sicherungspasswort öffnen, dann zusammenführen oder ersetzen';

  @override
  String get storage => 'Speicherort';

  @override
  String get fileOnDevice => 'Verschlüsselte Datei auf diesem Gerät';

  @override
  String get licenses => 'Drittanbieterlizenzen';

  @override
  String get licenseHint => 'Lizenzen für Schrift, Framework und Pakete';

  @override
  String get session => 'Tresorsitzung';

  @override
  String get unlocked => 'Entsperrt';

  @override
  String get minutes => ' Min.';

  @override
  String get idleLock => 'Sperre bei Inaktivität';

  @override
  String get exportCancelled => 'Export abgebrochen';

  @override
  String get exported => 'Verschlüsselte Sicherung exportiert';

  @override
  String get imported => 'Sicherung importiert';

  @override
  String get passwordChanged => 'Hauptpasswort geändert';

  @override
  String get importTitle => 'Verschlüsselte Sicherung importieren';

  @override
  String get merge => 'Zusammenführen';

  @override
  String get mergeHint => 'Je Eintrag die neuere Version behalten';

  @override
  String get replace => 'Ersetzen';

  @override
  String get replaceHint => 'Aktuelle Einträge durch die Sicherung ersetzen';

  @override
  String get importAction => 'Importieren';

  @override
  String get currentMaster => 'Aktuelles Hauptpasswort';

  @override
  String get newMaster => 'Neues Hauptpasswort';

  @override
  String get confirmNew => 'Neues Passwort bestätigen';

  @override
  String get change => 'Ändern';

  @override
  String get newShort => 'Das neue Passwort muss mindestens 8 Zeichen haben.';

  @override
  String get newMismatch => 'Die neuen Passwörter stimmen nicht überein.';

  @override
  String get mismatch => 'Die Hauptpasswörter stimmen nicht überein.';

  @override
  String get noPasswords => 'Keine Passwörter zu prüfen';

  @override
  String auditCounts(int total, int weak, int reused) {
    return 'Geprüft: $total · Schwach: $weak · Mehrfach genutzt: $reused';
  }

  @override
  String get auditScope =>
      'Prüft Zugangsdaten, SSH-Passwörter und Schlüsselpassphrasen lokal. Kein Abgleich mit Datenlecks.';

  @override
  String get auditAdvice =>
      'Passwort zuerst beim Dienst ändern, dann hier aktualisieren.';

  @override
  String get weak => 'Schwach';

  @override
  String get reused => 'Mehrfach genutzt';

  @override
  String get editRecord => 'Eintrag bearbeiten';

  @override
  String get trashEmpty => 'Papierkorb ist leer';

  @override
  String deletedCount(int n) {
    return 'Gelöschte Einträge: $n';
  }

  @override
  String get trashDetail =>
      'Gelöschte Einträge bleiben verschlüsselt. Getrennte Erinnerungen werden nicht neu verknüpft.';

  @override
  String deletedOn(String kind, String date) {
    return '$kind · Gelöscht: $date';
  }

  @override
  String get unknownDate => 'Unbekanntes Datum';

  @override
  String get restored => 'In ursprüngliche Kategorie zurückgelegt';

  @override
  String get name => 'Name';

  @override
  String get bank => 'Bank';

  @override
  String get type => 'Typ';

  @override
  String get lastFour => 'Letzte vier Ziffern';

  @override
  String get cardNumber => 'Kartennummer';

  @override
  String get expiry => 'Gültig bis';

  @override
  String get billingAddress => 'Rechnungsadresse';

  @override
  String get notes => 'Notizen';

  @override
  String get user => 'Benutzername';

  @override
  String get url => 'Website';

  @override
  String get category => 'Kategorie';

  @override
  String get password => 'Passwort';

  @override
  String get totpSecret => 'Bestätigungsschlüssel';

  @override
  String get service => 'Dienst';

  @override
  String get plan => 'Tarif';

  @override
  String get cost => 'Kosten';

  @override
  String get currency => 'Währung';

  @override
  String get billingCycle => 'Abrechnungszyklus';

  @override
  String get renewalDate => 'Verlängerungsdatum';

  @override
  String get payment => 'Zahlungsart';

  @override
  String get hintAccount => 'Kontohinweis';

  @override
  String get status => 'Status';

  @override
  String get syncRenewal => 'Erinnerung beim Speichern aktualisieren';

  @override
  String get provider => 'Anbieter';

  @override
  String get region => 'Region';

  @override
  String get ip => 'IP-Adresse';

  @override
  String get port => 'SSH-Port';

  @override
  String get sshPassword => 'SSH-Passwort';

  @override
  String get privateKey => 'Privater SSH-Schlüssel';

  @override
  String get passphrase => 'Schlüsselpassphrase';

  @override
  String get title => 'Titel';

  @override
  String get description => 'Beschreibung';

  @override
  String get dueDate => 'Fälligkeit';

  @override
  String get repeat => 'Wiederholung';

  @override
  String get interval => 'Intervall';

  @override
  String get linked => 'Verknüpfter Eintrag';

  @override
  String get unnamed => 'Ohne Titel';

  @override
  String get debit => 'Debitkarte';

  @override
  String get credit => 'Kreditkarte';

  @override
  String get prepaid => 'Prepaidkarte';

  @override
  String get other => 'Sonstige';

  @override
  String get bankTransfer => 'Überweisung';

  @override
  String get balance => 'Kontoguthaben';

  @override
  String get giftCard => 'Geschenkkarte';

  @override
  String get alipay => 'Alipay';

  @override
  String get weChatPay => 'WeChat Pay';

  @override
  String get free => 'Kostenlos';

  @override
  String get personal => 'Persönlich';

  @override
  String get pro => 'Professionell';

  @override
  String get team => 'Team';

  @override
  String get enterprise => 'Unternehmen';

  @override
  String get metered => 'Nutzungsabhängig';

  @override
  String get active => 'Aktiv';

  @override
  String get paused => 'Pausiert';

  @override
  String get cancelled => 'Gekündigt';

  @override
  String get running => 'In Betrieb';

  @override
  String get stopped => 'Angehalten';

  @override
  String get retired => 'Stillgelegt';

  @override
  String get openStatus => 'Offen';

  @override
  String get done => 'Erledigt';

  @override
  String get oneOff => 'Einmalig';

  @override
  String get noRepeat => 'Keine Wiederholung';

  @override
  String get daily => 'Täglich';

  @override
  String get weekly => 'Wöchentlich';

  @override
  String get monthly => 'Monatlich';

  @override
  String get quarterly => 'Vierteljährlich';

  @override
  String get halfYear => 'Halbjährlich';

  @override
  String get yearly => 'Jährlich';

  @override
  String get customDays => 'Eigene Tageszahl';

  @override
  String everyDays(int n) {
    return 'Alle $n Tage';
  }

  @override
  String everyWeeks(int n) {
    return 'Alle $n Wochen';
  }

  @override
  String everyMonths(int n) {
    return 'Alle $n Monate';
  }

  @override
  String everyYears(int n) {
    return 'Alle $n Jahre';
  }

  @override
  String get exampleCard => 'Z. B. Gehaltskarte';

  @override
  String get exampleCategory => 'Z. B. Arbeit, KI, E-Mail';

  @override
  String get exampleInterval => 'Für alle zwei Wochen: 2';

  @override
  String get otherManual => 'Sonstiges (Freitext)';

  @override
  String get chooseOrType => 'Wählen oder eingeben';

  @override
  String chooseField(String field) {
    return 'Wählen: $field';
  }

  @override
  String get keepReminder => 'Aus: Bestehende Erinnerung bleibt erhalten.';

  @override
  String get pickRenewalFirst => 'Zuerst das Verlängerungsdatum wählen.';

  @override
  String get inAppOnly =>
      'Nur in der App; nach dem Schließen keine Mitteilung.';

  @override
  String get unknownRule =>
      'Alte Regel bleibt erhalten. Zum Fortschreiben eine unterstützte Regel wählen.';

  @override
  String originalValue(String value) {
    return 'Originalwert: $value';
  }

  @override
  String get dateHint => 'Nur in der App; keine Mitteilung nach dem Beenden.';

  @override
  String get chooseDate => 'Datum wählen';

  @override
  String get billingHint =>
      'Bei eigenem Zyklus nur eine Erinnerung zum Verlängerungsdatum.';

  @override
  String get statusHint =>
      'Nur offene Erinnerungen erscheinen in der Übersicht.';

  @override
  String get noLink => 'Keine Verknüpfung';

  @override
  String get keepLink => 'Verknüpfung behalten (Eintrag fehlt)';

  @override
  String get linkHint =>
      'Verknüpfung optional. Details gehören in die Beschreibung.';

  @override
  String get requiredField => 'Pflichtfeld';

  @override
  String get needDate => 'Verlängerungsdatum wählen';

  @override
  String get invalidTotp =>
      'Base32-Schlüssel oder gültigen otpauth://totp-Link eingeben.';

  @override
  String get needNumber => 'Zahl eingeben';

  @override
  String get positiveInterval => 'Positive ganze Zahl eingeben.';

  @override
  String get invalidDate => 'Ungültiges Datum';

  @override
  String get noDetail => 'Keine Details vorhanden';

  @override
  String get lastCompleted => 'Zuletzt erledigt';

  @override
  String get createdAt => 'Erstellt';

  @override
  String get updatedAt => 'Geändert';

  @override
  String get show => 'Anzeigen';

  @override
  String get hide => 'Ausblenden';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get copiedSecret => 'Kopiert; Löschversuch nach 90 Sekunden';

  @override
  String get copyFailed => 'Kopieren fehlgeschlagen. Erneut versuchen.';

  @override
  String get generator => 'Passwortgenerator';

  @override
  String get generated => 'Generiertes Passwort';

  @override
  String get regenerate => 'Neu generieren';

  @override
  String length(int n) {
    return 'Länge: $n';
  }

  @override
  String get digits => 'Ziffern einschließen';

  @override
  String get symbols => 'Sonderzeichen einschließen';

  @override
  String get excludeSimilar => 'Ähnliche Zeichen ausschließen';

  @override
  String get similarHint => 'Ohne I, l, 1, L, o, 0, O';

  @override
  String get usePassword => 'Passwort verwenden';

  @override
  String get veryWeak => 'Sehr schwach';

  @override
  String get weakGrade => 'Schwach';

  @override
  String get medium => 'Mittel';

  @override
  String get strong => 'Stark';

  @override
  String get veryStrong => 'Sehr stark';

  @override
  String get totpInvalid =>
      'Kein Code erzeugt. Schlüssel oder otpauth-Link prüfen. Das Original bleibt erhalten.';

  @override
  String get totp => 'Bestätigungscode';

  @override
  String get showCode => 'Code anzeigen';

  @override
  String get hideCode => 'Code verbergen';

  @override
  String get copyCode => 'Code kopieren';

  @override
  String get basics => 'Basis';

  @override
  String get secrets => 'Sicherheit';

  @override
  String get billing => 'Abrechnung';

  @override
  String get schedule => 'Termin';

  @override
  String get extras => 'Zusätze';

  @override
  String renewTitle(String name) {
    return '$name verlängern';
  }

  @override
  String get autoRenew => 'Automatische Verlängerungserinnerung';

  @override
  String get noSession => 'Zuerst den Tresor entsperren.';

  @override
  String get alreadyExists =>
      'Es gibt bereits einen Tresor. Zuerst entsperren.';

  @override
  String get conflict => 'Der Eintrag wurde geändert. Bitte neu öffnen.';

  @override
  String get reminderChanged => 'Erinnerung geändert. Neue Fälligkeit prüfen.';

  @override
  String get lockedAgain => 'Tresor gesperrt. Erneut entsperren.';

  @override
  String get shortPassword =>
      'Das Hauptpasswort muss mindestens 8 Zeichen haben.';

  @override
  String get asciiPassword => 'Nur druckbare ASCII-Zeichen verwenden.';

  @override
  String get renewalFirst =>
      'Vor der Erinnerung ein Verlängerungsdatum wählen.';

  @override
  String get unsupportedRule => 'Zuerst eine unterstützte Wiederholung wählen.';

  @override
  String get badPassword => 'Falsches Passwort oder beschädigte Sicherung.';

  @override
  String get badFile => 'Ungültiges Tresor- oder Sicherungsformat.';

  @override
  String get ioError =>
      'Kein Dateizugriff. Speicherplatz, Berechtigungen und andere Fenster prüfen.';

  @override
  String get retry =>
      'Erneut versuchen. Bei anhaltenden Problemen Tresor und Sicherungen behalten.';

  @override
  String get badCrypto => 'Ungültige oder nicht unterstützte Verschlüsselung.';

  @override
  String get noRecovery =>
      'Tresor beschädigt. Keine nutzbare lokale Kopie gefunden.';

  @override
  String get otherWindow =>
      'Tresor in anderem Fenster geändert. Sperren und erneut entsperren.';

  @override
  String get inTrash => 'Eintrag zuerst aus dem Papierkorb wiederherstellen.';

  @override
  String get notInTrash => 'Eintrag nicht mehr im Papierkorb.';

  @override
  String get recentEntries => 'Zuletzt geändert';

  @override
  String get starredEntries => 'Favoriten';

  @override
  String get noStarred => 'Mit einem Stern markierte Einträge erscheinen hier.';
}
