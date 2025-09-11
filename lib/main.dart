import 'dart:async'; // 비동기 프로그래밍을 위한 Future, Stream 등을 제공합니다.
import 'dart:io'; // 파일 시스템 접근(File, Directory 등)을 위해 사용합니다.

import 'package:camera/camera.dart'; // 카메라 플러그인입니다. 카메라 미리보기, 사진 촬영 등의 기능을 제공합니다.
import 'package:flutter/material.dart'; // Flutter의 머티리얼 디자인 위젯을 사용하기 위해 필요합니다.
import 'package:path_provider/path_provider.dart'; // 애플리케이션의 파일 시스템 경로(예: 문서 디렉토리)를 얻기 위해 사용합니다.
import 'package:http/http.dart' as http; // HTTP 통신을 위한 패키지입니다. API 호출에 사용됩니다.
import 'package:http_parser/http_parser.dart'; // MediaType을 사용하기 위해 필요합니다. 파일의 MIME 타입을 지정합니다.


// 사용 가능한 카메라 목록을 저장할 전역 변수입니다.
// 'late' 키워드는 이 변수가 사용되기 전에 반드시 초기화될 것임을 나타냅니다.
late List<CameraDescription> _cameras;

// 애플리케이션의 메인 진입점입니다.
Future<void> main() async {
  // main 함수 시작 시 로그를 출력하여 실행 흐름을 추적합니다.
  print('[main] 앱 시작');

  // Flutter 엔진과 위젯 바인딩이 초기화되었는지 확인합니다.
  // 플러그인을 사용하기 전에 호출해야 안정적인 동작을 보장합니다.
  WidgetsFlutterBinding.ensureInitialized();

  // 사용 가능한 카메라 목록을 가져옵니다.
  try {
    // availableCameras() 함수 호출 전에 로그를 출력합니다.
    print('[main] availableCameras() 호출 전');
    // camera 플러그인의 availableCameras() 함수를 호출하여 장치에서 사용 가능한 카메라 목록을 비동기적으로 가져옵니다.
    _cameras = await availableCameras();
    // 카메라 목록을 성공적으로 가져온 후 로그를 출력하고, 카메라 개수를 표시합니다.
    print('[main] availableCameras() 호출 성공: 카메라 개수 = ${_cameras.length}');

    // 만약 사용 가능한 카메라가 없다면 로그를 출력합니다.
    if (_cameras.isEmpty) {
      print('[main] 사용 가능한 카메라가 없습니다.');
    } else {
      // 사용 가능한 카메라가 있다면, 첫 번째 카메라의 이름을 로그로 출력합니다.
      print('[main] 첫 번째 카메라: ${_cameras.first.name}');
    }
  } on CameraException catch (e) {
    // availableCameras() 호출 중 CameraException이 발생하면 로그를 출력합니다.
    // e.code는 오류 코드, e.description은 오류 설명을 담고 있습니다.
    print('[main] availableCameras() 호출 중 CameraException 발생: ${e.code} - ${e.description}');
    // 오류 발생 시 _cameras를 빈 리스트로 초기화하여 앱이 비정상 종료되지 않도록 합니다.
    _cameras = [];
  } catch (e) {
    // CameraException 이외의 다른 예외가 발생하면 로그를 출력합니다.
    print('[main] availableCameras() 호출 중 알 수 없는 오류 발생: $e');
    // 오류 발생 시 _cameras를 빈 리스트로 초기화합니다.
    _cameras = [];
  }

  // runApp() 함수 호출 전에 _cameras 변수의 현재 상태(카메라 이름 목록)를 로그로 출력합니다.
  print('[main] runApp() 호출 전. _cameras 상태: ${_cameras.map((c) => c.name).toList()}');
  // MyApp 위젯을 루트 위젯으로 하여 Flutter 애플리케이션을 실행합니다.
  runApp(const MyApp());
}

