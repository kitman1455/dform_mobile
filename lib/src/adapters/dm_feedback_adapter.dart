import 'package:dform_core/dform_core.dart';
import 'package:flutter/widgets.dart';

import '../widgets/dm_feedback.dart';

/// 把 [DFormFeedback] 接到移动端 Toast 上。
///
/// 安装后 `controller.submit()` 的失败提示走 DMToast；
/// 未安装时 dform_core 回退旧版交互实现。
class DMFeedback extends DFormFeedback {
  const DMFeedback();

  ///安装为全局反馈实现
  static void install() {
    DFormFeedback.instance = const DMFeedback();
  }

  @override
  void showMessage(BuildContext context, String message) {
    DMToast.show(context, message);
  }
}
