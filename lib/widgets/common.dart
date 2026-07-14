import 'package:flutter/material.dart';
import '../utils/theme.dart';

// ─── En-tête de section ───────────────────────────────────────────────────────
/// Titre de section avec ligne décorative en ocre BUI
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: BuiTheme.goldMid,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                if (subtitle != null)
                  Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

// ─── Carte statistique du tableau de bord ─────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? BuiTheme.darkCard : BuiTheme.paperWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? BuiTheme.darkBorder : BuiTheme.lineGray,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                Icon(Icons.arrow_forward_ios,
                    size: 12,
                    color: isDark ? BuiTheme.dustGray : BuiTheme.dustGray),
              ],
            ),
            const SizedBox(height: 16),
            Text(value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFFE8E6E0) : BuiTheme.navyDeep,
                  height: 1,
                )),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

// ─── Badge de statut ──────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? textColor;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor ?? color,
            letterSpacing: 0.3,
          )),
    );
  }
}

// ─── Champ de recherche BUI ───────────────────────────────────────────────────
class BuiSearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;

  const BuiSearchField(
      {super.key, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      decoration: BoxDecoration(
        color: isDark ? BuiTheme.darkCard : BuiTheme.paperWhite,
        borderRadius: BorderRadius.circular(10),
        border:
            Border.all(color: isDark ? BuiTheme.darkBorder : BuiTheme.lineGray),
      ),
      child: TextField(
        onChanged: onChanged,
        style: TextStyle(
          fontSize: 14,
          color: isDark ? const Color(0xFFE8E6E0) : BuiTheme.navyDeep,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: BuiTheme.dustGray, fontSize: 14),
          prefixIcon: Icon(Icons.search, color: BuiTheme.dustGray, size: 20),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        ),
      ),
    );
  }
}

// ─── Ligne d'information (label + valeur) ─────────────────────────────────────
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;

  const InfoRow(
      {super.key, required this.label, required this.value, this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: BuiTheme.dustGray),
            const SizedBox(width: 8),
          ],
          SizedBox(
            width: 130,
            child: Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

// ─── En-tête de profil ────────────────────────────────────────────────────────
class ProfileHeader extends StatelessWidget {
  final String name;
  final String subtitle;
  final String initials;
  final Color avatarColor;
  final List<Widget> chips;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.subtitle,
    required this.initials,
    required this.avatarColor,
    this.chips = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BuiTheme.navyDeep, BuiTheme.navyMid],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: avatarColor,
              shape: BoxShape.circle,
              border: Border.all(color: BuiTheme.goldMid, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(initials,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                )),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    )),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.7),
                    )),
                if (chips.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, children: chips),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Barre de progression horaie ─────────────────────────────────────────────
class HourProgressBar extends StatelessWidget {
  final double completed;
  final double total;
  final String label;

  const HourProgressBar({
    super.key,
    required this.completed,
    required this.total,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;
    final remaining = (total - completed).clamp(0, total);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text('${completed.toStringAsFixed(0)}h / ${total}h',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            backgroundColor: BuiTheme.lineGray,
            valueColor: AlwaysStoppedAnimation<Color>(
              pct >= 1.0 ? BuiTheme.success : BuiTheme.navyMid,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('${remaining.toStringAsFixed(0)}h restantes',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: remaining == 0 ? BuiTheme.success : BuiTheme.dustGray)),
      ],
    );
  }
}

// ─── Carte absence/présence ───────────────────────────────────────────────────
class AttendanceIndicator extends StatelessWidget {
  final int absent;
  final bool eligible;

  const AttendanceIndicator(
      {super.key, required this.absent, required this.eligible});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: (eligible ? BuiTheme.success : BuiTheme.danger)
            .withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (eligible ? BuiTheme.success : BuiTheme.danger)
              .withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            eligible ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 16,
            color: eligible ? BuiTheme.success : BuiTheme.danger,
          ),
          const SizedBox(width: 6),
          Text(
            eligible
                ? 'Éligible aux examens'
                : 'Inéligible – $absent absences injustifiées',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: eligible ? BuiTheme.success : BuiTheme.danger,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Selecteur de filtre ──────────────────────────────────────────────────────
class FilterChips extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const FilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: options.map((opt) {
          final isActive = opt == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isActive ? BuiTheme.navyDeep : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive ? BuiTheme.navyDeep : BuiTheme.lineGray,
                  ),
                ),
                child: Text(opt,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isActive ? Colors.white : BuiTheme.inkGray,
                    )),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Dialogue de confirmation de suppression ──────────────────────────────────
Future<bool?> showDeleteDialog(BuildContext context, String itemName) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text('Confirmer la suppression'),
      content: Text('Voulez-vous vraiment supprimer $itemName ?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: ElevatedButton.styleFrom(backgroundColor: BuiTheme.danger),
          child: const Text('Supprimer'),
        ),
      ],
    ),
  );
}

// ─── SnackBar utilitaire ─────────────────────────────────────────────────────
void showSnack(BuildContext context, String message, {bool success = true}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message),
    backgroundColor: success ? BuiTheme.success : BuiTheme.danger,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    margin: const EdgeInsets.all(16),
  ));
}