// MyApp 클래스는 Flutter 애플리케이션의 루트 위젯입니다.
// StatelessWidget을 상속받으며, 상태를 가지지 않습니다.
class MyApp extends StatelessWidget {
  // MyApp 위젯의 생성자입니다. const 키워드는 이 위젯이 컴파일 타임 상수로 최적화될 수 있음을 나타냅니다.
  const MyApp({super.key});

  // build 메소드는 위젯의 UI를 구성합니다.
  @override
  Widget build(BuildContext context) {
    // MyApp 위젯의 build 메소드가 호출될 때 로그를 출력하고, _cameras가 비어있는지 여부를 확인합니다.
    print('[MyApp build] MyApp 위젯 빌드 시작. _cameras.isEmpty: ${_cameras.isEmpty}');
    // MaterialApp 위젯은 머티리얼 디자인 앱의 기본 구조를 제공합니다.
    return MaterialApp(
      title: 'Flutter Camera Demo', // 앱의 제목입니다. (예: 앱 스위처에 표시됨)
      theme: ThemeData( // 앱의 전체적인 테마를 설정합니다.
        primarySwatch: Colors.blue, // 기본 색상 견본으로 파란색을 사용합니다.
      ),
      // home 속성은 앱이 처음 시작될 때 표시될 기본 화면(라우트)을 정의합니다.
      // _cameras 목록이 비어있는지 여부에 따라 다른 화면을 표시합니다.
      home: (_cameras.isEmpty)
          ? const Scaffold( // 사용 가능한 카메라가 없는 경우 표시할 화면입니다.
        body: Center( // 내용을 화면 중앙에 배치합니다.
          child: Column( // 자식 위젯들을 세로로 정렬합니다.
            mainAxisAlignment: MainAxisAlignment.center, // 세로축 중앙 정렬
            children: <Widget>[
              Icon( // 아이콘을 표시합니다.
                Icons.no_photography, // 카메라 없음 아이콘
                size: 64.0, // 아이콘 크기
                color: Colors.grey, // 아이콘 색상
              ),
              SizedBox(height: 16.0), // 아이콘과 텍스트 사이에 간격을 둡니다.
              Text( // 텍스트를 표시합니다.
                '사용 가능한 카메라가 없습니다.',
                style: TextStyle(fontSize: 18.0, color: Colors.grey), // 텍스트 스타일
              ),
            ],
          ),
        ),
      )
          : CameraScreen(camera: _cameras.first), // 사용 가능한 카메라가 있는 경우 CameraScreen을 표시하고, 첫 번째 카메라를 전달합니다.
    );
  }
}

// CameraScreen 클래스는 카메라 미리보기를 표시하고 사진 촬영 기능을 제공하는 StatefulWidget입니다.
// StatefulWidget은 위젯의 생명주기 동안 변경될 수 있는 상태를 가집니다.
class CameraScreen extends StatefulWidget {
  // 이 위젯으로 전달될 카메라 정보를 담는 변수입니다.
  final CameraDescription camera;

  // CameraScreen 위젯의 생성자입니다.
  // required 키워드는 camera 매개변수가 반드시 전달되어야 함을 나타냅니다.
  const CameraScreen({
    super.key,
    required this.camera,
  });

  // StatefulWidget은 자신의 상태를 관리할 State 객체를 생성해야 합니다.
  // createState 메소드는 CameraScreenState 객체를 반환합니다.
  @override
  CameraScreenState createState() => CameraScreenState();
}

// CameraScreenState 클래스는 CameraScreen 위젯의 상태를 관리합니다.
class CameraScreenState extends State<CameraScreen> {
  // CameraController는 카메라 하드웨어를 제어하고 미리보기를 표시하는 데 사용됩니다.
  late CameraController _controller;
  // _initializeControllerFuture는 CameraController의 초기화 과정을 나타내는 Future 객체입니다.
  // FutureBuilder 위젯에서 이 Future의 상태에 따라 UI를 다르게 표시하는 데 사용됩니다.
  late Future<void> _initializeControllerFuture;

