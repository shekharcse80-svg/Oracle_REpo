--------------------------------------------------------
--  File created - Monday-December-15-2025   
--------------------------------------------------------
--------------------------------------------------------
--  DDL for Function APPLY_DEALS_TO_ORDER
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."APPLY_DEALS_TO_ORDER" (O_error_message         IN OUT VARCHAR2,
                                                I_order_no              IN     VARCHAR2,
                                                I_order_appr_ind        IN     VARCHAR2,
                                                I_recalc_all_ind        IN     VARCHAR2,
                                                I_override_manual_ind   IN     VARCHAR2)
RETURN BINARY_INTEGER AUTHID CURRENT_USER IS

   L_program   VARCHAR2(30)   := 'APPLY_DEALS_TO_ORDER';

BEGIN
   if DEAL_ORD_LIB_SQL.EXTERNAL_SHARE_APPLY_DEALS(O_error_message,
                                                  I_order_no,
                                                  I_order_appr_ind,
                                                  I_recalc_all_ind,
                                                  I_override_manual_ind) = FALSE then
      return -1;
   end if;

   return 0;

EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                             SQLERRM,
                                             L_program,
                                             TO_CHAR(SQLCODE));
      return -1;
END APPLY_DEALS_TO_ORDER;
--------------------------------------------------------
--  DDL for Function APPLY_DEAL_PERFORM
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."APPLY_DEAL_PERFORM" (O_error_message                 IN OUT VARCHAR2,
                                              I_deal_id                       IN     VARCHAR2,
                                              I_deal_detail_id                IN     VARCHAR2,
                                              I_amt_per_unit                  IN OUT VARCHAR2,
                                              I_old_period_turnover           IN     VARCHAR2,
                                              I_new_period_turnover           IN     VARCHAR2,
                                              I_convert_amt_per_unit          IN     VARCHAR2,
                                              I_update_forecast_unit_amt      IN     VARCHAR2,
                                              I_update_actual_fixed_totals    IN     VARCHAR2,
                                              I_upd_deal_detail_actual_total  IN     VARCHAR2,
                                              I_update_budget_fixed_totals    IN     VARCHAR2,
                                              I_upd_deal_detail_budget_total  IN     VARCHAR2,
                                              I_update_total_baseline         IN     VARCHAR2,
                                              I_update_turnover_trend         IN     VARCHAR2,
                                              I_forecast_income_calc          IN     VARCHAR2,
                                              I_deal_to_date_calcs            IN     VARCHAR2)
RETURN BINARY_INTEGER AUTHID CURRENT_USER IS
   L_program              VARCHAR2(100) := 'APPLY_DEAL_PERFORM';

BEGIN
   if DEAL_INCOME_SQL.EXTERNAL_APPLY_DEAL_PERF(O_error_message,
                                               I_deal_id,
                                               I_deal_detail_id,
                                               I_amt_per_unit,
                                               I_old_period_turnover,
                                               I_new_period_turnover,
                                               I_convert_amt_per_unit,
                                               I_update_forecast_unit_amt,
                                               I_update_actual_fixed_totals,
                                               I_upd_deal_detail_actual_total,
                                               I_update_budget_fixed_totals,
                                               I_upd_deal_detail_budget_total,
                                               I_update_total_baseline,
                                               I_update_turnover_trend,
                                               I_forecast_income_calc,
                                               I_deal_to_date_calcs) = FALSE then
       return 1;
   end if;

   return 0;

EXCEPTION
when OTHERS then
    O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                           SQLERRM,
                                           L_program,
                                           to_char(SQLCODE));
   return 1;
END APPLY_DEAL_PERFORM;
--------------------------------------------------------
--  DDL for Function CALL_RMSSUB_XITEM
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."CALL_RMSSUB_XITEM" 
RETURN VARCHAR2
IS
    v_status_code VARCHAR2(1);
    v_result VARCHAR2(1000);
BEGIN
    -- Call RMSSUB_XITEM.CONSUME
    RMSSUB_XITEM.CONSUME(
        O_status_code => v_status_code
    );

    -- Check the status and form the result
    IF v_status_code = 'S' THEN
        v_result := 'Success: RMSSUB_XITEM.CONSUME executed successfully';
    ELSE
        v_result := 'Error: RMSSUB_XITEM.CONSUME failed with status: ' || v_status_code;
    END IF;

    -- Return the result
    RETURN v_result;

EXCEPTION
    WHEN OTHERS THEN
        RETURN 'Error: ' || SQLERRM;
END;
--------------------------------------------------------
--  DDL for Function CHECK_DATE_VAL
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."CHECK_DATE_VAL" (I_value                 IN     VARCHAR2,
                                          I_format                IN     VARCHAR2)
RETURN VARCHAR2 AUTHID CURRENT_USER IS

   L_val       DATE;

BEGIN

   L_val := TO_DATE(I_value, I_format);

   return 'TRUE';

EXCEPTION
   when OTHERS then
      return 'FALSE';
END;
--------------------------------------------------------
--  DDL for Function CHECK_NUM_VAL
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."CHECK_NUM_VAL" (I_value  IN     VARCHAR2)
RETURN VARCHAR2 AUTHID CURRENT_USER IS

   L_val   NUMBER;

BEGIN
   L_val := TO_NUMBER(I_value);
   return 'TRUE';

EXCEPTION
   when VALUE_ERROR then
      return 'FALSE';

END;
--------------------------------------------------------
--  DDL for Function CONV_TXT_TO_SWIFT_TXT
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."CONV_TXT_TO_SWIFT_TXT" (I_text       IN VARCHAR2,
                                                  I_msg_frmt   IN VARCHAR2)
  RETURN VARCHAR2 AUTHID CURRENT_USER IS
    L_inp_txt VARCHAR2 (4000) := '';
  BEGIN
    L_inp_txt := I_text;

    if I_msg_frmt = 'X' then
      L_inp_txt := replace (L_inp_txt, '=', '');
      L_inp_txt := replace (L_inp_txt, '!', '');
      L_inp_txt := replace (L_inp_txt, '%', '');
      L_inp_txt := replace (L_inp_txt, '&', '');
      L_inp_txt := replace (L_inp_txt, '*', '');
      L_inp_txt := replace (L_inp_txt, '@', '');
      L_inp_txt := replace (L_inp_txt, '#', '');

      /* Text not supported in SWIFT X standard */
      L_inp_txt := replace (L_inp_txt, '"', '');
      L_inp_txt := replace (L_inp_txt, '<', '');
      L_inp_txt := replace (L_inp_txt, '>', '');
      L_inp_txt := replace (L_inp_txt, ';', '');
    elsif I_msg_frmt = 'Y' then
      L_inp_txt := replace (L_inp_txt, '@', '');
      L_inp_txt := replace (L_inp_txt, '#', '');

      /* Text not supported in SWIFT Y standard */
      L_inp_txt := regexp_replace(L_inp_txt, '([a-z]*)', '');
      L_inp_txt := replace (L_inp_txt, '{', '');
      L_inp_txt := replace (L_inp_txt, '}', '');
      L_inp_txt := replace (L_inp_txt, chr(10), '');
      L_inp_txt := replace (L_inp_txt, chr(13), '');
    elsif I_msg_frmt = 'Z' then
      /* Text not supported in SWIFT Z standard */
      L_inp_txt := replace (L_inp_txt, '}', '');
    end if;

    return L_inp_txt;
  EXCEPTION
    WHEN OTHERS THEN
      L_inp_txt := '';
      RETURN L_inp_txt;
  END;
--------------------------------------------------------
--  DDL for Function CREATE_PO_SQL
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."CREATE_PO_SQL" (O_ERROR_MESSAGE                IN OUT VARCHAR2,
                                          I_SESSION_ID                   IN     VARCHAR2,
                                          I_APPROVAL_IND                 IN     VARCHAR2)
RETURN BINARY_INTEGER AUTHID CURRENT_USER AS
   L_program                VARCHAR2(50) := 'CREATE_PO_SQL';
   L_return                 BINARY_INTEGER;

BEGIN
   L_return := BUYER_BUILD_SQL.BUILD_PO_WRAPPER(I_session_id,
                                                I_approval_ind,
                                                O_error_message);
   return L_return;

EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR', SQLERRM, L_program, TO_CHAR(SQLCODE));
      return -1;
