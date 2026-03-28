import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../auth/providers/auth_provider.dart';

class PinChangeScreen extends ConsumerStatefulWidget {
  const PinChangeScreen({super.key});

  @override
  ConsumerState<PinChangeScreen> createState() => _PinChangeScreenState();
}

class _PinChangeScreenState extends ConsumerState<PinChangeScreen> {
  String _pin = '';
  String? _oldPin;
  String? _newPin;
  int _step = 0; // 0=old pin, 1=new pin, 2=confirm new pin
  bool _hasError = false;

  String get _title {
    switch (_step) {
      case 0:
        return 'Entrer l\'ancien PIN';
      case 1:
        return 'Nouveau PIN';
      case 2:
        return 'Confirmer le nouveau PIN';
      default:
        return '';
    }
  }

  void _onKeyPressed(String key) {
    HapticFeedback.lightImpact();
    setState(() {
      _hasError = false;
      if (key == 'delete') {
        if (_pin.isNotEmpty) {
          _pin = _pin.substring(0, _pin.length - 1);
        }
      } else if (_pin.length < 4) {
        _pin += key;
      }
    });

    if (_pin.length == 4) {
      _handlePinComplete();
    }
  }

  Future<void> _handlePinComplete() async {
    switch (_step) {
      case 0:
        final isValid =
            await ref.read(authProvider.notifier).verifyPin(_pin);
        if (isValid) {
          setState(() {
            _oldPin = _pin;
            _pin = '';
            _step = 1;
          });
        } else {
          setState(() {
            _hasError = true;
            _pin = '';
          });
        }
        break;
      case 1:
        setState(() {
          _newPin = _pin;
          _pin = '';
          _step = 2;
        });
        break;
      case 2:
        if (_pin == _newPin) {
          await ref.read(authProvider.notifier).changePin(_pin);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Code PIN modifié'),
                backgroundColor: AppColors.fertileGreen,
              ),
            );
            context.pop();
          }
        } else {
          setState(() {
            _hasError = true;
            _pin = '';
            _newPin = null;
            _step = 1;
          });
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Changer le PIN')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),
          Text(_title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xl),
          // PIN dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (index) {
              final isFilled = index < _pin.length;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _hasError
                      ? AppColors.error
                      : isFilled
                          ? AppColors.rosePink
                          : AppColors.lavender.withOpacity(0.3),
                ),
              );
            }),
          ),
          if (_hasError) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _step == 0
                  ? 'Code PIN incorrect'
                  : 'Les codes ne correspondent pas',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.error),
            ),
          ],
          const Spacer(),
          // Number pad (simplified inline)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              children: [
                for (final row in [
                  ['1', '2', '3'],
                  ['4', '5', '6'],
                  ['7', '8', '9'],
                  ['', '0', 'delete'],
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: row.map((key) {
                        if (key.isEmpty) {
                          return const SizedBox(width: 64, height: 64);
                        }
                        return GestureDetector(
                          onTap: () => _onKeyPressed(key),
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.surface,
                            ),
                            child: Center(
                              child: key == 'delete'
                                  ? const Icon(Icons.backspace_outlined,
                                      color: AppColors.textSecondary)
                                  : Text(
                                      key,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall,
                                    ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
