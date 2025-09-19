import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/speech_service.dart';
import 'senior_widgets.dart';

/// Senior-friendly error message widget
class SeniorErrorWidget extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final VoidCallback? onRetry;
  final String language;

  const SeniorErrorWidget({
    Key? key,
    required this.title,
    required this.message,
    this.icon,
    this.onRetry,
    this.language = 'hindi',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon ?? Icons.error_outline,
              size: 80,
              color: AppTheme.errorColor,
            ),
            SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.errorColor,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              SizedBox(height: 32),
              SeniorButton(
                text: language == 'hindi' ? 'दोबारा कोशिश करें' : 'Try Again',
                onPressed: onRetry,
                icon: Icons.refresh,
                voiceText: language == 'hindi' ? 'दोबारा कोशिश करने के लिए दबाएं' : 'Press to try again',
                language: language,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Senior-friendly alert dialog with voice support
class SeniorAlertDialog extends StatefulWidget {
  final String title;
  final String content;
  final String confirmText;
  final String cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final IconData? icon;
  final Color? iconColor;
  final bool autoSpeak;
  final String language;

  const SeniorAlertDialog({
    Key? key,
    required this.title,
    required this.content,
    this.confirmText = 'हाँ',
    this.cancelText = 'रद्द करें',
    this.onConfirm,
    this.onCancel,
    this.icon,
    this.iconColor,
    this.autoSpeak = true,
    this.language = 'hindi',
  }) : super(key: key);

  @override
  State<SeniorAlertDialog> createState() => _SeniorAlertDialogState();
}

class _SeniorAlertDialogState extends State<SeniorAlertDialog> {
  @override
  void initState() {
    super.initState();
    if (widget.autoSpeak) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        SpeechService().speak(
          '${widget.title}। ${widget.content}',
          language: widget.language,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      contentPadding: EdgeInsets.all(24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon != null) ...[
            Icon(
              widget.icon,
              size: 60,
              color: widget.iconColor ?? AppTheme.primaryColor,
            ),
            SizedBox(height: 20),
          ],
          Text(
            widget.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          Text(
            widget.content,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          Row(
            children: [
              if (widget.onCancel != null) ...[
                Expanded(
                  child: SeniorButton(
                    text: widget.cancelText,
                    onPressed: () {
                      widget.onCancel?.call();
                      Navigator.of(context).pop();
                    },
                    backgroundColor: Colors.grey[300],
                    textColor: Colors.black87,
                    voiceText: widget.cancelText,
                    language: widget.language,
                  ),
                ),
                SizedBox(width: 16),
              ],
              Expanded(
                child: SeniorButton(
                  text: widget.confirmText,
                  onPressed: () {
                    widget.onConfirm?.call();
                    Navigator.of(context).pop();
                  },
                  backgroundColor: AppTheme.primaryColor,
                  voiceText: widget.confirmText,
                  language: widget.language,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Senior-friendly confirmation dialog
class SeniorConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final IconData? icon;
  final Color? iconColor;
  final String language;

  const SeniorConfirmationDialog({
    Key? key,
    required this.title,
    required this.message,
    required this.onConfirm,
    this.onCancel,
    this.confirmText = 'हाँ',
    this.cancelText = 'रद्द करें',
    this.icon,
    this.iconColor,
    this.language = 'hindi',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SeniorAlertDialog(
      title: title,
      content: message,
      confirmText: confirmText,
      cancelText: cancelText,
      onConfirm: onConfirm,
      onCancel: onCancel ?? () {},
      icon: icon ?? Icons.help_outline,
      iconColor: iconColor ?? AppTheme.warningColor,
      language: language,
    );
  }
}

/// Senior-friendly success dialog
class SeniorSuccessDialog extends StatelessWidget {
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback? onPressed;
  final String language;

  const SeniorSuccessDialog({
    Key? key,
    required this.title,
    required this.message,
    this.buttonText = 'ठीक है',
    this.onPressed,
    this.language = 'hindi',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SeniorAlertDialog(
      title: title,
      content: message,
      confirmText: buttonText,
      onConfirm: onPressed,
      icon: Icons.check_circle,
      iconColor: AppTheme.successColor,
      language: language,
    );
  }
}

/// Senior-friendly loading dialog
class SeniorLoadingDialog extends StatefulWidget {
  final String message;
  final String language;

  const SeniorLoadingDialog({
    Key? key,
    required this.message,
    this.language = 'hindi',
  }) : super(key: key);

  @override
  State<SeniorLoadingDialog> createState() => _SeniorLoadingDialogState();
}

class _SeniorLoadingDialogState extends State<SeniorLoadingDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SpeechService().speak(widget.message, language: widget.language);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              ),
            ),
            SizedBox(height: 24),
            Text(
              widget.message,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Voice input dialog for senior-friendly voice commands
class SeniorVoiceInputDialog extends StatefulWidget {
  final String title;
  final String prompt;
  final Function(String) onResult;
  final VoidCallback? onCancel;
  final String language;
  final int listenDuration;

  const SeniorVoiceInputDialog({
    Key? key,
    required this.title,
    required this.prompt,
    required this.onResult,
    this.onCancel,
    this.language = 'hindi',
    this.listenDuration = 10,
  }) : super(key: key);

  @override
  State<SeniorVoiceInputDialog> createState() => _SeniorVoiceInputDialogState();
}

class _SeniorVoiceInputDialogState extends State<SeniorVoiceInputDialog>
    with SingleTickerProviderStateMixin {
  final SpeechService _speechService = SpeechService();
  bool _isListening = false;
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _startListening();
  }

  Future<void> _startListening() async {
    setState(() {
      _isListening = true;
    });
    
    _animationController.repeat(reverse: true);

    try {
      await _speechService.speak(widget.prompt, language: widget.language);
      await Future.delayed(Duration(milliseconds: 500)); // Brief pause
      
      await _speechService.startListening(
        onResult: (result) {
          _animationController.stop();
          widget.onResult(result);
          Navigator.of(context).pop();
        },
        listenFor: widget.listenDuration,
      );
    } catch (e) {
      _animationController.stop();
      setState(() {
        _isListening = false;
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _isListening ? _pulseAnimation.value : 1.0,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentColor.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.mic,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 24),
            Text(
              _isListening ? 'सुन रहे हैं...' : 'तैयार',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.accentColor,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            SeniorButton(
              text: 'रद्द करें',
              onPressed: () {
                _animationController.stop();
                widget.onCancel?.call();
                Navigator.of(context).pop();
              },
              backgroundColor: Colors.grey[300],
              textColor: Colors.black87,
              voiceText: 'रद्द करने के लिए दबाएं',
              language: widget.language,
            ),
          ],
        ),
      ),
    );
  }
}

/// Utility functions for showing senior-friendly dialogs
class SeniorDialogs {
  static Future<void> showError(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onRetry,
    String language = 'hindi',
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => SeniorAlertDialog(
        title: title,
        content: message,
        confirmText: onRetry != null 
            ? (language == 'hindi' ? 'दोबारा कोशिश करें' : 'Try Again') 
            : (language == 'hindi' ? 'ठीक है' : 'OK'),
        onConfirm: onRetry ?? () {},
        icon: Icons.error_outline,
        iconColor: AppTheme.errorColor,
        language: language,
      ),
    );
  }

  static Future<bool> showConfirmation(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'हाँ',
    String cancelText = 'रद्द करें',
    String language = 'hindi',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => SeniorConfirmationDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
        language: language,
      ),
    );
    return result ?? false;
  }

  static Future<void> showSuccess(
    BuildContext context, {
    required String title,
    required String message,
    String buttonText = 'ठीक है',
    VoidCallback? onPressed,
    String language = 'hindi',
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => SeniorSuccessDialog(
        title: title,
        message: message,
        buttonText: buttonText,
        onPressed: onPressed,
        language: language,
      ),
    );
  }

  static Future<void> showLoading(
    BuildContext context, {
    required String message,
    String language = 'hindi',
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => SeniorLoadingDialog(
        message: message,
        language: language,
      ),
    );
  }

  static Future<String?> showVoiceInput(
    BuildContext context, {
    required String title,
    required String prompt,
    String language = 'hindi',
    int listenDuration = 10,
  }) async {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => SeniorVoiceInputDialog(
        title: title,
        prompt: prompt,
        onResult: (result) => Navigator.of(context).pop(result),
        onCancel: () => Navigator.of(context).pop(null),
        language: language,
        listenDuration: listenDuration,
      ),
    );
  }
}