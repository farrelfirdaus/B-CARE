import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'auth_styles.dart';

/// Form input berbentuk pill untuk autentikasi (Masuk, Daftar, Buat Kata Sandi)
/// Persis sesuai desain halaman Masuk Akun B-Care:
/// - Tinggi field 43dp, bentuk pill (radius 24dp)
/// - Fill putih, border unfocused #F0C6D1 (1dp), border focused #BD4560 (1dp)
/// - Label Poppins w600 14sp #636363 (tanda * dengan warna yang sama)
/// - Ikon prefix #DAA9AB (22dp)
/// - Ikon toggle mata untuk input kata sandi
class AuthTextField extends StatefulWidget {
  final String? label;
  final String hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final Widget? prefixIcon;
  final bool isPassword;
  final bool isRequired;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final EdgeInsets scrollPadding;
  final List<TextInputFormatter>? inputFormatters;

  const AuthTextField({
    super.key,
    this.label,
    required this.hintText,
    this.controller,
    this.focusNode,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.prefixIcon,
    this.isPassword = false,
    this.isRequired = false,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.scrollPadding = const EdgeInsets.all(20.0),
    this.inputFormatters,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null && widget.label!.isNotEmpty) ...[
          Text(
            widget.isRequired ? '${widget.label}*' : widget.label!,
            style: AuthStyles.labelStyle,
          ),
          const SizedBox(height: 8),
        ],
        SizedBox(
          height: 43,
          child: TextFormField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            scrollPadding: widget.scrollPadding,
            obscureText: _obscureText,
            validator: widget.validator,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onFieldSubmitted,
            inputFormatters: widget.inputFormatters,
            style: AuthStyles.inputStyle,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              hintText: widget.hintText,
              hintStyle: AuthStyles.hintStyle,
              prefixIcon: widget.prefixIcon != null
                  ? Padding(
                      padding: const EdgeInsets.only(left: 14, right: 10),
                      child: IconTheme(
                        data: const IconThemeData(
                          color: AuthColors.iconMuted,
                          size: 22,
                        ),
                        child: widget.prefixIcon!,
                      ),
                    )
                  : null,
              prefixIconConstraints: const BoxConstraints(
                minWidth: 46,
                minHeight: 43,
              ),
              suffixIcon: widget.isPassword
                  ? IconButton(
                      icon: Icon(
                        _obscureText
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AuthColors.hintGrey,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                      },
                    )
                  : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(
                  color: AuthColors.inputBorder,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(
                  color: AuthColors.primary,
                  width: 1,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(
                  color: AuthColors.inputBorder,
                  width: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
