import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 입력 제한 기능을 위해 import 합니다.
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 네이비와 옐로우 색상 테마 정의
    const Color primaryNavy = Color(0xFF0A2342);
    const Color accentYellow = Color(0xFFFFC107);

    return MaterialApp(
      title: '임자도 횟집 주차정산',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryNavy,
          primary: primaryNavy,
          secondary: accentYellow,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          elevation: 4,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 20.0, horizontal: 20.0),
          // 입력창에 포커스가 갔을 때 테두리 색상 변경
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: accentYellow, width: 2.0),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentYellow, // 버튼 배경색: 옐로우
            foregroundColor: primaryNavy, // 버튼 글자색: 네이비
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            padding: const EdgeInsets.symmetric(vertical: 18.0),
            textStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      home: const ParkingDiscountScreen(),
    );
  }
}

class ParkingDiscountScreen extends StatefulWidget {
  const ParkingDiscountScreen({super.key});

  @override
  State<ParkingDiscountScreen> createState() => _ParkingDiscountScreenState();
}

class _ParkingDiscountScreenState extends State<ParkingDiscountScreen> {
  final _carNumberController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _carNumberController.dispose();
    super.dispose();
  }

  // --- [수정됨] ---
  // Django 서버로 할인 적용 API를 호출하는 함수
  Future<void> applyDiscount(String carNumber) async {
    // ❗️ [매우 중요] Django 서버의 IP 주소로 변경해주세요!
    const String apiUrl = 'http://ppsh0703.myds.me:8000/api/apply-discount/';
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'car_number': carNumber,
        }),
      );

      final responseData = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (!mounted) return;

      // 서버로부터 받은 message와 resultCode를 추출합니다.
      final String message = responseData['message'] ?? '알 수 없는 응답입니다.';
      final int resultCode = responseData['resultCode'] ?? 0;

      // 추출한 값으로 피드백을 표시합니다.
      _showFeedback(message, resultCode);

    } catch (e) {
      // 네트워크 연결 오류 등 요청 자체에 실패했을 경우
      _showFeedback('요청 실패: 서버에 연결할 수 없습니다.', 0);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- [수정됨] ---
  // resultCode에 따라 다른 UI를 보여주는 피드백 함수
  void _showFeedback(String message, int resultCode) {
    Color backgroundColor;
    IconData iconData;

    // resultCode 값에 따라 색상과 아이콘을 결정합니다.
    switch (resultCode) {
      case 200: // 성공
        backgroundColor = Colors.green[600]!;
        iconData = Icons.check_circle;
        break;
      case 100: // 문의
        backgroundColor = Colors.orange[600]!;
        iconData = Icons.error;
        break;
      default: // 0 또는 그 외 실패
        backgroundColor = Colors.red[600]!;
        iconData = Icons.cancel;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(iconData, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        margin: const EdgeInsets.all(15.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('주차 정산 시스템'),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(
                  '임자도 횟집',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0A2342),
                  ),
                ),
                const SizedBox(height: 0),
                const Text(
                  '주차 정산',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0A2342),
                  ),
                ),
                const SizedBox(height: 16),
                Icon(
                  Icons.directions_car_filled,
                  size: 90,
                  color: const Color(0xFFFFC107).withOpacity(0.9),
                ),
                const SizedBox(height: 40),
                const Text(
                  '차량 번호 4자리를 입력하세요',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _carNumberController,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 8),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: const InputDecoration(
                    hintText: '예시 : 1234',
                    hintStyle: TextStyle(letterSpacing: 8, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                      final carNumber = _carNumberController.text;
                      if (carNumber.length == 4) {
                        applyDiscount(carNumber);
                      } else {
                        // --- [수정됨] ---
                        // 클라이언트 측 유효성 검사 실패 시에도 피드백 함수 사용
                        _showFeedback('차량 번호 4자리를 정확히 입력해주세요.', 0);
                      }
                    },
                    child: _isLoading
                        ? const SizedBox(
                      height: 28,
                      width: 28,
                      child: CircularProgressIndicator(
                        color: Color(0xFF0A2342),
                        strokeWidth: 3.5,
                      ),
                    )
                        : const Text('할인 적용'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
