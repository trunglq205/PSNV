https://forms.cloud.microsoft/pages/responsepage.aspx?id=1vVjSGBHiUW-nEL4LgdXOVntTQOOkgNOth6-O5VX6M5UQVdBOEtUN0UxQkNPUTE0TVpEMUg5RDc3TS4u&origin=QRCode&zarsrc=1303&utm_source=zalo&utm_medium=zalo&utm_campaign=zalo&gidzl=c0ofNBlxzoEJ6wvRk-tp9PWRhLodxFHnqXgk1_QrzIxKJ_XI_ENpAOmQhWUfu_zxZK-c0ZKHpcXFk_Fn8G&route=shorturl


// Presentation: Razor Components (Blazor Server interactive)
builder.Services.AddRazorComponents()
    .AddInteractiveServerComponents()
    // Bản đồ kho gửi cả trăm khối trong một lần lưu -> vượt xa mức mặc định 32 KB
    // của SignalR, khiến circuit bị đóng giữa chừng.
    .AddHubOptions(o => o.MaximumReceiveMessageSize = 20 * 1024 * 1024);

builder.Services.AddServerSideBlazor()
    .AddCircuitOptions(o => o.DetailedErrors = true)
    .AddHubOptions(o => o.MaximumReceiveMessageSize = 20 * 1024 * 1024);

builder.Services.AddLocalization();

var supportedCultures = new[] { "vi", "en", "ja", "zh" };

builder.Services.Configure<RequestLocalizationOptions>(options =>
{
    options.SetDefaultCulture("vi")
           .AddSupportedCultures(supportedCultures)
           .AddSupportedUICultures(supportedCultures);

    // Ưu tiên đọc culture từ cookie (do endpoint /culture/set ghi).
    options.RequestCultureProviders.Insert(0, new CookieRequestCultureProvider());
});

builder.Services.AddScoped<PermissionState>();
builder.Services.AddSingleton<NavRegistry>();
builder.Services.AddFeatures(builder.Configuration, builder.Environment);

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error", createScopeForErrors: true);
    app.UseHsts();
}

app.UseStaticFiles();

// Áp dụng culture cho mỗi request (đặt trước routing/auth, sau static files).
app.UseRequestLocalization(
    app.Services.GetRequiredService<IOptions<RequestLocalizationOptions>>().Value);

app.UseAntiforgery();   
app.UseAuthentication();
app.UseAuthorization();

app.MapAuthCookieEndpoints();
app.MapTempLocRefreshEndpoints();   // proxy realtime cho map (polling cùng origin)

// Endpoint đổi ngôn ngữ: ghi cookie culture rồi redirect nội bộ.
app.MapGet("/culture/set", (string culture, string redirectUri, HttpContext ctx) =>
{
    if (Array.IndexOf(supportedCultures, culture) >= 0)
    {
        ctx.Response.Cookies.Append(
            CookieRequestCultureProvider.DefaultCookieName,
            CookieRequestCultureProvider.MakeCookieValue(new RequestCulture(culture)),
            new CookieOptions
            {
                Expires = DateTimeOffset.UtcNow.AddYears(1),
                IsEssential = true,
                Path = "/"
            });
    }

    return Results.LocalRedirect(string.IsNullOrEmpty(redirectUri) ? "/" : redirectUri);
}).AllowAnonymous();

app.MapRazorComponents<App>()
    .AddInteractiveServerRenderMode();

app.Run();
