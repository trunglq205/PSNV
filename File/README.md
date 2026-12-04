public string WET_R_PRODUCT_DECT_GET_MAX_SERIAL(int MONTH, int YEAR, string STR_PROCESS_FACTORY, string Cate)
{
    string[] para = { "@MONTH", "@YEAR", "@STR_PROCESS_FACTORY", "@CATEGORY_ID" };
    object[] objV = { MONTH, YEAR, STR_PROCESS_FACTORY, Cate };
    return objConnect.GetExcuteScalar("WET_R_PRODUCT_ALL_GET_MAX_SERIAL", para, objV);
}
