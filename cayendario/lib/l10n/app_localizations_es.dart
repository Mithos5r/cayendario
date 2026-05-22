// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get app_name => 'Cayendario';

  @override
  String get welcome => 'Bienvenido';

  @override
  String get share_events_with_friends => 'Comparte eventos con tus amigos';

  @override
  String get continue_with_google => 'Continuar con Google';

  @override
  String get or_use_email_password => 'O usa email y contraseña';

  @override
  String get sign_in => 'Iniciar sesión';

  @override
  String get sign_up => 'Registrarse';

  @override
  String get create_account => 'Crear cuenta';

  @override
  String get forgot_password => 'Olvidé mi contraseña';

  @override
  String get send_reset_link => 'Enviar enlace de recuperación';

  @override
  String get back_to_sign_in => 'Volver a iniciar sesión';

  @override
  String get already_have_account => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get dont_have_account => '¿No tienes cuenta? Regístrate';

  @override
  String get check_your_email => 'Revisa tu correo electrónico';

  @override
  String get sign_out => 'Cerrar sesión';

  @override
  String get enter_your_email =>
      'Ingresa tu email y te enviaremos un enlace de recuperación';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get confirm_password => 'Confirmar contraseña';

  @override
  String get name => 'Nombre';

  @override
  String get email_hint => 'tu@correo.com';

  @override
  String get password_hint => 'Tu contraseña';

  @override
  String get name_hint => 'Tu nombre completo';

  @override
  String get upcoming_events => 'Próximos eventos';

  @override
  String get your_groups => 'Tus grupos';

  @override
  String get no_upcoming_events => 'No tienes eventos próximos';

  @override
  String get no_groups_yet => 'Todavía no tienes grupos';

  @override
  String get create_group => 'Crear grupo';

  @override
  String get create_event => 'Crear evento';

  @override
  String get view_all => 'Ver todo';

  @override
  String get next_7_days => 'Próximos 7 días';

  @override
  String get no_events_this_day => 'No hay eventos este día';

  @override
  String get more_details => 'Más detalles →';

  @override
  String get all_day => 'Todo el día';

  @override
  String get add_event => 'Añadir evento';

  @override
  String get calendar => 'Calendario';

  @override
  String get groups => 'Grupos';

  @override
  String get invite_members => 'Invitar miembros';

  @override
  String get leave_group => 'Salir del grupo';

  @override
  String get copy_code => 'Copiar código';

  @override
  String get invitation_code => 'Código de invitación';

  @override
  String get members => 'Miembros';

  @override
  String member_count(int count) {
    return '$count miembros';
  }

  @override
  String get create_new_group => 'Crear nuevo grupo';

  @override
  String get group_name_hint => 'Nombre del grupo';

  @override
  String get group_description_hint => 'Descripción (opcional)';

  @override
  String get invite_by_email => 'Invitar por email';

  @override
  String get send_invitation => 'Enviar invitación';

  @override
  String get leave_group_confirmation =>
      '¿Estás seguro de que quieres salir del grupo?';

  @override
  String get copied_to_clipboard => 'Copiado al portapapeles';

  @override
  String get event_name => 'Nombre del evento';

  @override
  String get description => 'Descripción';

  @override
  String get date => 'Fecha';

  @override
  String get time => 'Hora';

  @override
  String get location => 'Ubicación';

  @override
  String get color => 'Color';

  @override
  String get more_options => 'Más opciones';

  @override
  String get has_end_date => '¿Tiene fecha fin?';

  @override
  String get notify_before => 'Notificar antes';

  @override
  String get create_event_title => 'Crear evento';

  @override
  String get save_changes => 'Guardar cambios';

  @override
  String get accept => 'Aceptar';

  @override
  String get decline => 'Rechazar';

  @override
  String get back => 'Volver';

  @override
  String get invite_people => 'Invitar personas';

  @override
  String get invite_groups => 'Invitar grupos';

  @override
  String get minutes => 'minutos';

  @override
  String get minute => 'minuto';

  @override
  String get event_name_required => 'El nombre del evento es obligatorio';

  @override
  String get date_required => 'La fecha es obligatoria';

  @override
  String get end_date => 'Fecha fin';

  @override
  String get event_created => 'Evento creado correctamente';

  @override
  String get event_updated => 'Evento actualizado correctamente';

  @override
  String get event_deleted => 'Evento eliminado correctamente';

  @override
  String get invitation_responded => 'Invitación actualizada';

  @override
  String get profile => 'Perfil';

  @override
  String get edit_profile => 'Editar perfil';

  @override
  String get about => 'Acerca de';

  @override
  String get theme => 'Tema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get system => 'Sistema';

  @override
  String get version => 'Versión';

  @override
  String get are_you_sure => '¿Estás seguro?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get save => 'Guardar';

  @override
  String get take_photo => 'Tomar foto';

  @override
  String get choose_from_gallery => 'Elegir de la galería';

  @override
  String get change_photo => 'Cambiar foto';

  @override
  String get profile_updated => 'Perfil actualizado';

  @override
  String get logout_confirmation =>
      '¿Estás seguro de que quieres cerrar sesión?';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get event_invitation_title => 'Invitación a evento';

  @override
  String event_invitation_body(String name, String event) {
    return '$name te invitó a $event';
  }

  @override
  String get event_reminder_title => 'Recordatorio de evento';

  @override
  String event_reminder_body(String event, int minutes) {
    return '$event comienza en $minutes minutos';
  }

  @override
  String get group_invitation_title => 'Invitación a grupo';

  @override
  String group_invitation_body(String name, String group) {
    return '$name te invitó a unirte a $group';
  }

  @override
  String get event_updated_title => 'Evento actualizado';

  @override
  String event_updated_body(String event, String name) {
    return '$event fue actualizado por $name';
  }

  @override
  String get error => 'Error';

  @override
  String get loading => 'Cargando';

  @override
  String get retry => 'Reintentar';

  @override
  String get delete => 'Eliminar';

  @override
  String get ok => 'Aceptar';

  @override
  String get close => 'Cerrar';

  @override
  String get search => 'Buscar';

  @override
  String get no_results => 'Sin resultados';

  @override
  String get unknown_error => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get no_internet => 'Sin conexión a internet';
}
