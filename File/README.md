else if(@CATEGORY_ID='DP')
begin
    set @MAX_SERI = (
        select top 1 STR_SERIAL 
        from Weight_DP   
        where STR_PROCESS_FACTORY = @STR_PROCESS_FACTORY 
          and TMR_DATE < @current_time
        order by right(STR_SERIAL,6) desc
    )
    IF @MAX_SERI IS NULL   
        set @MAX_SERI = 0
    SELECT @MAX_SERI
end
