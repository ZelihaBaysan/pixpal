class AppConfig {
  final String baseUrl;
  final int connectTimeout;
  final int receiveTimeout;
  
  const AppConfig({
    required this.baseUrl,
    this.connectTimeout = 30,
    this.receiveTimeout = 30,
  });
  
  static const AppConfig development = AppConfig(
    baseUrl: 'http://10.0.2.2:8000',
    connectTimeout: 30,
    receiveTimeout: 30,
  );
  
  static const AppConfig production = AppConfig(
    baseUrl: 'https://api.pixpal.com',
    connectTimeout: 15,
    receiveTimeout: 15,
  );
}


