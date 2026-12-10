import 'dart:io';
import 'dart:typed_data';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:image_picker/image_picker.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http_parser/http_parser.dart';
import 'package:business/widgets/custom_snackbar.dart';

class ChatService {
  late WebSocketChannel channel;
  final String userId;
  ChatService(this.userId);
  String base_url = "ws://aflaosi.com/api/wss/chat";
  String base_url2 = "https://aflaosi.com/api/wss/chat";
  final ImagePicker _picker = ImagePicker();

  final _record = AudioRecorder();
  void connect() {
    channel = WebSocketChannel.connect(Uri.parse(base_url));

    // Register this client with userId
    channel.sink.add(jsonEncode({"type": "register", "userId": userId}));
  }

  Stream get messages => channel.stream;

  call_api callCenter = call_api();

  Future<bool> requestPermissions() async {
    // Request microphone
    var micStatus = await Permission.microphone.request();

    // Request storage (for saving/reading files)
    var storageStatus = await Permission.storage.request();

    if (micStatus.isGranted && storageStatus.isGranted) {
      return true;
    } else {
      print("Permissions denied!");
      return false;
    }
  }

  void sendMessage(
    String sender,
    String receiver,
    String messagew,
    String name,
    Uint8List image,
    DateTime timestamp,
    String authorization,
    String who,
    String type,
    String Token,
  ) {
    Map data = {
      "type": type,
      "sender": sender,
      "receiver": receiver,
      "messagew": messagew,
      "name": name,
      "image": base64Encode(image),
      "timestamp": timestamp
          .toIso8601String()
          .substring(0, 19)
          .replaceFirst('T', ' '),
      "who": who,
      "fileUrl": "",
    };

    final addProduct = jsonEncode(data);
    Token.isNotEmpty
        ? callCenter.notify(
          Token,
          "CHAT",
            { "peerId": receiver ,
            "senderId": sender,
            "peerNickname":name,
            "peerAvatar": base64Encode(image),
            "click_action": 'FLUTTER_NOTIFICATION_CLICK',
            },
            authorization,
          )
        : null;
    channel.sink.add(addProduct);
  }

  Future<Map<String, dynamic>> stopRecording(
    String sender,
    String receiver,
    String messagew,
    String name,
    Uint8List image,
    DateTime timestamp,
    String authorization,
    String who,
    String type,
    String Token,
    XFile file,
  ) async {
    //Token.isNotEmpty? callCenter.getNotification("New message from $name","Voice message",Token,DateTime.now(),authorization):null;
    Map<String, dynamic> responseData = {};
    if (file != null) {
      var req = http.MultipartRequest(
        "POST",
        Uri.parse("${base_url2}/upload/voice"),
      );
      req.headers.addAll({
        'ngrok-skip-browser-warning': 'true',
        'authorization': 'Bearer $authorization',
      });
      req.fields.addAll({
        "sender": sender,
        "receiver": receiver,
        "messagew": "",
        "name": name,
        "imagew": "", // ✅ safe text
        "type": type,
        "who": who,
      });

      if (kIsWeb) {
        final bytes = await file!.readAsBytes();
        req.files.add(
          await http.MultipartFile.fromBytes(
            "voice",
            bytes,
            filename: file!.name,
            contentType: MediaType("audio", "webm"),
          ),
        );
      } else {
        req.files.add(await http.MultipartFile.fromPath("voice", file.path));
      }
      var res = await req.send();
      var body = await http.Response.fromStream(res);
      final responseData2 = jsonDecode(body.body);
      if (res.statusCode == 200 && responseData2["file_url"] != null) {
        // Step 2: Send metadata via WebSocket
        responseData = {
          "type": "voice",
          "sender": sender,
          "receiver": receiver,
          "messagew": "", // empty since it's an image
          "name": name,
          "image": "",
          "timestamp": responseData2['created_at'],
          "who": who,
          "fileUrl": responseData2["fileUrl"], // ✅ URL from server
        };
        Token.isNotEmpty
            ? callCenter.notify(
          Token,
          "CHAT",
            { "peerId": receiver ,
            "senderId": sender,
            "peerNickname":name,
            "peerAvatar": base64Encode(image),
            "click_action": 'FLUTTER_NOTIFICATION_CLICK',
            },
            authorization,
          )
            : null;

        channel.sink.add(jsonEncode(responseData));
      }
    }
    return responseData;
  }

