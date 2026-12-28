import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:swms_finish_goods/core/errors/exceptions.dart';
import 'package:swms_finish_goods/core/localization/generated/locale_keys.g.dart';
import 'package:swms_finish_goods/core/resources/app_dimens.dart';
import 'package:swms_finish_goods/core/utils/pda/pda_provider.dart';
import 'package:swms_finish_goods/core/widgets/buttons/app_button.dart';
import 'package:swms_finish_goods/core/widgets/buttons/back_icon_button.dart';
import 'package:swms_finish_goods/core/widgets/common/app_error_view.dart';
import 'package:swms_finish_goods/core/widgets/common/app_loading.dart';
import 'package:swms_finish_goods/core/widgets/common/app_stepper_bar.dart';
import 'package:swms_finish_goods/core/widgets/common/app_top_bar.dart';
import 'package:swms_finish_goods/core/widgets/dialogs/app_alert_dialog.dart';
import 'package:swms_finish_goods/core/widgets/dialogs/app_toast_helper.dart';
import 'package:swms_finish_goods/features/pallet/presentation/dialogs/storage_info_dialog.dart';
import 'package:swms_finish_goods/features/pallet/presentation/providers/pallet_flow.dart';
import 'package:swms_finish_goods/features/pallet/presentation/providers/pallet_flow_notifier.dart';
import 'package:swms_finish_goods/features/pallet/presentation/providers/pallet_flow_state.dart';
import 'package:swms_finish_goods/features/pallet/presentation/utils/pallet_i18n.dart';
import 'package:swms_finish_goods/features/pallet/presentation/widgets/flow/pallet_flow_action_body.dart';
import 'package:swms_finish_goods/features/pallet/presentation/widgets/flow/pallet_flow_scan_body.dart';
import 'package:swms_finish_goods/features/pallet/presentation/widgets/flow/pallet_list_move_card.dart';
import 'package:swms_finish_goods/features/receiving/presentation/widgets/receiving_bottom_hint.dart';

// ─────────────────────────────────────────────────────────────
//  Trang dùng chung cho Vị trí tạm / Lưu kho / Chuyển-Out.
//  Route thật (TempLocationScreen, StoringScreen, WarehouseMoveScreen)
//  chỉ là wrapper truyền [flow] vào đây.
//
//  Bước 1: quét mã pallet -> lookup by-lot-no (include theo flow).
//  Bước 2: chọn hành động -> quét vị trí (nếu cần) -> xác nhận.
//          Riêng Lưu kho: gọi thêm .../storage-suggestion ở nền.
//  Xong  : tự quay lại bước 1 để quét pallet tiếp.
// ─────────────────────────────────────────────────────────────

class PalletFlowPage extends ConsumerStatefulWidget {
  const PalletFlowPage({super.key, required this.flow, this.lotNo});

  final PalletFlow flow;

  /// Nếu truyền sẵn (từ Pallet Detail) thì tự lookup, bỏ bước quét.
  final String? lotNo;

  @override
  ConsumerState<PalletFlowPage> createState() => _PalletFlowPageState();
}

class _PalletFlowPageState extends ConsumerState<PalletFlowPage> {
  StreamSubscription<String>? _sub;

  /// Đang xử lý 1 mã (gọi API / đang mở popup) → bỏ qua mã quét chen vào,
  /// tránh PDA bắn liên tiếp mở nhiều popup chồng nhau.
  bool _busy = false;

