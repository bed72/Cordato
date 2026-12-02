import 'package:material_ui/material_ui.dart';

class const ImageWidget({
  super.key,
  required final String source,
  final String? alt,
  final BoxFit? fit,
  final double? width,
  final Color? color,
  final double? height,
  final String? fallback,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Image.asset(
    source,
    fit: fit ?? .cover,
    color: color,
    width: width,
    height: height,
    isAntiAlias: true,
    alignment: .center,
    filterQuality: .high,
    semanticLabel: alt ?? 'Local imagem',
    errorBuilder: (_, _, _) => switch (fallback) {
      null => SizedBox(width: width, height: height),
      final fallback => Image.asset(
        fallback,
        fit: fit ?? .cover,
        width: width,
        height: height,
      ),
    },
  );
}