  Future<Map<String, dynamic>> sendImage(
    String sender,
    String receiver,
    String messagew,
    String name,
    Uint8List image,
    DateTime timestamp,
    String authorization,
    String who,
    String type,
    String Token,
    XFile file,
  ) async {
    Map<String, dynamic> responseData = {};
    if (kIsWeb) {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      final bytes = await picked!.readAsBytes();
      var req = http.MultipartRequest(
        "POST",
        Uri.parse("${base_url2}/upload/image"),
      );
      req.headers.addAll({
        'ngrok-skip-browser-warning': 'true',
        'authorization': 'Bearer $authorization',
      });
      req.fields.addAll({
        "sender": sender,
        "receiver": receiver,
        "messagew": "",
        "name": name,
        "imagew": "", // ✅ safe text
        "type": type,
        "who": who,
      });

      if (kIsWeb) {
        final bytes = await file!.readAsBytes();
        req.files.add(
          await http.MultipartFile.fromBytes(
            "image",
            bytes,
            filename: file!.name,
            contentType: MediaType("audio", "webm"),
          ),
        );
      } else {
        req.files.add(await http.MultipartFile.fromPath("image", file.path));
      }

      var res = await req.send();
      var body = await http.Response.fromStream(res);
      final responseData2 = jsonDecode(body.body);
    
      if (res.statusCode == 200 && responseData2["file_url"] != null) {
        // Step 2: Send metadata via WebSocket
        responseData = {
          "type": "image",
          "sender": sender,
          "receiver": receiver,
          "messagew": "", // empty since it's an image
          "name": name,
          "image": "",
          "timestamp": responseData2['created_at'],
          "who": who,
          "fileUrl": responseData2["file_url"], // ✅ URL from server
        };
        Token.isNotEmpty
            ? callCenter.notify(
          Token,
          "CHAT",
            { "peerId": receiver ,
            "senderId": sender,
            "peerNickname":name,
            "peerAvatar": base64Encode(image),
            "click_action": 'FLUTTER_NOTIFICATION_CLICK',
            },
            authorization,
          )
            : null;

        channel.sink.add(jsonEncode(responseData));
      }
    } else {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return {};
      var req = http.MultipartRequest(
        "POST",
        Uri.parse("${base_url2}/upload/image"),
      );
      req.headers.addAll({
        'ngrok-skip-browser-warning': 'true',
        'authorization': 'Bearer $authorization',
      });
      req.fields["sender"] = sender;
      req.fields["receiver"] = receiver;
      req.fields["messagew"] = messagew;
      req.fields["name"] = name;
      req.fields["imagew"] = "";
      req.fields["timestamp"] = timestamp
          .toIso8601String()
          .substring(0, 19)
          .replaceFirst('T', ' ');
      req.fields["type"] = type;
      req.fields["who"] = who;
      req.files.add(await http.MultipartFile.fromPath("image", picked.path));
      var res = await req.send();
      var body = await http.Response.fromStream(res);
      final responseData2 = jsonDecode(body.body);
      if (res.statusCode == 200 && responseData["file_url"] != null) {
        // Step 2: Send metadata via WebSocket
        responseData = {
          "type": "image",
          "sender": sender,
          "receiver": receiver,
          "messagew": "", // empty since it's an image
          "name": name,
          "image": image,
          "timestamp": responseData2['created_at'],
          "who": who,
          "fileUrl": responseData2["file_url"], // ✅ URL from server
        };
        Token.isNotEmpty
            ? callCenter.notify(
          Token,
          "CHAT",
            { "peerId": receiver ,
            "senderId": sender,
            "peerNickname":name,
            "peerAvatar": base64Encode(image),
            "click_action": 'FLUTTER_NOTIFICATION_CLICK',
            },
            authorization,
          )
            : null;

        channel.sink.add(jsonEncode(responseData));
      }
    }

    return responseData;
  }

  Future<void> sendVoice() async {
    bool allowed = await requestPermissions();
    if (!allowed) {
      customSnackBar(
        "Permission Error",
        "Please allow voice permission and try again",
        Palette.error,
      );
      return;
    }
    if (kIsWeb) {
      // --- Web recording (record_web plugin) ---
      if (await _record.hasPermission()) {
        await _record.start(
          RecordConfig(encoder: AudioEncoder.opus, sampleRate: 48000),
          path: '',
        );
      }
    } else {
      final dir = await getTemporaryDirectory();
      final filePath =
          '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
      if (await _record.hasPermission()) {
        await _record.start(
          RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: filePath,
        );
      } else {}
    }
  }

  void disconnect() {
    channel.sink.close();
  }
}
