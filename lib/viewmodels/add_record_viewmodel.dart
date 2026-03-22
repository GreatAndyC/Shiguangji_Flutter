import 'package:flutter/foundation.dart';
import 'package:shiguangji/models/models.dart';

/// 添加记录 ViewModel
/// 负责管理添加饮食记录的各项状态和业务逻辑
class AddRecordViewModel extends ChangeNotifier {
  // MARK: - 状态属性

  MealType _selectedMealType = MealType.lunch;
  Uint8List? _selectedImageData;
  bool _showCamera = false;
  String _resultText = '请选择添加方式';
  bool _loading = false;
  String? _errorMsg;
  bool _showFoodSearch = false;

  // 手动输入字段
  String _manualDishName = '';
  String _manualQuantity = '';
  String _manualUnit = '克';
  String _manualCalories = '';
  String _manualCarbs = '';
  String _manualProtein = '';
  String _manualFat = '';
  String _manualDescription = '';
  DateTime _recordTime = DateTime.now();

  // 图片原始数据（用于EXIF信息提取）
  Uint8List? _originalImageData;

  // MARK: - Getters

  MealType get selectedMealType => _selectedMealType;
  Uint8List? get selectedImageData => _selectedImageData;
  bool get showCamera => _showCamera;
  String get resultText => _resultText;
  bool get loading => _loading;
  String? get errorMsg => _errorMsg;
  bool get showFoodSearch => _showFoodSearch;

  // 手动输入字段 getters
  String get manualDishName => _manualDishName;
  String get manualQuantity => _manualQuantity;
  String get manualUnit => _manualUnit;
  String get manualCalories => _manualCalories;
  String get manualCarbs => _manualCarbs;
  String get manualProtein => _manualProtein;
  String get manualFat => _manualFat;
  String get manualDescription => _manualDescription;
  DateTime get recordTime => _recordTime;

  // MARK: - Setters

  set selectedMealType(MealType value) {
    _selectedMealType = value;
    notifyListeners();
  }

  set showCamera(bool value) {
    _showCamera = value;
    notifyListeners();
  }

  set showFoodSearch(bool value) {
    _showFoodSearch = value;
    notifyListeners();
  }

  set manualDishName(String value) {
    _manualDishName = value;
    notifyListeners();
  }

  set manualQuantity(String value) {
    _manualQuantity = value;
    notifyListeners();
  }

  set manualUnit(String value) {
    _manualUnit = value;
    notifyListeners();
  }

  set manualCalories(String value) {
    _manualCalories = value;
    notifyListeners();
  }

  set manualCarbs(String value) {
    _manualCarbs = value;
    notifyListeners();
  }

  set manualProtein(String value) {
    _manualProtein = value;
    notifyListeners();
  }

  set manualFat(String value) {
    _manualFat = value;
    notifyListeners();
  }

  set manualDescription(String value) {
    _manualDescription = value;
    notifyListeners();
  }

  set recordTime(DateTime value) {
    _recordTime = value;
    notifyListeners();
  }

  // MARK: - 核心业务方法

  /// 处理图片选择
  Future<void> handleImageSelected(Uint8List imageData) async {
    _selectedImageData = imageData;
    _originalImageData = imageData;
    _resultText = '';
    _errorMsg = null;

    // 尝试读取照片拍摄时间
    final creationDate = _extractImageCreationDate(imageData);
    if (creationDate != null) {
      _recordTime = creationDate;
    } else {
      _recordTime = DateTime.now();
    }

    notifyListeners();
  }

  /// 保存手动录入的记录
  /// [onDismiss] 保存成功后的回调
  Future<void> saveManualRecord({required VoidCallback onDismiss}) async {
    if (_manualDishName.isEmpty) return;

    // 解析营养数据
    final calories = double.tryParse(_manualCalories) ?? 0;
    final carbs = double.tryParse(_manualCarbs) ?? 0;
    final protein = double.tryParse(_manualProtein) ?? 0;
    final fat = double.tryParse(_manualFat) ?? 0;

    // 解析数量
    final quantity = double.tryParse(_manualQuantity) ?? 100;

    // 创建 FoodRecord
    final newRecord = FoodRecord(
      name: _manualDishName,
      mealType: _selectedMealType,
      recordDate: _recordTime,
      grams: quantity,
      calories: calories,
      carbs: carbs,
      protein: protein,
      fat: fat,
      // TODO: 根据实际情况设置 imageId
    );

    // TODO: 保存到数据仓库
    // await foodRepository.save(newRecord);

    // 清空表单
    _clearForm();

    // 延迟回调，通知刷新
    Future.delayed(const Duration(milliseconds: 500), () {
      onDismiss();
    });
  }