END;
--------------------------------------------------------
--  DDL for Function DECRYPT_DATA
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."DECRYPT_DATA" wrapped
a000000
b2
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
8
510 29d
tKWLue5Vs4bQCulQ9eg24fdIqUkwg43Dr0oGfHRVgg/u/em6awkENtYzyOhIJugUXAZHTbDk
tQ/YhB2gdA5Ybgk67Rf4Md5DiRpg1RbM7LzvD57TyCG8zJDv0PIj77ymDszdnJVfZDn6iERP
FYWMfK3ngMboNilfNekZkyFQtJOpYbyCRd8GNsTH7mwefvu7tXAi3AAkohlbMxnx3sNzkJyW
y3hps7aDVBRGqzimdOfTAvkJcVBq0szUM2GfaK/NS0dUbCvjQ1eu8RcxXAYlarARpCKFgg60
/6ngnQCBTN0yOwEKvfbR9+0wuMmlBomV+pID6IdgUpZQiyAFH6CdtqsfMRaWmToLYEnymhBa
+N+glcfEg6l0h/ivfkH5Z6C0URSPWm2EiuxjZZI2inru+h4DSaeBntj9Mqc9pOUtfTF9nqEc
sCaOKbNuchYxJ21eubdj4Nm6SEm+vRpL/+v3j+tcC+WM389iY0tdoQcSZdzAkPgBrxVhu99T
ZJfg7dcYc9HGAMkTfurJ4LoBPcnWCvqZUwGR5XfynvLY1VQivh0aS55jlglT1As8DF363wOl
MFN/MLVbWg/i7tLPBU6a90l5VR+kLFQhnZPNd/HMr+SltMq+HtECvhGxvowneNAJCLsysIV/
w0Pucqotq2Is
--------------------------------------------------------
--  DDL for Function DETERMINE_MARK
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."DETERMINE_MARK" (
                                i_orig_retail	IN NUMBER,
                                i_old_retail	IN NUMBER,
                                i_new_retail	IN NUMBER,
				o_mark_type	OUT NUMBER,
				o_mark_amt	OUT NUMBER,
				o_mark_type_2	OUT NUMBER,
				o_mark_amt_2	OUT NUMBER,
                                error_message    IN OUT VARCHAR2)
                        RETURN VARCHAR2 AUTHID CURRENT_USER IS


BEGIN

o_mark_type   := 0;
o_mark_amt    := 0;
o_mark_type_2 := 0;
o_mark_amt_2  := 0;

-- No Change --
	if i_new_retail = i_old_retail then
		null;

-- Mark UP --
	elsif i_new_retail >  i_old_retail
	and   i_old_retail >= i_orig_retail then
		o_mark_type := 11;
		o_mark_amt  := i_new_retail - i_old_retail;

-- Mark UP Cancel --
	elsif i_new_retail <  i_old_retail
	and   i_new_retail >= i_orig_retail then
--              o_mark_type := 12;
                o_mark_type := 13;
		o_mark_amt  := i_old_retail - i_new_retail;

-- Mark DOWN --
	elsif i_new_retail <  i_old_retail
	and   i_old_retail <= i_orig_retail then
		o_mark_type := 13;
		o_mark_amt  := i_old_retail - i_new_retail;

-- Mark DOWN Cancel --
	elsif i_new_retail >  i_old_retail
	and   i_new_retail <= i_orig_retail then
		o_mark_type := 14;
		o_mark_amt  := i_new_retail - i_old_retail;

-- Mark DOWN Cancel --
-- and Mark UP        --
	elsif i_new_retail  >  i_orig_retail
	and   i_orig_retail >  i_old_retail then
		o_mark_type := 14;
		o_mark_amt  := i_orig_retail - i_old_retail;
		o_mark_type_2 := 11;
		o_mark_amt_2  := i_new_retail - i_orig_retail;

-- Mark UP Cancel --
-- and Mark DOWN    --
	elsif i_new_retail  <  i_orig_retail
	and   i_orig_retail <  i_old_retail then
--            o_mark_type := 12;
--            o_mark_amt  := i_old_retail - i_orig_retail;
--            o_mark_type_2 := 13;
--            o_mark_amt_2  := i_orig_retail - i_new_retail;
              o_mark_type := 13;
              o_mark_amt := i_old_retail - i_new_retail;

-- Should never drop through here --
        else
                error_message := 'Invalid price adjustment type in CALC_ADJUST';
                return 'FALSE';
        end if;

	return 'TRUE';

EXCEPTION
   WHEN OTHERS THEN
      error_message := SQLERRM || ' from function DETERMINE_MARK';
      return 'FALSE';

END determine_mark;
--------------------------------------------------------
--  DDL for Function ENCRYPT_DATA
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."ENCRYPT_DATA" wrapped
a000000
b2
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
abcd
8
4c1 280
VmyyEZjRlOxrXTkK4BxntyA/6j8wg43D2eKMfHSQMp0VmKw5XIkzK9IrA+evafXerNMX4lRD
tbXgRwpnsDvJNDcvT8fAfgcVPqGNK6ny7GGoT5nTL8O8CfDvIPrD5Tap8q8gOF1cdRRopYPK
rYzd4yAvSuJcyyWI1hg0AxEOwhPRCjPws2PzeHULUb3LUudPnXCYwxmHYGgfYQPOHdG9lscJ
PNOjmpCMbbmtFHSIFGVzO85nrkOAqwWDJS3WrXXJ+mVBL05j3MjbUuR1FY3Sd9+FmuyDwPO9
DCsXE67gHSBmckg8/m4jeFxaDi4i3CBwJOp8M5M+loI6cuNgXbw68TMLS5ViDYOpipd9B3vA
C1sOlats+7t3V4pVXJ6MIN3pbDRCVbHbZQ9AAWMjo1UOo/EzeRbIXTJiY1qWo7QX+qO6cQsP
R5mcNMnar1kvr6j0b0aWsONrSvxIDbcV8UlV7VsM9xKasDEpOa0ABr6FA2o+///erBdf0FLs
xgbD25UI4/g9uHIYdI2joTU3MojrWyi984qYjAfzaP6APd7BlQ5lCLc+nnsgPSJcmK+XkSAQ
Q++0GJLIV8UleQTtkHcy5DKU+Sg0wCL1EeQ9elML2U2b2dAkjIaIaA==
--------------------------------------------------------
--  DDL for Function FN_AGGR_Y_DEPT_RET
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."FN_AGGR_Y_DEPT_RET" (I_item_aggregate_ind   IN VARCHAR2,
                                              I_dept                 IN NUMBER)
     RETURN NUMBER AUTHID CURRENT_USER
     DETERMINISTIC
IS
BEGIN
   if I_item_aggregate_ind = 'Y' then
      return I_dept;
   else
      return NULL;
   end if;
END;
--------------------------------------------------------
--  DDL for Function GET_ITEM_STATUS
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_ITEM_STATUS" (I_item               IN   ITEM_MASTER.ITEM%TYPE,
                                           I_item_parent        IN   ITEM_MASTER.ITEM_PARENT%TYPE,
                                           I_item_grandparent   IN   ITEM_MASTER.ITEM_GRANDPARENT%TYPE,
                                           I_item_status        IN   ITEM_MASTER.STATUS%TYPE)
RETURN VARCHAR2 AUTHID CURRENT_USER DETERMINISTIC
IS

   L_exists        VARCHAR2(1) := NULL;
   L_status        VARCHAR2(1) := NULL;

   cursor C_EXISTS is
      select 'Y'
        from item_master
       where status='D'
         AND (item = I_item
          OR item = I_item_parent
          OR item = I_item_grandparent);

BEGIN
   if (I_item is NOT NULL or I_item_parent is NOT NULL or I_item_grandparent is NOT NULL) then
      open C_EXISTS;
      fetch C_EXISTS into L_exists;
      close C_EXISTS;

      if L_exists = 'Y' then
         L_status := 'D';
      else
         L_status := I_item_status;
      end if;
   end if;

   return L_status;
EXCEPTION
   -- ignore errors because a null will be returned
   when OTHERS then
      NULL;
END;
--------------------------------------------------------
--  DDL for Function GET_ITEM_TYPE
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_ITEM_TYPE" (I_simple_pack_ind     IN   ITEM_MASTER.SIMPLE_PACK_IND%TYPE,
                                         I_pack_ind            IN   ITEM_MASTER.PACK_IND%TYPE,
                                         I_deposit_item_type   IN   ITEM_MASTER.DEPOSIT_ITEM_TYPE%TYPE,
                                         I_item_xform_ind      IN   ITEM_MASTER.ITEM_XFORM_IND%TYPE,
                                         I_orderable_ind       IN   ITEM_MASTER.ORDERABLE_IND%TYPE,
                                         I_dept                IN   DEPS.DEPT%TYPE)
RETURN VARCHAR2 AUTHID CURRENT_USER DETERMINISTIC
IS

   L_item_type       VARCHAR2(1) := NULL;
   L_purchase_type   DEPS.PURCHASE_TYPE%TYPE;

   cursor C_GET_PURCHASE_TYPE is
      select purchase_type
        from deps
       where dept = I_dept;