  // 이미지를 전송할 API 엔드포인트 URL입니다.
  // 유니티에서 사용한 주소로 변경합니다.
  final String apiUrl = "http://203.252.147.196:8000/img_upload";

  // initState는 State 객체가 처음 생성될 때 호출됩니다.
  // 위젯이 위젯 트리에 삽입될 때 한 번만 호출됩니다.
  @override
  void initState() {
    super.initState(); // 반드시 super.initState()를 호출해야 합니다.
    // initState 메소드 시작 시 로그를 출력하고, 전달받은 카메라의 이름을 확인합니다.
    print('[CameraScreenState initState] initState 시작. 전달받은 카메라: ${widget.camera.name}');

    // CameraController를 생성합니다.
    _controller = CameraController(
      // widget.camera는 CameraScreen 위젯으로부터 전달받은 CameraDescription 객체입니다.
      // 사용할 특정 카메라를 지정합니다.
      widget.camera,
      // 카메라 해상도를 설정합니다. ResolutionPreset.medium은 중간 해상도를 의미합니다.
      // 다른 해상도 옵션: low, high, max, ultraHigh, veryHigh
      ResolutionPreset.medium,
      // 오디오 녹음 여부를 설정합니다. 사진만 찍을 경우 false로 설정할 수 있습니다.
      // enableAudio: false, // 현재는 기본값(true) 사용
    );

    // CameraController를 초기화합니다. 초기화 과정은 비동기적으로 수행되며 Future를 반환합니다.
    print('[CameraScreenState initState] _controller.initialize() 호출 전');
    _initializeControllerFuture = _controller.initialize().then((_) {
      // 컨트롤러 초기화가 성공적으로 완료되면 호출되는 콜백입니다.
      print('[CameraScreenState initState] _controller.initialize() 성공');
      // 위젯이 여전히 마운트된 상태(위젯 트리에 존재)인지 확인합니다.
      // 비동기 작업 완료 후 위젯이 이미 dispose된 상태일 수 있으므로, 이를 방지합니다.
      if (!mounted) {
        return;
      }
      // setState를 호출하여 위젯의 UI를 갱신합니다.
      // 컨트롤러가 초기화되면 카메라 미리보기를 표시하기 위해 UI를 다시 빌드해야 합니다.
      setState(() {});
    }).catchError((Object e) {
      // 컨트롤러 초기화 중 오류가 발생하면 호출되는 콜백입니다.
      if (e is CameraException) {
        // 발생한 오류가 CameraException인 경우, 오류 코드와 설명을 로그로 출력합니다.
        print('[CameraScreenState initState] _controller.initialize() CameraException: ${e.code}\n${e.description}');
      } else {
        // CameraException 이외의 다른 예외인 경우, 해당 예외를 로그로 출력합니다.
        print('[CameraScreenState initState] _controller.initialize() 알 수 없는 오류: $e');
      }
      // 오류 발생 시 사용자에게 알리는 UI를 표시할 수 있습니다.
      // 여기서는 setState를 호출하여 FutureBuilder가 오류 상태를 인지하고 UI를 갱신하도록 합니다.
      if (mounted) {
        setState(() {});
      }
    });
    // _initializeControllerFuture가 할당되었음을 로그로 출력합니다.
    print('[CameraScreenState initState] initState 종료. _initializeControllerFuture 할당됨.');
  }

  // dispose는 State 객체가 위젯 트리에서 영구적으로 제거될 때 호출됩니다.
  // 여기서 사용하던 리소스(예: CameraController)를 해제해야 합니다.
  @override
  void dispose() {
    // dispose 메소드 호출 시 로그를 출력합니다.
    print('[CameraScreenState dispose] dispose 호출됨.');
    // CameraController를 dispose하여 카메라 리소스를 해제합니다.
    _controller.dispose();
    super.dispose(); // 반드시 super.dispose()를 호출해야 합니다.
  }

