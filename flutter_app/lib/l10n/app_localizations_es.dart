// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get browserLink => 'Conexión del navegador';

  @override
  String get browserHint => 'Vincula Chrome o Edge durante esta sesión.';

  @override
  String get browserHelp =>
      'Activa la conexión y pega el código en la extensión. El código permite acceder a las cuentas del sitio; no lo compartas. La conexión termina al bloquear la bóveda o al cabo de 15 minutos.';

  @override
  String get pairCode => 'Código de esta sesión';

  @override
  String get copyPairCode => 'Copiar código';

  @override
  String get browserStart => 'Activar conexión';

  @override
  String get browserStop => 'Desconectar';

  @override
  String get useNewMaster =>
      'Contraseña cambiada. Usa la nueva contraseña maestra.';

  @override
  String get useOriginalMaster =>
      'El cambio no se completó. Usa la contraseña maestra anterior.';

  @override
  String get recoverLocalCopy =>
      'Restaurar la copia local con la contraseña introducida';

  @override
  String get recoverLocalWarning =>
      'La copia puede no incluir los últimos cambios. Si se verifica, se restaurará y el archivo cifrado actual se conservará por separado.';

  @override
  String get amountFormat =>
      'Introduce un importe sin separadores de miles, por ejemplo 9,99.';

  @override
  String get clearDate => 'Quitar fecha';

  @override
  String get appName => 'Gestor de cuentas local';

  @override
  String get vaultTag => 'Bóveda cifrada sin conexión';

  @override
  String get language => 'Idioma';

  @override
  String get system => 'Idioma del sistema';

  @override
  String get overview => 'Resumen';

  @override
  String get search => 'Buscar';

  @override
  String get security => 'Seguridad y copias';

  @override
  String get accounts => 'Accesos';

  @override
  String get account => 'Acceso';

  @override
  String get cards => 'Tarjetas bancarias';

  @override
  String get card => 'Tarjeta';

  @override
  String get subscriptions => 'Suscripciones de IA';

  @override
  String get subscription => 'Suscripción';

  @override
  String get servers => 'Servidores VPS';

  @override
  String get server => 'VPS';

  @override
  String get reminders => 'Recordatorios';

  @override
  String get reminder => 'Recordatorio';

  @override
  String createKind(String kind) {
    return 'Crear · $kind';
  }

  @override
  String editKind(String kind) {
    return 'Editar · $kind';
  }

  @override
  String deleteKind(String kind) {
    return 'Eliminar · $kind';
  }

  @override
  String emptyKind(String kind) {
    return 'Aún no hay entradas: $kind';
  }

  @override
  String noKind(String kind) {
    return 'Sin resultados: $kind';
  }

  @override
  String get addHint => 'Usa el botón + para añadir una entrada.';

  @override
  String findKind(String kind) {
    return 'Buscar · $kind';
  }

  @override
  String groupCount(String kind, int n) {
    return '$kind ($n)';
  }

  @override
  String created(String kind) {
    return 'Creado: $kind';
  }

  @override
  String saved(String kind) {
    return 'Guardado: $kind';
  }

  @override
  String synced(String result) {
    return '$result. Recordatorio de renovación actualizado.';
  }

  @override
  String moveTrash(String name) {
    return '¿Mover «$name» a la papelera? Puedes restaurarlo desde Seguridad y copias.';
  }

  @override
  String get trashMoved => 'Se movió a la papelera';

  @override
  String get favorite => 'Añadir a favoritos';

  @override
  String get unfavorite => 'Quitar de favoritos';

  @override
  String get complete => 'Completar y avanzar';

  @override
  String get more => 'Más acciones';

  @override
  String get details => 'Ver detalles';

  @override
  String get edit => 'Editar';

  @override
  String get delete => 'Eliminar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get save => 'Guardar';

  @override
  String get saving => 'Guardando…';

  @override
  String get ok => 'Aceptar';

  @override
  String get reminderUpdated => 'Recordatorio actualizado';

  @override
  String get overdue => 'Vencidos';

  @override
  String get dueToday => 'Vencen hoy';

  @override
  String get weekAhead => 'Próximos 7 días';

  @override
  String get renewMonth => 'Renovaciones · 30 días';

  @override
  String get recordCounts => 'Inventario';

  @override
  String get upcoming => 'Próximos vencimientos';

  @override
  String get noOpen => 'Sin recordatorios pendientes';

  @override
  String daysLate(String date, int n) {
    return '$date · retraso: $n d';
  }

  @override
  String todayDate(String date) {
    return '$date · vence hoy';
  }

  @override
  String daysUntil(String date, int n) {
    return '$date · en $n d';
  }

  @override
  String get anySearch => 'Buscar en todas las categorías';

  @override
  String get searchHint =>
      'Busca en todas las categorías, excepto en campos secretos.';

  @override
  String get noResults => 'Sin coincidencias';

  @override
  String get clearSearch => 'Limpiar búsqueda';

  @override
  String get setup => 'Crear bóveda local';

  @override
  String get unlockTitle => 'Desbloquear bóveda';

  @override
  String get localOnly =>
      'Los datos permanecen en este dispositivo, cifrados con tu contraseña maestra.';

  @override
  String get master => 'Contraseña maestra';

  @override
  String get passHint =>
      'Al menos 8 caracteres ASCII imprimibles; se aconsejan 12';

  @override
  String get pasteOriginal => 'Puedes pegar la contraseña original';

  @override
  String get confirmMaster => 'Confirmar contraseña maestra';

  @override
  String get working => 'Procesando…';

  @override
  String get createEnter => 'Crear bóveda';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get restoreBackup => 'Restaurar copia cifrada';

  @override
  String get lostWarning =>
      'No se puede restablecer la contraseña. Usa una larga y exporta copias cifradas con frecuencia.';

  @override
  String get backupPassDialog => 'Introducir contraseña de la copia';

  @override
  String get backupPass => 'Contraseña de la copia';

  @override
  String get chooseBackup => 'Elegir copia cifrada';

  @override
  String get restore => 'Restaurar';

  @override
  String get lock => 'Bloquear';

  @override
  String get tools => 'Herramientas de seguridad';

  @override
  String get audit => 'Revisión de contraseñas';

  @override
  String get auditHint =>
      'Detectar contraseñas débiles o reutilizadas en el dispositivo';

  @override
  String get trash => 'Papelera';

  @override
  String get trashHint => 'Recuperar entradas eliminadas';

  @override
  String get changeMaster => 'Cambiar contraseña maestra';

  @override
  String get changeHint =>
      'Cambia la contraseña. Si la pierdes, no se puede recuperar.';

  @override
  String get encryptedBackup => 'Copias cifradas';

  @override
  String get exportBackup => 'Exportar copia cifrada';

  @override
  String get exportHint => 'Guarda una copia cifrada donde elijas';

  @override
  String get importBackup => 'Importar copia';

  @override
  String get importHint =>
      'Abre con la contraseña y elige combinar o reemplazar';

  @override
  String get storage => 'Ubicación de almacenamiento';

  @override
  String get fileOnDevice => 'Archivo cifrado en este dispositivo';

  @override
  String get licenses => 'Licencias de terceros';

  @override
  String get licenseHint => 'Licencias de fuentes, entorno y paquetes';

  @override
  String get session => 'Sesión de la bóveda';

  @override
  String get unlocked => 'Desbloqueada';

  @override
  String get minutes => ' min';

  @override
  String get idleLock => 'Bloqueo por inactividad';

  @override
  String get exportCancelled => 'Exportación cancelada';

  @override
  String get exported => 'Copia cifrada exportada';

  @override
  String get imported => 'Copia importada';

  @override
  String get passwordChanged => 'Contraseña maestra cambiada';

  @override
  String get importTitle => 'Importar copia cifrada';

  @override
  String get merge => 'Combinar';

  @override
  String get mergeHint => 'Conservar la versión más reciente de cada entrada';

  @override
  String get replace => 'Reemplazar';

  @override
  String get replaceHint =>
      'Sustituir las entradas actuales por las de la copia';

  @override
  String get importAction => 'Importar';

  @override
  String get currentMaster => 'Contraseña maestra actual';

  @override
  String get newMaster => 'Nueva contraseña maestra';

  @override
  String get confirmNew => 'Confirmar nueva contraseña';

  @override
  String get change => 'Cambiar';

  @override
  String get newShort =>
      'La nueva contraseña debe tener al menos 8 caracteres.';

  @override
  String get newMismatch => 'Las nuevas contraseñas no coinciden.';

  @override
  String get mismatch => 'Las contraseñas maestras no coinciden.';

  @override
  String get noPasswords => 'No hay contraseñas que revisar';

  @override
  String auditCounts(int total, int weak, int reused) {
    return 'Revisadas: $total · Débiles: $weak · Reutilizadas: $reused';
  }

  @override
  String get auditScope =>
      'Revisa en el dispositivo las contraseñas de acceso, SSH y claves privadas. No consulta bases de filtraciones.';

  @override
  String get auditAdvice =>
      'Cambia primero la contraseña en el servicio y después actualiza la entrada aquí.';

  @override
  String get weak => 'Débil';

  @override
  String get reused => 'Reutilizada';

  @override
  String get editRecord => 'Editar entrada';

  @override
  String get trashEmpty => 'La papelera está vacía';

  @override
  String deletedCount(int n) {
    return 'Entradas eliminadas: $n';
  }

  @override
  String get trashDetail =>
      'Las entradas eliminadas siguen cifradas. Restaurarlas no restablece vínculos con recordatorios.';

  @override
  String deletedOn(String kind, String date) {
    return '$kind · Eliminación: $date';
  }

  @override
  String get unknownDate => 'Fecha desconocida';

  @override
  String get restored => 'Restaurado en su categoría';

  @override
  String get name => 'Nombre';

  @override
  String get bank => 'Banco';

  @override
  String get type => 'Tipo';

  @override
  String get lastFour => 'Últimos cuatro dígitos';

  @override
  String get cardNumber => 'Número de tarjeta';

  @override
  String get expiry => 'Caducidad';

  @override
  String get billingAddress => 'Dirección de facturación';

  @override
  String get notes => 'Notas';

  @override
  String get user => 'Usuario';

  @override
  String get url => 'Sitio web';

  @override
  String get category => 'Categoría';

  @override
  String get password => 'Contraseña';

  @override
  String get totpSecret => 'Clave de verificación';

  @override
  String get service => 'Servicio';

  @override
  String get plan => 'Plan';

  @override
  String get cost => 'Coste';

  @override
  String get currency => 'Moneda';

  @override
  String get billingCycle => 'Ciclo de facturación';

  @override
  String get renewalDate => 'Fecha de renovación';

  @override
  String get payment => 'Forma de pago';

  @override
  String get hintAccount => 'Pista de cuenta';

  @override
  String get status => 'Estado';

  @override
  String get syncRenewal => 'Actualizar el recordatorio al guardar';

  @override
  String get provider => 'Proveedor';

  @override
  String get region => 'Región';

  @override
  String get ip => 'Dirección IP';

  @override
  String get port => 'Puerto SSH';

  @override
  String get sshPassword => 'Contraseña SSH';

  @override
  String get privateKey => 'Clave privada SSH';

  @override
  String get passphrase => 'Frase de la clave';

  @override
  String get title => 'Título';

  @override
  String get description => 'Descripción';

  @override
  String get dueDate => 'Vencimiento';

  @override
  String get repeat => 'Repetición';

  @override
  String get interval => 'Intervalo';

  @override
  String get linked => 'Entrada vinculada';

  @override
  String get unnamed => 'Sin título';

  @override
  String get debit => 'Tarjeta de débito';

  @override
  String get credit => 'Tarjeta de crédito';

  @override
  String get prepaid => 'Tarjeta prepago';

  @override
  String get other => 'Otro';

  @override
  String get bankTransfer => 'Transferencia bancaria';

  @override
  String get balance => 'Saldo de la cuenta';

  @override
  String get giftCard => 'Tarjeta de regalo';

  @override
  String get alipay => 'Alipay';

  @override
  String get weChatPay => 'WeChat Pay';

  @override
  String get free => 'Gratis';

  @override
  String get personal => 'Personal';

  @override
  String get pro => 'Profesional';

  @override
  String get team => 'Equipo';

  @override
  String get enterprise => 'Empresa';

  @override
  String get metered => 'Por consumo';

  @override
  String get active => 'Activo';

  @override
  String get paused => 'En pausa';

  @override
  String get cancelled => 'Cancelado';

  @override
  String get running => 'En ejecución';

  @override
  String get stopped => 'Detenido';

  @override
  String get retired => 'Retirado';

  @override
  String get openStatus => 'Pendiente';

  @override
  String get done => 'Completado';

  @override
  String get oneOff => 'Una vez';

  @override
  String get noRepeat => 'Sin repetición';

  @override
  String get daily => 'Cada día';

  @override
  String get weekly => 'Cada semana';

  @override
  String get monthly => 'Cada mes';

  @override
  String get quarterly => 'Cada trimestre';

  @override
  String get halfYear => 'Cada semestre';

  @override
  String get yearly => 'Cada año';

  @override
  String get customDays => 'Días personalizados';

  @override
  String everyDays(int n) {
    return 'Cada $n d';
  }

  @override
  String everyWeeks(int n) {
    return 'Cada $n semanas';
  }

  @override
  String everyMonths(int n) {
    return 'Cada $n meses';
  }

  @override
  String everyYears(int n) {
    return 'Cada $n años';
  }

  @override
  String get exampleCard => 'P. ej., tarjeta de nómina';

  @override
  String get exampleCategory => 'P. ej., trabajo, IA, correo';

  @override
  String get exampleInterval => 'Para cada dos semanas, escribe 2';

  @override
  String get otherManual => 'Otro (escribir)';

  @override
  String get chooseOrType => 'Elige o escribe';

  @override
  String chooseField(String field) {
    return 'Elegir: $field';
  }

  @override
  String get keepReminder =>
      'Si se desactiva, se conserva el recordatorio actual.';

  @override
  String get pickRenewalFirst => 'Elige primero la fecha de renovación.';

  @override
  String get inAppOnly => 'Solo en la aplicación; no se notifica al cerrarla.';

  @override
  String get unknownRule =>
      'Regla original conservada. Elige una regla compatible para avanzar.';

  @override
  String originalValue(String value) {
    return 'Original: $value';
  }

  @override
  String get dateHint => 'Solo en la aplicación; sin notificación al salir.';

  @override
  String get chooseDate => 'Elegir fecha';

  @override
  String get billingHint =>
      'Un ciclo personalizado solo se recuerda en la fecha de renovación.';

  @override
  String get statusHint =>
      'Solo los recordatorios pendientes aparecen en el resumen.';

  @override
  String get noLink => 'Sin entrada vinculada';

  @override
  String get keepLink => 'Conservar vínculo (entrada no disponible)';

  @override
  String get linkHint =>
      'El vínculo es opcional. Añade los detalles en la descripción.';

  @override
  String get requiredField => 'Obligatorio';

  @override
  String get needDate => 'Elige la fecha de renovación';

  @override
  String get invalidTotp =>
      'Introduce una clave Base32 o un enlace otpauth://totp válido.';

  @override
  String get needNumber => 'Introduce un número';

  @override
  String get positiveInterval => 'Introduce un entero positivo.';

  @override
  String get invalidDate => 'Fecha no válida';

  @override
  String get noDetail => 'Sin detalles que mostrar';

  @override
  String get lastCompleted => 'Última finalización';

  @override
  String get createdAt => 'Creación';

  @override
  String get updatedAt => 'Actualización';

  @override
  String get show => 'Mostrar';

  @override
  String get hide => 'Ocultar';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get copiedSecret => 'Copiado; se intentará borrar tras 90 s';

  @override
  String get copyFailed => 'No se pudo copiar. Inténtalo de nuevo.';

  @override
  String get generator => 'Generador de contraseñas';

  @override
  String get generated => 'Contraseña generada';

  @override
  String get regenerate => 'Volver a generar';

  @override
  String length(int n) {
    return 'Longitud: $n';
  }

  @override
  String get digits => 'Incluir números';

  @override
  String get symbols => 'Incluir símbolos';

  @override
  String get excludeSimilar => 'Excluir caracteres parecidos';

  @override
  String get similarHint => 'Sin I, l, 1, L, o, 0, O';

  @override
  String get usePassword => 'Usar esta contraseña';

  @override
  String get veryWeak => 'Muy débil';

  @override
  String get weakGrade => 'Débil';

  @override
  String get medium => 'Media';

  @override
  String get strong => 'Fuerte';

  @override
  String get veryStrong => 'Muy fuerte';

  @override
  String get totpInvalid =>
      'No se pudo generar el código. Revisa la clave o el enlace otpauth. Se conserva el original.';

  @override
  String get totp => 'Código de verificación';

  @override
  String get showCode => 'Mostrar código';

  @override
  String get hideCode => 'Ocultar código';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get basics => 'General';

  @override
  String get secrets => 'Seguridad';

  @override
  String get billing => 'Facturación';

  @override
  String get schedule => 'Agenda';

  @override
  String get extras => 'Más';

  @override
  String renewTitle(String name) {
    return 'Renovar $name';
  }

  @override
  String get autoRenew => 'Recordatorio de renovación automático';

  @override
  String get noSession => 'Desbloquea primero la bóveda.';

  @override
  String get alreadyExists => 'Ya existe una bóveda. Desbloquéala primero.';

  @override
  String get conflict => 'La entrada cambió. Vuelve a abrirla.';

  @override
  String get reminderChanged =>
      'El recordatorio cambió. Revisa el vencimiento.';

  @override
  String get lockedAgain => 'La bóveda se bloqueó. Desbloquéala de nuevo.';

  @override
  String get shortPassword =>
      'La contraseña maestra debe tener al menos 8 caracteres.';

  @override
  String get asciiPassword => 'Utiliza solo caracteres ASCII imprimibles.';

  @override
  String get renewalFirst =>
      'Elige la fecha antes de actualizar el recordatorio.';

  @override
  String get unsupportedRule =>
      'Elige una regla de repetición compatible antes de completar.';

  @override
  String get badPassword => 'Contraseña incorrecta o copia dañada.';

  @override
  String get badFile => 'Formato de bóveda o copia no válido.';

  @override
  String get ioError =>
      'No se puede acceder al archivo. Revisa el espacio, los permisos y otras ventanas.';

  @override
  String get retry =>
      'Inténtalo de nuevo. Si el problema continúa, conserva la bóveda y las copias.';

  @override
  String get badCrypto => 'Cifrado de bóveda no válido o no compatible.';

  @override
  String get noRecovery => 'Bóveda dañada. No hay una copia local utilizable.';

  @override
  String get otherWindow =>
      'Otra ventana modificó la bóveda. Bloquéala y vuelve a abrirla.';

  @override
  String get inTrash => 'Restaura primero la entrada de la papelera.';

  @override
  String get notInTrash => 'La entrada ya no está en la papelera.';

  @override
  String get recentEntries => 'Entradas recientes';

  @override
  String get starredEntries => 'Favoritos';

  @override
  String get noStarred =>
      'Marca una entrada con la estrella para fijarla aquí.';
}
