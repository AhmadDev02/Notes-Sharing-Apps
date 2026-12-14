import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';
import 'package:shimmer/shimmer.dart';

/// Calm paper-toned loading skeleton shown while notes are being fetched.
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({
    super.key,
    this.label = 'Loading your paper notes...',
    this.crossAxisCount = 2,
  });

  final String label;
  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final grid = GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: crossAxisCount == 1 ? 2.4 : 0.92,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.paperSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 64,
                height: 20,
                decoration: BoxDecoration(
                  color: colors.paperSecondary,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                height: 16,
                decoration: BoxDecoration(
                  color: colors.paperSecondary,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 110,
                height: 12,
                decoration: BoxDecoration(
                  color: colors.paperSecondary,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const Spacer(),
              Container(
                width: 72,
                height: 10,
                decoration: BoxDecoration(
                  color: colors.paperSecondary,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primaryAction,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: PaperTypography.caption(colors.textSecondary),
              ),
            ],
          ),
        ),
        if (disableAnimations)
          grid
        else
          Shimmer.fromColors(
            baseColor: colors.paperSecondary,
            highlightColor: colors.paperSurface,
            child: grid,
          ),
      ],
    );
  }
}