  // 촬영된 이미지를 API로 전송하는 함수
  Future<void> _sendImageToApi(String imagePath) async {
    print('[CameraScreenState _sendImageToApi] API로 이미지 전송 시도: $imagePath');
    print('[CameraScreenState _sendImageToApi] 대상 API URL: $apiUrl');

    try {
      // Multipart 요청을 생성합니다. 이미지 파일은 보통 multipart/form-data 형태로 전송됩니다.
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      // 유니티 코드와 유사하게 파일 이름과 MIME 타입을 지정합니다.
      // 'image_file'은 서버에서 파일을 식별하는 데 사용되는 필드 이름입니다.
      request.files.add(await http.MultipartFile.fromPath(
        'image_file', // 서버에서 받을 파일 필드명 (유니티 코드와 동일)
        imagePath,    // 실제 이미지 파일 경로
        filename: 'image.png', // 서버로 전송될 파일 이름 (유니티 코드와 동일)
        contentType: MediaType('image', 'png'), // 파일의 MIME 타입 (유니티 코드와 동일)
      ));

      // 추가적인 텍스트 필드가 필요하다면 request.fields를 사용할 수 있습니다.
      // request.fields['userId'] = '123';

      print('[CameraScreenState _sendImageToApi] API 요청 전송 중...');
      // 요청을 전송하고 응답을 기다립니다.
      var response = await request.send();

      // 응답 상태 코드를 확인합니다.
      if (response.statusCode == 200 || response.statusCode == 201) { // 200: OK, 201: Created는 일반적인 성공 코드
        print('[CameraScreenState _sendImageToApi] 이미지 전송 성공! 응답 코드: ${response.statusCode}');
        // 응답 본문을 읽고 싶다면:
        // final respStr = await response.stream.bytesToString();
        // print('[CameraScreenState _sendImageToApi] 응답 본문: $respStr');
      } else {
        print('[CameraScreenState _sendImageToApi] 이미지 전송 실패. 응답 코드: ${response.statusCode}');
        // 오류 응답 본문을 읽고 싶다면:
        final respStr = await response.stream.bytesToString();
        print('[CameraScreenState _sendImageToApi] 오류 응답: $respStr');
      }
    } catch (e) {
      print('[CameraScreenState _sendImageToApi] 이미지 전송 중 오류 발생: $e');
    }
  }


  // _takePicture 메소드는 사진을 촬영하고 저장 경로를 반환하는 비동기 함수입니다.
  Future<String?> _takePicture() async {
    // 사진 촬영 시도 시 로그를 출력합니다.
    print('[CameraScreenState _takePicture] 사진 촬영 시도');
    // CameraController가 초기화되지 않았다면 사진을 찍을 수 없으므로 null을 반환합니다.
    if (!_controller.value.isInitialized) {
      print('[CameraScreenState _takePicture] 오류: 컨트롤러가 초기화되지 않음.');
      return null;
    }

    // 사진을 저장할 디렉토리 경로를 설정합니다.
    // getApplicationDocumentsDirectory()는 앱의 문서 디렉토리 경로를 반환합니다.
    final Directory extDir = await getApplicationDocumentsDirectory();
    final String dirPath = '${extDir.path}/Pictures/flutter_camera';
    // 해당 경로에 디렉토리가 없다면 생성합니다. recursive: true는 중간 경로도 함께 생성합니다.
    await Directory(dirPath).create(recursive: true);
    // 파일 이름은 현재 시간을 기준으로 생성할 수 있습니다. (현재는 사용되지 않음)
    // final String filePath = '$dirPath/${DateTime.now().millisecondsSinceEpoch}.jpg';

    try {
      // _controller.takePicture()를 호출하여 사진을 촬영합니다. 이 함수는 XFile 객체를 반환합니다.
      print('[CameraScreenState _takePicture] _controller.takePicture() 호출 전');
      final XFile imageFile = await _controller.takePicture();
      // 사진 촬영 및 저장이 완료되면 저장된 파일의 경로를 로그로 출력하고 반환합니다.
      print('[CameraScreenState _takePicture] 사진 저장 완료: ${imageFile.path}');
      return imageFile.path;
    } on CameraException catch (e) {
      // 사진 촬영 중 CameraException이 발생하면 로그를 출력하고 null을 반환합니다.
      print('[CameraScreenState _takePicture] 사진 촬영 중 CameraException: $e');
      return null;
    }
  }