BEGIN
  if I_dept is not null then
     open C_GET_PURCHASE_TYPE;
     fetch C_GET_PURCHASE_TYPE into L_purchase_type;
     close C_GET_PURCHASE_TYPE;
  end if;

  if I_simple_pack_ind = 'Y' then
      L_item_type := 'S';
  elsif I_pack_ind = 'Y' and I_simple_pack_ind = 'N' then
      L_item_type := 'C';
  elsif I_deposit_item_type is not null then
     L_item_type := I_deposit_item_type;
  elsif I_item_xform_ind = 'Y' and I_orderable_ind = 'Y' then
     L_item_type := 'O';
  elsif I_item_xform_ind = 'Y' and I_orderable_ind = 'N' then
     L_item_type := 'L';
  elsif L_purchase_type IN (1,2) then
     L_item_type := 'I';
  else
     L_item_type := 'R';
  end if;

  return L_item_type;
EXCEPTION
   -- ignore errors because a null will be returned
   when OTHERS then
      NULL;
END;
--------------------------------------------------------
--  DDL for Function GET_PARTITION
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_PARTITION" (I_owner     IN  VARCHAR2,
                                         I_tablename IN  VARCHAR2,
                                         I_domain_id  IN  VARCHAR2)
RETURN VARCHAR2 AUTHID CURRENT_USER AS

L_error_msg     rtk_errors.rtk_text%type;
L_table_index   NUMBER := 0;

TYPE Partition_Record IS RECORD
(
   L_partition_name   ALL_TAB_PARTITIONS.TABLE_NAME%TYPE,
   L_high_value       VARCHAR2(4000)
);

TYPE T_partition_type IS TABLE OF Partition_Record INDEX BY BINARY_INTEGER;

T_partition T_partition_type;

cursor C_GET_PARTITION is
       select partition_name, high_value
         from all_tab_partitions
        where table_name = I_tablename
          and table_owner = I_owner;

BEGIN

   for p_rec in C_GET_PARTITION
   LOOP
      T_partition(L_table_index).L_partition_name := p_rec.partition_name;
      T_partition(L_table_index).L_high_value := p_rec.high_value;
      L_table_index := L_table_index + 1;
   END LOOP;

   L_table_index := 0;

   FOR L_table_index in T_partition.FIRST.. T_partition.LAST
   LOOP
      if T_partition(L_table_index).L_high_value = I_domain_id
      then
         return T_partition(L_table_index).L_partition_name;
      end if;
   END LOOP;
   return null;

EXCEPTION
   when OTHERS then
         l_error_msg := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                           'GET_PARTITION',
                                            TO_CHAR(SQLCODE));

   return null;
END;
--------------------------------------------------------
--  DDL for Function GET_PRIMARY_ITEM_SUPPLIER
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_PRIMARY_ITEM_SUPPLIER" (I_item   IN   ITEM_MASTER.ITEM%TYPE)
RETURN NUMBER AUTHID CURRENT_USER DETERMINISTIC
IS

   L_supplier        ITEM_SUPPLIER.SUPPLIER%TYPE := NULL;

      cursor C_GET_SUPPLIER is
         select supplier
           from item_supplier
          where item = I_item
         and primary_supp_ind = 'Y';
BEGIN
   open C_GET_SUPPLIER;
   fetch C_GET_SUPPLIER into L_supplier;
   close C_GET_SUPPLIER;


   return L_supplier;

EXCEPTION
   -- ignore errors because a null will be returned
   when OTHERS then
      NULL;
END;
--------------------------------------------------------
--  DDL for Function GET_PRIMARY_ITEM_SUPPLIER_VPN
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_PRIMARY_ITEM_SUPPLIER_VPN" (I_item   IN   ITEM_MASTER.ITEM%TYPE)
RETURN VARCHAR2 AUTHID CURRENT_USER DETERMINISTIC
IS

   L_vpn             ITEM_SUPPLIER.VPN%TYPE := NULL;
   L_exists          BOOLEAN;
   L_error_message   VARCHAR2(255);

   cursor C_GET_VPN is
      select vpn
        from item_supplier
       where item = I_item
         and primary_supp_ind = 'Y';

BEGIN

   open C_GET_VPN;
   fetch C_GET_VPN into L_vpn;
   close C_GET_VPN;

   return L_vpn;

EXCEPTION
   -- ignore errors because a null will be returned
   when OTHERS then
      NULL;
END;
--------------------------------------------------------
--  DDL for Function GET_PRIMARY_LANG
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_PRIMARY_LANG" RETURN NUMBER AUTHID CURRENT_USER IS

   O_primary_lang lang.lang%TYPE  := NULL;

BEGIN
   O_primary_lang := LANGUAGE_SQL.GET_PRIMARY_LANGUAGE;
   return O_primary_lang;

EXCEPTION
   when OTHERS then
      return -999;

END GET_PRIMARY_LANG;
--------------------------------------------------------
--  DDL for Function GET_USER
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_USER" 
    RETURN VARCHAR2 AUTHID CURRENT_USER
IS
   pragma udf;
BEGIN
   RETURN substr(NVL(sys_context('RETAIL_CTX', 'APP_USER_ID'), NVL(sys_context('USERENV','CLIENT_INFO'),sys_context('USERENV','SESSION_USER'))),1,30);
END get_user;
--------------------------------------------------------
--  DDL for Function GET_USER_LANG
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_USER_LANG" RETURN NUMBER AUTHID CURRENT_USER IS

   O_user_lang lang.lang%TYPE  := NULL;

BEGIN
   O_user_lang := LANGUAGE_SQL.GET_USER_LANGUAGE;
   return O_user_lang;

EXCEPTION
   when OTHERS then
      return -999;

END GET_USER_LANG;
--------------------------------------------------------
--  DDL for Function GET_VDATE
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_VDATE" RETURN DATE AUTHID CURRENT_USER AS
   L_vdate       period.vdate%TYPE := null;
BEGIN
   L_vdate := DATES_SQL.GET_VDATE;

   return L_vdate;
EXCEPTION
   -- ignore errors because a null will be returned
   when OTHERS then
      NULL;
END;
--------------------------------------------------------
--  DDL for Function GET_VDATE_STR
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."GET_VDATE_STR" RETURN VARCHAR2 AUTHID CURRENT_USER AS
   L_vdate_str varchar2(6) := null;
   L_vdate     date        := null;
begin
   --
   L_vdate := GET_VDATE;
   --
   if L_vdate is not null then
      L_vdate_str := to_char(L_vdate,'mmddyy');
   end if;
   --
   return ( L_vdate_str );
   --
end;
--------------------------------------------------------
--  DDL for Function HASH_ITEM
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."HASH_ITEM" (IO_error_message       IN OUT VARCHAR2,
                                     IO_item_hash_code      IN OUT NUMBER,
                                     I_item                 IN     ITEM_MASTER.ITEM%TYPE)
RETURN BOOLEAN AUTHID CURRENT_USER IS
BEGIN
   IO_item_hash_code := 0;

   for i in 1..LENGTH(I_item) loop
      IO_item_hash_code := IO_item_hash_code + ASCII(SUBSTR(I_item, i, 1));
   end loop;

   return TRUE;
EXCEPTION
   WHEN OTHERS THEN
      IO_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                             SQLERRM,
                                  	         'HASH_ITEM',
                                  	          to_char(SQLCODE));
      return FALSE;
