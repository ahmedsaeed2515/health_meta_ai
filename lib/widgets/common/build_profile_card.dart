import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart'; // أضفها إذا كنت ستستخدم screenutil
// import 'package:flutter_svg/flutter_svg.dart'; // أضفها إذا كنت ستستخدم SVG

class BuildProfileCard extends StatelessWidget {
  const BuildProfileCard({
    super.key,
    required this.title,
    this.image,
    this.color,
    this.iconData,
    this.onPressed,
    this.removeColorIcon = false,
  });

  final String title;
  final String? image;
  final Color? color;
  final IconData? iconData;
  final VoidCallback? onPressed;
  final bool? removeColorIcon;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onPressed,
      contentPadding: const EdgeInsets.only(top: 6, bottom: 6, right: 6),
      title: Text(title, style: Theme.of(context).textTheme.bodyMedium),
      trailing: Icon(Icons.arrow_forward_ios,
          size: 16, // استخدم 16.r إذا كنت ستستخدم screenutil
          color: color ?? Theme.of(context).colorScheme.primary),
      leading: Container(
        width: 46, // استخدم 46.w إذا screenutil
        height: 46, // استخدم 46.w إذا screenutil
        decoration: BoxDecoration(
            color: (color ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.1),
            borderRadius: BorderRadius.circular(8)),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(12), // استخدم 12.w إذا screenutil
        child: iconData == null
            ? (image != null
                ? /*SvgPicture.asset(
                    image!,
                    color: removeColorIcon == true ? null : color ?? Colors.green,
                    width: 20, // استخدم 20.w إذا screenutil
                    height: 20, // استخدم 20.w إذا screenutil
                  )*/
                Icon(Icons.image,
                    color: color ?? Theme.of(context).colorScheme.primary)
                : null)
            : Icon(
                iconData,
                color: Theme.of(context)
                    .colorScheme
                    .secondary, // استبدل بلون مناسب إذا أردت
                size: 22, // استخدم 22.r إذا screenutil
              ),
      ),
    );
  }
}
