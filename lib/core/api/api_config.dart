/// Endereço da API.
///
/// Padrão: API publicada (PythonAnywhere, com HTTPS). Para usar outra,
/// informe o endereço ao rodar ou gerar o app (sem barra no final):
///
///   flutter run --dart-define=API_URL=http://10.0.2.2:8000/api       (back local, emulador)
///   flutter run --dart-define=API_URL=http://192.168.0.10:8000/api   (back local, celular)
///   flutter build apk --dart-define=API_URL=https://miguel1910.pythonanywhere.com/api
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://miguel1910.pythonanywhere.com/api',
  );
}