END;
--------------------------------------------------------
--  DDL for Function NEW_ITEM_LOC
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."NEW_ITEM_LOC" ( O_error_message         IN OUT VARCHAR2,
                                          I_item                  IN     ITEM_MASTER.ITEM%TYPE,
                                          I_location              IN     ITEM_LOC.LOC%TYPE,
                                          I_item_parent           IN     ITEM_MASTER.ITEM_PARENT%TYPE,
                                          I_item_grandparent      IN     ITEM_MASTER.ITEM_GRANDPARENT%TYPE,
                                          I_loc_type              IN     ITEM_LOC.LOC_TYPE%TYPE,
                                          I_short_desc            IN     ITEM_MASTER.SHORT_DESC%TYPE,
                                          I_dept                  IN     ITEM_MASTER.DEPT%TYPE,
                                          I_class                 IN     ITEM_MASTER.CLASS%TYPE,
                                          I_subclass              IN     ITEM_MASTER.SUBCLASS%TYPE,
                                          I_item_level            IN     ITEM_MASTER.ITEM_LEVEL%TYPE,
                                          I_tran_level            IN     ITEM_MASTER.TRAN_LEVEL%TYPE,
                                          I_item_status           IN     ITEM_MASTER.STATUS%TYPE,
                                          I_waste_type            IN     ITEM_MASTER.WASTE_TYPE%TYPE,
                                          I_daily_waste_pct       IN     ITEM_LOC.DAILY_WASTE_PCT%TYPE,
                                          I_sellable_ind          IN     ITEM_MASTER.SELLABLE_IND%TYPE,
                                          I_orderable_ind         IN     ITEM_MASTER.ORDERABLE_IND%TYPE,
                                          I_pack_ind              IN     ITEM_MASTER.PACK_IND%TYPE,
                                          I_pack_type             IN     ITEM_MASTER.PACK_TYPE%TYPE,
                                          I_unit_cost_loc         IN     ITEM_LOC_SOH.UNIT_COST%TYPE,
                                          I_unit_retail_loc       IN     ITEM_LOC.UNIT_RETAIL%TYPE,
                                          I_selling_retail_loc    IN     ITEM_LOC.SELLING_UNIT_RETAIL%TYPE,
                                          I_selling_uom           IN     ITEM_LOC.SELLING_UOM%TYPE,
                                          I_item_loc_status       IN     ITEM_LOC.STATUS%TYPE,
                                          I_taxable_ind           IN     ITEM_LOC.TAXABLE_IND%TYPE,
                                          I_ti                    IN     ITEM_LOC.TI%TYPE,
                                          I_hi                    IN     ITEM_LOC.HI%TYPE,
                                          I_store_ord_mult        IN     ITEM_LOC.STORE_ORD_MULT%TYPE,
                                          I_meas_of_each          IN     ITEM_LOC.MEAS_OF_EACH%TYPE,
                                          I_meas_of_price         IN     ITEM_LOC.MEAS_OF_PRICE%TYPE,
                                          I_uom_of_price          IN     ITEM_LOC.UOM_OF_PRICE%TYPE,
                                          I_primary_variant       IN     ITEM_LOC.PRIMARY_VARIANT%TYPE,
                                          I_primary_supp          IN     ITEM_LOC.PRIMARY_SUPP%TYPE,
                                          I_primary_cntry         IN     ITEM_LOC.PRIMARY_CNTRY%TYPE,
                                          I_local_item_desc       IN     ITEM_LOC.LOCAL_ITEM_DESC%TYPE,
                                          I_local_short_desc      IN     ITEM_LOC.LOCAL_SHORT_DESC%TYPE,
                                          I_primary_cost_pack     IN     ITEM_LOC.PRIMARY_COST_PACK%TYPE,
                                          I_receive_as_type       IN     ITEM_LOC.RECEIVE_AS_TYPE%TYPE,
                                          I_date                  IN     DATE,
                                          I_default_to_children   IN     BOOLEAN,
                                          I_like_store            IN     ITEM_LOC.LOC%TYPE DEFAULT NULL,
                                          I_item_desc             IN     ITEM_MASTER.ITEM_DESC%TYPE DEFAULT NULL,
                                          I_diff_1                IN     ITEM_MASTER.DIFF_1%TYPE DEFAULT NULL,
                                          I_diff_2                IN     ITEM_MASTER.DIFF_2%TYPE DEFAULT NULL,
                                          I_diff_3                IN     ITEM_MASTER.DIFF_3%TYPE DEFAULT NULL,
                                          I_diff_4                IN     ITEM_MASTER.DIFF_4%TYPE DEFAULT NULL,
                                          I_lang                  IN     STORE.LANG%TYPE DEFAULT NULL,
                                          I_class_vat_ind         IN     CLASS.CLASS_VAT_IND%TYPE DEFAULT NULL,
                                          I_elc_ind               IN     SYSTEM_OPTIONS.ELC_IND%TYPE DEFAULT NULL,
                                          I_std_av_ind            IN     SYSTEM_OPTIONS.STD_AV_IND%TYPE DEFAULT NULL,
                                          I_vat_ind               IN     VARCHAR2 DEFAULT NULL,--Column has been made obsolete
                                          I_rpm_ind               IN     VARCHAR2 DEFAULT NULL,
                                          I_inbound_handling_days IN   ITEM_LOC.INBOUND_HANDLING_DAYS%TYPE DEFAULT NULL,
                                          I_group_type            IN     CODE_DETAIL.CODE%TYPE DEFAULT NULL,
                                          I_store_price_ind       IN     ITEM_LOC.STORE_PRICE_IND%TYPE DEFAULT NULL,
                                          I_uin_type              IN     ITEM_LOC.UIN_TYPE%TYPE     DEFAULT NULL,
                                          I_uin_label             IN     ITEM_LOC.UIN_LABEL%TYPE    DEFAULT NULL,
                                          I_capture_time          IN     ITEM_LOC.CAPTURE_TIME%TYPE DEFAULT NULL,
                                          I_ext_uin_ind           IN     ITEM_LOC.EXT_UIN_IND%TYPE  DEFAULT 'N',
                                          I_source_method         IN     ITEM_LOC.SOURCE_METHOD%TYPE DEFAULT NULL,
                                          I_source_wh             IN     ITEM_LOC.SOURCE_WH%TYPE DEFAULT NULL,
                                          I_new_loc_ind           IN     VARCHAR2 DEFAULT NULL,
                                          I_ranged_ind            IN     ITEM_LOC.RANGED_IND%TYPE DEFAULT 'N',
                                          I_costing_loc           IN     ITEM_LOC.COSTING_LOC%TYPE DEFAULT NULL,
                                          I_costing_loc_type      IN     ITEM_LOC.COSTING_LOC_TYPE%TYPE DEFAULT NULL)
   RETURN BOOLEAN AUTHID CURRENT_USER IS

   L_program                 VARCHAR2(30)                          := 'NEW_ITEM_LOC';
   L_hier_level              NIL_INPUT_WORKING.HIER_LEVEL%TYPE     := NULL;
   L_hier_value              NIL_INPUT_WORKING.HIER_NUM_VALUE%TYPE := NULL;
   L_loc                     ITEM_LOC.LOC%TYPE                     := NULL;
   L_loc_type                ITEM_LOC.LOC_TYPE%TYPE                := NULL;
   L_owner                   VARCHAR2(50)                          := NULL;
   L_called_name             VARCHAR2(50)                          := NULL;
   L_line                    NUMBER                                := NULL;
   L_caller_type             VARCHAR2(50)                          := NULL;
   L_default_to_children_ind VARCHAR2(1)                           := 'N';
   L_input_rec               NEW_ITEM_LOC_SQL.nil_input_record;
   L_input                   NEW_ITEM_LOC_SQL.NIL_INPUT_TBL;

   cursor C_LOC_TYPE is
     select loc_type
       from(
            select store loc, 'S'  loc_type
              from store
             where store = I_location
           union
            select wh loc, 'W' loc_type
              from wh
             where wh = I_location
                   union
            select to_number(partner_id) loc, 'E' loc_type
              from partner
             where partner_id = I_location
               and partner_type = 'E')
      where loc = I_location;

