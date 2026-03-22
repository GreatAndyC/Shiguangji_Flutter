import 'package:flutter/material.dart';

// MARK: - User Food Row View
class UserFoodRowView extends StatelessWidget {
  final String name;
  final int calories;
  final String? brand;
  final String? imageData; // Base64 encoded or image path
  final bool isSelected;
  final VoidCallback onAdd;
  final VoidCallback onTap;

  const UserFoodRowView({
    super.key,
    required this.name,
    required this.calories,
    this.brand,
    this.imageData,
    required this.isSelected,
    required this.onAdd,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // 食物图标或图片
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.teal.withOpacity(0.2),
              ),
              child: imageData != null
                  ? ClipOval(
                      child: Image.asset(
                        imageData!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholder(),
                      ),
                    )
                  : _buildPlaceholder(),
            ),
            const SizedBox(width: 12),
            // 食物信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '100g · $calories kcal',
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      if (brand != null && brand!.isNotEmpty) ...[
                        const Text(' · ', style: TextStyle(color: Colors.grey)),
                        Text(
                          brand!,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // 添加按钮
            IconButton(
              icon: Icon(
                isSelected ? Icons.check_circle : Icons.add,
                size: 28,
                color: isSelected ? Colors.green : Colors.grey,
              ),
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0] : '?',
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.teal,
        ),
      ),
    );
  }
}
