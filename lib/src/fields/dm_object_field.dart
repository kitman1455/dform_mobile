import 'package:dform_core/dform_core.dart';
import 'package:flutter/widgets.dart';

import '../widgets/dm_group.dart';
import 'dm_array_fields.dart';

/// 子表单（object 容器）字段：`type: object` 且无 `x-component` 的节点。
///
/// 值聚合（Map）与级联校验直接复用 core 的 [DFormNestedFormField]，
/// 外层用 [DMGroup] 卡片呈现移动端视觉。读 core 后的判断与取舍：
/// * core 的 `_NestedFieldFrame` **只画标题、不画卡片**，且标题样式取自
///   core 的 [DFormThemeData]（不读 DM 主题，暗色下颜色错位）；因此这里
///   传一份去掉 title 的 [FormItem] 副本给 core，标题改由 [DMGroup]
///   用 DM 主题渲染，避免「重复标题 + 错色」；
/// * 内层字段用 [buildDMChildFields] 映射成移动端字段组件：若走 core
///   默认的 `items:` 渲染，会回落 core 自带字段组件（主题不跟随 DM）；
/// * 副本保留 name / type / required / 校验等属性，值绑定与级联校验不变；
///   仅嵌套必填提示里的 `{title}` 会缺标题（v1 取舍）。
/// * 本版不做全屏子表单页，后续迭代再补。
class DMObjectField extends StatelessWidget {
  const DMObjectField({super.key, required this.formItem});

  ///object 容器节点（children 为子字段模板）
  final FormItem formItem;

  @override
  Widget build(BuildContext context) {
    final title = formItem.titleWithoutColon;
    final fields = buildDMChildFields(formItem.children);
    return DMGroup(
      title: title.isEmpty ? null : title,
      children: [
        DFormNestedFormField(
          formItem: dmFormItemWithoutTitle(formItem),
          builder: (_, __) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: fields,
          ),
        ),
      ],
    );
  }
}

/// 复制一份去掉标题的 [FormItem]，供 core 嵌套字段使用。
///
/// core 的 `_NestedFieldFrame` 自带 core 主题样式的标题，移动端改由
/// DM 主题渲染标题（[DMGroup] / caption），避免重复与错色；
/// 名称、类型、必填、校验等其余属性原样保留，不影响值绑定与校验。
FormItem dmFormItemWithoutTitle(FormItem source) {
  return FormItem(
    originalJsonMap: source.originalJsonMap,
    component: source.component,
    decorator: source.decorator,
    display: source.display,
    name: source.name,
    pattern: source.pattern,
    componentProps: source.componentProps,
    type: source.type,
    title: null,
    index: source.index,
    required: source.required,
    reaction: source.reaction,
    defaultValue: source.defaultValue,
    validatorRules: source.validatorRules,
    content: source.content,
    staticValue: source.staticValue,
    children: source.children,
  );
}
