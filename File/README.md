protected string LoadGM(string gm)
{
    string Name = string.Empty;
    DataTable dt;
    if (Section.ToUpper() == "PUS" || Section.ToUpper() == "COS")
    {
        dt = BusinessRulesLocator.Conllection().GetAllList(
            "SELECT SignName, Position FROM tblSign WHERE SignName = N'" + gm + "'");
    }
    else
    {
        dt = BusinessRulesLocator.ConllectionOther().GetAllList(
            "SELECT SignName, Position FROM tblSign WHERE SignName = N'" + gm + "'");
    }
    if (dt.Rows.Count > 0)
    {
        Name = @"<b>" + dt.Rows[0]["SignName"].ToString() + @"</b><br />
                 <b>" + dt.Rows[0]["Position"].ToString() + @"</b>";
    }
    return Name;
}
