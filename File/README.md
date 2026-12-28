using Microsoft.Extensions.Localization;
using Swms.FinishGoods.API.Common.Business.Exceptions;
using Swms.FinishGoods.API.Features.Pallets.Business;
using Swms.FinishGoods.API.Features.ShipmentInstructions.DataAccess;
using Swms.FinishGoods.API.Features.StopShipments.Api;
using Swms.FinishGoods.API.Features.StopShipments.DataAccess;
using Swms.FinishGoods.API.Resource;
using Swms.FinishGoods.API.Shared.Business.Mail;
using Swms.FinishGoods.API.Shared.DataAccess;

namespace Swms.FinishGoods.API.Features.StopShipments.Business;

public class StopShipmentService
    : IStopShipmentService, IStopShipmentRuleGate, IStopShipmentReasonLookup
{
    /* Bốn mã sự kiện mail, khai trong mail.email_events bằng
       stop_shipment_schema.sql. Người nhận KHÔNG liệt kê trong code — khai ở
       màn Cấu hình email, nên thêm Quản lý kho Jupiter là thêm một dòng cấu
       hình chứ không phải build lại. */
    private const string MailRequested = "STOP_SHIPMENT_REQUESTED";
    private const string MailConfirmed = "STOP_SHIPMENT_CONFIRMED";
    private const string MailReleaseRequested = "STOP_SHIPMENT_RELEASE_REQUESTED";
    private const string MailReleased = "STOP_SHIPMENT_RELEASED";

    /// <summary>
    /// Quản lý FA đã duyệt đề nghị lấy hàng về — báo SCS vào duyệt tiếp.
    ///
    /// Thêm 24/12. Luồng TNTX vốn đã bắn mail ở đúng bước này
    /// (RETURN_BACK_FA_APPROVED), luồng dừng xuất thì không có lá nào, nên SCS
    /// chỉ biết có việc khi tình cờ mở phiếu ra xem. Đây là bước DUY NHẤT trong
    /// luồng back mà người phải hành động tiếp nằm ở bộ phận khác.
    /// </summary>
    /// <summary>
    /// Mục 1 (25/12) — DÙNG CHUNG cho cả bốn loại hàng, cùng mã với luồng TNTX.
    /// Xem ghi chú ở <c>ReturnMailEvents.FaBackApproved</c> bên Web.
    /// </summary>
    private const string MailBackFaApproved = "FA_BACK_FA_APPROVED";

    private readonly IStopShipmentRepository _repo;
    private readonly IShipmentInstructionRepository _siRepo;
    private readonly ICurrentUser _currentUser;
    private readonly IStringLocalizer<SharedResource> _localizer;
    private readonly IMailSender _mail;
    private readonly ILogger<StopShipmentService> _logger;
    private readonly string? _webBaseUrl;

    public StopShipmentService(
        IStopShipmentRepository repo,
        IShipmentInstructionRepository siRepo,
        ICurrentUser currentUser,
        IStringLocalizer<SharedResource> localizer,
        IMailSender mail,
        IConfiguration config,
        ILogger<StopShipmentService> logger)
    {
        _repo = repo;
        _siRepo = siRepo;
        _currentUser = currentUser;
        _localizer = localizer;
        _mail = mail;
        _logger = logger;
        _webBaseUrl = config["Web:BaseUrl"]?.TrimEnd('/');
    }

    private string? Actor => _currentUser.FullName;
    private string? ActorCode => _currentUser.EmployeeCode;

    // ═══════════════════════════════════════════════════════════════
    //  Đọc
    // ═══════════════════════════════════════════════════════════════

    public async Task<IReadOnlyList<StopShipmentSummaryResponse>> GetListAsync(
        string? status, string? scopeType, string? keyword)
        => (await _repo.GetListAsync(Trim(status), Trim(scopeType), keyword))
           .Select(StopShipmentSummaryResponse.From).ToList();

    public async Task<StopShipmentDetailResponse> GetAsync(long id)
    {
        var doc = await _repo.GetAsync(id)
                  ?? throw new NotFoundException(_localizer["StopShipment.NotFound"]);

        var pallets = await _repo.GetMatchingPalletsAsync(
            doc.ScopeType, doc.ScopeValue, doc.Id);

        return new StopShipmentDetailResponse(
            StopShipmentSummaryResponse.From(doc),
            doc.ConfirmComment, doc.ReleaseReason, doc.ReleaseComment, doc.CancelReason,
            doc.ReleasedTaskCount,
            pallets.Select(StopShipmentPalletResponse.From).ToList());
    }

    public async Task<StopShipmentPreviewResponse> PreviewAsync(string scopeType, string scopeValue)
    {
        scopeType = (scopeType ?? "").Trim();
        scopeValue = (scopeValue ?? "").Trim();
        EnsureScope(scopeType, scopeValue);

        var pallets = await _repo.GetMatchingPalletsAsync(scopeType, scopeValue);
        var live = await _repo.FindLiveByScopeAsync(scopeType, scopeValue);

        return new StopShipmentPreviewResponse(
            scopeType, scopeValue,
            pallets.Count,
            pallets.Count(p => p.StopShipment),
            pallets.Sum(p => p.SiPendingCount),
            pallets.Sum(p => p.SiPickedCount),
            live?.DocNo,
            pallets.Select(StopShipmentPalletResponse.From).ToList());
    }

    // ═══════════════════════════════════════════════════════════════
    //  Lập phiếu
    // ═══════════════════════════════════════════════════════════════

    public async Task<long> CreateAsync(CreateStopShipmentRequest request)
    {
        var scopeType = (request.ScopeType ?? "").Trim();
        var scopeValue = (request.ScopeValue ?? "").Trim();
        var reason = (request.Reason ?? "").Trim();

        EnsureScope(scopeType, scopeValue);
        if (reason.Length == 0)
            throw new BusinessRuleException(_localizer["StopShipment.ReasonRequired"]);

        // Hai phiếu cùng khoá một luật thì gỡ một phiếu vẫn không mở được hàng
        // (cờ tính theo "khớp ÍT NHẤT MỘT phiếu"), và người gỡ không hiểu vì
        // sao. Chặn ngay lúc lập, kèm số phiếu đang có để họ đi tìm đúng chỗ.
        var live = await _repo.FindLiveByScopeAsync(scopeType, scopeValue);
        if (live is not null)
            throw new BusinessRuleException(
                _localizer["StopShipment.AlreadyLive", live.DocNo]);

        // KHÔNG đòi phải có pallet nào khớp. Hàng chưa về kho vẫn lập phiếu
        // được — đó chính là nhánh Jupiter của flow: thông tin stop về trước
        // khi hàng về. Phiếu nằm sẵn, hàng về là tự khoá.
        // Lọc danh sách bỏ chọn NGAY Ở ĐÂY: id trùng nhau và id <= 0 đi xuống
        // tới câu INSERT sẽ thành dòng rác trong bảng loại trừ, mà bảng đó về
        // sau là căn cứ giải thích "vì sao pallet này không bị khoá".
        var boChon = (request.ExcludedPalletIds ?? Array.Empty<long>())
            .Where(x => x > 0)
            .Distinct()
            .ToList();

        var id = await _repo.CreateAsync(new StopShipmentDoc
        {
            ScopeType = scopeType,
            ScopeValue = scopeValue,
            Reason = reason,
        }, Actor, boChon);

        var doc = await _repo.GetAsync(id);
        if (doc is not null) await NotifyAsync(MailRequested, doc, null);

        return id;
    }

    // ═══════════════════════════════════════════════════════════════
    //  Bốn bước duyệt
    // ═══════════════════════════════════════════════════════════════

    public async Task ConfirmAsync(long id, StopShipmentActionRequest request)
    {
        var doc = await LoadAsync(id, StopDocStatuses.PendingScs);

        // Chốt danh sách pallet TRƯỚC khi đổi trạng thái: dùng để huỷ phân bổ
        // và để đếm. Cờ thì vẫn tính lại từ luật sau đó, nên danh sách này chỉ
        // là ảnh chụp phục vụ hai việc trên.
        var pallets = await _repo.GetMatchingPalletsAsync(
            doc.ScopeType, doc.ScopeValue, doc.Id);
        var palletIds = pallets.Select(p => p.PalletId).ToList();

        // Đổi trạng thái TRƯỚC khi tính lại cờ: hàm tính lại đọc doc_status để
        // biết phiếu nào đang hiệu lực. Đảo thứ tự là tính lại trên tập luật
        // chưa có phiếu này, và không pallet nào bị khoá.
        if (!await _repo.SetStatusAsync(
                id, StopDocStatuses.PendingScs, StopDocStatuses.Active,
                request.Comment?.Trim(), Actor))
            throw new BusinessRuleException(_localizer["StopShipment.StatusChanged"]);

        await _repo.RecomputeFlagsAsync(null, Actor, doc.DocNo, doc.Id);

        // Huỷ phân bổ những dòng SI còn CHỜ LẤY: chưa ai quét gì nên đó chỉ là
        // một lời hứa trên giấy, huỷ là vô hại và SI sẽ tự phân bổ lại sang lot
        // khác — đúng mũi "lấy hàng của lots khác" trong flow.
        //
        // Dòng ĐÃ LẤY thì KHÔNG tự xử lý. Hàng đã ra khỏi vị trí thật, nằm ở khu
        // vanning; huỷ hộ sẽ làm hệ thống nói pallet còn trong kho trong khi nó
        // không còn ở đó. Chúng được ĐẾM để cảnh báo trên phiếu và trong mail,
        // và đã bị chặn ở bước xếp lên container.
        var released = 0;
        foreach (var taskId in await _repo.GetPendingSiTaskIdsAsync(palletIds))
        {
            try
            {
                if (await _siRepo.ReleaseTaskAsync(taskId)) released++;
            }
            catch (Exception ex)
            {
                // Một dòng huỷ không được thì không làm đổ cả lượt duyệt: cờ đã
                // bật rồi, hàng đã khoá rồi. Ghi log để người vận hành gỡ tay.
                _logger.LogError(ex,
                    "Khong huy duoc dong giao viec SI {TaskId} khi duyet phieu {DocNo}.",
                    taskId, doc.DocNo);
            }
        }

        var picked = await _repo.CountPickedSiTasksAsync(palletIds);
        await _repo.SetConfirmCountsAsync(id, palletIds.Count, picked, released);

        var after = await _repo.GetAsync(id);
        if (after is not null) await NotifyAsync(MailConfirmed, after, null);
    }

    public async Task RequestReleaseAsync(long id, StopShipmentActionRequest request)
    {
        await LoadAsync(id, StopDocStatuses.Active);

        var reason = (request.Comment ?? "").Trim();
        if (reason.Length == 0)
            throw new BusinessRuleException(_localizer["StopShipment.ReleaseReasonRequired"]);

        if (!await _repo.SetStatusAsync(
                id, StopDocStatuses.Active, StopDocStatuses.PendingRelease, reason, Actor))
            throw new BusinessRuleException(_localizer["StopShipment.StatusChanged"]);

        // CỐ Ý KHÔNG tính lại cờ ở đây. pending_release nằm TRONG tập luật đang
        // hiệu lực, nên hàng vẫn khoá — đó là điểm của bước này. Gọi tính lại
        // cũng không đổi gì, nhưng viết ra một lời gọi vô nghĩa ở đây sẽ làm
        // người đọc sau tưởng bước này có mở hàng.

        var after = await _repo.GetAsync(id);
        if (after is not null) await NotifyAsync(MailReleaseRequested, after, null);
    }

    public async Task ConfirmReleaseAsync(long id, StopShipmentActionRequest request)
    {
        var doc = await LoadAsync(id, StopDocStatuses.PendingRelease);

        if (!await _repo.SetStatusAsync(
                id, StopDocStatuses.PendingRelease, StopDocStatuses.Released,
                request.Comment?.Trim(), Actor))
            throw new BusinessRuleException(_localizer["StopShipment.StatusChanged"]);

        var change = await _repo.RecomputeFlagsAsync(null, Actor, doc.DocNo, doc.Id);

        var after = await _repo.GetAsync(id);
        if (after is not null) await NotifyAsync(MailReleased, after, change.TurnedOff.Count);
    }

    public async Task CancelAsync(long id, StopShipmentActionRequest request)
    {
        await LoadAsync(id, StopDocStatuses.PendingScs);

        if (!await _repo.SetStatusAsync(
                id, StopDocStatuses.PendingScs, StopDocStatuses.Cancelled,
                request.Comment?.Trim(), Actor))
            throw new BusinessRuleException(_localizer["StopShipment.StatusChanged"]);

        // Không gửi mail và không tính lại cờ: phiếu chưa từng hiệu lực nên
        // chưa khoá gì, và không có ai đang chờ tin về nó.
    }

    // ═══════════════════════════════════════════════════════════════
    //  Bước 6 — gỡ stop theo TỪNG PALLET
    //
    //  Phiếu VẪN HIỆU LỰC, chỉ pallet được gỡ là thoát khỏi luật. Chốt của anh
    //  Gnurt 21/12: "OQC có thể gỡ 1 phần đã giao sang chứ không phải gỡ phát là
    //  toàn bộ luật khóa". Vẫn qua HAI BƯỚC như gỡ cả phiếu — OQC xin, SCS duyệt.
    // ═══════════════════════════════════════════════════════════════

    public async Task<List<StopPalletReleaseRow>> GetPalletReleasesAsync(long id)
        => await _repo.GetPalletReleasesAsync(id);

    public async Task RequestPalletReleaseAsync(long id, long palletId, string? comment)
    {
        // Cho xin gỡ ở CẢ active LẪN pending_release: phiếu đang chờ duyệt gỡ
        // toàn bộ thì hàng vẫn đang khoá, nên vẫn có lý do gỡ riêng một con mà
        // FA vừa trả về.
        var doc = await LoadAsync(id);
        if (doc.DocStatus is not (StopDocStatuses.Active or StopDocStatuses.PendingRelease))
            throw new BusinessRuleException(_localizer["StopShipment.NotActive", doc.DocNo]);

        var reason = (comment ?? "").Trim();
        if (reason.Length == 0)
            throw new BusinessRuleException(_localizer["StopShipment.ReleaseReasonRequired"]);

        if (!await _repo.RequestPalletReleaseAsync(id, palletId, reason, Actor))
            throw new ConflictException(_localizer["StopShipment.PalletReleaseExists"]);

        // CỐ Ý KHÔNG tính lại cờ: mới là ĐỀ NGHỊ, hàng vẫn khoá cho tới khi SCS
        // duyệt — cùng lý lẽ với RequestReleaseAsync ở trên.
        //
        // Đọc lại MỘT lần để lấy mã pallet cho mail. Dùng FirstOrDefault chứ
        // không First: dòng vừa ghi có thể đã bị người khác huỷ (xoá mềm) ngay
        // sau đó, và ném ở đây thì phiếu đã ghi xong rồi mà người dùng nhận lỗi.
        var row = (await _repo.GetPalletReleasesAsync(id))
            .FirstOrDefault(r => r.PalletId == palletId);

        await NotifyAsync(MailReleaseRequested, doc, null, row?.LotNo);
    }

    public async Task ConfirmPalletReleaseAsync(long id, long releaseId, string? comment)
    {
        var doc = await LoadAsync(id);

        var row = await _repo.GetPalletReleaseAsync(releaseId)
            ?? throw new NotFoundException(_localizer["StopShipment.PalletReleaseNotFound"]);

        if (row.StopDocId != id)
            throw new BusinessRuleException(_localizer["StopShipment.PalletReleaseOtherDoc"]);

        if (!await _repo.ConfirmPalletReleaseAsync(releaseId, comment?.Trim(), Actor))
            throw new ConflictException(_localizer["StopShipment.StatusChanged"]);

        // GIỜ mới tính lại cờ, và CHỈ cho pallet đó. Truyền palletId thay vì null
        // vì phép tính toàn kho quét mọi pallet trong CSDL — không cần, và trên
        // kho thật là một lượt quét rất đắt cho đúng một thay đổi.
        //
        // Pallet có thể VẪN KHOÁ sau lượt này: nó còn khớp phiếu stop khác mà
        // chưa được gỡ. Đó là đúng, và là lý do ngoại lệ phải gắn theo cặp
        // (phiếu, pallet) chứ không phải theo pallet.
        await _repo.RecomputeFlagsAsync(row.PalletId, Actor, doc.DocNo, doc.Id);

        await NotifyAsync(MailReleased, doc, null, row.LotNo);
    }

    public async Task CancelPalletReleaseAsync(long id, long releaseId, string? comment)
    {
        var row = await _repo.GetPalletReleaseAsync(releaseId)
            ?? throw new NotFoundException(_localizer["StopShipment.PalletReleaseNotFound"]);

        if (row.StopDocId != id)
            throw new BusinessRuleException(_localizer["StopShipment.PalletReleaseOtherDoc"]);

        var reason = (comment ?? "").Trim();
        if (reason.Length == 0)
            throw new BusinessRuleException(_localizer["StopShipment.CancelReasonRequired"]);

        if (!await _repo.CancelPalletReleaseAsync(releaseId, reason, Actor))
            throw new ConflictException(_localizer["StopShipment.StatusChanged"]);

        // Không gửi mail và không tính lại cờ: đề nghị chưa từng được duyệt nên
        // chưa mở gì cả — cùng lý lẽ với CancelAsync của phiếu.
    }

    // ═══════════════════════════════════════════════════════════════
    //  Hàng về sau
    // ═══════════════════════════════════════════════════════════════

    /// <summary>
    /// <see cref="IStopShipmentRuleGate.ApplyToPalletAsync"/> — xem interface đó
    /// (khai ở slice Pallets) về lý do hàm này tồn tại và hợp đồng của nó.
    /// </summary>
    public async Task ApplyToPalletAsync(long palletId)
    {
        // KHÔNG ném lỗi: hàm này gắn vào luồng nhập hàng. Một lỗi ở đây không
        // được phép làm đổ việc nhập pallet — hàng đã vào kho thật rồi. Hàng
        // không khoá được thì ghi log; lần duyệt phiếu sau sẽ tính lại toàn bộ
        // và bắt lại được pallet này.
        try
        {
            var change = await _repo.RecomputeFlagsAsync(palletId, Actor, null, null);
            if (change.TurnedOn.Count > 0)
                _logger.LogInformation(
                    "Pallet {PalletId} vua nhap khop mot phieu Stop shipment dang hieu luc -> da khoa.",
                    palletId);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex,
                "Khong ap duoc luat Stop shipment cho pallet {PalletId} vua nhap.", palletId);
        }
    }

    /// <summary>
    /// <see cref="IStopShipmentReasonLookup.GetReasonsAsync"/> — xem interface
    /// đó (khai ở slice Pallets) về hợp đồng.
    /// </summary>
    public async Task<IReadOnlyList<PalletStopReason>> GetReasonsAsync(long palletId)
    {
        // KHÔNG ném lỗi: đây là phần GIẢI THÍCH kèm theo một lượt quét pallet đã
        // có đủ dữ liệu. Mất lời giải thích thì người quét vẫn thấy dấu khoá và
        // vẫn bị chặn đúng; làm chết lượt quét vì câu truy vấn phụ này thì mới
        // là hỏng việc.
        try
        {
            var rows = await _repo.GetLiveRulesForPalletAsync(palletId);
            return rows
                .Select(r => new PalletStopReason(
                    r.DocNo, r.ScopeType, r.ScopeValue, r.DocStatus, r.Reason ?? string.Empty))
                .ToList();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex,
                "Khong doc duoc ly do dung xuat hang cua pallet {PalletId}.", palletId);
            return Array.Empty<PalletStopReason>();
        }
    }

    // ═══════════════════════════════════════════════════════════════
    //  Phần dùng chung
    // ═══════════════════════════════════════════════════════════════

    private static string? Trim(string? v) => string.IsNullOrWhiteSpace(v) ? null : v.Trim();

    private void EnsureScope(string scopeType, string scopeValue)
    {
        if (!StopScopeTypes.IsValid(scopeType))
            throw new BusinessRuleException(_localizer["StopShipment.ScopeTypeInvalid"]);
        if (scopeValue.Length == 0)
            throw new BusinessRuleException(_localizer["StopShipment.ScopeValueRequired"]);
    }

    /// <summary>
    /// Đọc phiếu và đòi nó đang ở đúng bước. Báo kèm trạng thái HIỆN TẠI: người
    /// bấm hai lần, hoặc hai người bấm cùng lúc, cần biết phiếu đang ở đâu chứ
    /// không phải một câu "không hợp lệ" rỗng nghĩa.
    /// </summary>
    /// <summary>
    /// Nạp phiếu KHÔNG ràng buộc trạng thái. Bước 6 cần vì gỡ riêng một pallet
    /// hợp lệ ở CẢ active lẫn pending_release, mà bản kia chỉ nhận đúng một
    /// trạng thái.
    /// </summary>
    private async Task<StopShipmentDoc> LoadAsync(long id)
        => await _repo.GetAsync(id)
           ?? throw new NotFoundException(_localizer["StopShipment.NotFound"]);

    private async Task<StopShipmentDoc> LoadAsync(long id, string requiredStatus)
    {
        var doc = await _repo.GetAsync(id)
                  ?? throw new NotFoundException(_localizer["StopShipment.NotFound"]);

        if (doc.DocStatus != requiredStatus)
            throw new BusinessRuleException(
                _localizer["StopShipment.WrongStatus", doc.DocNo, doc.DocStatus]);

        return doc;
    }

    /// <summary>
    /// Gửi mail của một bước. KHÔNG được phép ném lỗi: nghiệp vụ đã ghi xong,
    /// để lỗi mail vọt lên thì người duyệt thấy báo đỏ và bấm duyệt lại — lần
    /// hai bị chặn vì phiếu không còn ở bước cũ, thành bế tắc vì một lỗi hạ tầng.
    /// </summary>
    public async Task NotifyBackFaApprovedAsync(long stopDocId)
    {
        var doc = await _repo.GetAsync(stopDocId);
        if (doc is null) return;

        await NotifyAsync(MailBackFaApproved, doc, null);
    }

    private async Task NotifyAsync(string eventCode, StopShipmentDoc doc, int? openedCount,
                                   string? pallets = null)
    {
        try
        {
            var tpl = await _repo.GetMailTemplateAsync(eventCode);

            // Phân biệt hai trường hợp vì cách sửa khác nhau:
            //   không có dòng   -> chưa chạy stop_shipment_schema.sql
            //   có dòng, rỗng   -> đã khai nhưng chưa soạn nội dung mail
            // Mẫu rỗng mà vẫn gửi thì người nhận được một lá mail trắng không
            // tiêu đề, tệ hơn là không gửi.
            if (tpl is null)
            {
                _logger.LogWarning(
                    "Chua khai su kien mail {Event} trong mail.email_events "
                    + "(chay stop_shipment_schema.sql) — khong gui mail phieu {DocNo}.",
                    eventCode, doc.DocNo);
                return;
            }
            if (string.IsNullOrWhiteSpace(tpl.Subject) || string.IsNullOrWhiteSpace(tpl.Body))
            {
                _logger.LogWarning(
                    "Su kien {Event} chua co mau tieu de/than mail — khong gui mail phieu {DocNo}. "
                    + "Soan noi dung tren man Cau hinh email.",
                    eventCode, doc.DocNo);
                return;
            }

            var recipients = await _repo.GetEventRecipientsAsync(eventCode);
            if (recipients.Count == 0)
            {
                _logger.LogWarning(
                    "Su kien {Event} chua khai nguoi nhan nao trong mail.email_config "
                    + "— khong gui mail phieu {DocNo}.",
                    eventCode, doc.DocNo);
                return;
            }

            var subject = Fill(tpl.Subject, doc, openedCount, FillMode.Plain, eventCode, pallets).Trim();
            var body = MarkdownMail.Render(subject,
                Fill(tpl.Body, doc, openedCount, FillMode.Markdown, eventCode, pallets),
                // Đỏ cho lúc khoá, xanh cho lúc mở: người nhận nhìn màu khung là
                // biết tin tốt hay tin xấu trước khi đọc chữ.
                eventCode == MailReleased ? MarkdownMail.Blue : MarkdownMail.Red);

            var replyTo = await _repo.GetUserEmailAsync(ActorCode);
            await _mail.SendAsync(recipients, subject, body, Actor, replyTo);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex,
                "Loi khi gui mail {Event} cho phieu {DocNo} — phieu VAN da ghi xong.",
                eventCode, doc.DocNo);
        }
    }

    private enum FillMode { Plain, Markdown }

    /// <summary>
    /// Điền mẫu. GIỮ KHỚP danh sách biến với phần ghi chú trong
    /// stop_shipment_schema.sql và với màn soạn mẫu bên Web — mẫu dùng một biến
    /// không có trong danh sách này thì nó hiện nguyên chữ "{TenBien}" trong mail.
    /// </summary>
    private string Fill(string? template, StopShipmentDoc d, int? openedCount, FillMode mode,
                       string eventCode, string? pallets = null)
    {
        if (string.IsNullOrWhiteSpace(template)) return string.Empty;

        // Chỉ dựng link khi mẫu thật sự dùng tới, nếu không mẫu nào không có
        // {Link} cũng sinh một dòng cảnh báo thiếu Web:BaseUrl và lấp hết log.
        var link = template.Contains("{Link}", StringComparison.Ordinal)
            ? BuildLink(d, eventCode)
            : string.Empty;

        Func<string?, string> enc = mode == FillMode.Markdown
            ? MarkdownMail.Escape
            : v => v ?? "";

        // Nhãn phạm vi đọc được thay cho mã thô: mail ghi "Model ABC-123" dễ
        // hiểu hơn "model ABC-123".
        var scopeLabel = d.ScopeType == StopScopeTypes.Model ? "Model" : "Lot name";

        // {PalletCount} ở mail GỠ mang nghĩa "số pallet được mở", còn ở mail
        // KHOÁ mang nghĩa "số pallet bị khoá" — hai con số khác nhau nên không
        // dùng chung một nguồn.
        var palletCount = openedCount ?? d.PalletCount ?? d.MatchingNow;

        return template
            .Replace("{Link}", link)   // KHÔNG thoát markdown — thoát làm hỏng địa chỉ
            .Replace("{DocNo}", enc(d.DocNo))
            // {GoodsType} — BIẾN CHUNG, thêm 25/12. Lá thư "quản lý FA đã duyệt
            // back" nay dùng CHUNG một mẫu cho cả bốn loại hàng, mà một mẫu thì
            // được HAI bộ điền khác nhau điền (bộ này và bộ của luồng TNTX).
            // Nên mẫu đó chỉ được dùng những biến CẢ HAI bộ đều có; {GoodsType}
            // là biến nói cho người nhận biết thư đang nói về loại hàng nào.
            .Replace("{GoodsType}", enc("Dừng xuất hàng"))
            .Replace("{ScopeType}", enc(scopeLabel))
            .Replace("{ScopeValue}", enc(d.ScopeValue))
            // ── 23/12: BỎ HAI PHÉP RẼ THEO TRẠNG THÁI ──────────────────────
            //
            // Bản cũ: {Reason} trả ReleaseReason khi phiếu đang pending_release,
            // còn lại trả Reason; {ConfirmedBy} trả ReleasedBy khi phiếu đã
            // released, còn lại trả ConfirmedBy.
            //
            // Hỏng ở chỗ một BIẾN đổi nghĩa theo trạng thái phiếu tại thời điểm
            // gửi. Mẫu mail viết "Lý do xin gỡ | {Reason}" chỉ đúng khi mail được
            // gửi đúng lúc phiếu đang ở pending_release; gửi lại, gửi thủ công,
            // hay chỉ cần một bước nào đó đổi trạng thái trước khi dựng mail là
            // ra LÝ DO DỪNG XUẤT — đúng lỗi anh Gnurt báo 23/12.
            //
            // Nay mỗi cột một biến, không đoán theo trạng thái nữa. Mẫu nào cần
            // lý do gỡ thì viết {ReleaseReason}.
            //
            // ⚠ Mẫu mail trong CSDL phải đổi theo (xem stop_mail_sua_mau.sql):
            // mẫu cũ dùng {Reason} ở chỗ cần lý do gỡ nay sẽ hiện lý do dừng
            // xuất — và lần này thì hiện NHẤT QUÁN chứ không tuỳ lúc.
            .Replace("{Reason}", enc(d.Reason))
            .Replace("{ReleaseReason}", enc(d.ReleaseReason))
            .Replace("{PalletCount}", palletCount.ToString())
            .Replace("{PickedCount}", (d.PickedPalletCount ?? 0).ToString())
            .Replace("{CreatedBy}", enc(d.CreatedBy))
            .Replace("{ConfirmedBy}", enc(d.ConfirmedBy))
            .Replace("{ReleasedBy}", enc(d.ReleasedBy))
            .Replace("{RequestedBy}", enc(d.ReleaseRequestedBy))
            .Replace("{Now}", enc(DateTime.Now.ToString("dd/MM/yyyy HH:mm")))

            // Bước 6 — mã pallet được gỡ riêng. RỖNG khi gỡ cả phiếu, nên mẫu
            // mail cũ không đổi gì. Cố ý dùng lại hai sự kiện mail sẵn có thay
            // vì khai thêm sự kiện mới: người nhận đã cấu hình rồi, và thêm sự
            // kiện là bắt anh Gnurt đi khai lại người nhận cho chúng.
            .Replace("{Pallets}", enc(pallets ?? ""));
    }

    /// <summary>
    /// Danh sách việc kéo hàng (23/12). Kho trả MỘT DÒNG MỖI (phiếu, pallet);
    /// ở đây gộp lại theo phiếu, GIỮ NGUYÊN thứ tự kho đã sắp (khu → vị trí) để
    /// người kho đi một vòng.
    /// </summary>
    public async Task<IReadOnlyList<StopPullDocResponse>> GetPullListAsync()
    {
        var rows = await _repo.GetPullListAsync();

        var theoPhieu = new List<StopPullDocResponse>();
        var pallets = new Dictionary<long, List<StopPullPalletResponse>>();
        var thuTu = new List<StopPullRow>();

        foreach (var r in rows)
        {
            if (!pallets.TryGetValue(r.DocId, out var ds))
            {
                ds = new List<StopPullPalletResponse>();
                pallets[r.DocId] = ds;
                thuTu.Add(r);          // dòng ĐẦU TIÊN của phiếu giữ phần đầu phiếu
            }

            ds.Add(new StopPullPalletResponse(
                r.PalletId, r.PalletCode, r.LocatorCode, r.AreaCode, r.MapType,
                r.Models, r.BoxCount, r.Qty,
                r.InReceiving, r.HandedOver, r.PickedUp));
        }

        foreach (var head in thuTu)
        {
            var ds = pallets[head.DocId];
            theoPhieu.Add(new StopPullDocResponse(
                head.DocId, head.DocNo, head.ScopeType, head.ScopeValue,
                head.Reason, head.Round,
                // SL "còn phải kéo" đếm pallet CHƯA giao, không đếm cả danh
                // sách: từ 23/12 danh sách trả về TOÀN BỘ pallet của phiếu, nên
                // ds.Count là tổng chứ không còn là việc còn lại.
                ds.Count(x => !x.HandedOver),
                ds.Where(x => !x.HandedOver).Sum(x => x.Qty), ds));
        }

        return theoPhieu;
    }

    private string BuildLink(StopShipmentDoc d, string eventCode)
    {
        if (string.IsNullOrWhiteSpace(_webBaseUrl))
        {
            _logger.LogWarning(
                "Chua khai Web:BaseUrl trong appsettings — mail phieu {DocNo} se khong co link mo phieu.",
                d.DocNo);
            return string.Empty;
        }
        // Dùng SỐ PHIẾU chứ không phải id: màn hình điền nó vào ô tìm kiếm rồi
        // tìm, nên người dùng thấy rõ vì sao danh sách chỉ còn một dòng. Số
        // phiếu cũng là thứ người ta đọc được và nhắc lại cho nhau.
        // Lá thư DUYỆT BACK trỏ màn FA back hàng; mọi lá khác của phiếu dừng
        // xuất vẫn trỏ chính màn phiếu (sửa 25/12). Người nhận bấm link là để
        // làm việc tiếp theo, mà việc đó ở hai màn khác nhau tuỳ lá thư.
        if (eventCode == MailBackFaApproved)
            return $"{_webBaseUrl}/fa-back?sourceType=stop_shipment"
                 + $"&docNo={Uri.EscapeDataString(d.DocNo)}";

        return $"{_webBaseUrl}/stop-shipment?docNo={Uri.EscapeDataString(d.DocNo)}";
    }
}
