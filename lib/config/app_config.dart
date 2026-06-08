class AppConfig {
  // IP laptop kamu dari ipconfig
  static const String _host = '192.168.18.8';

  // Laravel API — port 8000
  static const String baseUrl = 'http://$_host:8000/api';

  // Reverb WebSocket — port 8080
  static const String reverbKey  = 'tpwjxyjfgwrtxbwuoqcs';
  static const String reverbHost = _host;
  static const int    reverbPort = 8080;
}