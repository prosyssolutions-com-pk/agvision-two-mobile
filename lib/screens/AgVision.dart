import 'dart:io';
import 'package:agvision_scanner/screens/history_screen.dart';
import 'package:agvision_scanner/screens/login_screen.dart';
import 'package:agvision_scanner/services/gemini_vision_service.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class AgVision extends StatefulWidget {
  const AgVision({super.key});

  @override
  State<AgVision> createState() => _AgVisionState();
}

class _AgVisionState extends State<AgVision> {
  CameraController? _cameraController;
  bool _isUploading = false;

  // Multi-tenant fields
  String? _organizationId;
  String _orgName = "Loading Packhouse...";
  String _destinationMarket =
      "Export"; // Toggle between 'Export' and 'Domestic'

  @override
  void initState() {
    super.initState();
    _initCamera();
    _loadOperatorTenant();
  }

  Future<void> _loadOperatorTenant() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final profile = await supabase
          .from('profiles')
          .select('organization_id, organizations(name)')
          .eq('id', user.id)
          .single();

      if (mounted) {
        setState(() {
          _organizationId = profile['organization_id'];
          _orgName = profile['organizations']?['name'] ?? 'Packhouse';
        });
      }
    } catch (e) {
      debugPrint("Tenant lookup error: $e");
      if (mounted) {
        setState(() {
          _orgName = "Packhouse (Unlinked)";
        });
      }
    }
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) return;

    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _handleLogout() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isReady =
        _cameraController != null && _cameraController!.value.isInitialized;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "AgVision Two",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              _orgName,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white, size: 26),
            tooltip: "View Scan History",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white, size: 24),
            tooltip: "Logout",
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: isReady
          ? Stack(
              children: [
                SizedBox.expand(child: CameraPreview(_cameraController!)),

                // Compact ChoiceChip Toggle at top of camera preview
                Positioned(
                  top: 14,
                  left: 16,
                  right: 16,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ChoiceChip(
                            label: const Text("Export"),
                            selected: _destinationMarket == "Export",
                            selectedColor: Colors.green,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: _destinationMarket == "Export"
                                  ? Colors.white
                                  : Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            side: BorderSide.none,
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _destinationMarket = "Export");
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text("Domestic"),
                            selected: _destinationMarket == "Domestic",
                            selectedColor: Colors.green,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: _destinationMarket == "Domestic"
                                  ? Colors.white
                                  : Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            side: BorderSide.none,
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _destinationMarket = "Domestic");
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (_isUploading)
                  Container(
                    color: Colors.black45,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 12),
                          Text(
                            "Uploading & Analyzing Produce...",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            )
          : const Center(child: CircularProgressIndicator(color: Colors.green)),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isUploading ? null : snapAndSavePhoto,
        backgroundColor: Colors.green,
        icon: const Icon(Icons.camera_alt, color: Colors.white),
        label: Text(
          _isUploading ? "Processing..." : "Scan Produce ($_destinationMarket)",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> snapAndSavePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    setState(() => _isUploading = true);

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null || _organizationId == null) {
        throw Exception("Operator organization profile not loaded.");
      }

      // 1. Capture photo
      XFile temporaryPhoto = await _cameraController!.takePicture();
      File imageFile = File(temporaryPhoto.path);

      // 2. UPLOAD FIRST (Compressed): Shrink photo so Supabase uploads in <1 second
      final compressedBytes = await FlutterImageCompress.compressWithFile(
        imageFile.absolute.path,
        minWidth: 640,
        minHeight: 640,
        quality: 75,
      );
      final finalBytes = compressedBytes ?? await imageFile.readAsBytes();

      String fileName =
          '$_organizationId/scan_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await supabase.storage
          .from('veg_fruit_scans')
          .uploadBinary(fileName, finalBytes);

      final String publicImageUrl = supabase.storage
          .from('veg_fruit_scans')
          .getPublicUrl(fileName);

      // 3. Insert initial multi-tenant record

      final insertedRow = await supabase
          .from('sorting_logs')
          .insert({
            'organization_id': _organizationId,
            'scanned_by': user.id,
            'produce_name': 'Analyzing...',
            'grade_rating': 'Grade B',
            'texture_score': 0.0,
            'destination_market': _destinationMarket,
            'photo_url': publicImageUrl,
          })
          .select()
          .single();
      final int rowId = insertedRow['id'];
      // 4. Analyze with Gemini Vision AI
      final aiResult = await GeminiVisionService.analyzeProduce(imageFile);
      final String produceName = aiResult['produce_name'] ?? 'Unknown';
      final String gradeRating = aiResult['grade_rating'] ?? 'Reject';
      final double textureScore = (aiResult['texture_score'] as num).toDouble();
      final String defectNotes =
          aiResult['defect_notes'] ?? 'AI quality verified';
      // 5. Update Supabase row with AI grade + defect_notes
      await supabase
          .from('sorting_logs')
          .update({
            'produce_name': produceName,
            'grade_rating': gradeRating,
            'texture_score': textureScore,
            'defect_notes': defectNotes,
          })
          .eq('id', rowId);
      // 6. Display result banner
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "AI Verified: $produceName ($gradeRating - $textureScore%) [$_destinationMarket]",
          ),
          backgroundColor: gradeRating == 'Grade A'
              ? Colors.green
              : (gradeRating == 'Grade B' ? Colors.orange : Colors.red),
        ),
      );
    } catch (errorDetails) {
      debugPrint("Pipeline Error: $errorDetails");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Photo saved, AI notice: $errorDetails"),
          backgroundColor: Colors.orange.shade800,
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }
}