  PalletFlowNotifierProvider get _provider => palletFlowProvider(widget.flow);
  PalletFlowNotifier get _notifier => ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    _listen();
    final lot = widget.lotNo;
    if (lot != null && lot.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _handleScan(lot.trim());
      });
    }
  }

  Future<void> _listen() async {
    final pda = await ref.read(pdaProvider.future);
    _sub = pda.scanStream.listen((data) {
      if (!mounted) return;
      _handleScan(data);
    });
  }

  Future<void> _handleScan(String data) async {
    if (_busy) return;
    _busy = true;
    try {
      final code = data.trim();
      final others = await _notifier.onScan(code);
      if (!mounted || others == null || others.isEmpty) return;

      final ok = await _confirmShared(code, others);
      if (ok == true && mounted) _notifier.confirmLocator(code);
    } finally {
      _busy = false;
    }
  }

  Future<bool?> _confirmShared(String locatorCode, List<String> others) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AppAlertDialog(
        type: AppAlertDialogType.confirm,
        title: LocaleKeys.pallet_flow_locator_occupied_title.tr(),
        message: LocaleKeys.pallet_flow_locator_occupied_message.tr(
          args: [locatorCode, others.join(', ')],
        ),
        confirmText: LocaleKeys.pallet_flow_locator_occupied_confirm.tr(),
        cancelText: LocaleKeys.common_cancel.tr(),
      ),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _submit() async {
    // Khu tập kết: đang cầm pallet list (cả cọc) -> chuyển mọi pallet của cọc.
    if (ref.read(_provider).palletList != null) {
      await _submitPalletList();
      return;
    }

    final result = await _notifier.submit();
    if (!mounted || result == null) return;

    // Out kho không có vị trí đích: dùng `pallet_flow_done_to` thì câu thông
    // báo thành "... tới ''".
    final text = result.isRelease
        ? LocaleKeys.pallet_flow_done_release.tr(
      args: [result.lotNo, result.fromLocatorCode ?? ''],
    )
        : LocaleKeys.pallet_flow_done_to.tr(
      args: [result.lotNo, result.toLocatorCode ?? ''],
    );

    AppToastHelper.toast(
      context,
      message: result.hasWarning ? '$text\n${result.warning}' : text,
      type: result.hasWarning ? .warning : .info,
    );
  }

  Future<void> _submitPalletList() async {
    final r = await _notifier.submitPalletList();
    if (!mounted || r == null) return;

    final text = LocaleKeys.pallet_flow_list_done.tr(
      args: [r.moved.length.toString(), r.columnCode, r.toLocatorCode],
    );
    AppToastHelper.toast(
      context,
      message: r.hasWarning ? '$text\n${r.warning}' : text,
      type: r.hasWarning ? .warning : .info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);

    return Scaffold(
      appBar: AppTopBar(
        title: widget.flow.titleKey.tr(),
        subtitle: widget.flow.subtitleKey.tr(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimens.md),
        child: Column(
          children: [
            AppStepperBar(
              current: state.step.number,
              steps: [
                StepItem(LocaleKeys.pallet_flow_step_scan.tr()),
                StepItem(LocaleKeys.pallet_flow_step_action.tr()),
              ],
              // Chỉ cho lùi về bước 1; muốn sang bước 2 phải quét pallet.
              onStepTap: (i) {
                if (i == 1) _notifier.goStep(1);
              },
            ),
            const SizedBox(height: AppDimens.sm),
            Expanded(child: _buildBody(state)),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottom(state),
    );
  }

  Widget _buildBody(PalletFlowState state) {
    switch (state.step) {
      case PalletFlowStep.scanPallet:
      // Loading / lỗi lookup hiện inline ở bước 1 (từ executePartial).
        return switch (state.pallet) {
          AsyncLoading() => const AppLoading(),
          AsyncError(:final error) => AppErrorView.page(
            message: _errorMessage(error),
            onRetry: _notifier.retry,
          ),
          _ => const PalletFlowScanBody(),
        };

      case PalletFlowStep.action:
        final list = state.palletList;
        if (list != null) {
          return PalletListMoveCard(
            list: list,
            scannedLocatorCode: state.scannedLocatorCode,
          );
        }
        final pallet = state.currentPallet;
        if (pallet == null) return const SizedBox.shrink();

        // Mục 10 (24/12) — radio chọn loại hàng, CHỈ luồng Vị trí tạm.
        //
        // Đặt ở đây, bọc ngoài PalletFlowActionBody, thay vì luồn thêm hai tham
        // số vào chính nó: widget đó dùng chung cho mọi luồng (Lưu kho, Chuyển
        // vị trí, Khu tập kết, Out kho), mà loại hàng chỉ là chuyện của lượt FA
        // giao hàng. Thêm tham số vào widget dùng chung để phục vụ một luồng là
        // bắt bốn luồng kia mang theo thứ chúng không dùng.
        //
        // Dựng TRƯỚC khi quét vị trí: server đóng dấu rồi mới chạy cổng chặn,
        // nên người FA phải chọn xong trước khi bấm lưu.
        final body = PalletFlowActionBody(
          pallet: pallet,
          actions: state.actions,
          action: state.action,
          scannedLocatorCode: state.scannedLocatorCode,
          onActionChanged: _notifier.selectAction,
          onClearLocator: _notifier.clearLocator,
          // Gợi ý vị trí lưu kho — các màn khác giữ AsyncData(null) nên khối
          // gợi ý tự ẩn, không cần rẽ nhánh theo flow ở đây.
          suggestion: state.suggestion,
          palletHeightCm: state.palletHeightCm,
          masterDraft: state.masterDraft,
          onRetrySuggestion: _notifier.reloadSuggestion,
          onStorageInfoSaved: _onStorageInfoSaved,
        );

        if (widget.flow != PalletFlow.tempLocation) return body;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ChonLoaiHang(
              chon: state.palletKind,
              doiChon: _notifier.setPalletKind,
            ),
            const SizedBox(height: AppDimens.md),
            body,
          ],
        );
    }
  }

  Widget _buildBottom(PalletFlowState state) {
    switch (state.step) {
      case PalletFlowStep.scanPallet:
        return ReceivingBottomHint(
          text: LocaleKeys.pallet_flow_scan_pallet_to_start.tr(),
        );

      case PalletFlowStep.action:
        final action = state.action;
        final label =
        (action?.submitKey ?? LocaleKeys.pallet_flow_choose_action).tr();

        return ReceivingBottomHint(
          child: Row(
            children: [
              BackIconButton(onPressed: () => _notifier.goStep(1)),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                child: AppButton(
                  label: label,
                  variant: AppButtonVariant.success,
                  icon: Icons.check_rounded,
                  isFullWidth: false,
                  onPressed: state.canSubmit ? _submit : null,
                ),
              ),
            ],
          ),
        );
    }
  }

  /// Người dùng vừa bấm Xác nhận ở dialog bổ sung thông tin lưu kho.
  ///
  /// Hai tab ghi vào hai chỗ khác hẳn nhau:
  ///   - "Nhập kích thước": chiều cao của RIÊNG pallet đang cầm, chỉ nằm trong
  ///     state rồi gửi kèm query khi xin gợi ý.
  ///   - "Khai báo master": PATCH thẳng master.models — có tác dụng cho mọi
  ///     pallet cùng model về sau, nên đi qua overlay + báo lỗi rõ ràng.
  ///
  /// Không dùng `switch` biểu thức ở đây vì cả hai nhánh đều là lời gọi trả
  /// Futurevoid>; `switch` câu lệnh (không cần `break` ở Dart 3) là đúng hình.
  void _onStorageInfoSaved(StorageInfoResult r) {
    switch (r.mode) {
      case StorageInfoMode.dimension:
        _notifier.setPalletHeight(r.heightCm);
      case StorageInfoMode.master:
        _notifier.saveMasterSuggestion(
          suggestAreaId: r.suggestAreaId,
          suggestRackRow: r.suggestRackRow,
        );
    }
  }

  String _errorMessage(Object error) =>
      error is AppException ? error.message : LocaleKeys.pallet_flow_load_error.tr();
}

