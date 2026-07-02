import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/navigation/app_navigation.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/db/lock/config/gemini_config.dart';
import 'package:nimazapp/db/lock/providers/lock_providers.dart';
import 'package:nimazapp/db/lock/services/prayer_verification_exception.dart';
import 'package:nimazapp/db/lock/utils/image_verify_utils.dart';

class VerifyPrayerScreen extends ConsumerStatefulWidget {
  const VerifyPrayerScreen({super.key});

  @override
  ConsumerState<VerifyPrayerScreen> createState() => _VerifyPrayerScreenState();
}

class _VerifyPrayerScreenState extends ConsumerState<VerifyPrayerScreen> {
  Uint8List? _preview;
  String? _mime;
  bool _submitting = false;

  Future<void> _pick(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: source,
        imageQuality: 72,
        maxWidth: 1280,
        maxHeight: 1280,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      ensureImageSizeForVerification(bytes);
      if (!mounted) return;
      setState(() {
        _preview = bytes;
        _mime = normalizeImageMimeType(file.mimeType);
      });
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        message: friendlyVerificationError(e),
        type: AppSnackBarType.error,
      );
    }
  }

  Future<void> _submit() async {
    if (_preview == null) {
      AppSnackBar.show(
        context,
        message: 'Add a photo first',
        type: AppSnackBarType.info,
      );
      return;
    }

    if (!GeminiConfig.isConfigured) {
      AppSnackBar.show(
        context,
        message: 'Add GEMINI_API_KEY to .env and restart the app.',
        type: AppSnackBarType.error,
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await ref.read(appLockProvider.notifier).verifyWithImage(
            bytes: _preview!,
            mimeType: _mime ?? 'image/jpeg',
          );
      if (!mounted) return;
      if (result.approved) {
        navigateToHomeFrom(context);
        if (!mounted) return;
        AppSnackBar.show(
          context,
          message: result.usedFallback
              ? 'Prayer accepted — apps unlocked (AI was offline)'
              : 'Prayer verified — apps unlocked',
          type: AppSnackBarType.success,
        );
      } else {
        AppSnackBar.show(
          context,
          message: result.reason,
          type: AppSnackBarType.info,
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: friendlyVerificationError(e),
          type: AppSnackBarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final lock = ref.watch(appLockProvider);
    final window = ref.watch(prayerLockWindowProvider);
    final prayer =
        lock.activePrayerName ?? window.currentPrayer?.apiKey ?? 'Prayer';
    final geminiReady = GeminiConfig.isConfigured;

    return SubPageScaffold(
      title: 'Verify $prayer',
      subtitle:
          'Share a photo of your prayer space or salah. AI checks gently — no strict pose.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!geminiReady)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: sl.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: sl.borderColor),
              ),
              child: Text(
                'GEMINI_API_KEY missing in .env — add your key and fully restart the app.',
                style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
              ),
            ),
          if (_preview != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(_preview!, height: 220, fit: BoxFit.cover),
            )
          else
            Container(
              height: 180,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sl.shimmerBase,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: sl.borderColor),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_camera_outlined, size: 48, color: sl.textSecondary),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Prayer mat, musallah, or you in salah',
                    style: AppTextStyles.caption(isDark: sl.isDark),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _submitting ? null : () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _submitting ? null : () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: _submitting ? 'Analyzing…' : 'Verify & unlock apps',
            onPressed: _submitting || !geminiReady ? null : _submit,
          ),
          if (lock.error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              lock.error is String
                  ? lock.error! as String
                  : friendlyVerificationError(lock.error!),
              style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
            ),
          ],
          if (kIsWeb) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Photo verification needs the Android/iOS app with GEMINI_API_KEY in .env.',
              style: AppTextStyles.caption(isDark: sl.isDark, color: sl.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
