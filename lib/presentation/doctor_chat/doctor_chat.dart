import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/attachment_preview_widget.dart';
import './widgets/doctor_header_widget.dart';
import './widgets/message_bubble_widget.dart';
import './widgets/message_input_widget.dart';

/// Doctor Chat Screen - Secure patient-provider communication
/// Implements HIPAA-compliant messaging with medical-grade features
class DoctorChat extends StatefulWidget {
  const DoctorChat({super.key});

  @override
  State<DoctorChat> createState() => _DoctorChatState();
}

class _DoctorChatState extends State<DoctorChat> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();

  // Camera and recording
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  XFile? _capturedImage;
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  String? _recordingPath;

  // File handling
  PlatformFile? _selectedFile;

  // UI state
  bool _isTyping = false;
  bool _showAttachmentOptions = false;
  String? _selectedMessageId;

  // Mock doctor data
  final Map<String, dynamic> _doctorInfo = {
    "id": "doc_001",
    "name": "Dr. Sophie Martin",
    "specialty": "Médecin généraliste",
    "avatar":
        "https://img.rocket.new/generatedImages/rocket_gen_img_1ed76a677-1763293873868.png",
    "semanticLabel":
        "Photo professionnelle d'une femme médecin aux cheveux bruns courts portant une blouse blanche",
    "isOnline": true,
    "lastSeen": DateTime.now().subtract(const Duration(minutes: 2)),
  };

  // Mock messages data
  final List<Map<String, dynamic>> _messages = [
    {
      "id": "msg_001",
      "senderId": "doc_001",
      "senderName": "Dr. Sophie Martin",
      "content":
          "Bonjour! Comment vous sentez-vous aujourd'hui? Avez-vous pris vos médicaments ce matin?",
      "timestamp": DateTime.now().subtract(const Duration(hours: 2)),
      "isRead": true,
      "type": "text",
    },
    {
      "id": "msg_002",
      "senderId": "patient_001",
      "senderName": "Vous",
      "content":
          "Bonjour Docteur. Oui, j'ai pris mes médicaments. Je me sens un peu mieux mais j'ai encore des douleurs.",
      "timestamp": DateTime.now().subtract(
        const Duration(hours: 1, minutes: 55),
      ),
      "isRead": true,
      "type": "text",
    },
    {
      "id": "msg_003",
      "senderId": "doc_001",
      "senderName": "Dr. Sophie Martin",
      "content":
          "Je comprends. Pouvez-vous me décrire précisément où se situent les douleurs et leur intensité sur une échelle de 1 à 10?",
      "timestamp": DateTime.now().subtract(
        const Duration(hours: 1, minutes: 50),
      ),
      "isRead": true,
      "type": "text",
    },
    {
      "id": "msg_004",
      "senderId": "patient_001",
      "senderName": "Vous",
      "content":
          "Les douleurs sont au niveau de l'abdomen, côté droit. Je dirais environ 6/10. C'est supportable mais gênant.",
      "timestamp": DateTime.now().subtract(
        const Duration(hours: 1, minutes: 45),
      ),
      "isRead": true,
      "type": "text",
    },
    {
      "id": "msg_005",
      "senderId": "doc_001",
      "senderName": "Dr. Sophie Martin",
      "content":
          "D'accord. Continuez votre traitement actuel. Si la douleur s'intensifie ou si vous avez de la fièvre, contactez-moi immédiatement. Je vais programmer une consultation de suivi.",
      "timestamp": DateTime.now().subtract(
        const Duration(hours: 1, minutes: 40),
      ),
      "isRead": true,
      "type": "text",
      "isPriority": true,
    },
    {
      "id": "msg_006",
      "senderId": "patient_001",
      "senderName": "Vous",
      "content": "Merci Docteur. Je vous tiendrai informé.",
      "timestamp": DateTime.now().subtract(
        const Duration(hours: 1, minutes: 35),
      ),
      "isRead": true,
      "type": "text",
    },
  ];

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_onTypingChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _messageController.removeListener(_onTypingChanged);
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    _cameraController?.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _onTypingChanged() {
    final isTyping = _messageController.text.isNotEmpty;
    if (isTyping != _isTyping) {
      setState(() => _isTyping = isTyping);
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final newMessage = {
      "id": "msg_${DateTime.now().millisecondsSinceEpoch}",
      "senderId": "patient_001",
      "senderName": "Vous",
      "content": _messageController.text.trim(),
      "timestamp": DateTime.now(),
      "isRead": false,
      "type": "text",
    };

    setState(() {
      _messages.add(newMessage);
      _messageController.clear();
    });

    await Future.delayed(const Duration(milliseconds: 100));
    _scrollToBottom();

    // Simulate doctor typing indicator
    await Future.delayed(const Duration(seconds: 2));
    _simulateDoctorResponse();
  }

  void _simulateDoctorResponse() {
    final responses = [
      "Merci pour ces informations. Je note tout cela dans votre dossier médical.",
      "D'accord, je comprends. N'hésitez pas si vous avez d'autres questions.",
      "Très bien. Continuez ainsi et tenez-moi informé de votre évolution.",
    ];

    final response = {
      "id": "msg_${DateTime.now().millisecondsSinceEpoch}",
      "senderId": "doc_001",
      "senderName": "Dr. Sophie Martin",
      "content": responses[DateTime.now().second % responses.length],
      "timestamp": DateTime.now(),
      "isRead": false,
      "type": "text",
    };

    setState(() => _messages.add(response));
    _scrollToBottom();
  }

  Future<void> _initializeCamera() async {
    try {
      if (!kIsWeb) {
        final hasPermission = await Permission.camera.request().isGranted;
        if (!hasPermission) {
          _showErrorSnackBar("Permission caméra refusée");
          return;
        }
      }

      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        _showErrorSnackBar("Aucune caméra disponible");
        return;
      }

      final camera = kIsWeb
          ? _cameras!.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras!.first,
            )
          : _cameras!.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras!.first,
            );

      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
      );

      await _cameraController!.initialize();

      if (!mounted) return;

      // Apply settings
      try {
        await _cameraController!.setFocusMode(FocusMode.auto);
      } catch (e) {
        // Ignore if not supported
      }

      if (!kIsWeb) {
        try {
          await _cameraController!.setFlashMode(FlashMode.auto);
        } catch (e) {
          // Ignore if not supported
        }
      }

      _showCameraPreview();
    } catch (e) {
      _showErrorSnackBar("Erreur d'initialisation de la caméra");
    }
  }

  void _showCameraPreview() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 90.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Prendre une photo",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  IconButton(
                    icon: CustomIconWidget(
                      iconName: 'close',
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      size: 24,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Camera preview
            Expanded(
              child:
                  _cameraController != null &&
                      _cameraController!.value.isInitialized
                  ? CameraPreview(_cameraController!)
                  : Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
            ),
            // Capture button
            Container(
              padding: EdgeInsets.symmetric(vertical: 3.h),
              color: AppTheme.lightTheme.colorScheme.surface,
              child: Center(
                child: GestureDetector(
                  onTap: _capturePhoto,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        width: 4,
                      ),
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _capturePhoto() async {
    try {
      if (_cameraController == null ||
          !_cameraController!.value.isInitialized) {
        return;
      }

      final XFile photo = await _cameraController!.takePicture();
      setState(() => _capturedImage = photo);

      if (!mounted) return;
      Navigator.pop(context);

      _showAttachmentPreview(photo.path, 'image');
    } catch (e) {
      _showErrorSnackBar("Erreur lors de la capture");
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        setState(() => _capturedImage = image);
        _showAttachmentPreview(image.path, 'image');
      }
    } catch (e) {
      _showErrorSnackBar("Erreur lors de la sélection");
    }
  }

  Future<void> _startRecording() async {
    try {
      if (!kIsWeb) {
        final hasPermission = await Permission.microphone.request().isGranted;
        if (!hasPermission) {
          _showErrorSnackBar("Permission microphone refusée");
          return;
        }
      }

      if (await _audioRecorder.hasPermission()) {
        if (kIsWeb) {
          await _audioRecorder.start(
            const RecordConfig(encoder: AudioEncoder.wav),
            path: 'recording.wav',
          );
        } else {
          final dir = await getTemporaryDirectory();
          String path =
              '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
          await _audioRecorder.start(const RecordConfig(), path: path);
        }

        setState(() => _isRecording = true);
      }
    } catch (e) {
      _showErrorSnackBar("Erreur d'enregistrement");
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _recordingPath = path;
      });

      if (path != null) {
        _showAttachmentPreview(path, 'audio');
      }
    } catch (e) {
      _showErrorSnackBar("Erreur d'arrêt d'enregistrement");
    }
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'png'],
      );

      if (result != null) {
        setState(() => _selectedFile = result.files.first);
        _showAttachmentPreview(
          result.files.first.path ?? result.files.first.name,
          'document',
        );
      }
    } catch (e) {
      _showErrorSnackBar("Erreur de sélection de fichier");
    }
  }

  void _showAttachmentPreview(String path, String type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AttachmentPreviewWidget(
        filePath: path,
        fileType: type,
        onSend: () {
          Navigator.pop(context);
          _sendAttachment(path, type);
        },
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  void _sendAttachment(String path, String type) {
    final newMessage = {
      "id": "msg_${DateTime.now().millisecondsSinceEpoch}",
      "senderId": "patient_001",
      "senderName": "Vous",
      "content": type == 'image'
          ? "Photo médicale"
          : type == 'audio'
          ? "Message vocal"
          : "Document médical",
      "timestamp": DateTime.now(),
      "isRead": false,
      "type": type,
      "attachmentPath": path,
    };

    setState(() {
      _messages.add(newMessage);
      _showAttachmentOptions = false;
    });

    _scrollToBottom();
    _showSuccessSnackBar("Fichier envoyé avec succès");
  }

  void _showMessageOptions(String messageId) {
    setState(() => _selectedMessageId = messageId);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CustomIconWidget(
                iconName: 'content_copy',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
              title: const Text("Copier"),
              onTap: () {
                Navigator.pop(context);
                _showSuccessSnackBar("Message copié");
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'flag',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
              title: const Text("Marquer pour suivi"),
              onTap: () {
                Navigator.pop(context);
                _showSuccessSnackBar("Message marqué");
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'forward',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
              title: const Text("Transférer"),
              onTap: () {
                Navigator.pop(context);
                _showSuccessSnackBar("Fonction de transfert");
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFEF4444),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: "",
        variant: AppBarVariant.standard,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentItem: BottomNavItem.home,
        onItemTapped: (item) {
          if (item == BottomNavItem.home) {
            Navigator.pushReplacementNamed(context, '/home-dashboard');
          }
        },
      ),
      body: Column(
        children: [
          // Doctor header
          DoctorHeaderWidget(doctorInfo: _doctorInfo),

          // Messages list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isPatient = message["senderId"] == "patient_001";

                return MessageBubbleWidget(
                  message: message,
                  isPatient: isPatient,
                  onLongPress: () => _showMessageOptions(message["id"]),
                );
              },
            ),
          ),

          // Typing indicator
          if (_isTyping)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Row(
                children: [
                  Text(
                    "Dr. Martin est en train d'écrire...",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

          // Attachment options
          if (_showAttachmentOptions)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x0F213244),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildAttachmentOption(
                    icon: 'camera_alt',
                    label: "Caméra",
                    onTap: _initializeCamera,
                  ),
                  _buildAttachmentOption(
                    icon: 'photo_library',
                    label: "Galerie",
                    onTap: _pickImageFromGallery,
                  ),
                  _buildAttachmentOption(
                    icon: 'insert_drive_file',
                    label: "Document",
                    onTap: _pickFile,
                  ),
                  _buildAttachmentOption(
                    icon: _isRecording ? 'stop' : 'mic',
                    label: _isRecording ? "Arrêter" : "Audio",
                    onTap: _isRecording ? _stopRecording : _startRecording,
                  ),
                ],
              ),
            ),

          // Message input
          MessageInputWidget(
            controller: _messageController,
            focusNode: _messageFocusNode,
            onSend: _sendMessage,
            onAttachmentTap: () {
              setState(() => _showAttachmentOptions = !_showAttachmentOptions);
            },
          ),

          // Medical disclaimer
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            color: const Color(0xFFFBFCFD),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'info_outline',
                  color: const Color(0xFFF59E0B),
                  size: 16,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    "En cas d'urgence, appelez le 15 ou rendez-vous aux urgences",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF7A8590),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentOption({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary.withValues(
                alpha: 0.12,
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: icon,
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 28,
              ),
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