/// Mục 10 (24/12) — ba ô radio chọn loại hàng lúc FA giao vào khu nhận hàng.
///
/// Tem Pallet ID in ra từ màn Web là TEM TRẮNG: không còn chọn loại lúc in nữa.
/// Lượt quét vào vị trí khu nhận hàng là lần duy nhất hệ thống gặp người biết
/// pallet này dùng vào việc gì, nên dấu loại được đóng ở đây.
///
/// `normal` ở server nghĩa là KHÔNG ĐÁNH DẤU GÌ, không phải một dấu thứ ba —
/// nên để sẵn ô này không làm đổi pallet nào, và nó an toàn làm mặc định.
class _ChonLoaiHang extends StatelessWidget {
  const _ChonLoaiHang({required this.chon, required this.doiChon});

  final String chon;
  final ValueChanged<String> doiChon;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    Widget o(String ma, String nhan) => Expanded(
          child: InkWell(
            onTap: () => doiChon(ma),
            borderRadius: BorderRadius.circular(AppDimens.rBtn),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppDimens.sm),
              child: Column(
                children: [
                  // CHẤM TRÒN, KHÔNG PHẢI Radio (28/12).
                  //
                  // Radio.groupValue/onChanged đã deprecated (Flutter > 3.32,
                  // phải bọc RadioGroup). Nhưng ở đây Radio vốn đã KHÔNG làm
                  // việc chọn: InkWell bọc ngoài mới gọi doiChon(ma), còn
                  // onChanged của Radio chỉ lặp lại đúng việc đó. Nó chỉ còn là
                  // cái chấm hiển thị. Nên bỏ hẳn widget thay vì dựng thêm một
                  // tầng RadioGroup để nuôi một tham số không ai đọc.
                  //
                  // Icons.radio_button_checked chính là glyph mà Material vẽ
                  // cho Radio, nên nhìn không khác đi. Dự án đã dùng khuôn này
                  // ở merge_candidates_card.dart và pallet_stack_page.dart.
                  //
                  // ĐÁNH ĐỔI: mất nhãn ngữ nghĩa "radio button" cho trình đọc
                  // màn hình. PDA kho không dùng trình đọc màn hình nên chấp
                  // nhận được — nếu sau này cần thì bọc Semantics(inMutuallyExclusiveGroup: true).
                  Icon(
                    chon == ma
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: chon == ma ? c.primary : c.outline,
                  ),
                  Text(
                    nhan,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight:
                              chon == ma ? FontWeight.w700 : FontWeight.w400,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleKeys.pallet_flow_kind_title.tr(),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              LocaleKeys.pallet_flow_kind_hint.tr(),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: c.onSurfaceVariant),
            ),
            const SizedBox(height: AppDimens.sm),
            Row(
              children: [
                o('normal', LocaleKeys.pallet_flow_kind_normal.tr()),
                o('rework', LocaleKeys.pallet_flow_kind_rework.tr()),
                o('stop', LocaleKeys.pallet_flow_kind_stop.tr()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
