import 'package:flutter/material.dart';

import '../core/network/network_service.dart';
import '../core/theme/app_theme.dart';

/// Compact, theme-consistent banner showing offline, weak, or restored
/// internet status without altering screen layouts.
class NetworkStatusBanner extends StatelessWidget {
  const NetworkStatusBanner({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<NetworkQuality>(
      valueListenable: NetworkService.instance.statusNotifier,
      builder: (context, quality, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: NetworkService.instance.restoredNotifier,
          builder: (context, justRestored, _) {
            if (quality == NetworkQuality.online && !justRestored) {
              return const SizedBox.shrink();
            }

            final String message;
            final IconData icon;
            if (quality == NetworkQuality.offline) {
              message = NetworkService.noInternetMessage;
              icon = Icons.wifi_off_rounded;
            } else if (quality == NetworkQuality.weak) {
              message = NetworkService.weakNetworkMessage;
              icon = Icons.network_check_rounded;
            } else {
              message = NetworkService.restoredMessage;
              icon = Icons.wifi_rounded;
            }

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.navyBlue,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cyan, width: 1.1),
              ),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.cyan, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: AppTextStyles.smallText.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  if (quality != NetworkQuality.online && onRetry != null)
                    TextButton(
                      onPressed: onRetry,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Retry',
                        style: AppTextStyles.smallText.copyWith(
                          color: AppColors.cyan,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
