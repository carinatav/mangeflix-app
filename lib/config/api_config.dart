/// Endereço da API Django.
///
/// Padrão: a API publicada na Railway (funciona em qualquer rede).
/// Para usar o backend local, passe --dart-define=API_URL=...
/// No iPhone físico, "localhost" é o próprio celular — por isso use o IP do Mac:
///   flutter run --dart-define=API_URL=http://192.168.0.10:8000/api
/// (o script `rodar_iphone.sh` descobre o IP e faz isso automaticamente).
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://mangeflix-backend-production.up.railway.app/api',
  );

  static const Duration timeout = Duration(seconds: 15);
}
