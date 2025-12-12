import 'package:dio/dio.dart';

class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: "https://apibumdespereankauh.ikya.my.id/api/",
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': '69420',
      },
    ),
  );

  static String? token;

  static void init() {
    // 🛠 WAJIB: hapus interceptor lama agar tidak menumpuk
    dio.interceptors.clear();

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (token != null && token!.isNotEmpty) {
            options.headers['Authorization'] = "Bearer $token";
          }

          print("🔵 REQUEST → ${options.uri}");
          print("🟣 HEADER DIKIRIM → ${options.headers}");

          return handler.next(options);
        },
      ),
    );
  }
}
