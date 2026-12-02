public static async Task CreateQM(List<QMImport> qms)
{
    try
    {
        LogWriter.LogWrite("Import starting.");
        string uris = Properties.Settings.Default.BaseURL;
        List<string> listURI = new List<string>();
        listURI = uris.Split(';').ToList();


        foreach (string uri in listURI)
        {
            using (HttpClient client = new HttpClient())
            {
                LogWriter.LogWrite("Import started.");
                client.BaseAddress = new Uri(uri);
                client.DefaultRequestHeaders.Accept.Clear();
                client.DefaultRequestHeaders.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
                client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", AutoUpdateQM.Properties.Settings.Default.Token);
                HttpContent httpContent = new StringContent(JsonConvert.SerializeObject(qms), Encoding.UTF8, "application/json");
                HttpResponseMessage response = await client.PostAsync("qm/create", httpContent);
                LogWriter.LogWrite("Import to: " + uri);
                if (response.IsSuccessStatusCode)
                {
                    LogWriter.LogWrite("Import OK");
                }
                else
                {
                    var data = await response.Content.ReadAsStringAsync();
                    ApiResponseDetail detail = JsonConvert.DeserializeObject<ApiResponseDetail>(data);
                    if (detail != null && !string.IsNullOrEmpty(detail.detail))
                    {
                        LogWriter.LogWrite(detail.detail);
                    }
                    else
                    {
                        LogWriter.LogWrite("An error occurred!");
                    }
                }                                                                           
                LogWriter.LogWrite("Import ended.");
            }
        }
        /*using (HttpClient client = new HttpClient())
        {
            client.BaseAddress = new Uri(AutoUpdateQM.Properties.Settings.Default.BaseURL);
            client.DefaultRequestHeaders.Accept.Clear();
            client.DefaultRequestHeaders.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));
            client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", AutoUpdateQM.Properties.Settings.Default.Token);
            HttpContent httpContent = new StringContent(JsonConvert.SerializeObject(qms), Encoding.UTF8, "application/json");
            HttpResponseMessage response = await client.PostAsync("qm/create", httpContent);

            if (response.IsSuccessStatusCode)
            {
                LogWriter.LogWrite("Import OK");
            }
            else
            {
                var data = await response.Content.ReadAsStringAsync();
                ApiResponseDetail detail = JsonConvert.DeserializeObject<ApiResponseDetail>(data);
                if (detail != null && !string.IsNullOrEmpty(detail.detail))
                {
                    LogWriter.LogWrite(detail.detail);
                }
                else
                {
                    LogWriter.LogWrite("An error occurred!");
                }
            }

        }*/
    }
    catch (Exception ex)
    {
        LogWriter.LogWrite(ex.Message);
    }
}