BEGIN
   ---
   SYS.OWA_UTIL.who_called_me( L_owner ,L_called_name ,L_line, L_caller_type );
   if L_called_name is not null then
      NEW_ITEM_LOC_SQL.GV_who_called_me := L_called_name;
   end if;
   ---
   if I_group_type is NOT NULL and I_group_type NOT IN ('S', 'W', 'I', 'E') then
      L_hier_level := I_group_type;
      L_hier_value := I_location;
      L_loc        := NULL;
      L_loc_type   := NULL;
   else
      L_hier_level := NULL;
      L_hier_value := NULL;
      L_loc        := I_location;

      if I_loc_type IS NULL then
         open  C_LOC_TYPE;
         fetch C_LOC_TYPE into L_loc_type;
         close C_LOC_TYPE;
      else
         L_loc_type   := I_loc_type;
      end if;
   end if;
   ---
   if I_default_to_children then
      L_default_to_children_ind := 'Y';
   else
      L_default_to_children_ind := 'N';
   end if;
   ---
   L_input_rec.item                    := I_item;
   L_input_rec.item_parent             := I_item_parent;
   L_input_rec.item_grandparent        := I_item_grandparent;
   L_input_rec.item_desc               := I_item_desc;
   L_input_rec.item_short_desc         := I_short_desc;
   L_input_rec.dept                    := I_dept;
   L_input_rec.item_class              := I_class;
   L_input_rec.subclass                := I_subclass;
   L_input_rec.item_level              := I_item_level;
   L_input_rec.tran_level              := I_tran_level;
   L_input_rec.item_status             := I_item_status;
   L_input_rec.waste_type              := I_waste_type;
   L_input_rec.sellable_ind            := I_sellable_ind;
   L_input_rec.orderable_ind           := I_orderable_ind;
   L_input_rec.pack_ind                := I_pack_ind;
   L_input_rec.pack_type               := I_pack_type;
   L_input_rec.diff_1                  := I_diff_1;
   L_input_rec.diff_2                  := I_diff_2;
   L_input_rec.diff_3                  := I_diff_3;
   L_input_rec.diff_4                  := I_diff_4;
   L_input_rec.loc                     := L_loc;
   L_input_rec.loc_type                := L_loc_type;
   L_input_rec.daily_waste_pct         := I_daily_waste_pct;
   L_input_rec.unit_cost_loc           := I_unit_cost_loc;
   L_input_rec.unit_retail_loc         := I_unit_retail_loc;
   L_input_rec.selling_retail_loc      := I_selling_retail_loc;
   L_input_rec.selling_uom             := I_selling_uom;
   L_input_rec.multi_units             := NULL;
   L_input_rec.multi_unit_retail       := NULL;
   L_input_rec.multi_selling_uom       := NULL;
   L_input_rec.item_loc_status         := I_item_loc_status;
   L_input_rec.taxable_ind             := I_taxable_ind;
   L_input_rec.ti                      := I_ti;
   L_input_rec.hi                      := I_hi;
   L_input_rec.store_ord_mult          := I_store_ord_mult;
   L_input_rec.meas_of_each            := I_meas_of_each;
   L_input_rec.meas_of_price           := I_meas_of_price;
   L_input_rec.uom_of_price            := I_uom_of_price;
   L_input_rec.primary_variant         := I_primary_variant;
   L_input_rec.primary_supp            := I_primary_supp;
   L_input_rec.primary_cntry           := I_primary_cntry;
   L_input_rec.local_item_desc         := I_local_item_desc;
   L_input_rec.local_short_desc        := I_local_short_desc;
   L_input_rec.primary_cost_pack       := I_primary_cost_pack;
   L_input_rec.receive_as_type         := I_receive_as_type;
   L_input_rec.store_price_ind         := I_store_price_ind;
   L_input_rec.uin_type                := I_uin_type;
   L_input_rec.uin_label               := I_uin_label;
   L_input_rec.capture_time            := I_capture_time;
   L_input_rec.ext_uin_ind             := I_ext_uin_ind;
   L_input_rec.source_method           := I_source_method;
   L_input_rec.source_wh               := I_source_wh;
   L_input_rec.inbound_handling_days   := I_inbound_handling_days;
   L_input_rec.CURRENCY_CODE           := NULL;
   L_input_rec.like_store              := I_like_store;
   L_input_rec.default_to_children_ind := L_default_to_children_ind;
   L_input_rec.class_vat_ind           := I_class_vat_ind;
   L_input_rec.hier_level              := L_hier_level;
   L_input_rec.hier_num_value          := L_hier_value;
   L_input_rec.hier_char_value         := NULL;
   L_input_rec.costing_loc             := I_costing_loc;
   L_input_rec.costing_loc_type        := I_costing_loc_type;
   L_input_rec.ranged_ind              := I_ranged_ind;
   L_input_rec.default_wh              := NULL;
   L_input_rec.item_loc_ind            := NULL;
   L_input_rec.promotable_ind          := 'Y';
   L_input_rec.calculation_basis       := NULL;
   L_input_rec.purchase_rate           := NULL;
   L_input_rec.unit_cost_sup           := NULL;
   L_input_rec.supp_currency_code      := NULL;
   L_input_rec.cost_uom                := NULL;
   L_input_rec.rfid_ind                := 'N';
   --
   L_input(1) := L_input_rec;
   ---
   if NEW_ITEM_LOC_SQL.NEW_ITEM_LOC(O_error_message,
                                    L_input) = FALSE then
      return FALSE;
   end if;
   ---
   return TRUE;

EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR', SQLERRM, L_program, TO_CHAR(SQLCODE));
      return FALSE;
END;
--------------------------------------------------------
--  DDL for Function NEW_ITEM_LOC_WRP
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."NEW_ITEM_LOC_WRP" ( O_error_message       IN OUT VARCHAR2,
                                                   I_item                IN     ITEM_MASTER.ITEM%TYPE,
                                                   I_location            IN     ITEM_LOC.LOC%TYPE,
                                                   I_item_parent         IN     ITEM_MASTER.ITEM_PARENT%TYPE,
                                                   I_item_grandparent    IN     ITEM_MASTER.ITEM_GRANDPARENT%TYPE,
                                                   I_loc_type            IN     ITEM_LOC.LOC_TYPE%TYPE,
                                                   I_short_desc          IN     ITEM_MASTER.SHORT_DESC%TYPE,
                                                   I_dept                IN     ITEM_MASTER.DEPT%TYPE,
                                                   I_class               IN     ITEM_MASTER.CLASS%TYPE,
                                                   I_subclass            IN     ITEM_MASTER.SUBCLASS%TYPE,
                                                   I_item_level          IN     ITEM_MASTER.ITEM_LEVEL%TYPE,
                                                   I_tran_level          IN     ITEM_MASTER.TRAN_LEVEL%TYPE,
                                                   I_item_status         IN     ITEM_MASTER.STATUS%TYPE,
                                                   I_waste_type          IN     ITEM_MASTER.WASTE_TYPE%TYPE,
                                                   I_daily_waste_pct     IN     ITEM_LOC.DAILY_WASTE_PCT%TYPE,
                                                   I_sellable_ind        IN     ITEM_MASTER.SELLABLE_IND%TYPE,
                                                   I_orderable_ind       IN     ITEM_MASTER.ORDERABLE_IND%TYPE,
                                                   I_pack_ind            IN     ITEM_MASTER.PACK_IND%TYPE,
                                                   I_pack_type           IN     ITEM_MASTER.PACK_TYPE%TYPE,
                                                   I_unit_cost_loc       IN     ITEM_LOC_SOH.UNIT_COST%TYPE,
                                                   I_unit_retail_loc     IN     ITEM_LOC.UNIT_RETAIL%TYPE,
                                                   I_selling_retail_loc  IN     ITEM_LOC.SELLING_UNIT_RETAIL%TYPE,
                                                   I_selling_uom         IN     ITEM_LOC.SELLING_UOM%TYPE,
                                                   I_item_loc_status     IN     ITEM_LOC.STATUS%TYPE,
                                                   I_taxable_ind         IN     ITEM_LOC.TAXABLE_IND%TYPE,
                                                   I_ti                  IN     ITEM_LOC.TI%TYPE,
                                                   I_hi                  IN     ITEM_LOC.HI%TYPE,
                                                   I_store_ord_mult      IN     ITEM_LOC.STORE_ORD_MULT%TYPE,
                                                   I_meas_of_each        IN     ITEM_LOC.MEAS_OF_EACH%TYPE,
                                                   I_meas_of_price       IN     ITEM_LOC.MEAS_OF_PRICE%TYPE,
                                                   I_uom_of_price        IN     ITEM_LOC.UOM_OF_PRICE%TYPE,
                                                   I_primary_variant     IN     ITEM_LOC.PRIMARY_VARIANT%TYPE,
                                                   I_primary_supp        IN     ITEM_LOC.PRIMARY_SUPP%TYPE,
                                                   I_primary_cntry       IN     ITEM_LOC.PRIMARY_CNTRY%TYPE,
                                                   I_local_item_desc     IN     ITEM_LOC.LOCAL_ITEM_DESC%TYPE,
                                                   I_local_short_desc    IN     ITEM_LOC.LOCAL_SHORT_DESC%TYPE,
                                                   I_primary_cost_pack   IN     ITEM_LOC.PRIMARY_COST_PACK%TYPE,
                                                   I_receive_as_type     IN     ITEM_LOC.RECEIVE_AS_TYPE%TYPE,
                                                   I_date                IN     DATE,
                                                   I_default_to_children IN     NUMBER,
                                                   I_like_store          IN     ITEM_LOC.LOC%TYPE DEFAULT NULL,
                                                   I_item_desc           IN     ITEM_MASTER.ITEM_DESC%TYPE DEFAULT NULL,
                                                   I_diff_1              IN     ITEM_MASTER.DIFF_1%TYPE DEFAULT NULL,
                                                   I_diff_2              IN     ITEM_MASTER.DIFF_2%TYPE DEFAULT NULL,
                                                   I_diff_3              IN     ITEM_MASTER.DIFF_3%TYPE DEFAULT NULL,
                                                   I_diff_4              IN     ITEM_MASTER.DIFF_4%TYPE DEFAULT NULL,
                                                   I_lang                IN     STORE.LANG%TYPE DEFAULT NULL,
                                                   I_class_vat_ind       IN     CLASS.CLASS_VAT_IND%TYPE DEFAULT NULL,
                                                   I_elc_ind             IN     SYSTEM_OPTIONS.ELC_IND%TYPE DEFAULT NULL,
                                                   I_std_av_ind          IN     SYSTEM_OPTIONS.STD_AV_IND%TYPE DEFAULT NULL,
                                                   I_vat_ind             IN     VARCHAR2 DEFAULT NULL,--Column has been made obsolete
                                                   I_rpm_ind             IN     VARCHAR2 DEFAULT NULL,
                                                   I_inbound_handling_days IN   ITEM_LOC.INBOUND_HANDLING_DAYS%TYPE DEFAULT NULL,
                                                   I_group_type          IN     CODE_DETAIL.CODE%TYPE DEFAULT NULL,
                                                   I_store_price_ind     IN     ITEM_LOC.STORE_PRICE_IND%TYPE DEFAULT NULL,
                                                   I_uin_type            IN     ITEM_LOC.UIN_TYPE%TYPE     DEFAULT NULL,
                                                   I_uin_label           IN     ITEM_LOC.UIN_LABEL%TYPE    DEFAULT NULL,
                                                   I_capture_time        IN     ITEM_LOC.CAPTURE_TIME%TYPE DEFAULT NULL,
                                                   I_ext_uin_ind         IN     ITEM_LOC.EXT_UIN_IND%TYPE  DEFAULT 'N',
                                                   I_source_method       IN     ITEM_LOC.SOURCE_METHOD%TYPE DEFAULT NULL,
                                                   I_source_wh           IN     ITEM_LOC.SOURCE_WH%TYPE DEFAULT NULL,
                                                   I_new_loc_ind         IN     VARCHAR2 DEFAULT NULL,
                                                   I_ranged_ind          IN     ITEM_LOC.RANGED_IND%TYPE DEFAULT 'N',
                                                   I_costing_loc         IN     ITEM_LOC.COSTING_LOC%TYPE DEFAULT NULL,
                                                   I_costing_loc_type    IN     ITEM_LOC.COSTING_LOC_TYPE%TYPE DEFAULT NULL)
