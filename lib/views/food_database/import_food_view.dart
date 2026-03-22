import 'package:flutter/material.dart';

// MARK: - Import Food View
class ImportFoodView extends StatefulWidget {
  final VoidCallback onDismiss;

  const ImportFoodView({super.key, required this.onDismiss});

  @override
  State<ImportFoodView> createState() => _ImportFoodViewState();
}

class _ImportFoodViewState extends State<ImportFoodView> {
  FileType _selectedFileType = FileType.csv;
  final List<ImportFoodItem> _importedItems = [];
  final bool _isLoading = false;
  String? _errorMessage;
  final bool _showError = false;
  final bool _importSuccess = false;
  final int _importedCount = 0;
  final int _duplicateCount = 0;

  FileType get selectedFileType => _selectedFileType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('批量导入'),
        leading: TextButton(
          onPressed: widget.onDismiss,
          child: const Text('取消'),
        ),
      ),
      body: _importedItems.isEmpty ? _buildFileSelectionView() : _buildPreviewView(),
    );
  }

  Widget _buildFileSelectionView() {
    return Column(
      children: [
        const Spacer(),
        const Icon(Icons.file_download, size: 64, color: Colors.orange),
        const SizedBox(height: 24),
        const Text('批量导入食物', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        const Text('支持 CSV 格式文件\n请确保文件编码为 UTF-8',
            style: TextStyle(fontSize: 14, color: Colors.grey), textAlign: TextAlign.center),
        const SizedBox(height: 32),
        // 文件类型选择
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              const Text('选择文件类型', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 8),
              SegmentedButton<FileType>(
                segments: FileType.values.map((type) {
                  return ButtonSegment(value: type, label: Text(type.rawValue));
                }).toList(),
                selected: {_selectedFileType},
                onSelectionChanged: (selection) {
                  setState(() => _selectedFileType = selection.first);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // 下载模板按钮
        TextButton.icon(
          onPressed: _downloadTemplate,
          icon: const Icon(Icons.description, color: Colors.orange),
          label: const Text('下载 CSV 模板', style: TextStyle(color: Colors.orange)),
        ),
        const SizedBox(height: 24),
        // 选择文件按钮
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: ElevatedButton(
            onPressed: _showFilePicker,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder),
                SizedBox(width: 8),
                Text('选择文件', style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
        const Spacer(),
        // CSV 格式说明
        _buildFormatHint(),
      ],
    );
  }

  Widget _buildFormatHint() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CSV 格式要求', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text(
            '必需列: 名称、热量\n可选列: 品牌、蛋白质、脂肪、碳水、纤维、份量、备注\n\n示例:\n名称,热量,蛋白质,脂肪,碳水\n鸡胸肉,133,25,3,0\n米饭,116,2,0.3,25',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewView() {
    return Column(
      children: [
        // 统计
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFFF5F5F5),
          child: Row(
            children: [
              _StatItem(value: _importedItems.length.toString(), label: '待导入', valueColor: Colors.orange),
              const SizedBox(width: 16),
              const VerticalDivider(),
              const SizedBox(width: 16),
              _StatItem(
                value: _importedItems.where((i) => i.hasError).length.toString(),
                label: '有错误',
                valueColor: Colors.red,
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _importedItems.clear()),
                child: const Text('重新选择', style: TextStyle(color: Colors.orange)),
              ),
            ],
          ),
        ),
        // 预览列表
        Expanded(
          child: ListView.builder(
            itemCount: _importedItems.length,
            itemBuilder: (context, index) {
              return ImportFoodRowView(item: _importedItems[index]);
            },
          ),
        ),
        // 底部确认按钮
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _importedItems.isEmpty ? null : _confirmImport,
            style: ElevatedButton.styleFrom(
              backgroundColor: _importedItems.isEmpty ? Colors.grey : Colors.orange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('确认导入 ${_importedItems.length} 项'),
          ),
        ),
      ],
    );
  }

  void _showFilePicker() {
    // TODO: 实现文件选择器
  }

  void _downloadTemplate() {
    // TODO: 实现模板下载
  }

  void _confirmImport() {
    // TODO: 实现确认导入
  }
}

// MARK: - Stat Item
class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const _StatItem({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: valueColor)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

// MARK: - Import Food Row View
class ImportFoodRowView extends StatelessWidget {
  final ImportFoodItem item;

  const ImportFoodRowView({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (item.brand != null)
                      Text(item.brand!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    if (item.brand != null) const SizedBox(width: 12),
                    Text('${item.calories.toInt()} kcal',
                        style: const TextStyle(fontSize: 12, color: Colors.orange)),
                  ],
                ),
              ],
            ),
          ),
          // 营养素小标签
          Row(
            children: [
              NutrientTag(value: item.protein, unit: 'P', color: Colors.green),
              const SizedBox(width: 4),
              NutrientTag(value: item.fat, unit: 'F', color: Colors.pink),
              const SizedBox(width: 4),
              NutrientTag(value: item.carbs, unit: 'C', color: Colors.blue),
            ],
          ),
        ],
      ),
    );
  }
}

// MARK: - Nutrient Tag
class NutrientTag extends StatelessWidget {
  final double value;
  final String unit;
  final Color color;

  const NutrientTag({
    super.key,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '${value.toInt()}$unit',
        style: TextStyle(fontSize: 11, color: color),
      ),
    );
  }
}

// MARK: - File Type
enum FileType {
  csv('CSV'),
  xlsx('Excel');

  final String rawValue;
  const FileType(this.rawValue);
}

// MARK: - Import Food Item
class ImportFoodItem {
  final String name;
  final double calories;
  final double protein;
  final double fat;
  final double carbs;
  final String? brand;
  final String? servingSize;
  final String? remarks;
  final bool hasError;

  const ImportFoodItem({
    required this.name,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    this.brand,
    this.servingSize,
    this.remarks,
    this.hasError = false,
  });
}