  // build 메소드는 CameraScreen 위젯의 UI를 구성합니다.
  @override
  Widget build(BuildContext context) {
    // build 메소드 실행 시 로그를 출력합니다.
    print('[CameraScreenState build] build 메소드 실행.');
    // Scaffold는 머티리얼 디자인 앱의 기본적인 시각적 레이아웃 구조를 제공합니다.
    return Scaffold(
      appBar: AppBar(title: const Text('카메라 미리보기')), // 앱 바에 제목을 표시합니다.
      // body에는 FutureBuilder 위젯을 사용하여 CameraController의 초기화 상태에 따라 다른 UI를 표시합니다.
      body: FutureBuilder<void>(
        future: _initializeControllerFuture, // _initializeControllerFuture의 상태 변화를 감지합니다.
        builder: (context, snapshot) { // snapshot은 Future의 현재 상태를 담고 있습니다.
          // ConnectionState.waiting은 Future가 아직 완료되지 않고 진행 중임을 의미합니다.
          if (snapshot.connectionState == ConnectionState.waiting) {
            print('[CameraScreenState build FutureBuilder] ConnectionState.waiting: 카메라 초기화 로딩 중...');
            // 로딩 중일 때는 파란색 배경의 로딩 인디케이터를 표시합니다.
            return Container(
              color: Colors.blue.withOpacity(0.1), // 로딩 인디케이터가 잘 보이도록 배경색 추가
              child: const Center(child: CircularProgressIndicator()), // 중앙에 원형 로딩 인디케이터 표시
            );
          }

          // snapshot.hasError는 Future 실행 중 오류가 발생했음을 의미합니다.
          if (snapshot.hasError) {
            final error = snapshot.error; // 발생한 오류 객체
            print('[CameraScreenState build FutureBuilder] 카메라 초기화 중 오류 발생: $error');
            // 오류 발생 시 사용자에게 오류 메시지를 표시합니다.
            return Center(child: Text('카메라 초기화 오류: $error'));
          }

          // ConnectionState.done은 Future가 성공적으로 완료되었음을 의미합니다.
          // 하지만 Future가 완료되었더라도 컨트롤러 내부 상태가 isInitialized가 아닐 수 있습니다.
          // (예: 권한 문제로 실제 카메라 초기화에 실패한 경우)
          if (snapshot.connectionState == ConnectionState.done && !_controller.value.isInitialized) {
            print('[CameraScreenState build FutureBuilder] ConnectionState.done 이지만 컨트롤러가 초기화되지 않음.');
            return const Center(child: Text('카메라 컨트롤러가 초기화되지 않았습니다. 권한을 확인하거나 앱을 재시작하세요.'));
          }

          // Future가 완료되고(_controller.initialize()가 성공적으로 끝남),
          // CameraController의 내부 상태도 초기화되었다면(value.isInitialized == true) 카메라 미리보기를 표시합니다.
          if (snapshot.connectionState == ConnectionState.done && _controller.value.isInitialized) {
            print('[CameraScreenState build FutureBuilder] ConnectionState.done 이고 컨트롤러 초기화됨. CameraPreview 표시.');
            // Stack 위젯을 사용하여 카메라 미리보기 위에 다른 위젯(예: 촬영 버튼)을 겹쳐서 표시할 수 있습니다.
            return Stack(
              alignment: Alignment.center, // 자식 위젯들을 Stack 중앙에 정렬 (기본값)
              children: <Widget>[
                // CameraPreview 위젯은 카메라의 실시간 미리보기를 화면에 표시합니다.
                CameraPreview(_controller),
                // Align 위젯을 사용하여 자식 위젯(촬영 버튼)의 위치를 조정합니다.
                Align(
                  alignment: Alignment.bottomCenter, // 화면 하단 중앙에 배치
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20.0), // 하단 여백 추가
                    child: FloatingActionButton( // 플로팅 액션 버튼 (사진 촬영 버튼)
                      onPressed: () async { // 버튼 클릭 시 비동기 작업 수행
                        try {
                          // _takePicture 메소드를 호출하여 사진을 촬영합니다.
                          final String? imagePath = await _takePicture();
                          // 사진 촬영이 성공하고 이미지 경로가 반환되면
                          if (imagePath != null) {
                            // 이미지를 API로 전송합니다.
                            await _sendImageToApi(imagePath);

                            // 위젯이 여전히 마운트된 상태인지 확인합니다.
                            // API 전송 후 화면 전환 등을 하려면 이 mounted 확인이 중요합니다.
                            if (mounted) {
                              // Navigator를 사용하여 DisplayPictureScreen으로 화면을 전환하고, 이미지 경로를 전달합니다.
                              // API 전송 후 다른 화면으로 바로 넘어가지 않도록 이 부분을 주석 처리하거나 필요에 맞게 수정할 수 있습니다.
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => DisplayPictureScreen(imagePath: imagePath),
                                ),
                              );
                            }
                          }
                        } catch (e) {
                          // 사진 촬영 또는 화면 전환 중 오류 발생 시 로그를 출력합니다.
                          print('[CameraScreenState build FAB onPressed] 사진 촬영/API 전송 후 오류: $e');
                        }
                      },
                      backgroundColor: Colors.black.withOpacity(0.5), // 버튼 배경색 (반투명 검정)
                      child: const Icon(Icons.camera_alt, color: Colors.white), // 버튼 아이콘 (카메라 모양, 흰색)
                    ),
                  ),
                ),
              ],
            );
          }

