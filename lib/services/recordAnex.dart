import 'dart:async';
import 'dart:io' show File; // only for mobile/desktop
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import 'package:image_picker/image_picker.dart'; // for XFile

class AudioRecorderWidget extends StatefulWidget {
  final Function(dynamic file) onSend; 
  // On mobile -> File, on web -> XFile/Uint8List

  const AudioRecorderWidget({super.key, required this.onSend});

  @override
  State<AudioRecorderWidget> createState() => _AudioRecorderWidgetState();
}

class _AudioRecorderWidgetState extends State<AudioRecorderWidget> {
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();

  File? _audioFile;       // for mobile
  XFile? _webAudioFile;   // for web
  bool _isRecording = false;
  String _recordDuration = "00:00";
  Timer? _timer;

  Future<void> _startRecording() async {
    if (await _recorder.hasPermission()) {
      if (kIsWeb) {
        await _recorder.start(
          RecordConfig(encoder: AudioEncoder.opus, sampleRate: 48000),
          path: '', // ignored on web
        );
      } else {
        final dir = await getTemporaryDirectory();
        final path ="${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a";
        await _recorder.start(
          RecordConfig(
              encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
          path: path,
        );
      }

      setState(() {
        _isRecording = true;
        _recordDuration = "00:00";
      });

      int seconds = 0;
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        seconds++;
        final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
        final secs = (seconds % 60).toString().padLeft(2, '0');
        setState(() {
          _recordDuration = "$minutes:$secs";
        });
      });
    }
  }

Future<void> _stopRecording() async {
  final result = await _recorder.stop();
  _timer?.cancel();

  if (result != null) {
    if (kIsWeb) {
      // On web, result is a blob URL (String), not bytes
      setState(() {
        _webAudioFile = XFile(
          result, // the blob URL
          mimeType: "audio/webm",
          name: "recording_${DateTime.now().millisecondsSinceEpoch}.webm",
        );
        _isRecording = false;
      });
    } else {
      // On Android/iOS/Desktop, result is a file path
      setState(() {
        _audioFile = File(result);
        _isRecording = false;
      });
    }
  }
}

  Future<void> _playRecording() async {
    if (!kIsWeb && _audioFile != null) {
      await _player.setFilePath(_audioFile!.path);
      _player.play();
    } else if (kIsWeb && _webAudioFile != null) {
      await _player.setUrl(Uri.dataFromBytes(await _webAudioFile!.readAsBytes(),
              mimeType: "audio/webm")
          .toString());
      _player.play();
    }
  }

  void _reRecord() {
    setState(() {
      _audioFile = null;
      _webAudioFile = null;
      _recordDuration = "00:00";
    });
    _startRecording();
  }

  void _send() {
    if (!kIsWeb && _audioFile != null) {
      widget.onSend(_audioFile!);
      setState(() {
        _audioFile = null;
      });
    } else if (kIsWeb && _webAudioFile != null) {
      widget.onSend(_webAudioFile!);
      setState(() {
        _webAudioFile = null;
      });
    }
  }

  @override
  void dispose() {
    _recorder.dispose();
    _player.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = kIsWeb ? _webAudioFile != null : _audioFile != null;

    return !hasFile
        ? Row(
            children: [
              if (_isRecording)
                Text(_recordDuration,
                    style: const TextStyle(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold)),
              IconButton(
                icon: Icon(_isRecording ? Icons.stop : Icons.mic,
                    color: Colors.deepPurple),
                onPressed: _isRecording ? _stopRecording : _startRecording,
              ),
            ],
          )
        : Row(
            children: [
              IconButton(
                icon: const Icon(Icons.play_circle, color: Colors.green),
                onPressed: _playRecording,
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.orange),
                onPressed: _reRecord,
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Colors.deepPurple),
                onPressed: _send,
              ),
            ],
          );
  }
}
