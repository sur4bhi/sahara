import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/theme.dart';
import '../services/speech_service.dart';

/// Large, senior-friendly button with voice feedback
class SeniorButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final bool isLoading;
  final String? voiceText;
  final String language;

  const SeniorButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.isLoading = false,
    this.voiceText,
    this.language = 'hindi',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed == null
          ? null
          : isLoading
              ? null
              : () {
                  // Provide haptic feedback
                  HapticFeedback.lightImpact();
                  
                  // Speak button action
                  if (voiceText != null) {
                    SpeechService().speak(voiceText!, language: language);
                  }
                  
                  onPressed!();
                },
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        minimumSize: Size(double.infinity, 64),
        textStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 4,
      ),
      child: isLoading
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      textColor ?? Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Text('Loading...'),
              ],
            )
          : icon != null
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 28),
                    SizedBox(width: 12),
                    Text(text),
                  ],
                )
              : Text(text),
    );
  }
}

/// Large card container with senior-friendly styling
class SeniorCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final double? elevation;

  const SeniorCard({
    Key? key,
    required this.child,
    this.onTap,
    this.padding,
    this.backgroundColor,
    this.elevation = 4,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: elevation,
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap != null
            ? () {
                HapticFeedback.lightImpact();
                onTap!();
              }
            : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: padding ?? EdgeInsets.all(20),
          child: child,
        ),
      ),
    );
  }
}

/// Voice input field with large UI elements
class SeniorVoiceTextField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final IconData prefixIcon;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool enableVoiceInput;
  final String language;
  final Function(String)? onVoiceResult;

  const SeniorVoiceTextField({
    Key? key,
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.prefixIcon,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.enableVoiceInput = true,
    this.language = 'hindi',
    this.onVoiceResult,
  }) : super(key: key);

  @override
  State<SeniorVoiceTextField> createState() => _SeniorVoiceTextFieldState();
}

class _SeniorVoiceTextFieldState extends State<SeniorVoiceTextField> {
  final SpeechService _speechService = SpeechService();
  bool _isListening = false;

  Future<void> _startVoiceInput() async {
    if (!widget.enableVoiceInput || _isListening) return;

    setState(() {
      _isListening = true;
    });

    try {
      await _speechService.speak(
        '${widget.labelText} बोलें',
        language: widget.language,
      );

      await _speechService.startListening(
        onResult: (recognizedText) {
          widget.controller.text = recognizedText;
          widget.onVoiceResult?.call(recognizedText);
          setState(() {
            _isListening = false;
          });
        },
        listenFor: 8,
      );
    } catch (e) {
      setState(() {
        _isListening = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.labelText,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: 12),
        TextFormField(
          controller: widget.controller,
          style: Theme.of(context).textTheme.bodyLarge,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: Icon(widget.prefixIcon, size: 28),
            suffixIcon: widget.enableVoiceInput
                ? GestureDetector(
                    onTap: _startVoiceInput,
                    child: Container(
                      margin: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _isListening
                            ? AppTheme.accentColor
                            : AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  )
                : null,
          ),
        ),
        if (_isListening) ...[
          SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentColor),
                ),
              ),
              SizedBox(width: 8),
              Text(
                'सुन रहे हैं...',
                style: TextStyle(
                  color: AppTheme.accentColor,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Large floating voice button for voice commands
class VoiceAssistantButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isListening;
  final String language;

  const VoiceAssistantButton({
    Key? key,
    required this.onPressed,
    this.isListening = false,
    this.language = 'hindi',
  }) : super(key: key);

  @override
  State<VoiceAssistantButton> createState() => _VoiceAssistantButtonState();
}

class _VoiceAssistantButtonState extends State<VoiceAssistantButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(VoiceAssistantButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening != oldWidget.isListening) {
      if (widget.isListening) {
        _animationController.repeat(reverse: true);
      } else {
        _animationController.stop();
        _animationController.reset();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isListening ? _scaleAnimation.value : 1.0,
          child: FloatingActionButton.extended(
            onPressed: widget.onPressed,
            backgroundColor: widget.isListening
                ? AppTheme.accentColor
                : AppTheme.successColor,
            icon: Icon(
              widget.isListening ? Icons.mic : Icons.mic_none,
              size: 32,
            ),
            label: Text(
              widget.isListening ? 'सुन रहे हैं...' : 'Voice',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 8,
          ),
        );
      },
    );
  }
}

/// Senior-friendly list tile with large text and icons
class SeniorListTile extends StatelessWidget {
  final IconData leadingIcon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? iconColor;
  final String? voiceText;
  final String language;

  const SeniorListTile({
    Key? key,
    required this.leadingIcon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.iconColor,
    this.voiceText,
    this.language = 'hindi',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: (iconColor ?? AppTheme.primaryColor).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          leadingIcon,
          size: 28,
          color: iconColor ?? AppTheme.primaryColor,
        ),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            )
          : null,
      trailing: trailing ??
          Icon(
            Icons.arrow_forward_ios,
            size: 20,
            color: AppTheme.textSecondary,
          ),
      onTap: onTap != null
          ? () {
              HapticFeedback.lightImpact();
              if (voiceText != null) {
                SpeechService().speak(voiceText!, language: language);
              }
              onTap!();
            }
          : null,
    );
  }
}

/// Loading indicator with senior-friendly styling
class SeniorLoadingIndicator extends StatelessWidget {
  final String message;
  final Color? color;

  const SeniorLoadingIndicator({
    Key? key,
    required this.message,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              valueColor: AlwaysStoppedAnimation<Color>(
                color ?? AppTheme.primaryColor,
              ),
            ),
          ),
          SizedBox(height: 24),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Empty state widget with senior-friendly design
class SeniorEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionText;
  final VoidCallback? onAction;
  final Color? iconColor;

  const SeniorEmptyState({
    Key? key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionText,
    this.onAction,
    this.iconColor,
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
              icon,
              size: 80,
              color: iconColor ?? AppTheme.textSecondary,
            ),
            SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionText != null && onAction != null) ...[
              SizedBox(height: 32),
              SeniorButton(
                text: actionText!,
                onPressed: onAction,
                icon: Icons.add,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Quick action card for home screen
class QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String titleHindi;
  final String titleEnglish;
  final Color color;
  final VoidCallback onTap;
  final String language;

  const QuickActionCard({
    Key? key,
    required this.icon,
    required this.titleHindi,
    required this.titleEnglish,
    required this.color,
    required this.onTap,
    this.language = 'hindi',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SeniorCard(
      onTap: () {
        SpeechService().speak(
          language == 'hindi' ? '$titleHindi देख रहे हैं' : titleEnglish,
          language: language,
        );
        onTap();
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 32,
              color: color,
            ),
          ),
          SizedBox(height: 16),
          Text(
            titleHindi,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            titleEnglish,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Haptic feedback utility
class HapticFeedback {
  static void lightImpact() {
    // This would use the haptic feedback plugin
    print('Light haptic feedback');
  }

  static void mediumImpact() {
    print('Medium haptic feedback');
  }

  static void heavyImpact() {
    print('Heavy haptic feedback');
  }
}