          // 위의 조건에 해당하지 않는 경우 (이론적으로는 거의 발생하지 않아야 함)
          // 예: snapshot.connectionState가 none이거나 active인 경우, 또는 예상치 못한 상태
          print('[CameraScreenState build FutureBuilder] 알 수 없는 상태 또는 아직 로딩 중. snapshot.connectionState: ${snapshot.connectionState}');
          // 기본 로딩 표시 또는 오류 상태 표시 (문제가 있다면 빨간색 배경으로 표시)
          return Container(
            color: Colors.red.withOpacity(0.1),
            child: const Center(child: Text('상태 확인 중...')),
          );
        },
      ),
    );
  }
}

// DisplayPictureScreen 클래스는 촬영된 사진을 화면에 표시하는 StatelessWidget입니다.
class DisplayPictureScreen extends StatelessWidget {
  // 표시할 이미지의 파일 경로입니다.
  final String imagePath;

  // DisplayPictureScreen 위젯의 생성자입니다.
  const DisplayPictureScreen({super.key, required this.imagePath});

  // build 메소드는 위젯의 UI를 구성합니다.
  @override
  Widget build(BuildContext context) {
    // Scaffold를 사용하여 기본적인 화면 구조를 만듭니다.
    return Scaffold(
      appBar: AppBar(title: const Text('찍은 사진')), // 앱 바에 제목을 표시합니다.
      // body에는 Image.file 위젯을 사용하여 파일 경로로부터 이미지를 로드하고 화면에 표시합니다.
      body: Image.file(File(imagePath)),
    );
  }
}