--------------------------------------------------------------------------------------------
---Overloaded version of the function for ease of call from java/ADF
--------------------------------------------------------------------------------------------
   RETURN NUMBER IS
---Declare L_program_name string for error handling
   L_program                      VARCHAR2(64):= 'NEW_ITEM_LOC_WRP';
---Declare local variables for any IN/OUT parameters that are Boolean in the original program unit
   L_i_default_to_children        BOOLEAN;
--------------------------------------------------------------------------------------------
BEGIN
---Transfer the IN and IN/OUT boolean parameters to their correspondent local variables
   if I_default_to_children = 1 then
      L_i_default_to_children:= TRUE;
   elsif I_default_to_children = 0 then
      L_i_default_to_children:= FALSE;
   end if;
---Call original function that uses Booleans
   if NEW_ITEM_LOC (O_error_message                 ,
                    I_item                          ,
                    I_location                      ,
                    I_item_parent                   ,
                    I_item_grandparent              ,
                    I_loc_type                      ,
                    I_short_desc                    ,
                    I_dept                          ,
                    I_class                         ,
                    I_subclass                      ,
                    I_item_level                    ,
                    I_tran_level                    ,
                    I_item_status                   ,
                    I_waste_type                    ,
                    I_daily_waste_pct               ,
                    I_sellable_ind                  ,
                    I_orderable_ind                 ,
                    I_pack_ind                      ,
                    I_pack_type                     ,
                    I_unit_cost_loc                 ,
                    I_unit_retail_loc               ,
                    I_selling_retail_loc            ,
                    I_selling_uom                   ,
                    I_item_loc_status               ,
                    I_taxable_ind                   ,
                    I_ti                            ,
                    I_hi                            ,
                    I_store_ord_mult                ,
                    I_meas_of_each                  ,
                    I_meas_of_price                 ,
                    I_uom_of_price                  ,
                    I_primary_variant               ,
                    I_primary_supp                  ,
                    I_primary_cntry                 ,
                    I_local_item_desc               ,
                    I_local_short_desc              ,
                    I_primary_cost_pack             ,
                    I_receive_as_type               ,
                    I_date                          ,
                    L_i_default_to_children         ,
                    I_like_store                    ,
                    I_item_desc                     ,
                    I_diff_1                        ,
                    I_diff_2                        ,
                    I_diff_3                        ,
                    I_diff_4                        ,
                    I_lang                          ,
                    I_class_vat_ind                 ,
                    I_elc_ind                       ,
                    I_std_av_ind                    ,
                    I_vat_ind                       ,
                    I_rpm_ind                       ,
                    I_inbound_handling_days         ,
                    I_group_type                    ,
                    I_store_price_ind               ,
                    I_uin_type                      ,
                    I_uin_label                     ,
                    I_capture_time                  ,
                    I_ext_uin_ind                   ,
                    I_source_method                 ,
                    I_source_wh                     ,
                    I_new_loc_ind                   ,
                    I_ranged_ind                    ,
                    I_costing_loc                   ,
                    I_costing_loc_type              ) = FALSE then
      return 0;
   end if;
---Return number value
   RETURN 1;
--------------------------------------------------------------------------------------------
---Standard function error handling, with number return value
EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                             SQLERRM,
                                             L_program,
                                             TO_CHAR(SQLCODE));
      return 0;
END NEW_ITEM_LOC_WRP;
--------------------------------------------------------
--  DDL for Function NEXT_TIFXPLD_SEQ_NO
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."NEXT_TIFXPLD_SEQ_NO" (O_seq_no IN OUT TIF_EXPLODE.SEQ_NO%TYPE,
                                               O_error_message IN OUT VARCHAR2)
RETURN BOOLEAN AUTHID CURRENT_USER IS
---
L_program      VARCHAR2(64) := 'NEXT_TIFXPLD_SEQ_NO';
L_exists       VARCHAR2(1)  := NULL;
L_first_time   VARCHAR2(3)  := 'YES';
L_wrap_seq_no  TIF_EXPLODE.SEQ_NO%TYPE := NULL;
---

cursor C_GET_SEQ(cc_number_param NUMBER) IS
  select 'x'
    from tif_explode
   where seq_no = cc_number_param
     and rownum = 1;

BEGIN

   O_error_message := NULL;

   LOOP

      select TIF_EXPLODE_SEQUENCE.NEXTVAL
        into O_seq_no
        from sys.dual;

      if (L_first_time = 'YES') then
         L_wrap_seq_no := O_seq_no;
         L_first_time := 'NO';
      elsif (O_seq_no = L_wrap_seq_no) then
         O_error_message := 'NO_MORE_TIFXPLD_SEQ_NO';
         close C_GET_SEQ;
         return FALSE;
      end if;

      open C_GET_SEQ(O_seq_no);
      fetch C_GET_SEQ INTO L_exists;
      if (C_GET_SEQ%NOTFOUND) THEN
         O_error_message := NULL;
         EXIT;
      end if;

      close C_GET_SEQ;

   END LOOP;

   return TRUE;

EXCEPTION
   when OTHERS then
      O_error_message := SQLERRM || ' from NEXT_TIFXPLD_SEQ_NO function.';
      return FALSE;
END NEXT_TIFXPLD_SEQ_NO;
--------------------------------------------------------
--  DDL for Function OBJ_COMP_ITEM_COST_RETURN
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."OBJ_COMP_ITEM_COST_RETURN" (I_collection IN OBJ_COMP_ITEM_COST_TBL)
   RETURN OBJ_COMP_ITEM_COST_TBL IS
BEGIN
   RETURN I_collection;
END OBJ_COMP_ITEM_COST_RETURN;
--------------------------------------------------------
--  DDL for Function POS_NEXT_GENERATED_NUMBER
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."POS_NEXT_GENERATED_NUMBER" (O_error_message    IN OUT VARCHAR2,
                                                     O_generated_number IN OUT NUMBER,
                                                     I_calling_dialogue IN  VARCHAR2)
RETURN BOOLEAN AUTHID CURRENT_USER IS

   L_number_sequence        NUMBER(6);
   L_wrap_sequence_number   NUMBER(6);
   L_first_time             VARCHAR2(3) := 'Yes';
   L_dummy                  VARCHAR2(1);

   cursor C_COUPON_ID_EXISTS is
      select 'x'
        from pos_coupon_head
       where coupon_id = O_generated_number;

   cursor C_POS_COUPON_NEXTVAL is
      select pos_coupon_sequence.NEXTVAL
        from sys.dual;


   cursor C_PROD_REST_ID_EXISTS is
      select 'x'
        from pos_prod_rest_head
       where pos_prod_rest_id = O_generated_number;

   cursor C_POS_PROD_REST_NEXTVAL is
      select pos_product_restr_sequence.NEXTVAL
        from sys.dual;



