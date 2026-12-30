import 'package:material_ui/material_ui.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 100});

  static const String assetPath = 'assets/images/yuk_sehat_logo.png';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.06),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.23),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.16),
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          semanticLabel: 'Logo Yuk Sehat',
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.favorite_rounded,
              size: size * 0.5,
              color: const Color(0xFF24473E),
            );
          },
        ),
      ),
    );
  }
}
