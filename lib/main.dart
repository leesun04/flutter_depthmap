import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart'; // 이미지를 저장할 경로를 얻기 위해
// import 'package:path/path.dart' show join; // 경로를 안전하게 결합하기 위해 (현재 미사용)

late List<CameraDescription> _cameras;

Future<void> main() async {
  print('[main] 앱 시작');
  // Flutter 앱이 실행되기 전에 플러그인 초기화를 보장합니다.
  WidgetsFlutterBinding.ensureInitialized();

  // 사용 가능한 카메라 목록을 가져옵니다.
  try {
    print('[main] availableCameras() 호출 전');
    _cameras = await availableCameras();
    print('[main] availableCameras() 호출 성공: 카메라 개수 = ${_cameras.length}');
    if (_cameras.isEmpty) {
      print('[main] 사용 가능한 카메라가 없습니다.');
    } else {
      print('[main] 첫 번째 카메라: ${_cameras.first.name}');
    }
  } on CameraException catch (e) {
    print('[main] availableCameras() 호출 중 CameraException 발생: ${e.code} - ${e.description}');
    _cameras = []; // 오류 발생 시 _cameras를 빈 리스트로 초기화
  } catch (e) {
    print('[main] availableCameras() 호출 중 알 수 없는 오류 발생: $e');
    _cameras = []; // 오류 발생 시 _cameras를 빈 리스트로 초기화
  }
  print('[main] runApp() 호출 전. _cameras 상태: ${_cameras.map((c) => c.name).toList()}');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    print('[MyApp build] MyApp 위젯 빌드 시작. _cameras.isEmpty: ${_cameras.isEmpty}');
    return MaterialApp(
      title: 'Flutter Camera Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: (_cameras.isEmpty)
          ? const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.no_photography,
                size: 64.0,
                color: Colors.grey,
              ),
              SizedBox(height: 16.0),
              Text(
                '사용 가능한 카메라가 없습니다.',
                style: TextStyle(fontSize: 18.0, color: Colors.grey),
              ),
            ],
          ),
        ),
      )
          : CameraScreen(camera: _cameras.first), // 첫 번째 사용 가능한 카메라를 사용
    );
  }
}

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;

  const CameraScreen({
    super.key,
    required this.camera,
  });

  @override
  CameraScreenState createState() => CameraScreenState();
}

class CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    print('[CameraScreenState initState] initState 시작. 전달받은 카메라: ${widget.camera.name}');
    // 카메라의 현재 출력을 표시하기 위해 CameraController를 생성합니다.
    _controller = CameraController(
      // 특정 카메라를 가져옵니다 (여기서는 전달받은 카메라).
      widget.camera,
      // 해상도를 정의합니다.
      ResolutionPreset.medium,
      // 오디오를 사용하지 않을 경우 false로 설정 (사진만 찍을 경우)
      // enableAudio: false,
    );

    // 다음으로, 컨트롤러를 초기화합니다. 이것은 Future를 반환합니다.
    print('[CameraScreenState initState] _controller.initialize() 호출 전');
    _initializeControllerFuture = _controller.initialize().then((_) {
      print('[CameraScreenState initState] _controller.initialize() 성공');
      if (!mounted) {
        return;
      }
      setState(() {}); // 초기화 완료 후 UI 갱신
    }).catchError((Object e) {
      if (e is CameraException) {
        // 카메라 초기화 중 오류 처리
        print('[CameraScreenState initState] _controller.initialize() CameraException: ${e.code}\n${e.description}');
      } else {
        print('[CameraScreenState initState] _controller.initialize() 알 수 없는 오류: $e');
      }
      // 사용자에게 오류를 알리는 UI를 표시할 수 있습니다.
      // 예를 들어, setState를 사용하여 오류 메시지를 화면에 표시
      if (mounted) {
        setState(() {}); // 오류 발생 시에도 UI 갱신을 위해
      }
    });
    print('[CameraScreenState initState] initState 종료. _initializeControllerFuture 할당됨.');
  }

  @override
  void dispose() {
    print('[CameraScreenState dispose] dispose 호출됨.');
    // 위젯이 dispose될 때 컨트롤러도 dispose합니다.
    _controller.dispose();
    super.dispose();
  }

  Future<String?> _takePicture() async {
    print('[CameraScreenState _takePicture] 사진 촬영 시도');
    // 사진을 찍기 전에 컨트롤러가 초기화되었는지 확인합니다.
    if (!_controller.value.isInitialized) {
      print('[CameraScreenState _takePicture] 오류: 컨트롤러가 초기화되지 않음.');
      return null;
    }

    final Directory extDir = await getApplicationDocumentsDirectory();
    final String dirPath = '${extDir.path}/Pictures/flutter_camera';
    await Directory(dirPath).create(recursive: true);
    // final String filePath = '$dirPath/${DateTime.now().millisecondsSinceEpoch}.jpg'; // 현재 미사용

    try {
      print('[CameraScreenState _takePicture] _controller.takePicture() 호출 전');
      final XFile imageFile = await _controller.takePicture();
      print('[CameraScreenState _takePicture] 사진 저장 완료: ${imageFile.path}');
      return imageFile.path;
    } on CameraException catch (e) {
      print('[CameraScreenState _takePicture] 사진 촬영 중 CameraException: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    print('[CameraScreenState build] build 메소드 실행.');
    return Scaffold(
      appBar: AppBar(title: const Text('카메라 미리보기')),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            print('[CameraScreenState build FutureBuilder] ConnectionState.waiting: 로딩 중...');
            return Container( // 로딩 인디케이터가 보이도록 파란색 배경 추가
              color: Colors.blue.withOpacity(0.1),
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            print('[CameraScreenState build FutureBuilder] 초기화 오류 발생: $error');
            return Center(child: Text('카메라 초기화 오류: $error'));
          }

          // isInitialized는 컨트롤러가 성공적으로 초기화되었는지 확인합니다.
          // initialize() Future가 성공적으로 완료되었더라도(ConnectionState.done),
          // 컨트롤러 내부 상태가 isInitialized가 아닐 수 있습니다(예: 권한 문제로 실제 초기화 실패).
          if (snapshot.connectionState == ConnectionState.done && !_controller.value.isInitialized) {
            print('[CameraScreenState build FutureBuilder] ConnectionState.done 이지만 컨트롤러가 초기화되지 않음.');
            return const Center(child: Text('카메라 컨트롤러가 초기화되지 않았습니다. 권한을 확인하거나 앱을 재시작하세요.'));
          }

          if (snapshot.connectionState == ConnectionState.done && _controller.value.isInitialized) {
            print('[CameraScreenState build FutureBuilder] ConnectionState.done 이고 컨트롤러 초기화됨. CameraPreview 표시.');
            // Future가 완료되고 컨트롤러가 초기화되면, 미리보기를 표시합니다.
            return Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CameraPreview(_controller),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20.0),
                    child: FloatingActionButton(
                      onPressed: () async {
                        try {
                          final String? imagePath = await _takePicture();
                          if (imagePath != null) {
                            if (mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => DisplayPictureScreen(imagePath: imagePath),
                                ),
                              );
                            }
                          }
                        } catch (e) {
                          print('[CameraScreenState build FAB onPressed] 사진 촬영 후 오류: $e');
                        }
                      },
                      backgroundColor: Colors.black.withOpacity(0.5),
                      child: const Icon(Icons.camera_alt, color: Colors.white),
                    ),
                  ),
                ),
              ],
            );
          }

          // 위의 조건에 해당하지 않는 경우 (이론적으로는 거의 발생하지 않음)
          print('[CameraScreenState build FutureBuilder] 알 수 없는 상태 또는 아직 로딩 중. snapshot.connectionState: ${snapshot.connectionState}');
          return Container( // 기본 로딩 표시
            color: Colors.red.withOpacity(0.1), // 문제가 있다면 빨간색으로 표시
            child: const Center(child: Text('상태 확인 중...')),
          );
        },
      ),
    );
  }
}

// 사용자가 찍은 사진을 표시하는 위젯입니다.
class DisplayPictureScreen extends StatelessWidget {
  final String imagePath;

  const DisplayPictureScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('찍은 사진')),
      body: Image.file(File(imagePath)),
    );
  }
}
