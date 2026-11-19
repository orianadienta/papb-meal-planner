/// Values come from `--dart-define-from-file=config/<env>.json`.
class AppConfig {
  AppConfig._();

  static const env = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://www.themealdb.com/api/json/v1/1',
  );

  static const dbName = String.fromEnvironment(
    'DB_NAME',
    defaultValue: 'meal_planner_dev.db',
  );

  static bool get isDev => env == 'dev';
  static bool get isProd => env == 'prod';
}