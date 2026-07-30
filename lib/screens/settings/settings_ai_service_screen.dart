import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../models/user/app_settings.dart';
import '../../providers/providers.dart';
import '../../viewmodels/settings_viewmodel.dart';
import 'settings_page_scaffold.dart';

class SettingsAiServiceScreen extends ConsumerWidget {
  final SettingsViewState state;
  final SettingsViewModel viewModel;

  const SettingsAiServiceScreen({
    super.key,
    required this.state,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentState = ref.watch(settingsViewModelProvider);
    final currentViewModel = ref.read(settingsViewModelProvider.notifier);
    final settings = currentState.settings;

    return SettingsPageScaffold(
      title: 'AI 服务设置',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.base,
          AppSpacing.pageHorizontal,
          AppSpacing.huge * 2,
        ),
        children: [
          _AiSection(
            title: '图像识别服务',
            footer: '图像识别由食光机官方 AI 提供，调整参数可影响识别速度与精度。',
            child: _AiCard(
              children: [
                _MenuRow(
                  title: '图片分析模式',
                  value: _imageDetailLabel(settings.volcengineImageDetail),
                  onTap: () => _showImageDetailPicker(
                    context,
                    currentValue: settings.volcengineImageDetail,
                    onSelected: (value) => currentViewModel.updateAiSettings(
                        volcengineImageDetail: value),
                  ),
                ),
                if (settings.volcengineImageDetail == 'high')
                  const _HintRow(
                    text: '高精度模式会传输更多图像细节，识别更充分，但响应时间通常更长。',
                  ),
                _MenuRow(
                  title: '估重模式',
                  value: _thinkingModeLabel(settings.volcengineThinkingMode),
                  onTap: () => _showThinkingModePicker(
                    context,
                    currentValue: settings.volcengineThinkingMode,
                    onSelected: (value) => currentViewModel.updateAiSettings(
                      volcengineThinkingMode: value,
                    ),
                  ),
                ),
                if (settings.volcengineThinkingMode == 'enabled')
                  const _HintRow(
                    text: '开启后会优先尝试更完整的推理链路，适合复杂菜品，但会增加等待时间。',
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          _AiSection(
            title: '对话服务',
            footer: settings.llmProvider == LlmProvider.supabase
                ? '选择并配置用于健康咨询的 AI 模型。官方服务无需额外配置。'
                : '切换到第三方服务后，请确保 API Key、模型名称与接入地址都已填写完整。',
            child: _AiCard(
              children: [
                _MenuRow(
                  title: 'AI 服务商',
                  value: settings.llmProvider.label,
                  onTap: () => _showProviderPicker(
                    context,
                    currentProvider: settings.llmProvider,
                    onSelected: (value) =>
                        currentViewModel.updateAiSettings(llmProvider: value),
                  ),
                ),
                ..._providerRows(
                  context,
                  settings: settings,
                  viewModel: currentViewModel,
                ),
                _PromptEditorRow(
                  label: '自定义提示词',
                  value: settings.customSystemPrompt,
                  placeholder: '你可以补充口味偏好、回复语气或特别关注的健康目标。',
                  onTap: () => _showMultilineEditDialog(
                    context,
                    title: '自定义提示词',
                    initialValue: settings.customSystemPrompt,
                    placeholder: '你可以补充口味偏好、回复语气或特别关注的健康目标。',
                    onConfirm: (value) => currentViewModel.updateAiSettings(
                        customSystemPrompt: value),
                  ),
                ),
              ],
            ),
          ),
          if (settings.llmProvider != LlmProvider.supabase) ...[
            const SizedBox(height: AppSpacing.sectionSpacing),
            _AiSection(
              title: '连接测试',
              child: _AiCard(
                children: [
                  _ActionRow(
                    title: '测试连接',
                    trailingIcon: Icons.network_check_rounded,
                    onTap: () => _showInfoSheet(
                      context,
                      title: '连接测试即将开放',
                      description:
                          'Flutter 版会在后续接入真实 LLM 服务后补齐网络测试。当前这轮先把 AI 服务设置页的结构与配置项对齐到 iOS。',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AiSection extends StatelessWidget {
  static const double _sectionTitleFontSize = 20;

  final String title;
  final Widget child;
  final String? footer;

  const _AiSection({
    required this.title,
    required this.child,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.base),
          child: Text(
            title,
            style: AppTextStyles.title3.copyWith(
              fontSize: _sectionTitleFontSize,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        child,
        if (footer != null) ...[
          const SizedBox(height: AppSpacing.base),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.base),
            child: Text(
              footer!,
              style: AppTextStyles.title3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _AiCard extends StatelessWidget {
  final List<Widget> children;

  const _AiCard({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: children
            .expand((child) => [
                  child,
                  if (child != children.last) const _CardDivider(),
                ])
            .toList(),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  static const double _titleFontSize = 20;
  static const double _valueFontSize = 19;

  final String title;
  final String value;
  final VoidCallback onTap;

  const _MenuRow({
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl + AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title2.copyWith(
                  fontSize: _titleFontSize,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.base),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title2.copyWith(
                  fontSize: _valueFontSize,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _HintRow extends StatelessWidget {
  static const double _hintFontSize = 12;

  final String text;

  const _HintRow({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.base,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Text(
        text,
        style: AppTextStyles.caption1.copyWith(
          fontSize: _hintFontSize,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  static const double _titleFontSize = 20;

  final String title;
  final IconData trailingIcon;
  final VoidCallback onTap;

  const _ActionRow({
    required this.title,
    required this.trailingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl + AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title2.copyWith(
                  fontSize: _titleFontSize,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              trailingIcon,
              color: AppColors.textSecondary,
              size: 30,
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptEditorRow extends StatelessWidget {
  static const double _labelFontSize = 12;
  static const double _editorFontSize = 18;

  final String label;
  final String value;
  final String placeholder;
  final VoidCallback onTap;

  const _PromptEditorRow({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = value.trim().isEmpty ? placeholder : value.trim();
    final displayColor =
        value.trim().isEmpty ? AppColors.separator : AppColors.textPrimary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.caption1.copyWith(
                fontSize: _labelFontSize,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 152),
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.6),
                border: Border.all(
                  color: AppColors.separator.withValues(alpha: 0.45),
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Text(
                displayText,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title3.copyWith(
                  fontSize: _editorFontSize,
                  color: displayColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoValueRow extends StatelessWidget {
  static const double _titleFontSize = 20;
  static const double _valueFontSize = 18;

  final String title;
  final String value;
  final VoidCallback onTap;

  const _InfoValueRow({
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl + AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title2.copyWith(
                  fontSize: _titleFontSize,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.base),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title3.copyWith(
                  fontSize: _valueFontSize,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.separator,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: AppSpacing.xl,
      endIndent: AppSpacing.xl,
      color: AppColors.separator.withValues(alpha: 0.55),
    );
  }
}

List<Widget> _providerRows(
  BuildContext context, {
  required AppSettings settings,
  required SettingsViewModel viewModel,
}) {
  switch (settings.llmProvider) {
    case LlmProvider.supabase:
      return const [];
    case LlmProvider.gemini:
      return [
        _InfoValueRow(
          title: '接入地址',
          value: 'Google API',
          onTap: () => _showInfoSheet(
            context,
            title: 'Google API',
            description: 'Gemini 方案默认走 Google 官方 API，无需单独修改接入域名。',
          ),
        ),
        _InfoValueRow(
          title: 'API Key',
          value: _maskedValue(settings.geminiApiKey),
          onTap: () => _showTextEditDialog(
            context,
            title: 'Gemini API Key',
            initialValue: settings.geminiApiKey,
            placeholder: '请输入 Gemini API Key',
            onConfirm: (value) =>
                viewModel.updateAiSettings(geminiApiKey: value),
          ),
        ),
        _InfoValueRow(
          title: '模型名称',
          value: settings.geminiModelName,
          onTap: () => _showTextEditDialog(
            context,
            title: 'Gemini 模型名称',
            initialValue: settings.geminiModelName,
            placeholder: '例如 gemini-2.0-flash',
            onConfirm: (value) =>
                viewModel.updateAiSettings(geminiModelName: value),
          ),
        ),
      ];
    case LlmProvider.deepSeek:
      return [
        _InfoValueRow(
          title: '接入地址',
          value: 'api.deepseek.com',
          onTap: () => _showInfoSheet(
            context,
            title: 'DeepSeek',
            description: 'DeepSeek 默认走官方接口地址 `api.deepseek.com`。',
          ),
        ),
        _InfoValueRow(
          title: 'API Key',
          value: _maskedValue(settings.deepSeekApiKey),
          onTap: () => _showTextEditDialog(
            context,
            title: 'DeepSeek API Key',
            initialValue: settings.deepSeekApiKey,
            placeholder: '请输入 DeepSeek API Key',
            onConfirm: (value) =>
                viewModel.updateAiSettings(deepSeekApiKey: value),
          ),
        ),
        _InfoValueRow(
          title: '模型名称',
          value: settings.deepSeekModelName,
          onTap: () => _showTextEditDialog(
            context,
            title: 'DeepSeek 模型名称',
            initialValue: settings.deepSeekModelName,
            placeholder: '例如 deepseek-chat',
            onConfirm: (value) =>
                viewModel.updateAiSettings(deepSeekModelName: value),
          ),
        ),
      ];
    case LlmProvider.openAI:
      return [
        _InfoValueRow(
          title: '接入地址',
          value: 'api.openai.com',
          onTap: () => _showInfoSheet(
            context,
            title: 'OpenAI',
            description: 'OpenAI 默认走官方接口地址 `api.openai.com`。',
          ),
        ),
        _InfoValueRow(
          title: 'API Key',
          value: _maskedValue(settings.openAiApiKey),
          onTap: () => _showTextEditDialog(
            context,
            title: 'OpenAI API Key',
            initialValue: settings.openAiApiKey,
            placeholder: '请输入 OpenAI API Key',
            onConfirm: (value) =>
                viewModel.updateAiSettings(openAiApiKey: value),
          ),
        ),
        _InfoValueRow(
          title: '模型名称',
          value: settings.openAiModelName,
          onTap: () => _showTextEditDialog(
            context,
            title: 'OpenAI 模型名称',
            initialValue: settings.openAiModelName,
            placeholder: '例如 gpt-4o-mini',
            onConfirm: (value) =>
                viewModel.updateAiSettings(openAiModelName: value),
          ),
        ),
      ];
    case LlmProvider.custom:
      return [
        _InfoValueRow(
          title: 'Base URL',
          value:
              settings.customBaseUrl.isEmpty ? '未设置' : settings.customBaseUrl,
          onTap: () => _showTextEditDialog(
            context,
            title: 'Base URL',
            initialValue: settings.customBaseUrl,
            placeholder: '例如 https://api.example.com/v1',
            onConfirm: (value) =>
                viewModel.updateAiSettings(customBaseUrl: value),
          ),
        ),
        _InfoValueRow(
          title: 'API Key',
          value: _maskedValue(settings.customApiKey),
          onTap: () => _showTextEditDialog(
            context,
            title: 'Custom API Key',
            initialValue: settings.customApiKey,
            placeholder: '请输入 API Key',
            onConfirm: (value) =>
                viewModel.updateAiSettings(customApiKey: value),
          ),
        ),
        _InfoValueRow(
          title: '模型名称',
          value: settings.customModelName.isEmpty
              ? '未设置'
              : settings.customModelName,
          onTap: () => _showTextEditDialog(
            context,
            title: 'Custom 模型名称',
            initialValue: settings.customModelName,
            placeholder: '请输入模型名称',
            onConfirm: (value) =>
                viewModel.updateAiSettings(customModelName: value),
          ),
        ),
      ];
  }
}

Future<void> _showImageDetailPicker(
  BuildContext context, {
  required String currentValue,
  required Future<void> Function(String value) onSelected,
}) async {
  final value = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('快速识别 (Low)'),
              trailing: currentValue == 'low'
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop('low'),
            ),
            ListTile(
              title: const Text('精细识别 (High)'),
              trailing: currentValue == 'high'
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop('high'),
            ),
          ],
        ),
      );
    },
  );

  if (value != null) {
    await onSelected(value);
  }
}

Future<void> _showThinkingModePicker(
  BuildContext context, {
  required String currentValue,
  required Future<void> Function(String value) onSelected,
}) async {
  final value = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('快速估算 (Disabled)'),
              trailing: currentValue == 'disabled'
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop('disabled'),
            ),
            ListTile(
              title: const Text('深度估算 (Enabled)'),
              trailing: currentValue == 'enabled'
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop('enabled'),
            ),
          ],
        ),
      );
    },
  );

  if (value != null) {
    await onSelected(value);
  }
}

Future<void> _showProviderPicker(
  BuildContext context, {
  required LlmProvider currentProvider,
  required Future<void> Function(LlmProvider provider) onSelected,
}) async {
  final provider = await showModalBottomSheet<LlmProvider>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: LlmProvider.values.map((item) {
            return ListTile(
              title: Text(item.label),
              trailing: item == currentProvider
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.of(context).pop(item),
            );
          }).toList(),
        ),
      );
    },
  );

  if (provider != null) {
    await onSelected(provider);
  }
}

Future<void> _showTextEditDialog(
  BuildContext context, {
  required String title,
  required String initialValue,
  required String placeholder,
  required Future<void> Function(String value) onConfirm,
}) async {
  final controller = TextEditingController(text: initialValue);
  final value = await showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: placeholder,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('保存'),
          ),
        ],
      );
    },
  );

  if (value != null) {
    await onConfirm(value);
  }
}

Future<void> _showMultilineEditDialog(
  BuildContext context, {
  required String title,
  required String initialValue,
  required String placeholder,
  required Future<void> Function(String value) onConfirm,
}) async {
  const dialogWidth = 420.0;
  final controller = TextEditingController(text: initialValue);
  final value = await showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: dialogWidth,
          child: TextField(
            controller: controller,
            autofocus: true,
            maxLines: 6,
            minLines: 4,
            decoration: InputDecoration(
              hintText: placeholder,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('保存'),
          ),
        ],
      );
    },
  );

  if (value != null) {
    await onConfirm(value);
  }
}

void _showInfoSheet(
  BuildContext context, {
  required String title,
  required String description,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cardBg,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.huge,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                description,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

String _imageDetailLabel(String value) {
  switch (value) {
    case 'high':
      return '精细识别 (High)';
    case 'low':
    default:
      return '快速识别 (Low)';
  }
}

String _thinkingModeLabel(String value) {
  switch (value) {
    case 'enabled':
      return '深度估算 (Enabled)';
    case 'disabled':
    default:
      return '快速估算 (Disabled)';
  }
}

String _maskedValue(String value) {
  if (value.trim().isEmpty) {
    return '未设置';
  }
  if (value.length <= 8) {
    return '已填写';
  }
  return '${value.substring(0, 4)}••••${value.substring(value.length - 4)}';
}
