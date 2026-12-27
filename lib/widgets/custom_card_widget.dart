import 'package:flutter/material.dart';
import 'package:nav_bars/models/post_icons.dart';
import 'package:nav_bars/models/post_model.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import 'package:nav_bars/services/supabase_service.dart';

class CustomCardWidget extends StatefulWidget {
  final PostModel post;
  final VoidCallback? onDeletePressed;

  const CustomCardWidget({super.key, required this.post, this.onDeletePressed});

  @override
  State<CustomCardWidget> createState() => _CustomCardWidgetState();
}

class _CustomCardWidgetState extends State<CustomCardWidget> {
  final _supabase = SupabaseService();

  String _formatDate(DateTime date) {
    final locale = Localizations.localeOf(context).languageCode;
    return DateFormat('HH:mm, dd MMM', locale).format(date);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.black12,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildIconBox(widget.post),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.post.title,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              widget.post.authorEmail,
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.secondary.withValues(
                                  alpha: 0.8,
                                ),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.onDeletePressed != null)
                        IconButton(
                          onPressed: widget.onDeletePressed,
                          icon: Icon(
                            Icons.delete_sweep_rounded,
                            color: colorScheme.error.withValues(alpha: 0.7),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (widget.post.imageUrl != null)
                    _buildImage(widget.post.imageUrl!, colorScheme),
                  Text(
                    widget.post.subtitle,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildFooter(widget.post, colorScheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconBox(PostModel post) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(post.colorValue),
            Color(post.colorValue).withValues(alpha: 0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Color(post.colorValue).withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(postIconFor(post.iconCode), color: Colors.white, size: 24),
    );
  }

  Widget _buildImage(String url, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(
          url,
          width: double.infinity,
          height: 250,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => const SizedBox.shrink(),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              height: 250,
              color: Colors.white10,
              child: const Center(child: CircularProgressIndicator()),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFooter(PostModel post, ColorScheme colorScheme) {
    // Wrap, bo przy dużym tekście stopka nie mieści się w jednym wierszu.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 14,
                color: colorScheme.secondary,
              ),
              const SizedBox(width: 6),
              Text(
                _formatDate(post.createdAt),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.secondary,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // LIKES
              StreamBuilder<bool>(
                stream: _supabase.isPostLiked(post.id),
                builder: (context, snapshotLiked) {
                  final isLiked = snapshotLiked.data ?? false;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () async {
                          await _supabase.toggleLike(post.id);
                          setState(() {}); // Wymuś odświeżenie po zmianie
                        },
                        icon: Icon(
                          isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isLiked
                              ? Colors.red
                              : colorScheme.onSurface.withValues(alpha: 0.5),
                          size: 20,
                        ),
                      ),
                      StreamBuilder<int>(
                        stream: _supabase.getLikesCount(post.id),
                        builder: (context, snapshotCount) {
                          return Text(
                            '${snapshotCount.data ?? 0}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'TRENDING',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
