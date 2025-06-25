import 'package:flutter/material.dart';
import '../models/user_type.dart';
import 'user_friendly_card.dart';
import 'help_widgets.dart';

class MultipleRoleSelector extends StatefulWidget {
  final Set<UserType> selectedRoles;
  final Function(Set<UserType>) onRolesChanged;
  final bool allowMultiple;
  final String? title;
  final String? helpText;

  const MultipleRoleSelector({
    Key? key,
    required this.selectedRoles,
    required this.onRolesChanged,
    this.allowMultiple = true,
    this.title,
    this.helpText,
  }) : super(key: key);

  @override
  State<MultipleRoleSelector> createState() => _MultipleRoleSelectorState();
}

class _MultipleRoleSelectorState extends State<MultipleRoleSelector> {
  late Set<UserType> _selectedRoles;

  @override
  void initState() {
    super.initState();
    _selectedRoles = Set.from(widget.selectedRoles);
  }

  void _toggleRole(UserType role) {
    setState(() {
      if (_selectedRoles.contains(role)) {
        _selectedRoles.remove(role);
      } else {
        if (!widget.allowMultiple) {
          _selectedRoles.clear();
        }
        _selectedRoles.add(role);
      }
    });
    widget.onRolesChanged(_selectedRoles);
  }

  Color _getRoleColor(UserType role) {
    switch (role) {
      case UserType.driver:
        return const Color(0xFFEA580C);
      case UserType.fleetOwner:
        return const Color(0xFF2563EB);
      case UserType.broker:
        return const Color(0xFF0D9488);
      case UserType.transporter:
        return const Color(0xFF7C3AED);
    }
  }

  IconData _getRoleIcon(UserType role) {
    switch (role) {
      case UserType.driver:
        return Icons.engineering;
      case UserType.fleetOwner:
        return Icons.business;
      case UserType.broker:
        return Icons.handshake;
      case UserType.transporter:
        return Icons.local_shipping;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        if (widget.title != null)
          Text(
            widget.title!,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onBackground,
            ),
          ),

        if (widget.title != null) const SizedBox(height: 8),

        // Help text
        if (widget.helpText != null)
          Text(
            widget.helpText!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),

        if (widget.helpText != null) const SizedBox(height: 16),

        // Help tip for multiple selection
        if (widget.allowMultiple)
          QuickTip(
            tip:
                'You can select multiple roles that apply to your business. For example: Fleet Owner + Broker',
            icon: Icons.info_outline,
          ),

        if (widget.allowMultiple) const SizedBox(height: 16),

        // Role selection cards
        ...UserType.values.map((role) {
          final isSelected = _selectedRoles.contains(role);
          final roleColor = _getRoleColor(role);
          final roleIcon = _getRoleIcon(role);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              elevation: isSelected ? 4 : 1,
              shadowColor: isSelected
                  ? roleColor.withOpacity(0.3)
                  : theme.colorScheme.shadow.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected
                      ? roleColor
                      : theme.colorScheme.outline.withOpacity(0.2),
                  width: isSelected ? 2 : 1,
                ),
              ),
              color: isSelected
                  ? roleColor.withOpacity(0.05)
                  : theme.colorScheme.surface,
              child: InkWell(
                onTap: () => _toggleRole(role),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Selection indicator and icon
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? roleColor.withOpacity(0.2)
                                  : roleColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              roleIcon,
                              size: 24,
                              color: roleColor,
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: roleColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(width: 16),

                      // Role information
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              role.displayName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? roleColor.withOpacity(0.9)
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              role.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Selection checkbox
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isSelected ? roleColor : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? roleColor
                                : theme.colorScheme.outline,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          isSelected ? Icons.check : null,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),

        // Selection summary
        if (_selectedRoles.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.primary.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.person_pin,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Selected Roles',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  UserRoles(_selectedRoles).displayString,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (_selectedRoles.length > 1) ...[
                  const SizedBox(height: 8),
                  Text(
                    'You\'ll be able to offer services in all selected categories and appear in relevant searches.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          theme.colorScheme.onPrimaryContainer.withOpacity(0.8),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class CompactRoleSelector extends StatefulWidget {
  final Set<UserType> selectedRoles;
  final Function(Set<UserType>) onRolesChanged;
  final bool allowMultiple;

  const CompactRoleSelector({
    Key? key,
    required this.selectedRoles,
    required this.onRolesChanged,
    this.allowMultiple = true,
  }) : super(key: key);

  @override
  State<CompactRoleSelector> createState() => _CompactRoleSelectorState();
}

class _CompactRoleSelectorState extends State<CompactRoleSelector> {
  late Set<UserType> _selectedRoles;

  @override
  void initState() {
    super.initState();
    _selectedRoles = Set.from(widget.selectedRoles);
  }

  void _toggleRole(UserType role) {
    setState(() {
      if (_selectedRoles.contains(role)) {
        _selectedRoles.remove(role);
      } else {
        if (!widget.allowMultiple) {
          _selectedRoles.clear();
        }
        _selectedRoles.add(role);
      }
    });
    widget.onRolesChanged(_selectedRoles);
  }

  Color _getRoleColor(UserType role) {
    switch (role) {
      case UserType.driver:
        return const Color(0xFFEA580C);
      case UserType.fleetOwner:
        return const Color(0xFF2563EB);
      case UserType.broker:
        return const Color(0xFF0D9488);
      case UserType.transporter:
        return const Color(0xFF7C3AED);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: UserType.values.map((role) {
        final isSelected = _selectedRoles.contains(role);
        final roleColor = _getRoleColor(role);

        return FilterChip(
          selected: isSelected,
          label: Text(role.displayName),
          onSelected: (selected) => _toggleRole(role),
          selectedColor: roleColor.withOpacity(0.2),
          checkmarkColor: roleColor,
          side: BorderSide(
            color: isSelected
                ? roleColor
                : theme.colorScheme.outline.withOpacity(0.5),
          ),
          labelStyle: TextStyle(
            color: isSelected ? roleColor : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        );
      }).toList(),
    );
  }
}
