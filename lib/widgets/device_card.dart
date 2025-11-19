import 'package:flutter/material.dart';

/// A reusable card widget to display a single smart device in the home screen grid.
class DeviceCard extends StatelessWidget {
  final String name;
  final String type;
  final bool isSwitchedOn;
  final IconData icon;
  final Color color;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const DeviceCard({
    super.key,
    required this.name,
    required this.type,
    required this.isSwitchedOn,
    required this.icon,
    required this.color,
    required this.onToggle,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top row with icon and delete button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // Glow effect when the device is on
                      color: isSwitchedOn ? color.withOpacity(0.2) : Colors.transparent,
                    ),
                    child: Icon(
                      icon,
                      // **EDITED**: Made the icon smaller
                      size: 36,
                      color: isSwitchedOn ? color : Colors.grey[600],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.white54),
                    onPressed: onDelete,
                  ),
                ],
              ),
              // Middle section for device name and type
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        type,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              // Bottom row with status text and toggle switch
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isSwitchedOn ? 'ON' : 'OFF',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isSwitchedOn ? Colors.greenAccent : Colors.redAccent,
                    ),
                  ),
                  Switch(
                    value: isSwitchedOn,
                    onChanged: onToggle,
                    activeColor: Theme.of(context).primaryColor,
                    inactiveTrackColor: Colors.grey[600],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