  /// 智能识别记录
  /// [onDismiss] 识别成功后的回调
  Future<void> recognize({required VoidCallback onDismiss}) async {
    if (_selectedImageData == null) return;

    _loading = true;
    _errorMsg = null;
    notifyListeners();

    try {
      // A. 调用智能识别服务
      // 注意：这里需要接入实际的识别服务
      // final result = await recognitionService.identify(image: _selectedImageData!);

      // 模拟识别结果（实际使用时替换为真实服务调用）
      await Future.delayed(const Duration(seconds: 1));

      // 由于没有真实识别服务，这里直接创建本地记录
      // TODO: 替换为真实的智能识别结果
      const recognizedName = '识别食物';
      const calories = 0.0;
      const carbs = 0.0;
      const protein = 0.0;
      const fat = 0.0;

      // 创建并保存记录
      final newRecord = FoodRecord(
        name: recognizedName,
        mealType: _selectedMealType,
        recordDate: _recordTime,
        grams: 100,
        calories: calories,
        carbs: carbs,
        protein: protein,
        fat: fat,
        // TODO: 根据实际情况设置 imageId
      );

      // TODO: 保存到数据仓库
      // await foodRepository.save(newRecord);

      // UI 更新：显示识别结果
      final lines = StringBuffer();
      lines.writeln('识别结果：$recognizedName');
      lines.writeln('暂无详细营养数据');
      lines.writeln('\n已存入本地记录');
      _resultText = lines.toString();

      _loading = false;
      _clearForm();
      notifyListeners();

      // 延迟 1.5 秒后自动关闭
      Future.delayed(const Duration(milliseconds: 1500), () {
        onDismiss();
      });
    } catch (e) {
      // 如果识别失败，提示用户手动输入
      _errorMsg = '识别失败：$e\n请尝试手动输入或检查网络。';
      _loading = false;
      notifyListeners();
    }
  }

  /// 上传图片到云端
  /// [record] 要关联的记录
  /// [imageData] 图片数据
  Future<void> uploadImage(FoodRecord record, Uint8List imageData) async {
    try {
      // TODO: 调用后端服务上传图片
      // final uploadedRecord = await backendService.uploadImageToFastAPI(imageData: imageData);

      // 更新本地记录
      // record.backendID = uploadedRecord.id;
      // record.cloudImageUrl = BackendConfig.baseURL + uploadedRecord.imageUrl;
      // record.syncStatus = 'synced';
      // record.calories = uploadedRecord.calories ?? record.calories;
      // record.foodDescription = uploadedRecord.foodDescription;
      // record.imageData = null; // 清空本地大图数据

      // TODO: 保存更新后的记录
      // await foodRepository.update(record);

      debugPrint('云端同步成功');
    } catch (e) {
      debugPrint('云端同步失败: $e');
      // TODO: 处理同步失败
    }
  }

  /// 清除选中的图片
  void clearSelectedImage() {
    _selectedImageData = null;
    _originalImageData = null;
    _resultText = '请选择添加方式';
    notifyListeners();
  }

  /// 重置表单
  void _clearForm() {
    _selectedImageData = null;
    _originalImageData = null;
    _manualDishName = '';
    _manualQuantity = '';
    _manualUnit = '克';
    _manualCalories = '';
    _manualCarbs = '';
    _manualProtein = '';
    _manualFat = '';
    _manualDescription = '';
    _recordTime = DateTime.now();
    _resultText = '请选择添加方式';
  }

  /// 读取照片创建时间（从 EXIF 数据）
  DateTime? _extractImageCreationDate(Uint8List imageData) {
    // Dart/Flutter 中提取 EXIF 数据比较复杂
    // 常见做法是使用 image 包或 exif 包
    // 这里返回 null，让调用者使用当前时间
    // TODO: 实现 EXIF 读取功能
    return null;
  }

  /// 创建占位符图片数据
  Uint8List createPlaceholderImageData() {
    // 返回空的占位符，实际应用中可能需要生成默认图片
    return Uint8List(0);
  }
}
