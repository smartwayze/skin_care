import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:skin_care/services/model_service.dart';
import 'package:skin_care/state/app_state.dart';
import 'package:skin_care/services/notification_service.dart';

// ============================================================================
// Main Screen
// ============================================================================
class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  // State variables
  File? _image;
  bool _isAnalyzing = false;
  PredictionResult? _result;
  List<_CosmeticRec> _cosmetics = [];
  String? _errorMsg;
  bool _isWrongImage = false;
  bool _isHealthySkin = false;

  final ImagePicker _picker = ImagePicker();

  // ==========================================================================
  // Image Picking
  // ==========================================================================
  Future<void> _pickFromCamera() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    if (status.isGranted) {
      _pickImage(ImageSource.camera);
    } else if (status.isPermanentlyDenied) {
      _showPermissionDialog();
    } else {
      _showSnack('Camera permission denied.');
    }
  }

  Future<void> _pickFromGallery() => _pickImage(ImageSource.gallery);

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (picked == null) return;
      setState(() {
        _image = File(picked.path);
        _result = null;
        _cosmetics = [];
        _errorMsg = null;
        _isWrongImage = false;
        _isHealthySkin = false;
      });
      _analyzeImage();
    } catch (e) {
      _showSnack('Could not pick image: $e');
    }
  }

  // ==========================================================================
  // Analysis Logic
  // ==========================================================================
  Future<void> _analyzeImage() async {
    if (_image == null) return;
    setState(() {
      _isAnalyzing = true;  // ← yeh bhi missing tha
      _errorMsg = null;
    });

    try {
      // Load model
      final ready = await ModelService.instance.waitUntilReady();
      if (!ready) throw Exception(ModelService.instance.loadError ?? 'Model failed to load');

      // Predict
      final bytes = await _image!.readAsBytes();
      final result = await ModelService.instance.predict(bytes);

      // Save to history
      final appState = Provider.of<AppState>(context, listen: false);
      final historyEntry = HistoryEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        label: result.label,
        confidence: result.confidence,
        isMalignant: result.isMalignant,
        probs: result.probs,
        date: DateTime.now(),
        imagePath: _image!.path,
      );
      await appState.addEntry(historyEntry);

      // Get cosmetic recommendations
      final recs = ModelService.instance
          .getCosmetics(result.classIndex)
          .map((r) => _CosmeticRec(r.productName, r.brand, r.category))
          .toList();

      // ✅ Label pehle save karo
      final detectedLabel = result.label;

      setState(() {
        _result = result;
        _cosmetics = recs;
        _isAnalyzing = false;
      });

      // ✅ Yahan — try block ke ANDAR, setState ke BAAD
      try {
        await NotificationService.instance.showScanResultTip(
          diseaseLabel: detectedLabel,
        );
        await NotificationService.instance.scheduleDailyTip(
          diseaseLabel: detectedLabel,
          hour: 9,
          minute: 0,
        );
      } catch (e) {
        debugPrint('⚠️ Notification skipped: $e');
      }

    } on NotSkinImageException {
      setState(() {
        _isAnalyzing = false;
        _isWrongImage = true;
      });
    } on HealthySkinException {
      setState(() {
        _isAnalyzing = false;
        _isHealthySkin = true;
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _errorMsg = 'Analysis failed: $e';
      });
    }
  }

  // ==========================================================================
  // UI Helpers
  // ==========================================================================
  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Camera Permission'),
        content: const Text('Camera access permanently denied. Please enable in settings.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () { Navigator.pop(context); openAppSettings(); }, child: const Text('Open Settings')),
        ],
      ),
    );
  }

  void _showSourcePicker() {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 16), decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2))),
              Text('Select image source', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ListTile(
                leading: _iconBox(Icons.camera_alt_rounded, cs.primaryContainer, cs.onPrimaryContainer),
                title: const Text('Take a Photo', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Use your camera'),
                onTap: () { Navigator.pop(context); _pickFromCamera(); },
              ),
              ListTile(
                leading: _iconBox(Icons.photo_library_rounded, cs.secondaryContainer, cs.onSecondaryContainer),
                title: const Text('Choose from Gallery', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Pick an existing photo'),
                onTap: () { Navigator.pop(context); _pickFromGallery(); },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon, Color bg, Color fg) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
    child: Icon(icon, color: fg),
  );

  // ==========================================================================
  // Build Method
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text('Skin Analysis', style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image picker area
            _buildImagePicker(cs, tt),
            const SizedBox(height: 14),

            // Action buttons
            _buildActionButtons(cs),
            const SizedBox(height: 20),

            // Status and results
            _buildStatusArea(cs, tt),
            if (_errorMsg != null) _buildErrorCard(cs),
            if (_isWrongImage) _WrongImageCard(onRetry: _showSourcePicker),
            if (_isHealthySkin) _HealthySkinCard(onRetry: _showSourcePicker),
            if (_result != null) _ResultCard(result: _result!, cosmetics: _cosmetics),

            // Tips (only when nothing is happening)
            if (_result == null && _errorMsg == null) _buildTipsSection(tt, cs),

            const SizedBox(height: 20),
            _buildDisclaimer(cs, tt),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Sub-builders for clarity
  Widget _buildImagePicker(ColorScheme cs, TextTheme tt) {
    return GestureDetector(
      onTap: _showSourcePicker,
      child: Container(
        width: double.infinity,
        height: 240,
        decoration: BoxDecoration(
          color: _image == null ? cs.surfaceContainerLow : null,
          borderRadius: BorderRadius.circular(20),
          border: _image == null ? Border.all(color: cs.primary.withOpacity(0.4), width: 1.5) : null,
        ),
        child: _image == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(18)),
              child: Icon(Icons.add_photo_alternate_rounded, color: cs.onPrimaryContainer, size: 34),
            ),
            const SizedBox(height: 14),
            Text('Tap to add a photo', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Camera or gallery', style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(_image!, fit: BoxFit.cover),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: _showSourcePicker,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(ColorScheme cs) {
    return Row(
      children: [
        Expanded(
          child: _SourceBtn(
            icon: Icons.camera_alt_rounded,
            label: 'Camera',
            bg: cs.primaryContainer,
            fg: cs.onPrimaryContainer,
            onTap: _pickFromCamera,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SourceBtn(
            icon: Icons.photo_library_rounded,
            label: 'Gallery',
            bg: cs.secondaryContainer,
            fg: cs.onSecondaryContainer,
            onTap: _pickFromGallery,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusArea(ColorScheme cs, TextTheme tt) {
    if (_image == null) return const SizedBox.shrink();
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _isAnalyzing
          ? Container(
        key: const ValueKey('analyzing'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(14)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: cs.onPrimaryContainer, strokeWidth: 2.5)),
            const SizedBox(width: 12),
            Text('Analyzing skin...', style: tt.labelLarge?.copyWith(color: cs.onPrimaryContainer, fontWeight: FontWeight.w600)),
          ],
        ),
      )
          : (_result != null
          ? SizedBox(
        key: const ValueKey('retry'),
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: _analyzeImage,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Re-analyze'),
        ),
      )
          : const SizedBox.shrink(key: ValueKey('empty'))),
    );
  }

  Widget _buildErrorCard(ColorScheme cs) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cs.errorContainer, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: cs.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(child: Text(_errorMsg!, style: TextStyle(color: cs.onErrorContainer))),
        ],
      ),
    );
  }

  Widget _buildTipsSection(TextTheme tt, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28),
        Text('Tips for best results', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...[
          (Icons.wb_sunny_rounded, 'Good lighting', 'Use natural light or a bright room'),
          (Icons.center_focus_strong_rounded, 'Clear focus', 'Hold camera steady and close to the skin'),
          (Icons.face_rounded, 'Clean skin', 'Remove makeup before scanning'),
          (Icons.straighten_rounded, 'Single lesion', 'Focus on one area at a time'),
        ].map((t) => _TipTile(icon: t.$1, title: t.$2, subtitle: t.$3)),
      ],
    );
  }

  Widget _buildDisclaimer(ColorScheme cs, TextTheme tt) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline.withOpacity(0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: cs.onSurfaceVariant, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'For informational purposes only. Always consult a qualified dermatologist for diagnosis and treatment.',
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Helper Models
// ============================================================================
class _CosmeticRec {
  final String productName;
  final String brand;
  final String category;
  const _CosmeticRec(this.productName, this.brand, this.category);
}

// ============================================================================
// Reusable Widgets
// ============================================================================
class _SourceBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg, fg;
  final VoidCallback onTap;
  const _SourceBtn({required this.icon, required this.label, required this.bg, required this.fg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: 20),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _TipTile({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: cs.onPrimaryContainer, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                Text(subtitle, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WrongImageCard extends StatelessWidget {
  final VoidCallback onRetry;
  const _WrongImageCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outline.withOpacity(0.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: cs.errorContainer, borderRadius: BorderRadius.circular(20)),
            child: Icon(Icons.hide_image_rounded, color: cs.onErrorContainer, size: 36),
          ),
          const SizedBox(height: 16),
          Text('No Skin Detected', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'The image does not appear to contain skin.\nPlease take a clear photo of the affected skin area.',
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.55),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cs.primaryContainer.withOpacity(0.4), borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('For best results:', style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: cs.primary)),
                const SizedBox(height: 8),
                ..._tipsList(cs, tt),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.add_photo_alternate_rounded),
              label: const Text('Try Another Photo'),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _tipsList(ColorScheme cs, TextTheme tt) {
    const items = [
      (Icons.crop_free_rounded, 'Fill the frame with skin'),
      (Icons.wb_sunny_rounded, 'Use good lighting'),
      (Icons.face_rounded, 'Focus on face, arm, or affected area'),
      (Icons.block_rounded, 'Avoid objects, clothes or backgrounds'),
    ];
    return items.map((t) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Icon(t.$1, size: 16, color: cs.primary.withOpacity(0.8)),
        const SizedBox(width: 8),
        Expanded(child: Text(t.$2, style: tt.bodySmall?.copyWith(color: cs.onSurface))),
      ]),
    )).toList();
  }
}