BEGIN
      if I_calling_dialogue = 'COUP' then
         LOOP
            SQL_LIB.SET_MARK('OPEN','C_POS_COUPON_NEXTVAL','DUAL',NULL);
            open C_POS_COUPON_NEXTVAL;
            SQL_LIB.SET_MARK('FETCH','C_POS_COUPON_NEXTVAL','DUAL',NULL);
            fetch C_POS_COUPON_NEXTVAL into L_number_sequence;
            if C_POS_COUPON_NEXTVAL%NOTFOUND then
               SQL_LIB.SET_MARK('CLOSE','C_POS_COUPON_NEXTVAL','DUAL',NULL);
               close C_POS_COUPON_NEXTVAL;
               O_error_message := SQL_LIB.CREATE_MSG('NO_AVAIL_COUPON_ID',NULL,NULL,NULL);
               return FALSE;
            end if;
            SQL_LIB.SET_MARK('CLOSE','C_POS_COUPON_NEXTVAL','DUAL',NULL);
            close C_POS_COUPON_NEXTVAL;

            if L_first_time = 'Yes' then
               L_wrap_sequence_number := L_number_sequence;
               L_first_time           := 'No';
            elsif L_number_sequence = L_wrap_sequence_number then
               O_error_message := SQL_LIB.CREATE_MSG('NO_AVAIL_COUPON_ID',NULL,NULL,NULL);
               RETURN FALSE;
            end if;

            O_generated_number      := L_number_sequence;

            SQL_LIB.SET_MARK('OPEN','C_COUPON_ID_EXISTS','POS_COUPON_HEAD',
                             'COUPON ID: '||TO_CHAR(O_generated_number));
            open  C_COUPON_ID_EXISTS;
            SQL_LIB.SET_MARK('FETCH','C_COUPON_ID_EXISTS','POS_COUPON_HEAD',
                             'COUPON ID: '||TO_CHAR(O_generated_number));

            fetch C_COUPON_ID_EXISTS into L_dummy;
            if C_COUPON_ID_EXISTS%NOTFOUND then
               SQL_LIB.SET_MARK('CLOSE','C_COUPON_ID_EXISTS','POS_COUPON_HEAD',
                                'COUPON ID: '||TO_CHAR(O_generated_number));
               close C_COUPON_ID_EXISTS;
               RETURN TRUE;
            end if;
            SQL_LIB.SET_MARK('CLOSE','C_COUPON_ID_EXISTS','POS_COUPON_HEAD',
                             'COUPON ID: '||TO_CHAR(O_generated_number));
            close C_COUPON_ID_EXISTS;
         END LOOP;

      elsif I_calling_dialogue = 'PRES' then
         LOOP
            SQL_LIB.SET_MARK('OPEN','C_POS_PROD_REST_NEXTVAL','DUAL',NULL);
            open C_POS_PROD_REST_NEXTVAL;
            SQL_LIB.SET_MARK('FETCH','C_POS_PROD_REST_NEXTVAL','DUAL',NULL);
            fetch C_POS_PROD_REST_NEXTVAL into L_number_sequence;
            if C_POS_PROD_REST_NEXTVAL%NOTFOUND then
               SQL_LIB.SET_MARK('CLOSE','C_POS_PROD_REST_NEXTVAL','DUAL',NULL);
               close C_POS_PROD_REST_NEXTVAL;
               O_error_message := SQL_LIB.CREATE_MSG('NO_AVAIL_PROD_REST_ID',NULL,NULL,NULL);
               return FALSE;
            end if;
            SQL_LIB.SET_MARK('CLOSE','C_POS_PROD_REST_NEXTVAL','DUAL',NULL);
            close C_POS_PROD_REST_NEXTVAL;

            if L_first_time = 'Yes' then
               L_wrap_sequence_number := L_number_sequence;
               L_first_time           := 'No';
            elsif L_number_sequence = L_wrap_sequence_number then
               O_error_message := SQL_LIB.CREATE_MSG('NO_AVAIL_PROD_REST_ID',NULL,NULL,NULL);
               RETURN FALSE;
            end if;

            O_generated_number      := L_number_sequence;

            SQL_LIB.SET_MARK('OPEN','C_PROD_REST_ID_EXISTS','POS_PROD_REST_HEAD',
                             'POS PROD REST ID: '||TO_CHAR(O_generated_number));
            open  C_PROD_REST_ID_EXISTS;
            SQL_LIB.SET_MARK('FETCH','C_PROD_REST_ID_EXISTS','POS_PROD_REST_HEAD',
                             'POS PROD REST ID: '||TO_CHAR(O_generated_number));
            fetch C_PROD_REST_ID_EXISTS into L_dummy;
            if C_PROD_REST_ID_EXISTS%NOTFOUND then
               SQL_LIB.SET_MARK('CLOSE','C_PROD_REST_ID_EXISTS','POS_PROD_REST_HEAD',
                                'POS PROD REST ID: '||TO_CHAR(O_generated_number));
               close C_PROD_REST_ID_EXISTS;
               RETURN TRUE;
            end if;
            SQL_LIB.SET_MARK('CLOSE','C_PROD_REST_ID_EXISTS','POS_PROD_REST_HEAD',
                             'POS PROD REST ID: '||TO_CHAR(O_generated_number));
            close C_PROD_REST_ID_EXISTS;
         END LOOP;

      else
        O_error_message := SQL_LIB.CREATE_MSG('POS_INV_CONFIG_TYPE',NULL,NULL,NULL);
      	RETURN TRUE;
      end if;

EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            'NEW_GENERATED_NUMBER',
                                            to_char(SQLCODE));
      RETURN FALSE;
END POS_NEXT_GENERATED_NUMBER;
--------------------------------------------------------
--  DDL for Function POS_NEXT_GENERATED_NUMBER_WRP
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."POS_NEXT_GENERATED_NUMBER_WRP" ( O_error_message       IN OUT VARCHAR2,
                                        O_generated_number    IN OUT NUMBER,
                                        I_calling_dialogue    IN     VARCHAR2 )
--------------------------------------------------------------------------------------------
---Overloaded version of the function for ease of call from java/ADF
--------------------------------------------------------------------------------------------
   RETURN NUMBER AUTHID CURRENT_USER IS
---Declare L_program_name string for error handling
   L_program                      VARCHAR2(64):= 'POS_NEXT_GENERATED_NUMBER_WRP';
---Declare local variables for any IN/OUT parameters that are Boolean in the original program unit
--------------------------------------------------------------------------------------------
BEGIN
---Call original function that uses Booleans
   if POS_NEXT_GENERATED_NUMBER (O_error_message,
                                 O_generated_number,
                                 I_calling_dialogue) = FALSE then
      return 0;
   end if;
---Return number value
   RETURN 1;
--------------------------------------------------------------------------------------------
---Standard function error handling, with number return value
EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                             SQLERRM,
                                             L_program,
                                             TO_CHAR(SQLCODE));
      return 0;
END POS_NEXT_GENERATED_NUMBER_WRP;
--------------------------------------------------------
--  DDL for Function PRICE_ENDS_IN
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."PRICE_ENDS_IN" (O_in_out_amount IN OUT NUMBER,
                                          I_ends_in_amt   IN     NUMBER,
                                          O_error_message IN OUT VARCHAR2)
	RETURN VARCHAR2 AUTHID CURRENT_USER IS

   L_io_amt               VARCHAR2(20) := O_in_out_amount;
   L_trunc_io_amt         VARCHAR2(20) := trunc(O_in_out_amount);
   L_ends_in_amt          VARCHAR2(2) := I_ends_in_amt;
   L_test_char            VARCHAR2(1);
   L_test_flag            VARCHAR2(1) := 'N';
   L_count                NUMBER := 0;

BEGIN

   if nvl(O_in_out_amount, 0) = 0 then
      O_in_out_amount := 0;
   else
      for N in 1 .. length(L_io_amt) LOOP
         if L_test_flag = 'Y' then
            L_count := L_count + 1;
         end if;
         L_test_char := substr(L_io_amt,N,1);
         if L_test_char = '.' then
         	  L_test_flag := 'Y';
         end if;
      END LOOP;

      if length(L_ends_in_amt) = 1 then
         if L_test_flag = 'Y' then
            if L_count = 1 then
               O_in_out_amount := L_io_amt||L_ends_in_amt;
            else
               O_in_out_amount := substr(L_io_amt,1,(length(L_io_amt) - 1))||L_ends_in_amt;
            end if;
         else
            O_in_out_amount := L_io_amt||'.0'||L_ends_in_amt;
         end if;
      else
         O_in_out_amount := trunc(O_in_out_amount) + I_ends_in_amt/POWER(10,length(I_ends_in_amt));
      end if;
   end if;

   return 'TRUE';

EXCEPTION
   WHEN OTHERS THEN
      O_error_message := SQLERRM || ' from function PRICE_ENDS_IN';
      return 'FALSE';

END PRICE_ENDS_IN;
--------------------------------------------------------
--  DDL for Function REFRESH_MV_CURR_CONV_RATES
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."REFRESH_MV_CURR_CONV_RATES" (O_error_message   IN OUT   RTK_ERRORS.RTK_TEXT%TYPE)
   return BOOLEAN AUTHID CURRENT_USER IS

   ------------------------------------------------------------------------------
   --- Function Name:  REFRESH_MV_CURR_CONV_RATES
   --- Purpose:        This Function will perform a complete refresh of the materialized view
   ---                 MV_CURRENCY_CONVERSION_RATES
------------------------------------------------------------------------------

   L_program               VARCHAR2(64) := 'MV_CURRENCY_CONVERSION_RATES';

BEGIN
   DBMS_MVIEW.REFRESH('mv_currency_conversion_rates','c');

   return TRUE;

EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('FUNCTION_ERROR',
                                            SQLERRM,
                                            L_program,
                                            To_Char(SQLCODE));
      return FALSE;

