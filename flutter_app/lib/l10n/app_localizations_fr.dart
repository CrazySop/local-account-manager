// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get browserLink => 'Connexion au navigateur';

  @override
  String get browserHint => 'Associez Chrome ou Edge pour cette session.';

  @override
  String get browserHelp =>
      'Activez la connexion et collez le code dans l’extension. Ce code donne accès aux identifiants du site : ne le partagez pas. Le verrouillage du coffre ou un délai de 15 minutes met fin à la connexion.';

  @override
  String get pairCode => 'Code de cette session';

  @override
  String get copyPairCode => 'Copier le code';

  @override
  String get browserStart => 'Activer la connexion';

  @override
  String get browserStop => 'Déconnecter';

  @override
  String get useNewMaster =>
      'Mot de passe modifié. Utilisez votre nouveau mot de passe principal.';

  @override
  String get useOriginalMaster =>
      'Modification non terminée. Utilisez votre ancien mot de passe principal.';

  @override
  String get recoverLocalCopy =>
      'Restaurer la copie locale avec le mot de passe saisi';

  @override
  String get recoverLocalWarning =>
      'Les dernières modifications peuvent manquer. Après vérification, la copie sera restaurée et le fichier chiffré actuel conservé séparément.';

  @override
  String get amountFormat =>
      'Saisissez un montant sans séparateur de milliers, par exemple 9,99.';

  @override
  String get clearDate => 'Effacer la date';

  @override
  String get appName => 'Coffre de comptes';

  @override
  String get vaultTag => 'Coffre chiffré hors ligne';

  @override
  String get language => 'Langue';

  @override
  String get system => 'Langue du système';

  @override
  String get overview => 'Vue d’ensemble';

  @override
  String get search => 'Recherche';

  @override
  String get security => 'Sécurité et sauvegarde';

  @override
  String get accounts => 'Identifiants';

  @override
  String get account => 'Identifiant';

  @override
  String get cards => 'Cartes bancaires';

  @override
  String get card => 'Carte';

  @override
  String get subscriptions => 'Abonnements IA';

  @override
  String get subscription => 'Abonnement';

  @override
  String get servers => 'Serveurs VPS';

  @override
  String get server => 'VPS';

  @override
  String get reminders => 'Rappels';

  @override
  String get reminder => 'Rappel';

  @override
  String createKind(String kind) {
    return 'Créer · $kind';
  }

  @override
  String editKind(String kind) {
    return 'Modifier · $kind';
  }

  @override
  String deleteKind(String kind) {
    return 'Supprimer · $kind';
  }

  @override
  String emptyKind(String kind) {
    return 'Aucune entrée : $kind';
  }

  @override
  String noKind(String kind) {
    return 'Aucun résultat : $kind';
  }

  @override
  String get addHint => 'Utilisez le bouton + pour ajouter une entrée.';

  @override
  String findKind(String kind) {
    return 'Rechercher · $kind';
  }

  @override
  String groupCount(String kind, int n) {
    return '$kind ($n)';
  }

  @override
  String created(String kind) {
    return 'Création : $kind';
  }

  @override
  String saved(String kind) {
    return 'Enregistrement : $kind';
  }

  @override
  String synced(String result) {
    return '$result. Rappel de renouvellement mis à jour.';
  }

  @override
  String moveTrash(String name) {
    return 'Mettre « $name » à la corbeille ? La restauration reste possible.';
  }

  @override
  String get trashMoved => 'Entrée mise à la corbeille';

  @override
  String get favorite => 'Ajouter aux favoris';

  @override
  String get unfavorite => 'Retirer des favoris';

  @override
  String get complete => 'Terminer et reporter';

  @override
  String get more => 'Autres actions';

  @override
  String get details => 'Voir le détail';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get save => 'Enregistrer';

  @override
  String get saving => 'Enregistrement…';

  @override
  String get ok => 'OK';

  @override
  String get reminderUpdated => 'Rappel mis à jour';

  @override
  String get overdue => 'En retard';

  @override
  String get dueToday => 'Aujourd’hui';

  @override
  String get weekAhead => 'Sous 7 jours';

  @override
  String get renewMonth => 'Renouvellements · 30 j';

  @override
  String get recordCounts => 'Inventaire';

  @override
  String get upcoming => 'À venir';

  @override
  String get noOpen => 'Aucun rappel en attente';

  @override
  String daysLate(String date, int n) {
    return '$date · $n j de retard';
  }

  @override
  String todayDate(String date) {
    return '$date · aujourd’hui';
  }

  @override
  String daysUntil(String date, int n) {
    return '$date · dans $n j';
  }

  @override
  String get anySearch => 'Rechercher dans toutes les catégories';

  @override
  String get searchHint =>
      'Recherche dans toutes les catégories, hors champs secrets.';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get setup => 'Créer un coffre local';

  @override
  String get unlockTitle => 'Déverrouiller le coffre';

  @override
  String get localOnly =>
      'Vos données restent sur cet appareil, chiffrées avec votre mot de passe principal.';

  @override
  String get master => 'Mot de passe principal';

  @override
  String get passHint =>
      '8 caractères ASCII imprimables minimum ; 12 conseillés';

  @override
  String get pasteOriginal => 'Vous pouvez coller le mot de passe d’origine';

  @override
  String get confirmMaster => 'Confirmer le mot de passe';

  @override
  String get working => 'En cours…';

  @override
  String get createEnter => 'Créer le coffre';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get restoreBackup => 'Restaurer une sauvegarde chiffrée';

  @override
  String get lostWarning =>
      'Aucune réinitialisation possible. Utilisez un mot de passe long et sauvegardez régulièrement.';

  @override
  String get backupPassDialog => 'Saisir le mot de passe de sauvegarde';

  @override
  String get backupPass => 'Mot de passe de sauvegarde';

  @override
  String get chooseBackup => 'Choisir une sauvegarde chiffrée';

  @override
  String get restore => 'Restaurer';

  @override
  String get lock => 'Verrouiller';

  @override
  String get tools => 'Outils de sécurité';

  @override
  String get audit => 'Vérification des mots de passe';

  @override
  String get auditHint =>
      'Détecter localement les mots de passe faibles ou réutilisés';

  @override
  String get trash => 'Corbeille';

  @override
  String get trashHint => 'Récupérer des entrées supprimées';

  @override
  String get changeMaster => 'Changer le mot de passe principal';

  @override
  String get changeHint =>
      'Changer le mot de passe. Aucun rétablissement en cas de perte.';

  @override
  String get encryptedBackup => 'Sauvegardes chiffrées';

  @override
  String get exportBackup => 'Exporter une sauvegarde chiffrée';

  @override
  String get exportHint =>
      'Enregistrer une copie chiffrée à l’emplacement choisi';

  @override
  String get importBackup => 'Importer une sauvegarde';

  @override
  String get importHint =>
      'Ouvrir avec le mot de passe, puis fusionner ou remplacer';

  @override
  String get storage => 'Emplacement de stockage';

  @override
  String get fileOnDevice => 'Fichier chiffré sur cet appareil';

  @override
  String get licenses => 'Licences tierces';

  @override
  String get licenseHint => 'Licences des polices, du framework et des paquets';

  @override
  String get session => 'Session du coffre';

  @override
  String get unlocked => 'Déverrouillé';

  @override
  String get minutes => ' min';

  @override
  String get idleLock => 'Verrouillage après inactivité';

  @override
  String get exportCancelled => 'Export annulé';

  @override
  String get exported => 'Sauvegarde chiffrée exportée';

  @override
  String get imported => 'Sauvegarde importée';

  @override
  String get passwordChanged => 'Mot de passe principal modifié';

  @override
  String get importTitle => 'Importer une sauvegarde chiffrée';

  @override
  String get merge => 'Fusionner';

  @override
  String get mergeHint => 'Garder la version la plus récente de chaque entrée';

  @override
  String get replace => 'Remplacer';

  @override
  String get replaceHint => 'Remplacer les entrées actuelles par la sauvegarde';

  @override
  String get importAction => 'Importer';

  @override
  String get currentMaster => 'Mot de passe actuel';

  @override
  String get newMaster => 'Nouveau mot de passe';

  @override
  String get confirmNew => 'Confirmer le nouveau mot de passe';

  @override
  String get change => 'Modifier';

  @override
  String get newShort =>
      'Le nouveau mot de passe doit contenir au moins 8 caractères.';

  @override
  String get newMismatch => 'Les nouveaux mots de passe ne correspondent pas.';

  @override
  String get mismatch => 'Les mots de passe principaux ne correspondent pas.';

  @override
  String get noPasswords => 'Aucun mot de passe à vérifier';

  @override
  String auditCounts(int total, int weak, int reused) {
    return 'Vérifiés : $total · Faibles : $weak · Réutilisés : $reused';
  }

  @override
  String get auditScope =>
      'Contrôle local des mots de passe de connexion, SSH et des clés. Aucune base de fuites n’est consultée.';

  @override
  String get auditAdvice =>
      'Modifiez d’abord le mot de passe auprès du service, puis actualisez son entrée ici.';

  @override
  String get weak => 'Faible';

  @override
  String get reused => 'Réutilisé';

  @override
  String get editRecord => 'Modifier l’entrée';

  @override
  String get trashEmpty => 'La corbeille est vide';

  @override
  String deletedCount(int n) {
    return 'Entrées supprimées : $n';
  }

  @override
  String get trashDetail =>
      'Les entrées supprimées restent chiffrées. La restauration ne rétablit pas les liens de rappel.';

  @override
  String deletedOn(String kind, String date) {
    return '$kind · Suppression : $date';
  }

  @override
  String get unknownDate => 'Date inconnue';

  @override
  String get restored => 'Entrée restaurée dans sa catégorie';

  @override
  String get name => 'Nom';

  @override
  String get bank => 'Banque';

  @override
  String get type => 'Type';

  @override
  String get lastFour => 'Quatre derniers chiffres';

  @override
  String get cardNumber => 'Numéro de carte';

  @override
  String get expiry => 'Expiration';

  @override
  String get billingAddress => 'Adresse de facturation';

  @override
  String get notes => 'Notes';

  @override
  String get user => 'Identifiant utilisateur';

  @override
  String get url => 'Site web';

  @override
  String get category => 'Catégorie';

  @override
  String get password => 'Mot de passe';

  @override
  String get totpSecret => 'Clé de vérification';

  @override
  String get service => 'Service';

  @override
  String get plan => 'Offre';

  @override
  String get cost => 'Coût';

  @override
  String get currency => 'Devise';

  @override
  String get billingCycle => 'Cycle de facturation';

  @override
  String get renewalDate => 'Renouvellement';

  @override
  String get payment => 'Mode de paiement';

  @override
  String get hintAccount => 'Indice du compte';

  @override
  String get status => 'Statut';

  @override
  String get syncRenewal => 'Mettre à jour le rappel lors de l’enregistrement';

  @override
  String get provider => 'Fournisseur';

  @override
  String get region => 'Région';

  @override
  String get ip => 'Adresse IP';

  @override
  String get port => 'Port SSH';

  @override
  String get sshPassword => 'Mot de passe SSH';

  @override
  String get privateKey => 'Clé privée SSH';

  @override
  String get passphrase => 'Phrase secrète de la clé';

  @override
  String get title => 'Titre';

  @override
  String get description => 'Description';

  @override
  String get dueDate => 'Échéance';

  @override
  String get repeat => 'Répétition';

  @override
  String get interval => 'Intervalle';

  @override
  String get linked => 'Entrée liée';

  @override
  String get unnamed => 'Sans titre';

  @override
  String get debit => 'Carte de débit';

  @override
  String get credit => 'Carte de crédit';

  @override
  String get prepaid => 'Carte prépayée';

  @override
  String get other => 'Autre';

  @override
  String get bankTransfer => 'Virement';

  @override
  String get balance => 'Solde du compte';

  @override
  String get giftCard => 'Carte cadeau';

  @override
  String get alipay => 'Alipay';

  @override
  String get weChatPay => 'WeChat Pay';

  @override
  String get free => 'Gratuit';

  @override
  String get personal => 'Personnel';

  @override
  String get pro => 'Professionnel';

  @override
  String get team => 'Équipe';

  @override
  String get enterprise => 'Entreprise';

  @override
  String get metered => 'À l’usage';

  @override
  String get active => 'Actif';

  @override
  String get paused => 'En pause';

  @override
  String get cancelled => 'Annulé';

  @override
  String get running => 'En service';

  @override
  String get stopped => 'Arrêté';

  @override
  String get retired => 'Hors service';

  @override
  String get openStatus => 'En attente';

  @override
  String get done => 'Terminé';

  @override
  String get oneOff => 'Unique';

  @override
  String get noRepeat => 'Sans répétition';

  @override
  String get daily => 'Chaque jour';

  @override
  String get weekly => 'Chaque semaine';

  @override
  String get monthly => 'Chaque mois';

  @override
  String get quarterly => 'Chaque trimestre';

  @override
  String get halfYear => 'Chaque semestre';

  @override
  String get yearly => 'Chaque année';

  @override
  String get customDays => 'Nombre de jours';

  @override
  String everyDays(int n) {
    return 'Tous les $n j';
  }

  @override
  String everyWeeks(int n) {
    return 'Toutes les $n semaines';
  }

  @override
  String everyMonths(int n) {
    return 'Tous les $n mois';
  }

  @override
  String everyYears(int n) {
    return 'Tous les $n ans';
  }

  @override
  String get exampleCard => 'Ex. : carte de salaire';

  @override
  String get exampleCategory => 'Ex. : travail, IA, e-mail';

  @override
  String get exampleInterval => 'Pour deux semaines, saisir 2';

  @override
  String get otherManual => 'Autre (saisie libre)';

  @override
  String get chooseOrType => 'Choisir ou saisir';

  @override
  String chooseField(String field) {
    return 'Choisir : $field';
  }

  @override
  String get keepReminder => 'Désactivé : le rappel existant est conservé.';

  @override
  String get pickRenewalFirst =>
      'Choisissez d’abord une date de renouvellement.';

  @override
  String get inAppOnly =>
      'Dans l’application uniquement ; aucune notification après fermeture.';

  @override
  String get unknownRule =>
      'Règle conservée. Choisissez une répétition prise en charge pour reporter.';

  @override
  String originalValue(String value) {
    return 'Valeur initiale : $value';
  }

  @override
  String get dateHint => 'Rappel dans l’application uniquement.';

  @override
  String get chooseDate => 'Choisir une date';

  @override
  String get billingHint =>
      'Pour un cycle libre, seul le jour du renouvellement est rappelé.';

  @override
  String get statusHint =>
      'Seuls les rappels en attente figurent dans la vue d’ensemble.';

  @override
  String get noLink => 'Aucune entrée liée';

  @override
  String get keepLink => 'Garder le lien existant (entrée indisponible)';

  @override
  String get linkHint =>
      'Le lien est facultatif. Utilisez la description pour les précisions.';

  @override
  String get requiredField => 'Obligatoire';

  @override
  String get needDate => 'Choisissez une date de renouvellement';

  @override
  String get invalidTotp =>
      'Saisissez une clé Base32 ou un lien otpauth://totp valide.';

  @override
  String get needNumber => 'Saisissez un nombre';

  @override
  String get positiveInterval => 'Saisissez un entier positif.';

  @override
  String get invalidDate => 'Date incorrecte';

  @override
  String get noDetail => 'Aucun détail à afficher';

  @override
  String get lastCompleted => 'Dernier achèvement';

  @override
  String get createdAt => 'Création';

  @override
  String get updatedAt => 'Modification';

  @override
  String get show => 'Afficher';

  @override
  String get hide => 'Masquer';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get copy => 'Copier';

  @override
  String get copied => 'Copié';

  @override
  String get copiedSecret => 'Copié ; tentative d’effacement après 90 s';

  @override
  String get copyFailed => 'Échec de la copie. Réessayez.';

  @override
  String get generator => 'Générateur de mot de passe';

  @override
  String get generated => 'Mot de passe généré';

  @override
  String get regenerate => 'Générer à nouveau';

  @override
  String length(int n) {
    return 'Longueur : $n';
  }

  @override
  String get digits => 'Inclure des chiffres';

  @override
  String get symbols => 'Inclure des symboles';

  @override
  String get excludeSimilar => 'Exclure les caractères ambigus';

  @override
  String get similarHint => 'Sans I, l, 1, L, o, 0, O';

  @override
  String get usePassword => 'Utiliser ce mot de passe';

  @override
  String get veryWeak => 'Très faible';

  @override
  String get weakGrade => 'Faible';

  @override
  String get medium => 'Moyen';

  @override
  String get strong => 'Fort';

  @override
  String get veryStrong => 'Très fort';

  @override
  String get totpInvalid =>
      'Code indisponible. Vérifiez la clé ou le lien otpauth. L’original est conservé.';

  @override
  String get totp => 'Code de vérification';

  @override
  String get showCode => 'Afficher le code';

  @override
  String get hideCode => 'Masquer le code';

  @override
  String get copyCode => 'Copier le code';

  @override
  String get basics => 'Général';

  @override
  String get secrets => 'Sécurité';

  @override
  String get billing => 'Facturation';

  @override
  String get schedule => 'Calendrier';

  @override
  String get extras => 'Compléments';

  @override
  String renewTitle(String name) {
    return 'Renouveler $name';
  }

  @override
  String get autoRenew => 'Rappel de renouvellement automatique';

  @override
  String get noSession => 'Déverrouillez d’abord le coffre.';

  @override
  String get alreadyExists => 'Un coffre existe déjà. Déverrouillez-le.';

  @override
  String get conflict => 'Cette entrée a changé. Rouvrez-la.';

  @override
  String get reminderChanged => 'Le rappel a changé. Vérifiez l’échéance.';

  @override
  String get lockedAgain => 'Le coffre est verrouillé. Déverrouillez-le.';

  @override
  String get shortPassword =>
      'Le mot de passe principal doit avoir au moins 8 caractères.';

  @override
  String get asciiPassword =>
      'Utilisez uniquement des caractères ASCII imprimables.';

  @override
  String get renewalFirst => 'Choisissez la date avant d’actualiser le rappel.';

  @override
  String get unsupportedRule =>
      'Choisissez une répétition prise en charge avant de terminer.';

  @override
  String get badPassword => 'Mot de passe incorrect ou sauvegarde endommagée.';

  @override
  String get badFile => 'Format du coffre ou de la sauvegarde incorrect.';

  @override
  String get ioError =>
      'Fichier inaccessible. Vérifiez l’espace libre, les permissions et les autres fenêtres.';

  @override
  String get retry =>
      'Réessayez. Si le problème persiste, conservez le coffre et les sauvegardes.';

  @override
  String get badCrypto =>
      'Paramètres de chiffrement incorrects ou non pris en charge.';

  @override
  String get noRecovery => 'Coffre endommagé. Aucune copie locale utilisable.';

  @override
  String get otherWindow =>
      'Un autre volet a modifié le coffre. Verrouillez-le puis déverrouillez-le.';

  @override
  String get inTrash => 'Restaurez d’abord l’entrée de la corbeille.';

  @override
  String get notInTrash => 'Cette entrée n’est plus dans la corbeille.';

  @override
  String get recentEntries => 'Entrées récentes';

  @override
  String get starredEntries => 'Favoris';

  @override
  String get noStarred =>
      'Marquez une entrée d’une étoile pour l’épingler ici.';
}