class _HealthySkinCard extends StatelessWidget {
  final VoidCallback onRetry;
  const _HealthySkinCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    const green = Color(0xFF2E7D32);
    const greenBg = Color(0xFFE8F5E9);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: greenBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: green.withOpacity(0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: green.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.verified_rounded, color: green, size: 40),
          ),
          const SizedBox(height: 16),
          Text('Skin Looks Healthy!', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: green)),
          const SizedBox(height: 8),
          Text(
            'No significant skin condition was detected in this image. Your skin appears to be in good health.',
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.55),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: green.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Maintain healthy skin:', style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: green)),
                const SizedBox(height: 8),
                ..._healthyTipsList(cs, tt, green),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.add_photo_alternate_rounded),
              label: const Text('Analyze a Different Area'),
              style: OutlinedButton.styleFrom(foregroundColor: green),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _healthyTipsList(ColorScheme cs, TextTheme tt, Color green) {
    const items = [
      (Icons.wb_sunny_rounded, 'Apply sunscreen daily (SPF 30+)'),
      (Icons.water_drop_rounded, 'Stay hydrated — drink 8 glasses of water'),
      (Icons.nightlight_round, 'Follow a consistent skincare routine'),
      (Icons.calendar_today_rounded, 'Get annual skin checkups'),
    ];
    return items.map((t) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Icon(t.$1, size: 16, color: green.withOpacity(0.8)),
        const SizedBox(width: 8),
        Expanded(child: Text(t.$2, style: tt.bodySmall?.copyWith(color: cs.onSurface))),
      ]),
    )).toList();
  }
}