END REFRESH_MV_CURR_CONV_RATES;
--------------------------------------------------------
--  DDL for Function REFRESH_MV_SIZE_PROFILE
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."REFRESH_MV_SIZE_PROFILE" (O_error_message   IN OUT   RTK_ERRORS.RTK_TEXT%TYPE)
   return BOOLEAN AUTHID CURRENT_USER IS

   ------------------------------------------------------------------------------
   --- Function Name:  REFRESH_MV_SIZE_PROFILE
   --- Purpose:        This Function will perform a complete refresh of the materialized view
   ---                 MV_SIZE_PROFILE
------------------------------------------------------------------------------

   L_program               VARCHAR2(64) := 'REFRESH_MV_SIZE_PROFILE';

BEGIN

  DBMS_MVIEW.REFRESH('mv_size_profile_1a','f');

  DBMS_MVIEW.REFRESH('mv_size_profile_1b','f');

  DBMS_MVIEW.REFRESH(list=>'mv_size_profile', parallelism=>4, atomic_refresh=>FALSE);

   return TRUE;

EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('FUNCTION_ERROR',
                                            SQLERRM,
                                            L_program,
                                            To_Char(SQLCODE));
      return FALSE;

END REFRESH_MV_SIZE_PROFILE;
--------------------------------------------------------
--  DDL for Function RESTART_THREAD_RETURN
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."RESTART_THREAD_RETURN" (in_unit_value    NUMBER,
					         in_total_threads NUMBER)
   RETURN NUMBER AUTHID CURRENT_USER IS
   ret_val NUMBER;
BEGIN

   ret_val := MOD(ABS(in_unit_value),in_total_threads) + 1;

   RETURN ret_val;
END;
--------------------------------------------------------
--  DDL for Function RPM_CURRENCY_FUNCTION
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."RPM_CURRENCY_FUNCTION" (I_currency_value            IN      NUMBER,
                                                   I_cost_retail_ind           IN      VARCHAR2,
                                                   I_currency_code_in          IN      CURRENCY_RATES.CURRENCY_CODE%TYPE,
                                                   I_currency_code_out         IN      CURRENCY_RATES.CURRENCY_CODE%TYPE)
RETURN NUMBER AUTHID CURRENT_USER AS

   L_error_message  VARCHAR2(255);
   L_currency_value future_cost.pricing_cost%TYPE := NULL;
BEGIN

   if CURRENCY_SQL.CONVERT(L_error_message,
                           I_currency_value,
                           I_currency_code_in,
                           I_currency_code_out,
                           L_currency_value,
                           I_cost_retail_ind,
                           NULL,
                           NULL) = FALSE then
      raise_application_error(-20000, 'Currency conversion error');

   end if;

   return L_currency_value;

EXCEPTION
   when OTHERS then
      raise;

END RPM_CURRENCY_FUNCTION;
--------------------------------------------------------
--  DDL for Function SA_DATE_HASH
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."SA_DATE_HASH" ( I_date IN DATE)
   RETURN NUMBER AUTHID CURRENT_USER IS

BEGIN
   return to_number(to_char(I_date,'DD'));
EXCEPTION
   when OTHERS then
      return NULL;
END SA_DATE_HASH;
--------------------------------------------------------
--  DDL for Function SCALE_CONSTRAINTS_SQL
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."SCALE_CONSTRAINTS_SQL" (O_error_message                IN OUT VARCHAR2,
                                                 I_order_no                     IN     VARCHAR2)
RETURN BINARY_INTEGER AUTHID CURRENT_USER AS

   L_program                VARCHAR2(50) := 'SCALE_CONSTRAINTS_SQL';
   L_return                 BINARY_INTEGER;

BEGIN
   L_return := SUP_CONSTRAINTS_SQL.SCALING_CNSTR(O_error_message,
                                                 I_order_no);
   /* Error Msg needs to be parsed before it is written on ord_inv_mgmt table */
   if O_error_message is NOT NULL and L_return = 1 then
      O_error_message := SQL_LIB.PARSE_MSG(O_error_message);
   end if;
   return L_return;

EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR', SQLERRM, L_program, TO_CHAR(SQLCODE));
      return -1;
END;
--------------------------------------------------------
--  DDL for Function SPLIT_PO_SQL
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."SPLIT_PO_SQL" (O_ERROR_MESSAGE                IN OUT VARCHAR2,
                                         I_ORDER_NO                     IN     VARCHAR2)
RETURN BINARY_INTEGER AUTHID CURRENT_USER AS
   L_program                VARCHAR2(50) := 'SPLIT_PO_SQL';
   L_return                 BINARY_INTEGER;

BEGIN
   L_return := SPLIT_WRAPPER_SQL.SPLIT_WRAPPER(I_order_no,
                                               O_error_message);
   return L_return;

EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR', SQLERRM, L_program, TO_CHAR(SQLCODE));
      return -1;
END;
--------------------------------------------------------
--  DDL for Function STRAGG
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."STRAGG" 
  ( input varchar2 )
  return varchar2 authid current_user
  deterministic
  parallel_enable
  aggregate using stragg_type
;
--------------------------------------------------------
--  DDL for Function TRUNCATE_TABLE
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."TRUNCATE_TABLE" (O_error_message    IN OUT   VARCHAR2,
                                           I_table_name       IN       VARCHAR2,
                                           I_partition_name   IN       VARCHAR2   DEFAULT NULL)
   RETURN BOOLEAN AUTHID CURRENT_USER IS

   L_program   VARCHAR2(30) := 'TRUNCATE_TABLE';

   L_system_options   SYSTEM_OPTIONS%ROWTYPE;
   L_sql              VARCHAR2(1000);

BEGIN
   ---
   IF I_table_name IS NULL THEN
      ---
      O_error_message := SQL_LIB.CREATE_MSG('REQUIRED_INPUT_IS_NULL',
                                            'I_table_name',
                                             L_program,
                                             NULL);
      ---
      RETURN FALSE;
   END IF;
   ---
   IF SYSTEM_OPTIONS_SQL.GET_SYSTEM_OPTIONS(O_error_message,
                                            L_system_options) = FALSE THEN
      RETURN FALSE;
   END IF;

   -- If no partition is passed in, truncate the entire table.
   IF I_partition_name IS NULL THEN
      L_sql := 'TRUNCATE TABLE ' || L_system_options.table_owner || '.' || I_table_name;
   -- If partition is passed in, truncate only the specific partition
   ELSE
      L_sql := 'ALTER TABLE ' || L_system_options.table_owner || '.' || I_table_name || ' TRUNCATE PARTITION ' || I_partition_name;
   END IF;

   EXECUTE IMMEDIATE L_sql;

   return TRUE;

EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            TO_CHAR(SQLCODE));
      return FALSE;
END;
--------------------------------------------------------
--  DDL for Function UPDATE_RET_SER_RPT_URL
--------------------------------------------------------

  CREATE OR REPLACE EDITIONABLE FUNCTION "RMS19DEV"."UPDATE_RET_SER_RPT_URL" (O_error_message  IN OUT  RTK_ERRORS.RTK_TEXT%TYPE,
                                                  I_rs_code        IN      RETAIL_SERVICE_REPORT_URL.RS_CODE%TYPE,
                                                  I_sys_account    IN      VARCHAR2,
                                                  I_account_type   IN      VARCHAR2 DEFAULT NULL)
RETURN BOOLEAN AUTHID CURRENT_USER IS

   L_program VARCHAR2(50) := 'UPDATE_RET_SER_RPT_URL';

BEGIN

   if I_rs_code is NULL then
      O_error_message:= SQL_LIB.CREATE_MSG('REQUIRED_INPUT_IS_NULL',
                                           'I_rs_code',
                                           L_program,
                                           NULL);
      return FALSE;
   end if;

   if I_sys_account is NULL then
      O_error_message:= SQL_LIB.CREATE_MSG('REQUIRED_INPUT_IS_NULL',
                                           'I_sys_account',
                                           L_program,
                                           NULL);
      return FALSE;
   end if;

   /*The I_account_type will determine what encrypted column to update into retail_service_report_url.
     Valid values are 'SA' (system_account), 'KSP' (key store password) or 'PKP' (private key alias password).*/
   if NVL(I_account_type, 'SA') = 'SA' then

      update retail_service_report_url
         set sys_account = ENCRYPT_DATA(I_sys_account)
       where rs_code = I_rs_code;

   elsif I_account_type = 'KSP' then

      update retail_service_report_url
         set keystore_passwd = ENCRYPT_DATA(I_sys_account)
       where rs_code = I_rs_code;

   elsif I_account_type = 'PKP' then

      update retail_service_report_url
         set private_key_alias_passwd = ENCRYPT_DATA(I_sys_account)
       where rs_code = I_rs_code;

   end if;

   return TRUE;

EXCEPTION
   when OTHERS then
      O_error_message := sql_lib.create_msg('PACKAGE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            to_char(SQLCODE));
      return FALSE;
END;
