import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// MARK: - 创建/编辑用户食物视图
class CreateUserFoodView extends StatefulWidget {
  final VoidCallback onDismiss;
  final Function(Map<String, dynamic>)? onSave;
  final Map<String, dynamic>? existingFood;

  const CreateUserFoodView({
    super.key,
    required this.onDismiss,
    this.onSave,
    this.existingFood,
  });

  bool get isEditMode => existingFood != null;

  @override
  State<CreateUserFoodView> createState() => _CreateUserFoodViewState();
}

class _CreateUserFoodViewState extends State<CreateUserFoodView> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();

  dynamic _selectedImage;
  bool _showDeleteConfirm = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode) {
      final food = widget.existingFood!;
      _nameController.text = food['name'] ?? '';
      _brandController.text = food['brand'] ?? '';
      final cal = food['calories'] ?? 0;
      _caloriesController.text = cal > 0 ? cal.toString() : '';
      final pro = food['protein'] ?? 0;
      _proteinController.text = pro > 0 ? pro.toString() : '';
      final f = food['fat'] ?? 0;
      _fatController.text = f > 0 ? f.toString() : '';
      final carb = food['carbs'] ?? 0;
      _carbsController.text = carb > 0 ? carb.toString() : '';
      _selectedImage = food['imageData'];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _fatController.dispose();
    _carbsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? '编辑食物' : '创建食物'),
        leading: TextButton(
          onPressed: widget.onDismiss,
          child: const Text('取消'),
        ),
        actions: [
          TextButton(
            onPressed: _nameController.text.isEmpty ? null : _saveFood,
            child: const Text('保存'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 图片区域
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _showCamera,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _selectedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(
                                _selectedImage,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(onPressed: _showCamera, child: const Text('拍照')),
                      const SizedBox(width: 24),
                      TextButton(onPressed: _showImagePicker, child: const Text('从相册选择')),
                      if (_selectedImage != null) ...[
                        const SizedBox(width: 24),
                        TextButton(
                          onPressed: () => setState(() => _selectedImage = null),
                          child: const Text('移除图片', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // 基础信息
            _buildSection(
              title: '基础信息',
              children: [
                _buildTextFieldRow('食物名称 *', _nameController, isRequired: true),
                const Divider(height: 1),
                _buildTextFieldRow('品牌 (可选)', _brandController),
              ],
            ),
            const SizedBox(height: 16),
            // 营养信息
            _buildSection(
              title: '营养信息 (每100g)',
              children: [
                _buildNumberFieldRow('热量', _caloriesController, 'kcal'),
                const Divider(height: 1),
                _buildNumberFieldRow('蛋白质', _proteinController, 'g'),
                const Divider(height: 1),
                _buildNumberFieldRow('脂肪', _fatController, 'g'),
                const Divider(height: 1),
                _buildNumberFieldRow('碳水', _carbsController, 'g'),
              ],
            ),
            // 删除按钮
            if (widget.isEditMode) ...[
              const SizedBox(height: 16),
              _buildSection(
                title: '',
                children: [
                  InkWell(
                    onTap: () => setState(() => _showDeleteConfirm = true),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('删除食物', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildTextFieldRow(String label, TextEditingController controller, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(label),
          const Spacer(),
          SizedBox(
            width: 200,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              decoration: InputDecoration(
                hintText: isRequired ? '必填' : '',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberFieldRow(String label, TextEditingController controller, String unit) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(label),
          const Spacer(),
          SizedBox(
            width: 80,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                hintText: '0',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Text(unit, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  void _showCamera() {
    // TODO: 显示相机
  }

  void _showImagePicker() {
    // TODO: 显示图片选择器
  }

  void _saveFood() {
    final data = {
      'name': _nameController.text,
      'brand': _brandController.text,
      'calories': double.tryParse(_caloriesController.text) ?? 0,
      'protein': double.tryParse(_proteinController.text) ?? 0,
      'fat': double.tryParse(_fatController.text) ?? 0,
      'carbs': double.tryParse(_carbsController.text) ?? 0,
      'imageData': _selectedImage,
    };
    widget.onSave?.call(data);
    widget.onDismiss();
  }

  void _deleteFood() {
    // TODO: 删除食物
    widget.onDismiss();
  }
}