class _ResultCard extends StatelessWidget {
  final PredictionResult result;
  final List<_CosmeticRec> cosmetics;
  const _ResultCard({required this.result, required this.cosmetics});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isMalignant = result.isMalignant;
    final color = isMalignant ? const Color(0xFFC62828) : const Color(0xFF1B5E20);
    const bgColor = Color(0xFFFFFFFF);
    const onBg = Color(0xFF212121);
    const subText = Color(0xFF616161);
    final icon = isMalignant ? Icons.warning_rounded : Icons.check_circle_rounded;

    final description = isMalignant
        ? 'The lesion shows characteristics that may indicate a malignant condition. Please consult a dermatologist immediately.'
        : 'The detected condition is generally considered benign or manageable. Monitor any changes and consult a dermatologist if symptoms worsen.';
    final precaution = isMalignant
        ? 'Seek immediate medical attention. A biopsy may be required. Early detection is critical for effective treatment.'
        : 'Monitor the area using the ABCDE rule (Asymmetry, Border, Colour, Diameter, Evolution). Annual skin check is recommended.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ANALYSIS RESULT', style: tt.labelSmall?.copyWith(color: subText, letterSpacing: 0.8, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(result.label, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: color), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                    child: Text(result.confidencePercent, style: tt.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Malignant/Benign badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: color.withOpacity(0.10), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(isMalignant ? Icons.dangerous_rounded : Icons.verified_rounded, size: 14, color: color),
                    const SizedBox(width: 6),
                    Text(isMalignant ? 'Potentially Malignant' : 'Benign / Non-critical', style: tt.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFBDBDBD)),
              const SizedBox(height: 10),
              // Top 3 predictions
              Text('Top Predictions', style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: onBg)),
              const SizedBox(height: 10),
              ..._topThreePredictions(result, color, subText, tt),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFBDBDBD)),
              const SizedBox(height: 10),
              // Description
              Text('What this means', style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: onBg)),
              const SizedBox(height: 6),
              Text(description, style: tt.bodyMedium?.copyWith(color: subText, height: 1.55)),
              const SizedBox(height: 14),
              // Precaution
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.medical_services_outlined, color: color, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Recommended Action', style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: color)),
                          const SizedBox(height: 4),
                          Text(precaution, style: tt.bodySmall?.copyWith(color: subText, height: 1.55)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Cosmetics section
        if (cosmetics.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Recommended Products', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...cosmetics.map((rec) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.spa_rounded, color: cs.onPrimaryContainer, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rec.brand, style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                      Text(rec.category, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: cs.onSurfaceVariant),
              ],
            ),
          )),
        ],
      ],
    );
  }

  List<Widget> _topThreePredictions(PredictionResult result, Color accent, Color subtextColor, TextTheme tt) {
    final indices = List.generate(result.probs.length, (i) => i)
      ..sort((a, b) => result.probs[b].compareTo(result.probs[a]));
    final top3 = indices.take(3).toList();

    return top3.map((i) {
      final label = PredictionResult.humanLabels[i] ?? 'Class $i';
      final val = result.probs[i];
      final isTop = i == result.classIndex;
      final barColor = isTop ? accent : const Color(0xFF9E9E9E);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Text(label,
                  style: tt.labelSmall?.copyWith(
                    color: isTop ? accent : subtextColor,
                    fontWeight: isTop ? FontWeight.w700 : FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 7,
                  backgroundColor: const Color(0xFFE0E0E0),
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 44,
              child: Text('${(val * 100).toStringAsFixed(1)}%',
                  textAlign: TextAlign.right,
                  style: tt.labelSmall?.copyWith(
                    color: isTop ? accent : subtextColor,
                    fontWeight: FontWeight.w700,
                  )),
            ),
          ],
        ),
      );
    }).toList();
  }
}