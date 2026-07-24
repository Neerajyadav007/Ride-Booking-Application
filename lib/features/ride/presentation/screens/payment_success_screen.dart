import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../providers/ride_provider.dart';
import 'rating_sheet.dart';

/// Screen for processing and confirming simulated payment (PRD §14.17)
class PaymentSuccessScreen extends ConsumerStatefulWidget {
  const PaymentSuccessScreen({super.key});

  @override
  ConsumerState<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends ConsumerState<PaymentSuccessScreen> {
  bool _isProcessing = false;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    // Start processing automatically when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _processPayment();
    });
  }

  Future<void> _processPayment() async {
    setState(() {
      _isProcessing = true;
    });
    
    final success = await ref.read(rideViewModelProvider.notifier).processPayment();
    
    if (mounted) {
      setState(() {
        _isProcessing = false;
        _isSuccess = success;
      });
    }
  }

  void _showRatingSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const RatingSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rideViewModelProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (state.currentRide == null) return const Scaffold();
    
    final ride = state.currentRide!;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              
              if (_isProcessing) ...[
                const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  'Processing ${ride.paymentMethod} Payment...',
                  style: AppTypography.title.copyWith(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
              ] else if (_isSuccess) ...[
                // Success Animation / Icon
                Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check_circle_rounded, color: AppColors.success, size: 72),
                  ),
                ),
                const SizedBox(height: AppSpacing.space6),
                
                Text(
                  'Payment Successful',
                  style: AppTypography.title.copyWith(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.space3),
                Text(
                  '₹${ride.fare} paid via ${ride.paymentMethod}',
                  style: AppTypography.bodyLarge.copyWith(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  'Transaction ID: TXN${DateTime.now().millisecondsSinceEpoch}',
                  style: AppTypography.caption.copyWith(
                    color: isDark ? AppColors.textDisabledDark : AppColors.textDisabledLight,
                  ),
                  textAlign: TextAlign.center,
                ),
              ] else if (state.errorMessage != null) ...[
                Icon(Icons.error_outline_rounded, color: AppColors.error, size: 72),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  'Payment Failed',
                  style: AppTypography.title.copyWith(color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  state.errorMessage!,
                  style: AppTypography.bodyMedium.copyWith(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.space4),
                ElevatedButton(
                  onPressed: _processPayment,
                  child: const Text('Retry'),
                ),
              ],
              
              const Spacer(),
              
              if (_isSuccess)
                ElevatedButton(
                  onPressed: _showRatingSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: Text('Rate your driver', style: AppTypography.button),
                ),
                
              const SizedBox(height: AppSpacing.space4),
            ],
          ),
        ),
      ),
    );
  }
}
