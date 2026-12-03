-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[SP_ModelMaster_LoadData]
	-- Add the parameters for the stored procedure here

AS
BEGIN
  
  Select  top 1000   ID_Part  AS ID  , a.PartNo, a.Part_Name,b.ID_ModelType,  b.Model_Name,C.CategogyID, c.CategogyName , a.Remask , a.User_Insert, a.Date_Insert ,a.User_Update, a.Date_Update from  tbl_PartMater a  inner join  
  tbl_ModelMaster b  on a.TypeModel_ID = b.ID_ModelType
  inner join tbl_CategoryMaster c on b.CategoryID  = c.CategogyID
  where a.Delete_Flag = 'N'
  order by ID_Part desc

	
END
