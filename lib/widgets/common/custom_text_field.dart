import 'package:flutter/material.dart';

class CustomTextFormField extends StatefulWidget {
  const CustomTextFormField({
    super.key,
    this.hintText,
    this.label,
    this.onSaved,
    this.onChanged,
    this.onFieldSubmitted,
    this.validator,
    this.controller,
    this.keyboardType,
    this.icon,
    this.title,
    this.isVisible,
    this.fillColor,
    this.isVisibleColor,
    this.cursorColor,
    this.obscureText,
    this.initialValue,
    this.maxLines,
    this.closeWhenTapOutside,
  });

  final bool? closeWhenTapOutside;
  final String? hintText;
  final String? label;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldValidator<String>? validator;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final String? icon;
  final String? title;
  final bool? isVisible;
  final Color? fillColor;
  final Color? isVisibleColor;
  final Color? cursorColor;
  final bool? obscureText;
  final String? initialValue;
  final int? maxLines;

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool isTap = false;
  bool isObscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(children: <Widget>[
      Container(
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(
          widget.title ?? '',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
      TextFormField(
        initialValue: widget.initialValue,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
        cursorColor:
            widget.cursorColor ?? Theme.of(context).colorScheme.primary,
        keyboardType: widget.keyboardType,
        controller: widget.controller,
        obscureText: widget.obscureText ??
            (widget.isVisible == true ? isObscure : false),
        validator: widget.validator ??
            (String? value) {
              if (value!.isEmpty) {
                return '${widget.title} cannot be empty';
              } else {
                return null;
              }
            },
        onFieldSubmitted: widget.onFieldSubmitted,
        onSaved: widget.onSaved,
        onChanged: widget.onChanged,
        onTap: () {
          isTap = true;
          setState(() {});
        },
        onTapOutside: (_) {
          isTap = false;
          if (widget.closeWhenTapOutside == true) {
            FocusScope.of(context).unfocus();
          }
          setState(() {});
        },
        maxLines: widget.maxLines ?? 1,
        decoration: InputDecoration(
          isCollapsed: true,
          isDense: true,
          errorMaxLines: 2,
          // errorStyle: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.red, fontSize: 14),
          suffixIcon: widget.isVisible == true
              ? _buildSuffixIcon(Icons.visibility_off, Icons.visibility)
              : null,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
          filled: true,
          fillColor: widget.fillColor ?? Theme.of(context).colorScheme.surface,
          hintText: widget.hintText,
          hintStyle: Theme.of(context).textTheme.bodySmall,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
                color:
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.12)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                BorderSide(color: Theme.of(context).colorScheme.primary),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
          ),
        ),
      )
    ]);
  }

  Widget _buildSuffixIcon(IconData icon1, IconData icon2) {
    return Builder(
      builder: (BuildContext contxt) => IconButton(
        onPressed: () {
          isObscure = !isObscure;
          setState(() {});
        },
        icon: Icon(isObscure == true ? icon1 : icon2),
        color: isTap
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
        iconSize: 21,
      ),
    );
  }
}
