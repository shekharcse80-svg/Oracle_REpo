--------------------------------------------------------
--  File created - Monday-December-15-2025   
--------------------------------------------------------
--------------------------------------------------------
--  DDL for Procedure ALTER_AIP_SESS
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."ALTER_AIP_SESS" AUTHID CURRENT_USER IS
BEGIN
   execute immediate 'alter session set hash_area_size=100000000';
END ALTER_AIP_SESS;
--------------------------------------------------------
--  DDL for Procedure C454_TO_CAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."C454_TO_CAL" (in_dd_454     IN     NUMBER,
                                         in_wk_454     IN     NUMBER,
                                         in_mm_454     IN     NUMBER,
                                         in_yyyy_454   IN     NUMBER,
                                         out_dd        IN OUT NUMBER,
                                         out_mm        IN OUT NUMBER,
                                         out_yyyy      IN OUT NUMBER,
                                         return_code   IN OUT VARCHAR2,
                                         error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   ABORTING    EXCEPTION;
   cal_date    DATE;
   no_of_weeks NUMBER;
BEGIN
   return_code := 'TRUE';

   IF (in_dd_454 < 1) OR
      (in_dd_454 > 7) THEN
      raise ABORTING;
   ELSIF (in_wk_454 < 1) OR
      (in_wk_454 > 6) THEN
      raise ABORTING;
   ELSIF (in_mm_454 < 1) OR
      (in_mm_454 > 12) THEN
      raise ABORTING;
   END IF;

   SELECT calendar.no_of_weeks,
          calendar.first_day + (in_wk_454 - 1) * 7 + in_dd_454 - 1
     INTO no_of_weeks,
          cal_date
     FROM calendar
     WHERE calendar.year_454 = in_yyyy_454
       AND calendar.month_454 = in_mm_454;

   IF (in_wk_454 > no_of_weeks) THEN
      raise ABORTING;
   END IF;

   out_dd   := to_char(cal_date, 'DD');
   out_mm   := to_char(cal_date, 'MM');
   out_yyyy := to_char(cal_date, 'YYYY');

EXCEPTION
    WHEN ABORTING THEN
        return_code := 'FALSE';
        error_message := error_message || ' from C454_TO_CAL';
    WHEN OTHERS THEN
        error_message := SQLERRM || ' from C454_TO_CAL';
        return_code := 'FALSE';
END C454_TO_CAL;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_454
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_454" (in_dd         IN     NUMBER,
                                        in_mm         IN     NUMBER,
                                        in_yyyy       IN     NUMBER,
                                        out_dd_454    IN OUT NUMBER,
                                        out_wk_454    IN OUT NUMBER,
                                        out_mm_454    IN OUT NUMBER,
                                        out_yyyy_454  IN OUT NUMBER,
                                        return_code   IN OUT VARCHAR2,
                                        error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS

   ABORTING  EXCEPTION;
   cal_date  DATE;
   first_day DATE;
   days      NUMBER;
   v_wk_454  NUMBER(5);

BEGIN
   VALIDATE_CAL(in_dd, in_mm, in_yyyy, return_code, error_message);
   if (return_code != 'FALSE') then

      cal_date := to_date(to_char(in_dd, '09') || to_char(in_mm, '09') ||
                          to_char(in_yyyy, '0999'), 'DDMMYYYY');

      begin
         select cal_date - calendar.first_day,
                calendar.month_454,
                calendar.year_454
           into days,
                out_mm_454,
                out_yyyy_454
           from calendar
           where calendar.first_day =
                (select max(calendar.first_day)
                 from calendar
                 where calendar.first_day <= cal_date);

         v_wk_454 := trunc((days / 7)) + 1;

         if v_wk_454 > 6 then
            raise NO_DATA_FOUND;
         end if;

         out_wk_454 := v_wk_454;

         out_dd_454 := days - ((out_wk_454 - 1) * 7) + 1;
      exception
         when OTHERS then
            error_message := 'CALENDAR table out of range, no data found ' ||
                             'see your DBA';
            raise ABORTING;
      end;

   end if;

   return_code := 'TRUE';

EXCEPTION
    when ABORTING then
        return_code := 'FALSE';
        error_message := error_message || ' from CAL_TO_454';
    when OTHERS then
        error_message := SQLERRM || ' from CAL_TO_454';
        return_code := 'FALSE';
END CAL_TO_454;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_454_FDOM
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_454_FDOM" (in_dd         IN     NUMBER,
                                             in_mm         IN     NUMBER,
                                             in_yyyy       IN     NUMBER,
                                             out_dd        IN OUT NUMBER,
                                             out_mm        IN OUT NUMBER,
                                             out_yyyy      IN OUT NUMBER,
                                             return_code   IN OUT VARCHAR2,
                                             error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS

   ABORTING        EXCEPTION;

   work_454_year   NUMBER(4);
   work_454_month  NUMBER(2);
   dummy           NUMBER(1);

BEGIN
   return_code := 'TRUE';

   CAL_TO_454(in_dd, in_mm, in_yyyy,
              dummy, dummy, work_454_month, work_454_year,
              return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   C454_TO_CAL(1, 1, work_454_month, work_454_year,
               out_dd, out_mm, out_yyyy,
               return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

EXCEPTION
   WHEN ABORTING THEN
      NULL;
   WHEN OTHERS THEN
       error_message := SQLERRM || ' from CAL_TO_454_FDOM proc.';
       return_code := 'FALSE';
END CAL_TO_454_FDOM;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_454_HALF
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_454_HALF" 
                            (in_dd             IN     NUMBER,
                             in_mm             IN     NUMBER,
                             in_yyyy           IN     NUMBER,
                             half_no           IN OUT NUMBER,
                             month_in_half     IN OUT NUMBER,
                             return_code       IN OUT VARCHAR2,
                             error_message     IN OUT VARCHAR2) AUTHID CURRENT_USER AS

   /* User defined exceptions */
   ABORTING EXCEPTION;

   /* Local variables */
   L_dummy             VARCHAR2(1);
   start_of_half_month NUMBER(2);
   start_of_last_year  NUMBER(1);
   out_dd_454          NUMBER(1);
   out_wk_454          NUMBER(2);
   out_mm_454          NUMBER(2);
   out_yyyy_454        NUMBER(4);
   half                NUMBER(5);
   nett_addition       NUMBER(9);

BEGIN
   return_code := 'TRUE';

   if SYSTEM_CALENDAR_SQL.GET_CAL_OPTS ( error_message,
                                         L_dummy,
                                         start_of_half_month,
                                         start_of_last_year) = FALSE then
      return_code := 'FALSE';
      raise ABORTING;
   end if;

   CAL_TO_454(in_dd, in_mm, in_yyyy,
              out_dd_454, out_wk_454, out_mm_454, out_yyyy_454,
              return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   half_no := (out_yyyy_454 -
                TRUNC((start_of_half_month - out_mm_454 + 11) / 12)) * 10;

   IF (start_of_last_year < 0) THEN
      half_no := half_no + 10;
   END IF;

   half := TRUNC((start_of_half_month - out_mm_454 + 11) / 6);

   IF (MOD(half, 2) = 1) THEN
      half_no := half_no + 1;
   ELSE
      half_no := half_no + 2;
   END IF;

   nett_addition := MOD((out_mm_454 - start_of_half_month + 12), 6);
   IF (nett_addition = 6) THEN
      nett_addition := 0;
   END IF;
   month_in_half := out_mm_454 + (nett_addition - out_mm_454 + 1);

EXCEPTION
   WHEN ABORTING THEN
      NULL;
   WHEN OTHERS THEN
       error_message := SQLERRM || ' from CAL_TO_454_HALF';
       return_code := 'FALSE';
END CAL_TO_454_HALF;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_454_LDOM
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_454_LDOM" 
                            (in_dd         IN     NUMBER,
                             in_mm         IN     NUMBER,
                             in_yyyy       IN     NUMBER,
                             out_dd_last   IN OUT NUMBER,
                             out_mm_last   IN OUT NUMBER,
                             out_yyyy_last IN OUT NUMBER,
                             return_code   IN OUT VARCHAR2,
                             error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS

   /* User defined exceptions */
   ABORTING EXCEPTION;

   work_day    NUMBER(2);
   work_week   NUMBER(2);
   work_month  NUMBER(2);
   work_year   NUMBER(4);

BEGIN
   CAL_TO_454(in_dd, in_mm, in_yyyy,
              work_day, work_week, work_month, work_year,
              return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   work_day := 7;

   select no_of_weeks
     into work_week
     from calendar
     where month_454 = work_month
       and year_454 = work_year;

   C454_TO_CAL(work_day, work_week, work_month, work_year,
               out_dd_last, out_mm_last, out_yyyy_last,
               return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   return_code := 'TRUE';

EXCEPTION
   when ABORTING then
      error_message := error_message || ' from CAL_TO_454_LDOM';
   WHEN OTHERS THEN
      error_message := SQLERRM || ' from CAL_TO_454_LDOM';
      return_code := 'FALSE';
END CAL_TO_454_LDOM;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_454_LDOW
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_454_LDOW" (i_dd          IN     NUMBER,
                                             i_mm          IN     NUMBER,
                                             i_yyyy        IN     NUMBER,
                                             o_dd          IN OUT NUMBER,
                                             o_mm          IN OUT NUMBER,
                                             o_yyyy        IN OUT NUMBER,
                                             return_code   IN OUT VARCHAR2,
                                             error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   L_day        NUMBER(2);
   L_week       NUMBER(2);
   L_month      NUMBER(2);
   L_year       NUMBER(4);
   ABORTING     EXCEPTION;
BEGIN
   return_code := 'TRUE';
   error_message := NULL;

   CAL_TO_454(i_dd, i_mm, i_yyyy,
              L_day, L_week, L_month, L_year,
              return_code,
              error_message);
   if return_code <> 'TRUE' then
      raise ABORTING;
   end if;

   L_day := 7;

   C454_TO_CAL(L_day, L_week, L_month, L_year,
               o_dd, o_mm, o_yyyy,
               return_code,
               error_message);
   if return_code <> 'TRUE' then
      raise ABORTING;
   end if;
EXCEPTION
   when ABORTING then
      NULL;
   when OTHERS then
      error_message := SQLERRM||' from CAL_TO_454_LDOW.';
      return_code := 'FALSE';
END CAL_TO_454_LDOW;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_454_WEEKNO
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_454_WEEKNO" 
                            (in_dd         IN     NUMBER,
                             in_mm         IN     NUMBER,
                             in_yyyy       IN     NUMBER,
                             week_no       IN OUT NUMBER,
                             return_code   IN OUT VARCHAR2,
                             error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   ABORTING EXCEPTION;

   /* Local variables */
   half_no                NUMBER(5);
   month_in_half          NUMBER;
   work_day               NUMBER(2);
   work_month             NUMBER(2);
   work_year              NUMBER(4);
   in_ddmmyyyy            NUMBER(8);
   first_doh              NUMBER(8);
   days_between           VARCHAR2(3);

BEGIN
   return_code := 'TRUE';

   VALIDATE_CAL(in_dd, in_mm, in_yyyy,
                return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   CAL_TO_454_HALF(in_dd, in_mm, in_yyyy,
                   half_no, month_in_half,
                   return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   HALF_TO_454_FDOH(half_no,
                    work_day, work_month, work_year,
                    return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   in_ddmmyyyy := (in_dd * 1000000) + (in_mm * 10000) + in_yyyy;
   first_doh   := (work_day * 1000000) + (work_month * 10000) + work_year;

   days_between :=
     to_date(to_char(in_ddmmyyyy, '09999999'), 'DDMMYYYY') -
     to_date(to_char(first_doh, '09999999'), 'DDMMYYYY');

   week_no := trunc(to_number(days_between) / 7) + 1;

EXCEPTION
   when ABORTING then
      NULL;
   when OTHERS then
      return_code := 'FALSE';
      error_message := SQLERRM || ' from CAL_TO_454_WEEKNO';
END CAL_TO_454_WEEKNO;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_CAL_FDOM
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_CAL_FDOM" (in_dd         IN     NUMBER,
                                             in_mm         IN     NUMBER,
                                             in_yyyy       IN     NUMBER,
                                             out_dd        IN OUT NUMBER,
                                             out_mm        IN OUT NUMBER,
                                             out_yyyy      IN OUT NUMBER,
                                             return_code   IN OUT VARCHAR2,
                                             error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
BEGIN
   out_dd   := 1;
   out_mm   := in_mm;
   out_yyyy := in_yyyy;
EXCEPTION
   when OTHERS then
      return_code := 'FALSE';
      error_message := SQLERRM || ' from CAL_TO_CAL_FDOM proc.';
END CAL_TO_CAL_FDOM;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_CAL_HALF
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_CAL_HALF" 
                            (in_dd             IN     NUMBER,
                             in_mm             IN     NUMBER,
                             in_yyyy           IN     NUMBER,
                             half_no           IN OUT NUMBER,
                             month_in_half     IN OUT NUMBER,
                             return_code       IN OUT VARCHAR2,
                             error_message     IN OUT VARCHAR2) AUTHID CURRENT_USER AS

   /* User defined exceptions */
   ABORTING EXCEPTION;

   /* Local variables */
   L_dummy             VARCHAR2(1);
   start_of_half_month NUMBER(2);
   start_of_last_year  NUMBER;
   out_dd_454          NUMBER(1);
   out_wk_454          NUMBER(2);
   out_mm_454          NUMBER(2);
   out_yyyy_454        NUMBER(4);
   half                NUMBER(5);
   nett_addition       NUMBER(9);

BEGIN
   return_code := 'TRUE';

   if SYSTEM_CALENDAR_SQL.GET_CAL_OPTS ( error_message,
                                         L_dummy,
                                         start_of_half_month,
                                         start_of_last_year) = FALSE then
      return_code := 'FALSE';
      raise ABORTING;
   end if;

   half_no := (in_yyyy -
                TRUNC((start_of_half_month - in_mm + 11) / 12)) * 10;

   IF (start_of_last_year < 0) THEN
      half_no := half_no + 10;
   END IF;

   half := TRUNC((start_of_half_month - in_mm + 11) / 6);

   IF (MOD(half, 2) = 1) THEN
      half_no := half_no + 1;
   ELSE
      half_no := half_no + 2;
   END IF;

   nett_addition := MOD((in_mm - start_of_half_month + 12), 6);
   IF (nett_addition = 6) THEN
      nett_addition := 0;
   END IF;
   month_in_half := in_mm + (nett_addition - in_mm + 1);

EXCEPTION
   WHEN ABORTING THEN
      NULL;
   WHEN OTHERS THEN
       error_message := SQLERRM || ' from CAL_TO_CAL_HALF';
       return_code := 'FALSE';
END CAL_TO_CAL_HALF;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_CAL_LDOM
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_CAL_LDOM" (in_dd         IN     NUMBER,
                                             in_mm         IN     NUMBER,
                                             in_yyyy       IN     NUMBER,
                                             out_dd        IN OUT NUMBER,
                                             out_mm        IN OUT NUMBER,
                                             out_yyyy      IN OUT NUMBER,
                                             return_code   IN OUT VARCHAR2,
                                             error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   dummy_date date;
BEGIN
   dummy_date := last_day(to_date(to_char(in_dd, '09') ||
                                  to_char(in_mm, '09') ||
                                  to_char(in_yyyy, '0999'), 'DDMMYYYY'));
   out_dd     := substr(to_char(dummy_date, 'DDMMYYYY'), 1, 2);
   out_mm     := substr(to_char(dummy_date, 'DDMMYYYY'), 3, 2);
   out_yyyy   := substr(to_char(dummy_date, 'DDMMYYYY'), 5, 4);
EXCEPTION
   when OTHERS then
      return_code := 'FALSE';
      error_message := SQLERRM || ' from CAL_TO_CAL_LDOM';
END CAL_TO_CAL_LDOM;
--------------------------------------------------------
--  DDL for Procedure CAL_TO_CAL_WEEKNO
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CAL_TO_CAL_WEEKNO" (in_dd         IN     NUMBER,
                                               in_mm         IN     NUMBER,
                                               in_yyyy       IN     NUMBER,
                                               week_no       IN OUT NUMBER,
                                               return_code   IN OUT VARCHAR2,
                                               error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   ABORTING EXCEPTION;

   /* Local variables */
   half_no                NUMBER(5);
   dummy                  NUMBER(9);
   work_day               NUMBER(2);
   work_month             NUMBER(2);
   work_year              NUMBER(4);
   total_days             NUMBER(4) := 0;
   out_dd_454             NUMBER(1);
   end_month              NUMBER(6);

   TYPE cal_days_in_month_tab IS TABLE OF NUMBER(2)
      INDEX BY BINARY_INTEGER;
   cal_days_tab cal_days_in_month_tab;

BEGIN
   return_code := 'TRUE';

   CAL_TO_CAL_HALF(in_dd, in_mm, in_yyyy,
                   half_no, dummy,
                   return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   HALF_TO_CAL_FDOH(half_no,
                    work_day, work_month, work_year,
                    return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   CAL_TO_454(work_day, work_month, work_year,
              out_dd_454, dummy, dummy, dummy,
              return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;

   end_month := in_mm;
   IF (in_mm < work_month) THEN
      end_month := end_month  + 12;
   END IF;

   cal_days_tab(1)  := 31;
   cal_days_tab(2)  := 29;
   cal_days_tab(3)  := 31;
   cal_days_tab(4)  := 30;
   cal_days_tab(5)  := 31;
   cal_days_tab(6)  := 30;
   cal_days_tab(7)  := 31;
   cal_days_tab(8)  := 31;
   cal_days_tab(9)  := 30;
   cal_days_tab(10) := 31;
   cal_days_tab(11) := 30;
   cal_days_tab(12) := 31;

   FOR counter IN work_month..(end_month - 1) LOOP
      IF (counter > 12) THEN
         total_days := total_days + cal_days_tab(counter - 12);
      ELSE
         total_days := total_days + cal_days_tab(counter);
      END IF;
   END LOOP;

   IF (work_month < 3 OR work_month > 9) AND
      (in_mm > 2 AND in_mm < 8) AND
      (MOD(in_yyyy, 4) != 4) THEN
      total_days := total_days - 1;
   END IF;

   total_days := total_days - in_dd;
   total_days := total_days - out_dd_454 - 1;
   week_no := trunc(total_days - 1, 7) + 1;

EXCEPTION
   when OTHERS then
      return_code := 'FALSE';
      error_message := SQLERRM || ' from CAL_TO_CAL_WEEKNO';
END CAL_TO_CAL_WEEKNO;
--------------------------------------------------------
--  DDL for Procedure CHECK_VEND_MIN
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHECK_VEND_MIN" (I_order_no      IN  ORDHEAD.ORDER_NO%TYPE,
                                           I_store         IN  STORE.STORE%TYPE,
                                           I_wh            IN  WH.WH%TYPE,
                                           O_min_qty       OUT NUMBER,
                                           O_ord_qty       OUT NUMBER,
                                           O_min_flag      OUT VARCHAR2,
                                           return_code     OUT VARCHAR2,
                                           O_error_message OUT VARCHAR2) AUTHID CURRENT_USER IS
   ABORTING            EXCEPTION;
   QUICKEXIT           EXCEPTION;
   L_error_message     VARCHAR2(255);
   O_code_flag         VARCHAR2(5);
   L_min_level         ORD_INV_MGMT.MIN_CNSTR_LVL%TYPE;
   L_min_type1         ORD_INV_MGMT.MIN_CNSTR_TYPE1%TYPE;
   L_min_uom1          ORD_INV_MGMT.MIN_CNSTR_UOM1%TYPE;
   L_min_curr1         ORD_INV_MGMT.MIN_CNSTR_CURR1%TYPE;
   L_min_conj          ORD_INV_MGMT.MIN_CNSTR_CONJ%TYPE;
   L_min_type2         ORD_INV_MGMT.MIN_CNSTR_TYPE2%TYPE;
   L_min_uom2          ORD_INV_MGMT.MIN_CNSTR_UOM2%TYPE;
   L_min_curr2         ORD_INV_MGMT.MIN_CNSTR_CURR2%TYPE;
   L_uom               UOM_CLASS.UOM%TYPE;
   L_uom_class         UOM_CLASS.UOM_CLASS%TYPE;
   L_supplier          SUPS.SUPPLIER%TYPE;
   L_order_status      ORDHEAD.STATUS%TYPE;
   L_min_value1        ORD_INV_MGMT.MIN_CNSTR_VAL1%TYPE := 0;
   L_min_value2        ORD_INV_MGMT.MIN_CNSTR_VAL2%TYPE := 0;
   L_act_value         ORD_INV_MGMT.MIN_CNSTR_VAL1%TYPE := 0;
   L_location          ORDLOC.LOCATION%TYPE             := 0;

   cursor C_SUPPLIER is
      select ord_inv_mgmt.min_cnstr_lvl,
             ord_inv_mgmt.min_cnstr_type1,
             ord_inv_mgmt.min_cnstr_uom1,
             ord_inv_mgmt.min_cnstr_curr1,
             ord_inv_mgmt.min_cnstr_val1,
             ord_inv_mgmt.min_cnstr_conj,
             ord_inv_mgmt.min_cnstr_type2,
             ord_inv_mgmt.min_cnstr_uom2,
             ord_inv_mgmt.min_cnstr_curr2,
             ord_inv_mgmt.min_cnstr_val2,
             ordhead.supplier,
             ordhead.status
        from ord_inv_mgmt,
             ordhead
       where ordhead.order_no = I_order_no
         and ord_inv_mgmt.order_no = I_order_no;


   /******************************/
   PROCEDURE MAKE_ERROR_MESSAGE (L_location  IN  ORDLOC.LOCATION%TYPE,
                                 L_type      IN  VARCHAR2,
                                 L_uom       IN  UOM_CLASS.UOM%TYPE,
                                 L_curr      IN  VARCHAR2,
                                 L_min       IN  NUMBER) IS

      L_type_decode CODE_DETAIL.CODE_DESC%TYPE;
      L_min_uom     VARCHAR2(4) := '';

   BEGIN
      if L_type = 'A' THEN
         L_min_uom := L_curr;
      else
         L_min_uom := L_uom;
      end if;
      if LANGUAGE_SQL.GET_CODE_DESC(L_error_message,
                                    'SCT',
                                    L_type,
                                    L_type_decode) = FALSE then
         raise ABORTING;
      end if;
      ---
      if L_location > 0 then
         L_error_message := sql_lib.create_msg('VEND_MIN_STORE',TO_CHAR(L_location),L_type_decode,TO_CHAR(L_min) || ' ' ||L_min_uom);
      else
         L_error_message := sql_lib.create_msg('VEND_MIN_ORDER',TO_CHAR(I_order_no),L_type_decode,TO_CHAR(L_min) || ' ' ||L_min_uom);
      end if;
   END MAKE_ERROR_MESSAGE;

   /************************/
   FUNCTION CALCULATE_UOM (L_min_value  IN ORD_INV_MGMT.MIN_CNSTR_VAL1%TYPE,
                           L_type       IN ORD_INV_MGMT.MIN_CNSTR_TYPE1%TYPE,
                           L_uom        IN UOM_CLASS.UOM%TYPE)
   RETURN BOOLEAN IS

      L_actual_value     NUMBER := NULL;
      L_pre_scale_value  NUMBER := NULL;
      L_location_uom     ORDLOC.LOCATION%TYPE;
      L_uom_calc         UOM_CLASS.UOM%TYPE;

      L_error_message_2  VARCHAR2(255);

      cursor C_ALL_LOCATION is
         select distinct location
           from ordloc
          where order_no = I_order_no
		    and loc_type = 'S'
        union
        select distinct wh.physical_wh
          from ordloc ol,
               wh wh
         where ol.order_no = I_order_no
           and ol.location = wh.wh
           and ol.loc_type = 'W';

   BEGIN
      if (L_type ='E') then
         L_uom_calc := 'EA';
      else
         L_uom_calc := L_uom;
      end if;

      if L_min_level = 'O' then
         --- retrieve total order cost
         if L_type in ('V', 'M', 'E') then
            if ORDER_ATTRIB_SQL.GET_TOTAL_UOM(I_order_no,
                                              NULL,                    -- item
                                              NULL,                    -- location
                                              L_uom_calc,
                                              L_supplier,
                                              'O',                      -- we want only the post-scaled order value
                                              L_actual_value,           -- qty
                                              L_pre_scale_value,        -- ignored
                                              L_error_message) = FALSE then
               return FALSE;
            end if;
         elsif L_type = 'C' then
            if ORDER_ATTRIB_SQL.GET_TOTAL_CASES(L_error_message,
                                                L_actual_value,         -- total cases
                                                L_pre_scale_value,
                                                I_order_no,
                                                NULL,                   -- item
                                                NULL) = FALSE then      --location
               return FALSE;
            end if;
         elsif L_type = 'P' then
            if ORDER_ATTRIB_SQL.GET_TOTAL_PALLETS(L_error_message,
                                                  L_actual_value,       -- total pallets
                                                  L_pre_scale_value,
                                                  I_order_no,
                                                  L_supplier,
                                                  NULL,                 -- item
                                                  NULL) = FALSE then    --location
               return FALSE;
            end if;
         elsif L_type = 'S' then
            if ORDER_ATTRIB_SQL.GET_TOTAL_STATCASE(L_error_message,
                                                   L_actual_value,      -- total statcase
                                                   L_pre_scale_value,
                                                   I_order_no,
                                                   L_supplier,
                                                   NULL,                -- item
                                                   NULL) = FALSE then   -- location
               return FALSE;
            end if;
         else
            L_error_message_2 := SQL_LIB.CREATE_MSG('INVALID_PARM',
                                                    'L_type',
                                                     L_type,
                                                    'V, M, P, C, E , S');
            L_error_message := 'CHECK_VEND_MIN.CALCULATE_UOM: ' || L_error_message_2;
            return FALSE;
         end if;

         if L_actual_value < L_min_value then
            O_min_qty := L_min_value;
            O_ord_qty := L_actual_value;
            MAKE_ERROR_MESSAGE(0,L_type,L_uom,NULL,L_min_value);
            return FALSE;
         end if;
      elsif (L_location > 0) then
         --- L_min_level = 'L'
         if L_type in ('V', 'M', 'E') then
            if ORDER_ATTRIB_SQL.GET_TOTAL_UOM(I_order_no,
                                              NULL,                          -- item
                                              L_location,                    -- location
                                              L_uom_calc,
                                              L_supplier,
                                              'O',                           -- we want only the post-scaled order value
                                              L_actual_value,                -- qty
                                              L_pre_scale_value,             -- ignored
                                              L_error_message) = FALSE then
               return FALSE;
            end if;
         elsif L_type = 'C' then
            if ORDER_ATTRIB_SQL.GET_TOTAL_CASES(L_error_message,
                                                L_actual_value,              -- total cases
                                                L_pre_scale_value,
                                                I_order_no,
                                                NULL,                        -- item
                                                L_location) = FALSE then     --location
               return FALSE;
            end if;
         elsif L_type = 'P' then
            if ORDER_ATTRIB_SQL.GET_TOTAL_PALLETS(L_error_message,
                                                  L_actual_value,            -- total pallets
                                                  L_pre_scale_value,
                                                  I_order_no,
                                                  L_supplier,
                                                  NULL,                      -- item
                                                  L_location) = FALSE then   --location
               return FALSE;
            end if;
         elsif L_type = 'S' then
            if ORDER_ATTRIB_SQL.GET_TOTAL_STATCASE(L_error_message,
                                                   L_actual_value,           -- total statcase
                                                   L_pre_scale_value,
                                                   I_order_no,
                                                   L_supplier,
                                                   NULL,                     -- item
                                                   L_location) = FALSE then  -- location
               return FALSE;
            end if;
         else
            L_error_message_2 := SQL_LIB.CREATE_MSG('INVALID_PARM',
                                                    'L_type',
                                                     L_type,
                                                    'V, M, P, C, E , S');
            L_error_message := 'CHECK_VEND_MIN.CALCULATE_UOM: ' || L_error_message_2;
            return FALSE;
         end if;

         if L_actual_value < L_min_value then
            O_min_qty := L_min_value;
            O_ord_qty := L_actual_value;
            MAKE_ERROR_MESSAGE(L_location,L_type,L_uom,NULL,L_min_value);
            return FALSE;
         end if;
      else
         --- L_min_level = 'L' and location is -1
         FOR C_rec in C_ALL_LOCATION LOOP
            L_location := C_rec.location;
            ---
            if L_type in ('V', 'M', 'E') then
               if ORDER_ATTRIB_SQL.GET_TOTAL_UOM(I_order_no,
                                                 NULL,                         -- item
                                                 L_location,                   -- location
                                                 L_uom_calc,
                                                 L_supplier,
                                                 'O',                          -- we want only the post-scaled order value
                                                 L_actual_value,               -- qty
                                                 L_pre_scale_value,            -- ignored
                                                 L_error_message) = FALSE then --location
                  return FALSE;
               end if;
            elsif L_type = 'C' then
               if ORDER_ATTRIB_SQL.GET_TOTAL_CASES(L_error_message,
                                                   L_actual_value,             -- total cases
                                                   L_pre_scale_value,
                                                   I_order_no,
                                                   NULL,                       -- item
                                                   L_location) = FALSE then    --location
                  return FALSE;
               end if;
            elsif L_type = 'P' then
               if ORDER_ATTRIB_SQL.GET_TOTAL_PALLETS(L_error_message,
                                                     L_actual_value,           -- total pallets
                                                     L_pre_scale_value,
                                                     I_order_no,
                                                     L_supplier,
                                                     NULL,                     -- item
                                                     L_location) = FALSE then  -- location
                  return FALSE;
               end if;
            elsif L_type = 'S' then
               if ORDER_ATTRIB_SQL.GET_TOTAL_STATCASE(L_error_message,
                                                      L_actual_value,          -- total statcase
                                                      L_pre_scale_value,
                                                      I_order_no,
                                                      L_supplier,
                                                      NULL,                    -- item
                                                      L_location) = FALSE then -- location
               return FALSE;
            end if;
            else
               L_error_message_2 := SQL_LIB.CREATE_MSG('INVALID_PARM',
                                                       'L_type',
                                                        L_type,
                                                       'V, M, P, C, E , S');
               L_error_message := 'CHECK_VEND_MIN.CALCULATE_UOM: ' || L_error_message_2;
               return FALSE;
            end if;
            ---
            if L_actual_value < L_min_value then
               O_min_qty := L_min_value;
               O_ord_qty := L_actual_value;
               MAKE_ERROR_MESSAGE(L_location, L_type, L_uom, NULL, L_min_value);
               return FALSE; -- no need to process the rest
            end if;
         end loop;

      end if;
      return TRUE;
   EXCEPTION
      when OTHERS then
         O_code_flag := 'TRUE';
         L_error_message := SQLERRM || 'from CHECK_VEND_MIN proc.';
         return FALSE;
   END CALCULATE_UOM;

   FUNCTION GET_ORDER_COSTS(O_error_message      IN OUT VARCHAR2,
                            O_supp_order_cost    IN OUT ORDLOC.UNIT_COST%TYPE,
                            I_order_no           IN     ORDHEAD.ORDER_NO%TYPE,
                            I_location           IN     ORDLOC.LOCATION%TYPE,
                            I_supplier           IN     SUPS.SUPPLIER%TYPE,
                            I_order_status       IN     ORDHEAD.STATUS%TYPE)
   RETURN BOOLEAN IS


      L_program             VARCHAR2(64) := 'CHECK_VEND_MIN.GET_ORDER_COSTS';
      L_ord_currency_code   CURRENCIES.CURRENCY_CODE%TYPE;
      L_ord_exchange_rate   CURRENCY_RATES.EXCHANGE_RATE%TYPE;
      L_order_cost          ORDLOC.UNIT_COST%TYPE;
      L_supp_order_cost     ORDLOC.UNIT_COST%TYPE;
      L_supp_currency_code  SUPS.CURRENCY_CODE%TYPE;


      cursor C_ORDHEAD is
         select currency_code,
                exchange_rate
           from ordhead
          where order_no = I_order_no;

      cursor C_ORD_UNAPP is
         select SUM(qty_ordered   * decode(cost_source,'MANL',o.unit_cost,0)),
                SUM(qty_ordered   * decode(cost_source,'MANL',0,i.unit_cost))
           from ordloc o,
                ordsku s,
                v_item_supp_country_loc i
          where o.order_no          = I_order_no
            and o.order_no          = s.order_no
            and o.item              = i.item
            and o.item              = s.item
            and i.supplier          = I_supplier
            and i.loc               = o.location
            and i.origin_country_id = s.origin_country_id;



      cursor C_ORD_LOC_UNAPP is
         select SUM(qty_ordered   * decode(cost_source,'MANL',o.unit_cost,0)),
                SUM(qty_ordered   * decode(cost_source,'MANL',0,i.unit_cost))
           from ordloc o,
                ordsku s,
                v_item_supp_country_loc i
          where o.order_no          = I_order_no
            and o.location          = I_location
            and o.order_no          = s.order_no
            and o.item              = s.item
            and o.item              = i.item
            and i.supplier          = I_supplier
            and o.location          = i.loc
            and i.origin_country_id = s.origin_country_id
         UNION
         select SUM(qty_ordered   * decode(cost_source,'MANL',o.unit_cost,0)),
                SUM(qty_ordered   * decode(cost_source,'MANL',0,i.unit_cost))
           from ordloc o,
                ordsku s,
                v_item_supp_country_loc i,
                wh
          where o.order_no          = I_order_no
            and o.order_no          = s.order_no
            and o.item              = s.item
            and o.item              = i.item
            and i.supplier          = I_supplier
            and o.location          = i.loc
            and (wh.physical_wh     = I_location
                 and wh.stockholding_ind = 'Y')
            and i.loc               = wh.wh
            and i.origin_country_id = s.origin_country_id;

   BEGIN
      O_supp_order_cost         := 0;
      SQL_LIB.SET_MARK('OPEN','C_ORDHEAD','ordhead','Order No: '||to_char(I_order_no));
      open C_ORDHEAD;
      SQL_LIB.SET_MARK('FETCH','C_ORDHEAD','ordhead','Order No: '||to_char(I_order_no));
      fetch C_ORDHEAD into L_ord_currency_code,
                           L_ord_exchange_rate;
      if C_ORDHEAD%NOTFOUND then
         SQL_LIB.SET_MARK('CLOSE','C_ORDHEAD','ordhead','Order No: '||to_char(I_order_no));
         close C_ORDHEAD;
         raise NO_DATA_FOUND;
      end if;
      ---
      SQL_LIB.SET_MARK('CLOSE','C_ORDHEAD','ordhead','Order No: '||to_char(I_order_no));
      close C_ORDHEAD;

      if I_location is null then
         SQL_LIB.SET_MARK('OPEN',
                          'C_ORD_UNAPP',
                          'ordloc, ordsku, v_item_supp_country_loc',
                          'Order No: '||to_char(I_order_no));
         open C_ORD_UNAPP;

         SQL_LIB.SET_MARK('FETCH',
                          'C_ORD_UNAPP',
                          'ordloc, ordsku, v_item_supp_country_loc',
                          'Order No: '||to_char(I_order_no));
         fetch C_ORD_UNAPP into L_order_cost,
                                L_supp_order_cost;
         SQL_LIB.SET_MARK('CLOSE',
                          'C_ORD_UNAPP',
                          'ordloc, ordsku, v_item_supp_country_loc',
                          'Order No: '||to_char(I_order_no));
         close C_ORD_UNAPP;

      --- order/item
      elsif I_location is not null then
         SQL_LIB.SET_MARK('OPEN',
                          'C_ORD_LOC_UNAPP',
                          'ordloc, ordsku, v_item_supp_country_loc',
                          'Order No: '||to_char(I_order_no)||
                          ', Location: '||to_char(I_location));
         open C_ORD_LOC_UNAPP;

         SQL_LIB.SET_MARK('FETCH',
                          'C_ORD_LOC_UNAPP',
                          'ordloc, ordsku, v_item_supp_country_loc',
                          'Order No: '||to_char(I_order_no)||
                          ', Location: '||to_char(I_location));
         fetch C_ORD_LOC_UNAPP into L_order_cost,L_supp_order_cost;
         SQL_LIB.SET_MARK('CLOSE',
                          'C_ORD_LOC_UNAPP',
                          'ordloc, ordsku, v_item_supp_country_loc',
                          'Order No: '||to_char(I_order_no)||
                          ', Location: '||to_char(I_location));
         close C_ORD_LOC_UNAPP;

      end if;

      if SUPP_ATTRIB_SQL.GET_CURRENCY_CODE(O_error_message,
                                           L_supp_currency_code,
                                           L_supplier) = FALSE then
         return FALSE;
      end if;

      if L_supp_order_cost != 0 and L_ord_currency_code != L_supp_currency_code then
         if CURRENCY_SQL.CONVERT(O_error_message,
                                 L_supp_order_cost,
                                 L_supp_currency_code,
                                 L_ord_currency_code,
                                 L_supp_order_cost,
                                 'C',
                                 NULL,
                                 'P',
                                 NULL,
                                 L_ord_exchange_rate) = FALSE then
            return FALSE;
         end if;
      end if;

      O_supp_order_cost := nvl(L_supp_order_cost,0) + nvl(L_order_cost,0);

     return TRUE;
   EXCEPTION
      when NO_DATA_FOUND then
         O_error_message := SQL_LIB.CREATE_MSG('INV_CURSOR',
                                               'C_ORDHEAD',
                                               L_program,
                                               NULL);
         RETURN FALSE;
      when OTHERS then
         O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                               SQLERRM,
                                               L_program,
                                               to_char(SQLCODE));
         RETURN FALSE;
   END;

   /************************/
   FUNCTION CALCULATE_DOLLAR (L_min_value  IN ORD_INV_MGMT.MIN_CNSTR_VAL1%TYPE,
                              L_curr       IN ORD_INV_MGMT.MIN_CNSTR_CURR1%TYPE)
   RETURN BOOLEAN IS

     L_error_message      VARCHAR2(255);
     L_supp_prescale_cost ORDLOC.UNIT_COST%TYPE;
     L_prescale_cost      ORDLOC.UNIT_COST%TYPE;
     L_order_cost         ORDLOC.UNIT_COST%TYPE;
     L_qty_prescaled      ORDLOC.QTY_PRESCALED%TYPE;
     L_qty_ordered        ORDLOC.QTY_ORDERED%TYPE;
     L_supp_item_cost     ORDLOC.UNIT_COST%TYPE;
     L_ord_item_cost      ORDLOC.UNIT_COST%TYPE;
     ---
     cursor C_ALL_LOCATION is
        select distinct location
           from ordloc
          where order_no = I_order_no
		    and loc_type = 'S'
        union
        select distinct wh.physical_wh
          from ordloc ol,
               wh wh
         where ol.order_no = I_order_no
           and ol.location = wh.wh
           and ol.loc_type = 'W';

   BEGIN
      ---
      if L_min_level = 'O' then
         --- retrieve total order cost for unapproved orders
         if L_order_status != 'A' and L_order_status != 'C' then
            if GET_ORDER_COSTS(L_error_message,
                               L_act_value,  -- supplier (gross) order_cost
                               I_order_no,
                               NULL, -- location
                               L_supplier,
                               L_order_status) = FALSE then
              return FALSE;
            end if;
         else
         --- call supplier cost units for approved orders to get supplier cost
         if ORDER_CALC_SQL.SUPPLIER_COST_UNITS(L_error_message,
                                               L_supp_prescale_cost,
                                               L_act_value,  -- supplier (gross) order_cost
                                               L_prescale_cost,
                                               L_order_cost,
                                               L_qty_prescaled,
                                               L_qty_ordered,
                                               L_supp_item_cost,
                                               L_ord_item_cost,
                                               I_order_no,
                                               NULL, -- item
                                               NULL, -- location
                                               NULL, -- alloc no
                                               L_supplier,
                                               L_order_status,
                                               NULL,
                                               NULL) = FALSE then
            return FALSE;
         end if;
         end if;
         ---
         if L_act_value < L_min_value then
            O_min_qty := L_min_value;
            O_ord_qty := L_act_value;
            MAKE_ERROR_MESSAGE(0,'A',NULL,L_curr,L_min_value);
            return FALSE;
         end if;
      elsif L_location > 0  then
         --- L_min_level = 'L'
         --- retrieve total order cost for unapproved orders
         if L_order_status != 'A' and L_order_status != 'C' then
            if GET_ORDER_COSTS(L_error_message,
                               L_act_value,  -- supplier (gross) order_cost
                               I_order_no,
                               L_location, -- location
                               L_supplier,
                               L_order_status) = FALSE then
              return FALSE;
            end if;
         else
         if ORDER_CALC_SQL.SUPPLIER_COST_UNITS(L_error_message,
                                               L_supp_prescale_cost,
                                               L_act_value,  -- supplier (gross) order_cost
                                               L_prescale_cost,
                                               L_order_cost,
                                               L_qty_prescaled,
                                               L_qty_ordered,
                                               L_supp_item_cost,
                                               L_ord_item_cost,
                                               I_order_no,
                                               NULL, -- item
                                               L_location,
                                               NULL, -- alloc no
                                               L_supplier,
                                               L_order_status,
                                               NULL,
                                               NULL) = FALSE then
            return FALSE;
         end if;
         end if;
         ---
         if L_act_value < L_min_value then
            O_min_qty := L_min_value;
            O_ord_qty := L_act_value;
            MAKE_ERROR_MESSAGE(L_location, 'A', NULL, L_curr, L_min_value);
            return FALSE;
         end if;
      else
         --- L_min_level = 'L' and location is -1
         FOR C_rec IN C_ALL_LOCATION LOOP
            L_location := C_rec.location;
            if L_order_status != 'A' and L_order_status != 'C' then
               if GET_ORDER_COSTS(L_error_message,
                                  L_act_value,  -- supplier (gross) order_cost
                                  I_order_no,
                                  L_location, -- location
                                  L_supplier,
                                  L_order_status) = FALSE then
                  return FALSE;
               end if;
            else
            if ORDER_CALC_SQL.SUPPLIER_COST_UNITS(L_error_message,
                                                  L_supp_prescale_cost,
                                                  L_act_value,  -- supplier (gross) order_cost
                                                  L_prescale_cost,
                                                  L_order_cost,
                                                  L_qty_prescaled,
                                                  L_qty_ordered,
                                                  L_supp_item_cost,
                                                  L_ord_item_cost,
                                                  I_order_no,
                                                  NULL, -- item
                                                  L_location,
                                                  NULL, -- alloc no
                                                  L_supplier,
                                                  L_order_status,
                                                  NULL,
                                                  NULL) = FALSE then
               return FALSE;
            end if;
            end if;
            ---
            if L_act_value < L_min_value then
               O_min_qty := L_min_value;
               O_ord_qty := L_act_value;
               MAKE_ERROR_MESSAGE(L_location, 'A', NULL, L_curr, L_min_value);
               return FALSE; -- no need to process the rest
            end if;
         end loop;

      end if;
      return TRUE;
   EXCEPTION
      when OTHERS then
         O_code_flag := 'TRUE';
         L_error_message := SQLERRM || 'from CHECK_VEND_MIN proc.';
         return FALSE;
   END CALCULATE_DOLLAR;


/*******MAIN PROCEDURE*******/
BEGIN
   ---
   if I_store > 0 then
      L_location := I_store;
   else
      L_location := I_wh;
   end if;
   ---
   O_code_flag     := 'FALSE';
   O_min_flag      := 'FALSE';
   return_code     := 'TRUE';
   O_error_message :=  NULL;

   open C_SUPPLIER;
   fetch C_SUPPLIER into L_min_level,
                         L_min_type1,
                         L_min_uom1,
                         L_min_curr1,
                         L_min_value1,
                         L_min_conj,
                         L_min_type2,
                         L_min_uom2,
                         L_min_curr2,
                         L_min_value2,
                         L_supplier,
                         L_order_status;
   close C_SUPPLIER;

   if L_min_level is NOT NULL then
      if L_min_conj is NULL THEN
         if L_min_type1 = 'A' then
            -- min1 is amount
            if CALCULATE_DOLLAR(L_min_value1,
                                L_min_curr1) then
               O_min_flag := 'FALSE';
            elsif O_code_flag = 'TRUE' then
               raise ABORTING;
            else
               raise QUICKEXIT;
            end if;
         else
            -- min1 is either volume, mass, pallet, case , statcase or each
            if CALCULATE_UOM(L_min_value1,
                             L_min_type1,
                             L_min_uom1) then
               O_min_flag := 'FALSE';
            elsif O_code_flag = 'TRUE' then
               raise ABORTING;
            else
               raise QUICKEXIT;
            end if;
         end if;
      elsif L_min_conj = 'O' then  /* conjuction is OR */
         if L_min_type1 = 'A' then
            -- min1 is amount and
            -- min2 is either volume, mass, pallet, case ,statcase or each
            if CALCULATE_DOLLAR(L_min_value1,
                                L_min_curr1) or
               CALCULATE_UOM(L_min_value2,
                             L_min_type2,
                             L_min_uom2) then
               O_min_flag := 'FALSE';
            elsif O_code_flag = 'TRUE' then
               raise ABORTING;
            else
               raise QUICKEXIT;
            end if;
         else
            if L_min_type2 = 'A' then
               -- min1 is either volume, mass, pallet, case , statcase or each, and
               -- min2 is amount
               if CALCULATE_UOM(L_min_value1,
                                L_min_type1,
                                L_min_uom1) or
                  CALCULATE_DOLLAR(L_min_value2,
                                   L_min_curr2) then
                  O_min_flag := 'FALSE';
               elsif O_code_flag = 'TRUE' then
                  raise ABORTING;
               else
                  raise QUICKEXIT;
               end if;
            else
               -- min1 and min2 are either volume, mass, pallet, case , statcase or each
               if CALCULATE_UOM(L_min_value1,
                                L_min_type1,
                                L_min_uom1) or
                  CALCULATE_UOM(L_min_value2,
                                L_min_type2,
                                L_min_uom2) then
                  O_min_flag := 'FALSE';
               elsif O_code_flag = 'TRUE' then
                  raise ABORTING;
               else
                  raise QUICKEXIT;
               end if;
            end if;
         end if;
      else  /* conjunction is AND */
         if L_min_type1 = 'A' then
            -- min1 is amount and
            -- min2 is either volume, mass, pallet, case ,statcase or each
               if CALCULATE_DOLLAR(L_min_value1,
                                   L_min_curr1) and
               CALCULATE_UOM(L_min_value2,
                             L_min_type2,
                             L_min_uom2) then
               O_min_flag := 'FALSE';
            elsif O_code_flag = 'TRUE' then
               raise ABORTING;
            else
               raise QUICKEXIT;
            end if;
         else
            if L_min_type2 = 'A' then
               -- min1 is either volume, mass, pallet, case , statcase or each, and
               -- min2 is amount
               if CALCULATE_UOM(L_min_value1,
                                L_min_type1,
                                L_min_uom1) and
                  CALCULATE_DOLLAR(L_min_value2,
                                   L_min_curr2) then
                  O_min_flag := 'FALSE';
               elsif O_code_flag = 'TRUE' then
                  raise ABORTING;
               else
                  raise QUICKEXIT;
               end if;
            else
               -- min1 and min2 are either volume, mass, pallet, case , statcase or each
               if CALCULATE_UOM(L_min_value1,
                                L_min_type1,
                                L_min_uom1) and
                  CALCULATE_UOM(L_min_value2,
                                L_min_type2,
                                L_min_uom2) then
                  O_min_flag := 'FALSE';
               elsif O_code_flag = 'TRUE' then
                  raise ABORTING;
               else
                  raise QUICKEXIT;
               end if;
            end if;
         end if;
      end if;
   end if;
EXCEPTION
   when QUICKEXIT then
      O_min_flag      := 'TRUE';
      return_code     := 'TRUE';
      O_error_message := L_error_message;
   when ABORTING then
      O_min_flag      := 'FALSE';
      return_code     := 'FALSE';
      O_error_message := L_error_message;
   when OTHERS then
      O_error_message := 'CHECK_VEND_MIN:' || SQLERRM;
      return_code     := 'FALSE';

END CHECK_VEND_MIN;
--------------------------------------------------------
--  DDL for Procedure CHKDIG_ADD
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHKDIG_ADD" (IO_number_to_chk        IN OUT NUMBER,
                     IO_check_digit          IN OUT NUMBER,
                     I_use_check_digit_logic IN     VARCHAR2 DEFAULT NULL ) AUTHID CURRENT_USER is

L_use_check_digit_logic SYSTEM_OPTIONS.CHECK_DIGIT_IND%TYPE := I_use_check_digit_logic;

cursor C_USE_CHECK_DIGITS is
   select check_digit_ind
     from system_options;

BEGIN

   if L_use_check_digit_logic is NULL then
      open C_USE_CHECK_DIGITS;
      fetch C_USE_CHECK_DIGITS into L_use_check_digit_logic;
      close C_USE_CHECK_DIGITS;
   end if;

   if L_use_check_digit_logic = 'Y' then

      /* This statement returns the check digit appended to the number (and the
         check digit itself) or -1 if the number has no valid check digit.
      */
      select mod(system_options.cd_modulus -
                    mod( ((mod(  TRUNC(IO_number_to_chk / 1),       10)  * system_options.cd_weight_1) +
                          (mod(  TRUNC(IO_number_to_chk / 10),      10)  * system_options.cd_weight_2) +
                          (mod(  TRUNC(IO_number_to_chk / 100),     10)  * system_options.cd_weight_3) +
                          (mod(  TRUNC(IO_number_to_chk / 1000),    10)  * system_options.cd_weight_4) +
                          (mod(  TRUNC(IO_number_to_chk / 10000),   10)  * system_options.cd_weight_5) +
                          (mod(  TRUNC(IO_number_to_chk / 100000),  10)  * system_options.cd_weight_6) +
                          (mod(  TRUNC(IO_number_to_chk / 1000000), 10)  * system_options.cd_weight_7) +
                          (mod(  TRUNC(IO_number_to_chk / 10000000),10)  * system_options.cd_weight_8)),
                         system_options.cd_modulus), 10)
        into IO_check_digit
        from system_options;

      if ( IO_check_digit >= 0 ) then
         IO_number_to_chk := (IO_number_to_chk * 10) + IO_check_digit;
      end if;
   else   /* L_use_check_digit_logic != 'Y' */
      IO_check_digit := 0;
   end if;

END CHKDIG_ADD;
--------------------------------------------------------
--  DDL for Procedure CHKDIG_ADD_UPC_A
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHKDIG_ADD_UPC_A" (number_to_chk IN OUT NUMBER,
                                             check_digit   IN OUT NUMBER ) AUTHID CURRENT_USER IS

   counter     NUMBER(2)    := 0;
   char_value  VARCHAR2(11) := NULL;
   even_digits NUMBER(4)    := 0;
   odd_digits  NUMBER(4)    := 0;
   last_digit  NUMBER(4)    := 0;
BEGIN

   char_value := LPAD(TO_CHAR(number_to_chk), 11, '0');

   /* Get each of the odd placed digits, summing them together
      and then multiplying the result by 3.
   */
   counter := 1;
   WHILE (counter < 12) LOOP
      odd_digits := odd_digits + to_number(substr(char_value, counter, 1));
      counter := counter + 2;
   END LOOP;
   odd_digits := odd_digits * 3;

   /* Get each of the even placed digits, summing them together. */
   counter := 2;
   WHILE (counter < 12) LOOP
      even_digits := even_digits + to_number(substr(char_value, counter, 1));
      counter := counter + 2;
   END LOOP;

   /* Add the even and odd digits together and MOD the result by 10
      to get the last digit of the result (if the MOD returns itself, it
      will be handled by the next step).
   */
   last_digit := MOD(odd_digits + even_digits, 10);

   /* Decode the last digit to determine what would be required to make
      the last digit equal to 10.  If the last digit is not from 1 to 9
      then it is assumed that the last digit was a 10 (or actually it was
      set to (odd_digits + even_digits).
   */
   SELECT DECODE(last_digit, 1, 9,
                             2, 8,
                             3, 7,
                             4, 6,
                             5, 5,
                             6, 4,
                             7, 3,
                             8, 2,
                             9, 1,
                             0)
     INTO check_digit
     FROM dual;

   /* Now recalculate the number_to_chk with the new check digit. */
   number_to_chk := (number_to_chk * 10) + check_digit;

END CHKDIG_ADD_UPC_A;
--------------------------------------------------------
--  DDL for Procedure CHKDIG_VERIFY
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHKDIG_VERIFY" (O_check_digit   OUT NUMBER,
                        I_number_to_chk IN  NUMBER) AUTHID CURRENT_USER is

L_use_check_digit_logic SYSTEM_OPTIONS.CHECK_DIGIT_IND%TYPE;

cursor C_USE_CHECK_DIGITS is
   select check_digit_ind
     from system_options;

BEGIN

   open C_USE_CHECK_DIGITS;
   fetch C_USE_CHECK_DIGITS into L_use_check_digit_logic;
   close C_USE_CHECK_DIGITS;

   if L_use_check_digit_logic = 'Y' then

      /*  This statement returns 0 if the number with it's check digit is valid
          else -1
      */
      select decode(
               mod(system_options.cd_modulus -
                      mod( ((mod(  TRUNC(I_number_to_chk / 10),       10)  * system_options.cd_weight_1) +
                            (mod(  TRUNC(I_number_to_chk / 100),      10)  * system_options.cd_weight_2) +
                            (mod(  TRUNC(I_number_to_chk / 1000),     10)  * system_options.cd_weight_3) +
                            (mod(  TRUNC(I_number_to_chk / 10000),    10)  * system_options.cd_weight_4) +
                            (mod(  TRUNC(I_number_to_chk / 100000),   10)  * system_options.cd_weight_5) +
                            (mod(  TRUNC(I_number_to_chk / 1000000),  10)  * system_options.cd_weight_6) +
                            (mod(  TRUNC(I_number_to_chk / 10000000), 10)  * system_options.cd_weight_7) +
                            (mod(  TRUNC(I_number_to_chk / 100000000),10)  * system_options.cd_weight_8)),
                           system_options.cd_modulus), 10),
               mod(I_number_to_chk, 10), 0,
               -1)
          into O_check_digit
          from system_options;

   else   /* L_use_check_digit_logic != 'Y' */
      O_check_digit := 0;
   end if;

END CHKDIG_VERIFY;
--------------------------------------------------------
--  DDL for Procedure CHKDIG_VERIFY_EAN
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHKDIG_VERIFY_EAN" (I_number_to_chk IN     VARCHAR2,
                                              return_code            OUT VARCHAR2,
                                              error_message          OUT VARCHAR2) AUTHID CURRENT_USER IS

   temp_number        NUMBER(13)   := 0;
   number_len         NUMBER(2)    := 0;
   counter            NUMBER(2)    := 0;
   char_value         VARCHAR2(13) := NULL;
   even_digits        NUMBER(4)    := 0;
   odd_digits         NUMBER(4)    := 0;
   last_digit         NUMBER(4)    := 0;
   check_digit        NUMBER(4)    := 0;
   actual_check_digit NUMBER(4)    := 0;

BEGIN

   number_len := LENGTH(I_number_to_chk);

   IF number_len != 8 AND number_len != 13 AND number_len != 14 THEN
      error_message := 'EAN number is of incorrect length.';
      return_code := 'FALSE';
      RETURN;
   END IF;

   /* Drop off the check digit from the argument EAN number. */
   temp_number := TRUNC(To_Number(I_number_to_chk) / 10);
   /* Left pad the test number with 0's to make it max EAN length
      (14 minus the check digit = 13).
   */
   char_value  := LPAD(TO_CHAR(temp_number), 13, '0');

   /* Get each of the odd placed digits starting on the right,
      summing them together and then multiplying the result by 3.
      (Note that in the original EAN number, these are the even
      digits like 2, 4, 6, 8, etc.)
   */
   counter := 13;
   WHILE (counter > 13-number_len) LOOP
      odd_digits := odd_digits + to_number(substr(char_value, counter, 1));
      counter := counter - 2;
   END LOOP;
   odd_digits := odd_digits * 3;

   /* Get each of the even placed digits, summing them together.
      (Note that in the original EAN number, these are the odd
      digits like 1, 3, 5, 7, etc.)
   */
   counter := 12;
   WHILE (counter > 14-number_len) LOOP
      even_digits := even_digits + to_number(substr(char_value, counter, 1));
      counter := counter - 2;
   END LOOP;

   /* Add the even and odd digits together and MOD the result by 10
      to get the last digit of the result (if the MOD returns itself, it
      will be handled by the next step).
   */
   last_digit := MOD(odd_digits + even_digits, 10);

   /* Decode the last digit to determine what would be required to make
      the last digit equal to 10.  If the last digit is not from 1 to 9
      then it is assumed that the last digit was a 10 (or actually it was
      set to (odd_digits + even_digits).
   */
   SELECT DECODE(last_digit, 1, 9,
                             2, 8,
                             3, 7,
                             4, 6,
                             5, 5,
                             6, 4,
                             7, 3,
                             8, 2,
                             9, 1,
                             0)
   INTO check_digit
   FROM dual;


   /* Determine if the calculated check digit is equal to the actual
      check digit.
   */
   actual_check_digit := MOD(I_number_to_chk, 10);
   IF (actual_check_digit > 9) THEN
      actual_check_digit := 0;
   END IF;

   IF (actual_check_digit = check_digit) THEN
      return_code := 'TRUE';
   ELSE
      return_code := 'FALSE';
      error_message := 'Invalid EAN entered.';
   END IF;
EXCEPTION
   when OTHERS then
      return_code := 'NULL';
      error_message := SQLERRM || ' from CHKDIG_VERIFY_EAN proc.';
END CHKDIG_VERIFY_EAN;
--------------------------------------------------------
--  DDL for Procedure CHKDIG_VERIFY_ISBN
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHKDIG_VERIFY_ISBN" (ISBN          IN     VARCHAR2,
                                                return_code      OUT VARCHAR2,
                                                error_message    OUT VARCHAR2) AUTHID CURRENT_USER AS

   L_counter          NUMBER(2)    := 0;
   L_weight           NUMBER(2)    := 0;
   char_value         VARCHAR2(25) := NULL;
   L_sum              NUMBER(4)    := 0;
   last_digit         NUMBER(4)    := 0;
   check_digit        VARCHAR2(1)  := NULL;
   actual_check_digit VARCHAR2(1)  := NULL;
   L_isbn_length      NUMBER;

BEGIN

   L_isbn_length := length(ISBN);

   if L_isbn_length = 10 then
      --
      -- Trucate the check digit off the ISBN number.
      --
      char_value := substr(ISBN, 1, 9);

      --
      -- Weight the digits according to ISBN standards
      --
      L_counter := 1;
      L_weight  := 10;

      WHILE (L_counter < 10) LOOP
         L_sum := L_sum + (to_number(substr(char_value, L_counter, 1))* L_weight);
         L_counter := L_counter + 1;
         L_weight  := L_weight - 1;
      END LOOP;

      --
      --  MOD the result by 11 to get the last digit of the result
      --
      last_digit := MOD(L_sum, 11);

      --
      -- Decode the last digit to determine what would be required
      -- to make the sum divisible by 11 without remainder.
      -- If the last digit is not from 1 to 9 then it is assumed
      -- that the last digit was a 0 and is set to '0'
      --
      SELECT DECODE(last_digit, 0, '0',
                                1, 'X',
                                2, '9',
                                3, '8',
                                4, '7',
                                5, '6',
                                6, '5',
                                7, '4',
                                8, '3',
                                9, '2',
                               10, '1',
                                'E')
        INTO check_digit
        FROM dual;

      --
      -- Determine if the calculated check digit is equal to the actual
      --   check digit.
      --
      actual_check_digit := UPPER(substr(ISBN, 10, 1));

      IF (actual_check_digit = check_digit) THEN
         return_code := 'TRUE';
      --
      -- Error handling for return value of E - Error.
      --
      elsif check_digit = 'E' then
         return_code   := 'FALSE';
         error_message := 'Error determining check digit in CHKDIG_VERIFY_ISBN stored procedure';
      ELSE
         return_code := 'FALSE';
         error_message := 'Invalid ISBN entered.';
      END IF;
   elsif L_isbn_length = 13 then
      char_value := substr(ISBN, 1, 12);

      L_counter := 1;
      L_weight := 1;
      while L_counter < 13 loop
         L_sum := L_sum + (to_number(substr(char_value, L_counter, 1)) * L_weight);
         --
         L_counter := L_counter + 1;
         if L_weight = 1 then
            L_weight := 3;
         else
            L_weight := 1;
         end if;
      end loop;

      last_digit := mod(L_sum, 10);

      select decode(last_digit, 1, 9,
                                2, 8,
                                3, 7,
                                4, 6,
                                5, 5,
                                6, 4,
                                7, 3,
                                8, 2,
                                9, 1,
                                0)
      into check_digit
      from dual;

      actual_check_digit := substr(ISBN, 13, 1);

      if actual_check_digit = check_digit then
         return_code := 'TRUE';
      else
         return_code := 'FALSE';
         error_message := 'Invalid ISBN entered.';
      end if;
   else
      return_code := 'FALSE';
      error_message := 'Invalid ISBN entered.';
   end if;

EXCEPTION
   when OTHERS then
      return_code := 'NULL';
      error_message := SQLERRM || ' from CHKDIG_VERIFY_ISBN proc.';
END CHKDIG_VERIFY_ISBN;
--------------------------------------------------------
--  DDL for Procedure CHKDIG_VERIFY_PRC
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHKDIG_VERIFY_PRC" (O_error_message          OUT VARCHAR2,
                            O_return_code            OUT VARCHAR2,
                            I_price_to_chk IN      VARCHAR2) AUTHID CURRENT_USER is

   L_price_len          NUMBER(2)   := 0;
   L_check_digit        NUMBER(1)   := 0;
   L_temp_number        NUMBER(3)   := 0;
   L_actual_check_digit NUMBER(1)   := 0;
   L_first_digit        NUMBER(1);
   L_second_digit       NUMBER(1);
   L_third_digit        NUMBER(1);
   L_fourth_digit       NUMBER(1);

    L_program  VARCHAR2(50) := 'CHKDIG_VERIFY_PRC';

BEGIN

   L_price_len := length(I_price_to_chk);
   L_actual_check_digit := substr(I_price_to_chk, 1, 1);
   L_fourth_digit := substr(I_price_to_chk, L_price_len, 1);
   L_third_digit  := substr(I_price_to_chk, L_price_len-1, 1);
   L_second_digit := substr(I_price_to_chk, L_price_len-2, 1);
   L_first_digit  := substr(I_price_to_chk, L_price_len-3, 1);

   select decode(L_first_digit, 1, 2,
                                2, 4,
                                3, 6,
                                4, 8,
                                5, 9,
                                6, 1,
                                7, 3,
                                8, 5,
                                9, 7,
                                0, 0)
   into L_first_digit
   from dual;

   select DECODE(L_second_digit, 1, 2,
                                 2, 4,
                                 3, 6,
                                 4, 8,
                                 5, 9,
                                 6, 1,
                                 7, 3,
                                 8, 5,
                                 9, 7,
                                 0, 0)
   into L_second_digit
   from dual;

   select DECODE(L_third_digit, 1, 3,
                                2, 6,
                                3, 9,
                                4, 2,
                                5, 5,
                                6, 8,
                                7, 1,
                                8, 4,
                                9, 7,
                                0, 0)
   into L_third_digit
   from dual;

   select DECODE(L_fourth_digit, 1, 5,
                                 2, 9,
                                 3, 4,
                                 4, 8,
                                 5, 3,
                                 6, 7,
                                 7, 2,
                                 8, 6,
                                 9, 1,
                                 0, 0)
   into L_fourth_digit
   from dual;

   L_temp_number := L_first_digit+L_second_digit+L_third_digit+L_fourth_digit;
   L_temp_number := L_temp_number*3;
   L_check_digit := mod(L_temp_number, 10);

   if (L_actual_check_digit = L_check_digit) then
      O_return_code := 'TRUE';
   else
      O_return_code := 'FALSE';
      O_error_message := SQL_LIB.GET_MESSAGE_TEXT('INV_CHK_DIG',
                                                  NULL,
                                                  NULL,
                                                  NULL);
   end if;

EXCEPTION
   when OTHERS then
      O_return_code := 'NULL';
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            to_char(SQLCODE));
END CHKDIG_VERIFY_PRC;
--------------------------------------------------------
--  DDL for Procedure CHKDIG_VERIFY_UCC
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHKDIG_VERIFY_UCC" (O_error_message          OUT VARCHAR2,
                            O_return_code            OUT VARCHAR2,
                            I_number_to_chk IN     VARCHAR2) AUTHID CURRENT_USER is

   L_temp_number        NUMBER(17)   := 0;
   L_number_len         NUMBER(2)    := 0;
   L_counter            NUMBER(2)    := 0;
   L_char_value         VARCHAR2(17) := NULL;
   L_even_digits        NUMBER(4)    := 0;
   L_odd_digits         NUMBER(4)    := 0;
   L_last_digit         NUMBER(4)    := 0;
   L_check_digit        NUMBER(4)    := 0;
   L_actual_check_digit NUMBER(4)    := 0;
   L_program  VARCHAR2(50)           := 'CHKDIG_VERIFY_UCC';
BEGIN

   L_number_len := length(I_number_to_chk);

   if L_number_len != 8 AND L_number_len != 12 AND L_number_len != 13 AND L_number_len != 14 AND L_number_len != 18 THEN
      O_error_message := SQL_LIB.GET_MESSAGE_TEXT('INV_UCC_LEN',
                                                  NULL,
                                                  NULL,
                                                  NULL);
      O_return_code := 'FALSE';
      return;
   end if;

   /* Drop off the check digit from the argument UCC number. */
   L_temp_number := trunc(to_number(I_number_to_chk) / 10);
   /* Left pad the test number with 0's to make it max UCC length
      (14 minus the check digit = 13).
   */
   L_char_value  := lpad(to_char(L_temp_number), 17, '0');

   /* Get each of the odd placed digits starting on the right,
      summing them together and then multiplying the result by 3.
      (Note that in the original UCC number, these are the even
      digits like 2, 4, 6, 8, etc.)
   */
   L_counter := 17;
   WHILE (L_counter > 17-L_number_len) LOOP
      L_odd_digits := L_odd_digits + to_number(substr(L_char_value, L_counter, 1));
      L_counter := L_counter - 2;
   END LOOP;
   L_odd_digits := L_odd_digits * 3;

   /* Get each of the even placed digits, summing them together.
      (Note that in the original UCC number, these are the odd
      digits like 1, 3, 5, 7, etc.)
   */
   L_counter := 16;
   WHILE (L_counter > 18-L_number_len) LOOP
      L_even_digits := L_even_digits + to_number(substr(L_char_value, L_counter, 1));
      L_counter := L_counter - 2;
   END LOOP;

   /* Add the even and odd digits together and MOD the result by 10
      to get the last digit of the result (if the MOD returns itself, it
      will be handled by the next step).
   */
   L_last_digit := mod(L_odd_digits + L_even_digits, 10);

   /* Decode the last digit to determine what would be required to make
      the last digit equal to 10.  If the last digit is not from 1 to 9
      then it is assumed that the last digit was a 10 (or actually it was
      set to (odd_digits + even_digits).
   */
   select decode(L_last_digit, 1, 9,
                               2, 8,
                               3, 7,
                               4, 6,
                               5, 5,
                               6, 4,
                               7, 3,
                               8, 2,
                               9, 1,
                               0)
   into L_check_digit
   from dual;


   /* Determine if the calculated check digit is equal to the actual
      check digit.
   */
   L_actual_check_digit := mod(I_number_to_chk, 10);
   if (L_actual_check_digit > 9) then
       L_actual_check_digit := 0;
   end if;

   if (L_actual_check_digit = L_check_digit) then
       O_return_code := 'TRUE';
   else
      O_return_code := 'FALSE';
      O_error_message := SQL_LIB.GET_MESSAGE_TEXT('INV_CHK_DIG',
                                                  NULL,
                                                  NULL,
                                                  NULL);
   end if;
EXCEPTION
   when OTHERS then
      O_return_code := 'NULL';
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            to_char(SQLCODE));
END CHKDIG_VERIFY_UCC;
--------------------------------------------------------
--  DDL for Procedure CHKDIG_VERIFY_UPC_A
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHKDIG_VERIFY_UPC_A" ( number_to_chk IN     VARCHAR2,
                                                  return_code      OUT VARCHAR2,
                                                  error_message    OUT VARCHAR2) AUTHID CURRENT_USER IS

   temp_number        NUMBER(11)   := 0;
   counter            NUMBER(2)    := 0;
   char_value         VARCHAR2(11) := NULL;
   even_digits        NUMBER(4)    := 0;
   odd_digits         NUMBER(4)    := 0;
   last_digit         NUMBER(4)    := 0;
   check_digit        NUMBER(4)    := 0;
   actual_check_digit NUMBER(4)    := 0;

BEGIN

   temp_number := TRUNC(To_Number(number_to_chk) / 10);
   char_value  := LPAD(TO_CHAR(temp_number), 11, '0');

   /* Get each of the odd placed digits, summing them together
      and then multiplying the result by 3.
   */
   counter := 1;
   WHILE (counter < 12) LOOP
      odd_digits := odd_digits + to_number(substr(char_value, counter, 1));
      counter := counter + 2;
   END LOOP;
   odd_digits := odd_digits * 3;

   /* Get each of the even placed digits, summing them together. */
   counter := 2;
   WHILE (counter < 12) LOOP
      even_digits := even_digits + to_number(substr(char_value, counter, 1));
      counter := counter + 2;
   END LOOP;

   /* Add the even and odd digits together and MOD the result by 10
      to get the last digit of the result (if the MOD returns itself, it
      will be handled by the next step).
   */
   last_digit := MOD(odd_digits + even_digits, 10);

   /* Decode the last digit to determine what would be required to make
      the last digit equal to 10.  If the last digit is not from 1 to 9
      then it is assumed that the last digit was a 10 (or actually it was
      set to (odd_digits + even_digits).
   */
   SELECT DECODE(last_digit, 1, 9,
                             2, 8,
                             3, 7,
                             4, 6,
                             5, 5,
                             6, 4,
                             7, 3,
                             8, 2,
                             9, 1,
                             0)
     INTO check_digit
     FROM dual;


   /* Determine if the calculated check digit is equal to the actual
      check digit.
   */
   actual_check_digit := MOD(number_to_chk, 10);
   IF (actual_check_digit > 9) THEN
      actual_check_digit := 0;
   END IF;

   IF (actual_check_digit = check_digit) THEN
      return_code := 'TRUE';
   ELSE
      return_code := 'FALSE';
      error_message := 'Invalid UPC-A entered.';
   END IF;

EXCEPTION
   when OTHERS then
      return_code := 'NULL';
      error_message := SQLERRM || ' from CHKDIG_VERIFY_UPC_A proc.';
END CHKDIG_VERIFY_UPC_A;
--------------------------------------------------------
--  DDL for Procedure CHK_DEPENDENCY_EXISTS
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHK_DEPENDENCY_EXISTS" (I_order_no           IN      ORDHEAD.ORDER_NO%TYPE,
                                                   I_rpl_ord_hist_days  IN      SYSTEM_OPTIONS.REPL_ORDER_HISTORY_DAYS%TYPE,
                                                   I_vdate              IN      PERIOD.VDATE%TYPE,
                                                   I_hist_months        IN      PURGE_CONFIG_OPTIONS.ORDER_HISTORY_MONTHS%TYPE,
                                                   I_invc_match_ind     IN      NUMBER,
                                                   O_exists             IN OUT  VARCHAR2,
                                                   O_error_message      IN OUT  RTK_ERRORS.RTK_TEXT%TYPE) AUTHID CURRENT_USER AS

   L_obligation         OBLIGATION.OBLIGATION_KEY%TYPE;
   L_custom_id          CE_ORD_ITEM.CE_ID%TYPE;
   L_exists             VARCHAR2(1) :='N';
   L_program            VARCHAR2(50) := 'CHK_DEPENDENCY_EXISTS';

   cursor C_OBLIGATION_KEY IS
         SELECT distinct obligation_key
           FROM alc_head
          WHERE order_no = TO_NUMBER(I_order_no)
            AND obligation_key IS NOT NULL;

   cursor C_CUSTOM_ID IS
         SELECT distinct ce_id
           FROM alc_head
          WHERE order_no = TO_NUMBER(I_order_no)
            AND ce_id IS NOT NULL;

   cursor C_ORD_OBL_DPND_NO_INVC IS
         SELECT 'Y'
           FROM alc_head
          WHERE order_no <> TO_NUMBER(I_order_no)
            AND obligation_key = L_obligation
            AND order_no NOT IN (SELECT oh.order_no FROM ordhead oh,ordlc lc
            WHERE lc.order_no(+) = oh.order_no
              AND ((0 < (NVL(MONTHS_BETWEEN(TO_DATE(I_vdate,'YYYYMMDD'),oh.close_date),0) - I_hist_months)) OR
                                (oh.status = 'W' AND oh.orig_ind = 0 AND oh.contract_no is NULL AND (TO_DATE(I_vdate,'YYYYMMDD') - oh.written_date) >= I_rpl_ord_hist_days)));

   cursor C_ORD_OBL_DPND_INVC IS
         SELECT 'Y'
           FROM alc_head
          WHERE order_no <> TO_NUMBER(I_order_no)
            AND obligation_key = L_obligation
            AND order_no NOT IN (
          SELECT oh.order_no
            FROM ordhead oh,
                 shipment sh,
                 shipsku ss,
                 invc_head ih,
                 ordlc lc
           WHERE oh.order_no = sh.order_no
             AND lc.order_no(+) = oh.order_no
             AND sh.shipment = ss.shipment
             AND ss.match_invc_id = ih.invc_id(+)
             AND (0 < (NVL(MONTHS_BETWEEN(TO_DATE(I_vdate,'YYYYMMDD'),
                        oh.close_date),0) - I_hist_months))
             AND ((0 < (NVL(MONTHS_BETWEEN(TO_DATE(I_vdate,'YYYYMMDD'),
                           sh.invc_match_date),0) - I_hist_months))
                  OR (sh.invc_match_date IS NULL))
             AND (ss.match_invc_id IS NULL OR ih.status = 'P')
             AND sh.invc_match_status = 'C'
             AND 'C' = (SELECT decode(MAX(ship.invc_match_status),  MIN(ship.invc_match_status),'C','X')
                          FROM shipment ship
                         WHERE ship.order_no = oh.order_no
                      GROUP BY ship.order_no)
           UNION
           SELECT oh.order_no
             FROM ordhead oh,
                  ordlc lc
            WHERE lc.order_no(+) = oh.order_no
              AND oh.status = 'W'
              AND oh.orig_ind = 0
              AND oh.contract_no IS NULL
              AND (TO_DATE(I_vdate,'YYYYMMDD') - oh.written_date) >= I_rpl_ord_hist_days
           UNION
           SELECT oh.order_no
             FROM ordhead oh,
                  ordlc lc
            WHERE lc.order_no(+) = oh.order_no
              AND (0 < (NVL(MONTHS_BETWEEN(TO_DATE(I_vdate,'YYYYMMDD'),
                        oh.close_date),0) - I_hist_months))
              AND oh.status = 'C'
              AND NOT EXISTS (SELECT 'x'
                                FROM shipment sh
                               WHERE sh.order_no = oh.order_no));

   cursor C_ORD_CUS_DPND_NO_INVC IS
         SELECT 'Y'
           FROM alc_head
          WHERE order_no <> TO_NUMBER(I_order_no)
            AND ce_id = L_custom_id
            AND order_no NOT IN
                (SELECT oh.order_no
                   FROM ordhead oh,ordlc lc
                  WHERE lc.order_no(+) = oh.order_no
                        AND ((0 < (NVL(MONTHS_BETWEEN(TO_DATE(I_vdate,'YYYYMMDD'),oh.close_date),0) - I_hist_months))
                              OR (oh.status = 'W' AND oh.orig_ind = 0 AND oh.contract_no IS NULL AND (TO_DATE(I_vdate,'YYYYMMDD') - oh.written_date) >= I_rpl_ord_hist_days)));

   cursor C_ORD_CUS_DPND_INVC IS
         SELECT 'Y'
           FROM alc_head
          WHERE order_no <> TO_NUMBER(I_order_no)
            AND ce_id = L_custom_id
            AND order_no NOT IN
                (SELECT oh.order_no
                   FROM ordhead oh,
                        shipment sh,
                        shipsku ss,
                        invc_head ih,
                        ordlc lc
                  WHERE oh.order_no = sh.order_no
                    AND lc.order_no(+) = oh.order_no
                    AND sh.shipment = ss.shipment
                    AND ss.match_invc_id = ih.invc_id(+)
                    AND (0 < (NVL(MONTHS_BETWEEN(TO_DATE(I_vdate,'YYYYMMDD'),
                               oh.close_date),0) - I_hist_months))
                    AND ((0 < (NVL(MONTHS_BETWEEN(TO_DATE(I_vdate,'YYYYMMDD'),
                                  sh.invc_match_date),0) - I_hist_months))
                         OR (sh.invc_match_date IS NULL))
                    AND (ss.match_invc_id IS NULL OR ih.status = 'P')
                    AND sh.invc_match_status = 'C'
                    AND 'C' = (SELECT decode(MAX(ship.invc_match_status),  MIN(ship.invc_match_status),'C','X')
                               FROM shipment ship
                              WHERE ship.order_no = oh.order_no
                           GROUP BY ship.order_no)
           UNION
           SELECT oh.order_no
             FROM ordhead oh,
                  ordlc lc
            WHERE lc.order_no(+) = oh.order_no
              AND oh.status = 'W'
              AND oh.orig_ind = 0
              AND oh.contract_no IS NULL
              AND (TO_DATE(I_vdate,'YYYYMMDD') - oh.written_date) >= I_rpl_ord_hist_days
           UNION
           SELECT oh.order_no
             FROM ordhead oh,
                  ordlc lc
            WHERE lc.order_no(+) = oh.order_no
              AND (0 < (NVL(MONTHS_BETWEEN(TO_DATE(I_vdate,'YYYYMMDD'),
                        oh.close_date),0) - I_hist_months))
              AND oh.status = 'C'
              AND NOT EXISTS (SELECT 'x'
                                FROM shipment sh
                               WHERE sh.order_no = oh.order_no));


BEGIN

   OPEN  C_OBLIGATION_KEY;

   LOOP
   FETCH C_OBLIGATION_KEY into L_obligation;

      if L_obligation IS NULL then
         OPEN C_CUSTOM_ID;

         LOOP
         FETCH C_CUSTOM_ID into L_custom_id;
         EXIT WHEN C_CUSTOM_ID%NOTFOUND;

            if I_invc_match_ind = '0' then
               OPEN C_ORD_CUS_DPND_NO_INVC;

               FETCH C_ORD_CUS_DPND_NO_INVC into L_exists;

               CLOSE C_ORD_CUS_DPND_NO_INVC;

            else

               OPEN C_ORD_CUS_DPND_INVC;

               FETCH C_ORD_CUS_DPND_INVC into L_exists;

               CLOSE C_ORD_CUS_DPND_INVC;

            end if;

            EXIT WHEN L_exists = 'Y';

         END LOOP;

         CLOSE C_CUSTOM_ID;

      else

         if I_invc_match_ind = '0' then
            OPEN C_ORD_OBL_DPND_NO_INVC;

            FETCH C_ORD_OBL_DPND_NO_INVC into L_exists;

            CLOSE C_ORD_OBL_DPND_NO_INVC;

         else

            OPEN C_ORD_OBL_DPND_INVC;

            FETCH C_ORD_OBL_DPND_INVC into L_exists;

            CLOSE C_ORD_OBL_DPND_INVC;

         end if;

         EXIT WHEN L_exists = 'Y';

    end if;

    EXIT WHEN C_OBLIGATION_KEY%NOTFOUND;

    END LOOP;

    CLOSE C_OBLIGATION_KEY;

    if L_exists IS NULL then
       O_exists := 'N';
    else
       O_exists := L_exists;
    end if;

EXCEPTION
   when OTHERS then
     O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            TO_CHAR(SQLCODE));
END CHK_DEPENDENCY_EXISTS;
--------------------------------------------------------
--  DDL for Procedure CHK_REV_DEPENDENCY_EXISTS
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."CHK_REV_DEPENDENCY_EXISTS" (I_order_no        IN      ORDHEAD.ORDER_NO%TYPE,
                                                       I_rev_days        IN      SYSTEM_OPTIONS.EDI_REV_DAYS%TYPE,
                                                       I_vdate           IN      PERIOD.VDATE%TYPE,
                                                       O_exists          IN OUT  VARCHAR2,
                                                       O_error_message   IN OUT  RTK_ERRORS.RTK_TEXT%TYPE) AUTHID CURRENT_USER AS

   L_obligation         OBLIGATION.OBLIGATION_KEY%TYPE;
   L_custom_id          CE_ORD_ITEM.CE_ID%TYPE;
   L_exists             VARCHAR2(1) :='N';
   L_program            VARCHAR2(50) := 'CHK_REV_DEPENDENCY_EXISTS';

   cursor C_OBLIGATION_KEY IS
         SELECT distinct obligation_key
           FROM alc_head
          WHERE order_no = TO_NUMBER(I_order_no)
            AND obligation_key IS NOT NULL;

   cursor C_CUSTOM_ID IS
         SELECT distinct ce_id
           FROM alc_head
          WHERE order_no = TO_NUMBER(I_order_no)
            AND ce_id IS NOT NULL;

   cursor C_ORD_OBL_REV_DPND IS
         SELECT 'Y'
           FROM alc_head
          WHERE order_no <> TO_NUMBER(I_order_no)
            AND obligation_key = L_obligation
            AND order_no NOT IN
                (SELECT oh.order_no
                   FROM ordhead oh,
                        ordlc lc
                  WHERE oh.status = 'C'
                    AND lc.order_no(+) = oh.order_no
                    AND (TO_DATE(I_vdate,'YYYYMMDD') - I_rev_days) >
                        NVL(oh.close_date, TO_DATE(I_vdate,'YYYYMMDD')));

   cursor C_ORD_CUS_REV_DPND is
         SELECT 'Y'
           FROM alc_head
          WHERE order_no <> TO_NUMBER(I_order_no)
            AND ce_id = L_custom_id
            AND order_no NOT IN
                (SELECT oh.order_no
                   FROM ordhead oh,
                        ordlc lc
                  WHERE oh.status = 'C'
                    AND lc.order_no(+) = oh.order_no
                    AND (TO_DATE(I_vdate,'YYYYMMDD') - I_rev_days) >
                        NVL(oh.close_date, TO_DATE(I_vdate,'YYYYMMDD')));

BEGIN

   OPEN  C_OBLIGATION_KEY;

   LOOP
   FETCH C_OBLIGATION_KEY into L_obligation;

      if L_obligation IS NULL then
         OPEN C_CUSTOM_ID;

         LOOP
         FETCH C_CUSTOM_ID into L_custom_id;
         EXIT WHEN C_CUSTOM_ID%NOTFOUND;

            OPEN C_ORD_CUS_REV_DPND;

            FETCH C_ORD_CUS_REV_DPND into L_exists;

            CLOSE C_ORD_CUS_REV_DPND;

            EXIT WHEN L_exists = 'Y';
         END LOOP;

         CLOSE C_CUSTOM_ID;

      else

         OPEN  C_ORD_OBL_REV_DPND;

         FETCH C_ORD_OBL_REV_DPND into L_exists;

         CLOSE C_ORD_OBL_REV_DPND;

         EXIT WHEN L_exists = 'Y';

      end if;

   EXIT WHEN C_OBLIGATION_KEY%NOTFOUND;

   END LOOP;

   CLOSE C_OBLIGATION_KEY;

   if L_exists IS NULL then
      O_exists := 'N';
   else
      O_exists := L_exists;
   end if;

EXCEPTION
   when OTHERS then
     O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            TO_CHAR(SQLCODE));
END CHK_REV_DEPENDENCY_EXISTS;
--------------------------------------------------------
--  DDL for Procedure DATE_VAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."DATE_VAL" (in_date       IN     VARCHAR2,
                                      return_code   IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   dummy_date date;
BEGIN
   dummy_date := to_date(nvl(in_date, '999999'), 'MMDDYY');
   return_code := 'TRUE';
EXCEPTION
   WHEN OTHERS THEN
      return_code := 'FALSE';
END DATE_VAL;
--------------------------------------------------------
--  DDL for Procedure DEPT_VAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."DEPT_VAL" (in_dept       IN     NUMBER,
                                      out_dept_name IN OUT VARCHAR2,
                                      return_code   IN OUT VARCHAR2,
                                      error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   cursor C_DEPT_EXISTS is
      SELECT dept_name
          FROM v_deps_tl
          WHERE dept = in_dept;
BEGIN
   open  c_dept_exists;
   fetch c_dept_exists into out_dept_name;
   if (c_dept_exists%NOTFOUND) then
      return_code := 'FALSE';
      error_message := 'Invalid Department Number.';
   else
      return_code := 'TRUE';
   end if;
   close c_dept_exists;
EXCEPTION
    when OTHERS then
        return_code := 'NULL';
        error_message := SQLERRM || ' from DEPT_VAL proc.';
END DEPT_VAL;
--------------------------------------------------------
--  DDL for Procedure DISTRICT_VAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."DISTRICT_VAL" (in_district       IN     NUMBER,
                                          out_district_name IN OUT VARCHAR2,
                                          return_code       IN OUT VARCHAR2,
                                          error_message     IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   cursor C_DISTRICT_EXISTS is
      SELECT district_name
        FROM v_district_tl
       WHERE district = in_district;
BEGIN
   open  c_district_exists;
   fetch c_district_exists into out_district_name;
   if c_district_exists%NOTFOUND then
      return_code := 'FALSE';
      error_message := 'Invalid District Number entered.';
   else
      return_code := 'TRUE';
   end if;
   close c_district_exists;
EXCEPTION
   when OTHERS then
      return_code := 'NULL';
      error_message := SQLERRM || ' from DISTRICT_VAL proc.';
END DISTRICT_VAL;
--------------------------------------------------------
--  DDL for Procedure EXECUTE_SIMPLE_PURGE_MASTER
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."EXECUTE_SIMPLE_PURGE_MASTER" IS
    v_sql VARCHAR2(4000);
    v_count NUMBER := 0;

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== SIMPLE AUTOMATED PURGE/TRUNCATE ===');
    DBMS_OUTPUT.PUT_LINE('Started: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('------------------------------------------');

    -- Process all active configurations
    FOR rec IN (
        SELECT 
            config_id,
            table_owner,
            table_name,
            action,
            keep_criteria,
            description,
            EXECUTION_COUNT
        FROM purge_master_config
        WHERE is_active = 1
        ORDER BY table_owner, table_name
    ) LOOP
        BEGIN
            v_count := v_count + 1;

            DBMS_OUTPUT.PUT_LINE('Processing: ' || rec.table_owner || '.' || rec.table_name);
            DBMS_OUTPUT.PUT_LINE('  Action: ' || rec.action);

            IF rec.action = 'TRUNCATE' AND rec.EXECUTION_COUNT=0 THEN
                -- Simple truncate operation
                DBMS_OUTPUT.PUT_LINE('  Executing TRUNCATE...');

			   EXECUTE IMMEDIATE 'ALTER TABLE ' || rec.table_owner || '.' || rec.table_name || ' DISABLE ALL TRIGGERS'; -- Trigger Disable

			       -- Disable all constraints on the table (including primary key, unique, and foreign key constraints)
                FOR c_rec IN (SELECT constraint_name
                  FROM all_constraints
                  WHERE table_name = UPPER(rec.table_name)
                  AND status = 'ENABLED') 
					LOOP
						EXECUTE IMMEDIATE 'ALTER TABLE ' || rec.table_owner || '.' || rec.table_name || ' DISABLE CONSTRAINT ' || c_rec.constraint_name;
					END LOOP;

                v_sql := 'TRUNCATE TABLE ' || rec.table_owner || '.' || rec.table_name;
                EXECUTE IMMEDIATE v_sql;

				EXECUTE IMMEDIATE 'ALTER TABLE ' || rec.table_owner || '.' || rec.table_name || ' ENABLE ALL TRIGGERS'; -- Trigger ENABLE

				    FOR c_rec IN (SELECT constraint_name
					FROM user_constraints
					WHERE table_name = UPPER(rec.table_name)
					AND status = 'DISABLED') 
					LOOP
					EXECUTE IMMEDIATE 'ALTER TABLE ' || rec.table_owner || '.' || rec.table_name || ' ENABLE CONSTRAINT ' || c_rec.constraint_name;
					END LOOP;

                DBMS_OUTPUT.PUT_LINE('  Status: TRUNCATE COMPLETED');

                -- Update master table
                UPDATE purge_master_config
                SET last_executed = SYSDATE,
                    last_status = 'TRUNCATE COMPLETED',
                    execution_count = execution_count + 1
                WHERE config_id = rec.config_id;

            ELSIF rec.action = 'PURGE' and rec.EXECUTION_COUNT=0 THEN
                -- Call purge procedure
                DBMS_OUTPUT.PUT_LINE('  Executing PURGE...');
                DBMS_OUTPUT.PUT_LINE('  Criteria: ' || NVL(rec.keep_criteria, 'NULL'));

                purge_table_with_backup(rec.table_name,rec.keep_criteria,rec.table_owner);


                DBMS_OUTPUT.PUT_LINE('  Status: PURGE COMPLETED');

                -- Update master table
                UPDATE purge_master_config
                SET last_executed = SYSDATE,
                    last_status = 'PURGE COMPLETED',
                    execution_count = execution_count + 1
                WHERE config_id = rec.config_id;

            END IF;

            COMMIT;
            DBMS_OUTPUT.PUT_LINE('------------------------------------------');

        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('  Status: ERROR - ' || SQLERRM);

                -- Update master table with error
                UPDATE purge_master_config
                SET last_executed = SYSDATE,
                    last_status = 'ERROR: '-- || SUBSTR(SQLERRM, 1, 100)
                WHERE config_id = rec.config_id;
                COMMIT;

                DBMS_OUTPUT.PUT_LINE('------------------------------------------');
        END;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('=== EXECUTION COMPLETED ===');
    DBMS_OUTPUT.PUT_LINE('Total Configurations Processed: ' || v_count);
    DBMS_OUTPUT.PUT_LINE('Finished: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('CRITICAL ERROR: ' || SQLERRM);
        ROLLBACK;
        RAISE;
END execute_simple_purge_master;
--------------------------------------------------------
--  DDL for Procedure HALF_TO_454_FDOH
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."HALF_TO_454_FDOH" (half_no       IN     NUMBER,
                                              out_dd        IN OUT NUMBER,
                                              out_mm        IN OUT NUMBER,
                                              out_yyyy      IN OUT NUMBER,
                                              return_code   IN OUT VARCHAR2,
                                              error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   ABORTING            EXCEPTION;

   L_dummy             VARCHAR2(1);
   start_of_half_month NUMBER(2);
   start_lst_year      NUMBER(1);
   work_day            NUMBER(2);
   work_month          NUMBER(2);
   work_year           NUMBER(4);

BEGIN
   return_code := 'TRUE';

   if SYSTEM_CALENDAR_SQL.GET_CAL_OPTS (error_message,
                                        L_dummy,
                                        start_of_half_month,
                                        start_lst_year) = FALSE then
      return_code := 'FALSE';
      raise ABORTING;
   end if;

   work_day   := 15;
   work_month := start_of_half_month;

   IF (MOD(half_no, 10) = 2) THEN
      work_month := work_month + 6;
   END IF;

   work_year := to_number(substr(to_char(half_no), 1, 4));

   IF (start_lst_year < 0) THEN
      work_year := work_year - 1;
   END IF;

   IF (work_month > 12) THEN
      work_month := work_month - 12;
      work_year := work_year + 1;
   END IF;

   CAL_TO_454_FDOM(work_day, work_month, work_year,
                   out_dd, out_mm, out_yyyy,
                   return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;
EXCEPTION
   when ABORTING then
      NULL;
   when OTHERS then
      error_message := SQLERRM || ' from HALF_TO_454_FDOH proc.';
      return_code := 'FALSE';
END HALF_TO_454_FDOH;
--------------------------------------------------------
--  DDL for Procedure HALF_TO_454_LDOH
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."HALF_TO_454_LDOH" (half_no       IN     NUMBER,
                                              out_dd        IN OUT NUMBER,
                                              out_mm        IN OUT NUMBER,
                                              out_yyyy      IN OUT NUMBER,
                                              return_code   IN OUT VARCHAR2,
                                              error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   ABORTING            EXCEPTION;

   L_dummy             VARCHAR2(1);
   start_of_half_month NUMBER(2);
   start_lst_year      NUMBER(1);
   work_day            NUMBER(2);
   work_month          NUMBER(2);
   work_year           NUMBER(4);

BEGIN
   return_code := 'TRUE';

   if SYSTEM_CALENDAR_SQL.GET_CAL_OPTS ( error_message,
                                         L_dummy,
                                         start_of_half_month,
                                         start_lst_year ) = FALSE then
      return_code := 'FALSE';
      raise ABORTING;
   end if;

   work_day   := 15;
   work_month := start_of_half_month + 5;

   IF (MOD(half_no, 10) = 2) THEN
      work_month := work_month + 6;
   END IF;

   work_year := to_number(substr(to_char(half_no), 1, 4));

   IF (start_lst_year < 0) THEN
      work_year := work_year - 1;
   END IF;

   IF (work_month > 12) THEN
      work_month := work_month - 12;
      work_year := work_year + 1;
   END IF;

   CAL_TO_454_LDOM(work_day, work_month, work_year,
                   out_dd, out_mm, out_yyyy,
                   return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;
EXCEPTION
   when ABORTING then
      NULL;
   when OTHERS then
      error_message := SQLERRM || ' from HALF_TO_454_LDOH proc.';
      return_code := 'FALSE';
END HALF_TO_454_LDOH;
--------------------------------------------------------
--  DDL for Procedure HALF_TO_CAL_FDOH
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."HALF_TO_CAL_FDOH" (half_no       IN     NUMBER,
                                              out_dd        IN OUT NUMBER,
                                              out_mm        IN OUT NUMBER,
                                              out_yyyy      IN OUT NUMBER,
                                              return_code   IN OUT VARCHAR2,
                                              error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   ABORTING            EXCEPTION;

   L_dummy             VARCHAR2(1);
   start_of_half_month NUMBER(2);
   start_lst_year      NUMBER(1);
   work_day            NUMBER(2);
   work_month          NUMBER(2);
   work_year           NUMBER(4);

BEGIN
   return_code := 'TRUE';

   if SYSTEM_CALENDAR_SQL.GET_CAL_OPTS ( error_message,
                                         L_dummy,
                                         start_of_half_month,
                                         start_lst_year ) = FALSE then
      return_code := 'FALSE';
      raise ABORTING;
   end if;

   work_day   := 15;
   work_month := start_of_half_month;

   IF (MOD(half_no, 10) = 2) THEN
      work_month := work_month + 6;
   END IF;

   work_year := to_number(substr(to_char(half_no), 1, 4));

   IF (start_lst_year < 0) THEN
      work_year := work_year - 1;
   END IF;

   IF (work_month > 12) THEN
      work_month := work_month - 12;
      work_year := work_year + 1;
   END IF;

   CAL_TO_CAL_FDOM(work_day, work_month, work_year,
                   out_dd, out_mm, out_yyyy,
                   return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;
EXCEPTION
   when ABORTING then
      NULL;
   when OTHERS then
      error_message := SQLERRM || ' from HALF_TO_CAL_FDOH proc.';
      return_code := 'FALSE';
END HALF_TO_CAL_FDOH;
--------------------------------------------------------
--  DDL for Procedure HALF_TO_CAL_LDOH
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."HALF_TO_CAL_LDOH" (half_no       IN     NUMBER,
                                              out_dd        IN OUT NUMBER,
                                              out_mm        IN OUT NUMBER,
                                              out_yyyy      IN OUT NUMBER,
                                              return_code   IN OUT VARCHAR2,
                                              error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   ABORTING            EXCEPTION;

   L_dummy             VARCHAR2(1);
   start_of_half_month NUMBER(2);
   start_lst_year      NUMBER(1);
   work_day            NUMBER(2);
   work_month          NUMBER(2);
   work_year           NUMBER(4);

BEGIN
   return_code := 'TRUE';

   if SYSTEM_CALENDAR_SQL.GET_CAL_OPTS ( error_message,
                                         L_dummy,
                                         start_of_half_month,
                                         start_lst_year ) = FALSE then
      return_code := 'FALSE';
      raise ABORTING;
   end if;

   work_day   := 15;
   work_month := start_of_half_month + 5;

   IF (MOD(half_no, 10) = 2) THEN
      work_month := work_month + 6;
   END IF;

   work_year := to_number(substr(to_char(half_no), 1, 4));

   IF (start_lst_year < 0) THEN
      work_year := work_year - 1;
   END IF;

   IF (work_month > 12) THEN
      work_month := work_month - 12;
      work_year := work_year + 1;
   END IF;

   CAL_TO_CAL_LDOM(work_day, work_month, work_year,
                   out_dd, out_mm, out_yyyy,
                   return_code, error_message);
   IF (return_code = 'FALSE') THEN
      raise ABORTING;
   END IF;
EXCEPTION
   when ABORTING then
      NULL;
   when OTHERS then
      error_message := SQLERRM || ' from HALF_TO_CAL_LDOH proc.';
      return_code := 'FALSE';
END HALF_TO_CAL_LDOH;
--------------------------------------------------------
--  DDL for Procedure LOC_TRAIT_VAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."LOC_TRAIT_VAL" (in_trait       IN     NUMBER,
                                           out_trait_name IN OUT VARCHAR2,
                                           return_code    IN OUT VARCHAR2,
                                           error_message  IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   cursor C_TRAIT_EXISTS is
      SELECT description
          FROM v_loc_traits_tl
          WHERE loc_trait = in_trait;
BEGIN
   open  c_trait_exists;
   fetch c_trait_exists into out_trait_name;
   if (c_trait_exists%NOTFOUND) then
      return_code := 'FALSE';
      error_message := 'INV_LOC_TRAIT';
   else
      return_code := 'TRUE';
   end if;
   close c_trait_exists;
EXCEPTION
    when OTHERS then
        return_code := 'NULL';
        error_message := SQLERRM || ' from LOC_TRAIT_VAL proc.';
END LOC_TRAIT_VAL;
--------------------------------------------------------
--  DDL for Procedure LOGGER_CONFIGURE
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."LOGGER_CONFIGURE" 
is
  -- Note: The license is defined in the package specification of the logger package
	--
	l_rac_lt_11_2 varchar2(50) := 'FALSE';  -- is this a RAC instance less than 11.2, no GAC support

  l_apex varchar2(50) := 'FALSE';
  tbl_not_exist exception;
  pls_pkg_not_exist exception;

  l_text_data_length user_tab_columns.data_length%type;
  l_large_text_column varchar2(50);

  l_sql varchar2(32767);
  l_variables varchar2(1000) := ' ';
  l_dummy number;
  l_flashback varchar2(50) := 'FALSE';
  l_utl_lms varchar2(5) := 'FALSE';

  pragma exception_init(tbl_not_exist, -942);
  pragma exception_init(pls_pkg_not_exist, -06550);

	l_version constant number  := dbms_db_version.version + (dbms_db_version.release / 10);
  l_pref_value logger_prefs.pref_Value%type;
  l_logger_debug boolean;

	l_pref_type_logger logger_prefs.pref_type%type;
begin

  -- Check to see if we are in a RAC Database, 11.1 or lower.
  --
  -- Tyler to check if this works
  if dbms_utility.is_cluster_database then
    l_rac_lt_11_2 := 'TRUE';
  else
    l_rac_lt_11_2 := 'FALSE';
  end if;

  if l_version >= 11.2 then
    l_rac_lt_11_2 := 'FALSE';
  end if;

  l_variables := 'RAC_LT_11_2:'||l_rac_lt_11_2||',';


  -- Check lenth of TEXT size (this is for future 12c 32767 integration
  -- In support of Issue #17 and future proofing for #30
  select data_length
  into l_text_data_length
  from user_tab_columns
  where 1=1
    and table_name = 'LOGGER_LOGS'
    and column_name = 'TEXT';

  if l_text_data_length > 4000 then
    l_large_text_column := 'TRUE';
  else
    l_large_text_column := 'FALSE';
  end if;
  l_variables := l_variables||'LARGE_TEXT_COLUMN:'||l_large_text_column||',';


  -- Is APEX installed ?
  --
  begin
    execute immediate 'select 1 from apex_application_items where rownum = 1' into l_dummy;

    l_apex := 'TRUE';
  exception
    when tbl_not_exist then
      l_apex := 'FALSE';
    when no_data_found then
      l_apex := 'TRUE';
  end;

  l_variables := l_variables||'APEX:'||l_apex||',';


  -- Can we call dbms_flashback to get the currect System Commit Number?
  --
  begin
    execute immediate 'begin :d := dbms_flashback.get_system_change_number; end; ' using out l_dummy;

    l_flashback := 'TRUE';
  exception when pls_pkg_not_exist then
    l_flashback := 'FALSE';
  end;

  l_variables := l_variables||'FLASHBACK_ENABLED:'||l_flashback||',';


  -- #64: Support to run Logger in debug mode

	-- #127
	-- Since this procedure will recompile Logger, if it directly references a variable in Logger
	-- It will lock itself while trying to recompile
	-- Work around is to pre-store the variable using execute immediate
	execute immediate 'begin :x := logger.g_pref_type_logger; end;' using out l_pref_type_logger;

  select lp.pref_value
  into l_pref_value
  from logger_prefs lp
  where 1=1
		and lp.pref_type = upper(l_pref_type_logger)
    and lp.pref_name = 'LOGGER_DEBUG';
  l_variables := l_variables || 'LOGGER_DEBUG:' || l_pref_value||',';

  l_logger_debug := false;
  if upper(l_pref_value) = 'TRUE' then
    l_logger_debug := true;
  end if;


  -- #46
  -- Handle plugin settings
-- Set for each plugin type
  for x in (
    select
      'LOGGER_' ||
      regexp_replace(lp.pref_name, '^PLUGIN_FN_', 'PLUGIN_') || ':' ||
      decode(nvl(upper(lp.pref_value), 'NONE'), 'NONE', 'FALSE', 'TRUE') ||
      ',' var
    from logger_prefs lp
    where 1=1
			and lp.pref_type = l_pref_type_logger
      and lp.pref_name like 'PLUGIN_FN%'
  ) loop
    l_variables := l_variables || x.var;
  end loop;


  l_variables := rtrim(l_variables,',');
  if l_logger_debug then
    dbms_output.put_line('l_variables: ' || l_variables);
  end if;


	-- Recompile Logger
 	l_sql := q'!alter package logger compile body PLSQL_CCFLAGS='%VARIABLES%' reuse settings!';
	l_sql := replace(l_sql, '%VARIABLES%', l_variables);
	execute immediate l_sql;

  -- #31: Dropped trigger
	-- l_sql := q'[alter trigger BI_LOGGER_LOGS compile PLSQL_CCFLAGS=']'||l_variables||q'[' reuse settings]';
	-- execute immediate l_sql;

  -- -- TODO mdsouza: 3.1.1 org l_sql := q'!alter trigger biu_logger_prefs compile PLSQL_CCFLAGS='CURRENTLY_INSTALLING:FALSE'!';
  l_sql := q'!alter trigger biu_logger_prefs compile!';
  execute immediate l_sql;

  -- just in case this is a re-install / upgrade, the global contexts will persist so reset them
  logger.null_global_contexts;

end logger_configure;
--------------------------------------------------------
--  DDL for Procedure MID_MONTH
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."MID_MONTH" (in_out_date   IN OUT VARCHAR2,
                                       return_code   IN OUT VARCHAR2,
                                       error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS

   /* User defined exceptions */
   ABORTING EXCEPTION;

   /* Local variables */
   cal_454_ind     VARCHAR2(1);
   work_day        NUMBER(2);
   work_month      NUMBER(2);
   work_year       NUMBER(4);
   out_dd_454      NUMBER(1);
   out_wk_454      NUMBER(1);
   out_mm_454      NUMBER(2);
   out_yyyy_454    NUMBER(4);

BEGIN
   return_code := 'TRUE';
   error_message := NULL;

   SELECT DECODE(system_options.calendar_454_ind, 'C', 1, 0)
     INTO cal_454_ind
     FROM system_options;

   work_month := TO_NUMBER(SUBSTR(in_out_date, 1, 2));
   work_day   := TO_NUMBER(SUBSTR(in_out_date, 3, 2));
   work_year  := TO_NUMBER(SUBSTR(in_out_date, 5, 4));

   IF (cal_454_ind = 0) THEN
      CAL_TO_454(work_day, work_month, work_year,
                 out_dd_454, out_wk_454, out_mm_454, out_yyyy_454,
                 return_code, error_message);
      IF (return_code = 'FALSE') THEN
         error_message := 'Date conversion error.' || ' from MID_MONTH proc.';
         raise ABORTING;
      END IF;

      work_month := out_mm_454;
      work_year  := out_yyyy_454;

   END IF;

   in_out_date := 15000000 + (work_month * 10000) + work_year;

EXCEPTION
   WHEN ABORTING THEN
      NULL;
   WHEN OTHERS THEN
      error_message := SQLERRM || ' from MID_MONTH proc.';
      return_code := 'FALSE';
END MID_MONTH;
--------------------------------------------------------
--  DDL for Procedure NEXT_ALLOC_NO
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_ALLOC_NO" 
                       (O_alloc_no      IN OUT alloc_header.alloc_no%TYPE,
                        O_return_code   IN OUT VARCHAR2,
                        O_error_message IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_alloc_sequence       alloc_header.alloc_no%TYPE;
   L_wrap_sequence_number alloc_header.alloc_no%TYPE;
   L_check_digit          NUMBER(1);
   L_first_time           VARCHAR2(3) := 'Yes';
   L_dummy                VARCHAR2(1);

   cursor C_ALLOC_EXISTS(alloc_number_param NUMBER) is
      select 'x'
         from alloc_header
         where alloc_header.alloc_no = alloc_number_param
   union all
      select 'x'
        from tsfhead
       where tsfhead.tsf_no = alloc_number_param;

   cursor C_ALLOC_ORDER_SEQUENCE is
     select alloc_order_sequence.NEXTVAL
       from sys.dual;

BEGIN
   LOOP
      open C_ALLOC_ORDER_SEQUENCE;
      fetch C_ALLOC_ORDER_SEQUENCE into L_alloc_sequence;
      close C_ALLOC_ORDER_SEQUENCE;

      if (L_first_time = 'Yes') then
         L_wrap_sequence_number := L_alloc_sequence;
         L_first_time := 'No';
      elsif (L_alloc_sequence = L_wrap_sequence_number) then
         O_error_message := 'Fatal error - no available alloc numbers';
         O_return_code := 'FALSE';
         exit;
      end if;

      O_alloc_no := L_alloc_sequence;

      open c_alloc_exists(O_alloc_no);
      fetch c_alloc_exists into L_dummy;
      if (c_alloc_exists%notfound) then
         O_return_code := 'TRUE';
         close c_alloc_exists;
         exit;
      end if;
      close c_alloc_exists;
   end LOOP;
EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            'NEXT_ALLOC_NO',
                                            to_char(SQLCODE));
      O_return_code := 'FALSE';
END NEXT_ALLOC_NO;
--------------------------------------------------------
--  DDL for Procedure NEXT_BILL_OF_LADING
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_BILL_OF_LADING" (O_error_message IN OUT RTK_ERRORS.RTK_TEXT%TYPE,
                                                 O_bol_no        IN OUT BOL_SHIPMENT.BOL_NO%TYPE,
                                                 O_return_code   IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_bol_sequence           BOL_SHIPMENT.BOL_NO%TYPE;
   L_wrap_sequence_number   BOL_SHIPMENT.BOL_NO%TYPE;
   L_first_time             VARCHAR2(3) := 'Yes';
   L_dummy                  VARCHAR2(1);

   cursor C_BOL_EXISTS(bol_number_param BOL_SHIPMENT.BOL_NO%TYPE) IS
      select 'x'
        from bol_shipment b
       where b.bol_no = bol_number_param
          or exists (select 'y'
                       from shipment s
                      where s.bol_no = bol_number_param
                        and rownum = 1)
         and rownum = 1;

   cursor C_BOL_NO_SEQUENCE is
      select bill_of_lading_sequence.NEXTVAL
        from sys.dual;

BEGIN
   LOOP
      open C_BOL_NO_SEQUENCE;
      fetch C_BOL_NO_SEQUENCE into L_bol_sequence;
      close C_BOL_NO_SEQUENCE;

      if (L_first_time = 'Yes') then
         L_wrap_sequence_number := L_bol_sequence;
         L_first_time := 'No';
      elsif (L_bol_sequence = L_wrap_sequence_number) then
         O_error_message := 'Fatal error - no available BOL numbers';
         O_return_code := 'FALSE';
         EXIT;
      end if;

      O_bol_no := L_bol_sequence;

      open C_BOL_EXISTS(O_bol_no);
      fetch C_BOL_EXISTS into L_dummy;
      if C_BOL_EXISTS%NOTFOUND then
         O_return_code := 'TRUE';
         close C_BOL_EXISTS;
         EXIT;
      end if;
      close C_BOL_EXISTS;
   END LOOP;

EXCEPTION
   when OTHERS then
      O_error_message := SQLERRM|| ' from NEXT_BILL_OF_LADING procedure';
      O_return_code := 'FALSE';
END NEXT_BILL_OF_LADING;
--------------------------------------------------------
--  DDL for Procedure NEXT_BUYER_NUMBER
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_BUYER_NUMBER" (buyer_number  IN OUT NUMBER,
                                               return_code   IN OUT VARCHAR2,
                                               error_message IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_buyer_sequence       NUMBER(6);
   wrap_sequence_number   NUMBER(6);
   check_digit            NUMBER(1);
   first_time             VARCHAR2(3) := 'Yes';
   dummy                  VARCHAR2(1);

   CURSOR c_buyer_exists(buyer_number_param NUMBER) IS
      SELECT 'x'
         FROM buyer
         WHERE buyer.buyer = buyer_number_param;

BEGIN
    LOOP
        SELECT buyer_sequence.NEXTVAL
          INTO L_buyer_sequence
          FROM sys.dual;

        IF (first_time = 'Yes') THEN
            wrap_sequence_number := L_buyer_sequence;
            first_time := 'No';
        ELSIF (L_buyer_sequence = wrap_sequence_number) THEN
            error_message := 'Fatal error - no available buyer numbers';
            return_code := 'FALSE';
            EXIT;
        END IF;

        buyer_number := L_buyer_sequence;
        OPEN  c_buyer_exists(buyer_number);
        FETCH c_buyer_exists into dummy;
        IF (c_buyer_exists%notfound) THEN
            return_code := 'TRUE';
            CLOSE c_buyer_exists;
            EXIT;
        END IF;
        CLOSE c_buyer_exists;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        error_message := SQLERRM || ' from NEXT_BUYER_NUMBER proc.';
        return_code := 'FALSE';
END NEXT_BUYER_NUMBER;
--------------------------------------------------------
--  DDL for Procedure NEXT_CONTRACT_NO
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_CONTRACT_NO" 
(contract_number	IN OUT		NUMBER,
return_code		IN OUT		VARCHAR2,
error_message		IN OUT		VARCHAR2) AUTHID CURRENT_USER IS

	L_contract_sequence		NUMBER(6);
	wrap_sequence_number		NUMBER(6);
	check_digit			NUMBER(1);
	first_time			VARCHAR2(1) := 'Y';
	dummy				VARCHAR2(1);

	CURSOR c_contract_exists (contract_number_param NUMBER) IS
	SELECT 'x'
	  FROM	contract_header
	 WHERE	contract_header.contract_no = contract_number_param;

	CURSOR c_sequence IS
	SELECT contract_sequence.NEXTVAL
	  FROM sys.dual;

BEGIN
   LOOP
      OPEN c_sequence;
      FETCH c_sequence into L_contract_sequence;
      CLOSE c_sequence;

      IF (first_time = 'Y') THEN
         wrap_sequence_number := L_contract_sequence;
         first_time := 'N';
      ELSIF (L_contract_sequence = wrap_sequence_number) THEN
         error_message := 'Fatal error: no available contract numbers';
         return_code := 'FALSE';
         EXIT;
      END IF;

      contract_number := L_contract_sequence;
      OPEN c_contract_exists(contract_number);
      FETCH c_contract_exists into dummy;
      IF (c_contract_exists%NOTFOUND) THEN
         return_code := 'TRUE';
         CLOSE c_contract_exists;
         EXIT;
      END IF;
      CLOSE c_contract_exists;
      END LOOP;
EXCEPTION
   WHEN OTHERS THEN
      error_message := SQLERRM || ' from NEXT_CONTRACT_NO proc.';
      return_code := 'FALSE';
END NEXT_CONTRACT_NO;
--------------------------------------------------------
--  DDL for Procedure NEXT_COSTCHG_NUMBER
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_COSTCHG_NUMBER" (O_cost_change_number     IN OUT  NUMBER,
                                                O_return_code            IN OUT  VARCHAR2,
                                                O_error_message          IN OUT  VARCHAR2) AUTHID CURRENT_USER IS

   L_wrap_sequence_number   NUMBER;
   L_first_time             VARCHAR2(3) := 'Y';
   L_dummy                  VARCHAR2(1);
   L_program                VARCHAR2(50) := 'NEXT_COSTCHG_NUMBER';
   L_cc_number              NUMBER;

   cursor C_CC_EXISTS is
      SELECT DISTINCT 'x'
        FROM cost_susp_sup_head
       WHERE cost_change =  L_cc_number;

BEGIN
   LOOP
      SELECT cc_sequence.NEXTVAL
        INTO L_cc_number
        FROM sys.dual;
      ---
      if (L_first_time = 'Y') then
         L_wrap_sequence_number := L_cc_number;
         L_first_time := 'N';
      elsif (L_cc_number = L_wrap_sequence_number) then
         O_error_message := 'INV_COST_CHANGE';
         O_return_code := 'FALSE';
         EXIT;
      end if;
      ---
      SQL_LIB.SET_MARK('open',
                       'C_CC_EXISTS',
                       'cost_susp_sup_head',
                       NULL);

      open  C_CC_EXISTS;
      ---
      L_dummy := NULL;
      ---
      SQL_LIB.SET_MARK('fetch',
                       'C_CC_EXISTS',
                       'cost_susp_sup_head',
                       NULL);
      fetch C_CC_EXISTS into L_dummy;
      ---
      if (L_dummy is NULL) then
         O_cost_change_number := L_cc_number;
         O_return_code := 'TRUE';
         close C_CC_EXISTS;
         EXIT;
      end if;
      ---
      SQL_LIB.SET_MARK('close',
                       'C_CC_EXISTS',
                       'cost_susp_sup_head',
                       NULL);
      close C_CC_EXISTS;

   END LOOP;
EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR', SQLERRM, L_program, TO_CHAR(SQLCODE));
      O_return_code := 'FALSE';
END NEXT_COSTCHG_NUMBER;
--------------------------------------------------------
--  DDL for Procedure NEXT_CYCLE_COUNT_NUMBER
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_CYCLE_COUNT_NUMBER" (
                                              cc_number     IN OUT NUMBER,
                                              return_code   IN OUT VARCHAR2,
                                              error_message IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_cycle_count            NUMBER(8)   := 0;
   L_wrap_sequence_number   NUMBER(8)   := 0;
   L_first_time             VARCHAR2(3) := 'Yes';
   L_dummy                  VARCHAR2(1) := NULL;

   CURSOR c_exist_stake_head(cc_number_param NUMBER) IS
      SELECT 'x'
        FROM stake_head
       WHERE stake_head.cycle_count = cc_number_param;

BEGIN
    return_code := 'TRUE';
    error_message := NULL;

    LOOP
        SELECT cycle_count_sequence.NEXTVAL
          INTO L_cycle_count
          FROM sys.dual;

        IF (L_first_time = 'Yes') THEN
            L_wrap_sequence_number := L_cycle_count;
            L_first_time := 'No';
        ELSIF (L_cycle_count = L_wrap_sequence_number) THEN
            error_message := 'There are no available Cycle Count numbers.';
            return_code := 'FALSE';
            EXIT;
        END IF;

        cc_number := L_cycle_count;

        OPEN  c_exist_stake_head(cc_number);
        FETCH c_exist_stake_head into L_dummy;
        IF (c_exist_stake_head%notfound) THEN
           return_code := 'TRUE';
           CLOSE c_exist_stake_head;
           EXIT;
        END IF;
        CLOSE c_exist_stake_head;

   END LOOP;

EXCEPTION
    WHEN OTHERS THEN
        error_message := SQLERRM || ' from NEXT_CYCLE_COUNT_NUMBER proc.';
        return_code := 'FALSE';
END NEXT_CYCLE_COUNT_NUMBER;
--------------------------------------------------------
--  DDL for Procedure NEXT_LOCLIST_NUMBER
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_LOCLIST_NUMBER" (O_error_message IN OUT VARCHAR2,
                                                O_list_number   IN OUT LOC_LIST_HEAD.LOC_LIST%TYPE,
                                                O_return_code   IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_list_sequence          LOC_LIST_HEAD.LOC_LIST%TYPE;
   L_wrap_sequence_number   LOC_LIST_HEAD.LOC_LIST%TYPE;
   L_first_time             VARCHAR2(3) := 'Yes';
   L_dummy                  VARCHAR2(1);

   cursor C_LIST_EXISTS is
      select 'x'
        from loc_list_head
       where loc_list = O_list_number;

   cursor C_LOC_LIST_SEQUENCE is
      select loc_list_sequence.NEXTVAL
        from sys.dual;

BEGIN
   LOOP
      open C_LOC_LIST_SEQUENCE;
      fetch C_LOC_LIST_SEQUENCE into L_list_sequence;
      close C_LOC_LIST_SEQUENCE;

      if L_first_time = 'Yes' then
         L_wrap_sequence_number := L_list_sequence;
         L_first_time           := 'No';
      elsif L_list_sequence = L_wrap_sequence_number then
         O_error_message := SQL_LIB.CREATE_MSG('NO_AVAIL_LL',NULL,NULL,NULL);
         O_return_code   := 'FALSE';
         EXIT;
      end if;

      O_list_number      := L_list_sequence;

      open  C_LIST_EXISTS;
      fetch C_LIST_EXISTS into L_dummy;
      if C_LIST_EXISTS%NOTFOUND then
         O_return_code := 'TRUE';
         close C_LIST_EXISTS;
         EXIT;
      end if;
      close C_LIST_EXISTS;
   END LOOP;
EXCEPTION
   when OTHERS then
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            'NEW_LOCLIST_NUMBER',
                                            to_char(SQLCODE));
      O_return_code := 'FALSE';
END NEXT_LOCLIST_NUMBER;
--------------------------------------------------------
--  DDL for Procedure NEXT_LOC_TRAIT
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_LOC_TRAIT" (v_loc_trait     IN OUT NUMBER,
                                            return_code     IN OUT VARCHAR2,
                                            error_message   IN OUT VARCHAR2) AUTHID CURRENT_USER AS

   wrap_sequence_number   NUMBER(4);
   first_time             VARCHAR2(3) := 'Yes';
   dummy                  VARCHAR2(1);


   CURSOR c_trait_exists(v_loc_trait_param NUMBER) IS
      SELECT   'x'
         FROM  loc_traits
         WHERE loc_trait = v_loc_trait_param;

BEGIN
    LOOP
        SELECT location_trait_sequence.NEXTVAL
          INTO v_loc_trait
          FROM sys.dual;

         IF (first_time = 'Yes') THEN
            wrap_sequence_number := v_loc_trait;
            first_time := 'No';
         ELSIF (v_loc_trait = wrap_sequence_number) THEN
            error_message := 'Fatal error - no available trait numbers';
            return_code := 'FALSE';
            EXIT;
         END IF;

         OPEN  c_trait_exists(v_loc_trait);
         FETCH c_trait_exists into dummy;
         IF (c_trait_exists%notfound) THEN
             return_code := 'TRUE';
             CLOSE c_trait_exists;
             EXIT;
         END IF;
         CLOSE c_trait_exists;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        error_message := SQLERRM || ' from NEXT_LOC_TRAIT proc.';
        return_code := 'FALSE';
END next_loc_trait;
--------------------------------------------------------
--  DDL for Procedure NEXT_MERCH_NUMBER
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_MERCH_NUMBER" (merch_number  IN OUT NUMBER,
                                               return_code   IN OUT VARCHAR2,
                                               error_message IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_merch_sequence       NUMBER(6);
   wrap_sequence_number   NUMBER(6);
   check_digit            NUMBER(1);
   first_time             VARCHAR2(3) := 'Yes';
   dummy                  VARCHAR2(1);

   CURSOR c_merch_exists(merch_number_param NUMBER) IS
      SELECT 'x'
         FROM merchant
         WHERE merchant.merch = merch_number_param;

BEGIN
    LOOP
        SELECT merch_sequence.NEXTVAL
          INTO L_merch_sequence
          FROM sys.dual;

        IF (first_time = 'Yes') THEN
            wrap_sequence_number := L_merch_sequence;
            first_time := 'No';
        ELSIF (L_merch_sequence = wrap_sequence_number) THEN
            error_message := 'Fatal error - no available merch numbers';
            return_code := 'FALSE';
            EXIT;
        END IF;

        merch_number := L_merch_sequence;
        OPEN  c_merch_exists(merch_number);
        FETCH c_merch_exists into dummy;
        IF (c_merch_exists%notfound) THEN
            return_code := 'TRUE';
            CLOSE c_merch_exists;
            EXIT;
        END IF;
        CLOSE c_merch_exists;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
      error_message := SQLERRM || ' from NEXT_MERCH_NUMBER proc.';
        return_code := 'FALSE';
END NEXT_MERCH_NUMBER;
--------------------------------------------------------
--  DDL for Procedure NEXT_ORDER_NUMBER
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_ORDER_NUMBER" (O_order_number  IN OUT ORDHEAD.ORDER_NO%TYPE,
                                               O_return_code   IN OUT VARCHAR2,
                                               O_error_message IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_order_sequence         ORDHEAD.ORDER_NO%TYPE;
   L_wrap_sequence_number   ORDHEAD.ORDER_NO%TYPE;
   L_first_time             VARCHAR2(3) := 'Yes';
   L_dummy                  VARCHAR2(1);

   CURSOR c_order_exists(order_number_param ORDHEAD.ORDER_NO%TYPE) IS
       SELECT DISTINCT'x'
         FROM ordhead
        WHERE ordhead.order_no = order_number_param;

BEGIN
    LOOP
        SELECT order_sequence.NEXTVAL
          INTO L_order_sequence
          FROM sys.dual;

        IF (L_first_time = 'Yes') THEN
            L_wrap_sequence_number := L_order_sequence;
            L_first_time := 'No';
        ELSIF (L_order_sequence = L_wrap_sequence_number) THEN
            O_error_message := 'Fatal error - no available order numbers';
            O_return_code := 'FALSE';
            EXIT;
        END IF;

        O_order_number := L_order_sequence;

        OPEN  c_order_exists(O_order_number);
        FETCH c_order_exists into L_dummy;
        IF (c_order_exists%notfound) THEN
            O_return_code := 'TRUE';
            CLOSE c_order_exists;
            EXIT;
        END IF;
        CLOSE c_order_exists;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        O_error_message := SQLERRM || ' from NEXT_ORDER_NO proc.';
        O_return_code := 'FALSE';
END NEXT_ORDER_NUMBER;
--------------------------------------------------------
--  DDL for Procedure NEXT_RTV_ORDER_NO
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_RTV_ORDER_NO" ( O_rtv_order_no IN OUT rtv_head.rtv_order_no%TYPE,
                                                O_ret_code     IN OUT VARCHAR2,
                                                O_err_msg      IN OUT VARCHAR2
                                              ) AUTHID CURRENT_USER IS

   L_rtv_tmp   rtv_head.rtv_order_no%TYPE := NULL;
   L_wrap_sequence_number   ORDHEAD.ORDER_NO%TYPE;
   L_first_time             VARCHAR2(3) := 'Yes';
   L_exists    VARCHAR2(1);


   cursor C_SEQ is
      select rtv_order_no_seq.nextval seq
         from sys.dual;

   cursor C_EXISTS ( S_RTV_ORDER_NO rtv_head.rtv_order_no%TYPE ) is
      select 'Y'
         from rtv_head
        where rtv_head.rtv_order_no = S_RTV_ORDER_NO;

BEGIN

   LOOP                                   -- this WILL loop forever

      open C_SEQ;
      fetch C_SEQ into L_rtv_tmp;
      close C_SEQ;

	 IF (L_first_time = 'Yes') THEN
         L_wrap_sequence_number := L_rtv_tmp;
         L_first_time := 'No';
     ELSIF (L_rtv_tmp = L_wrap_sequence_number) THEN
         O_err_msg := 'Fatal error - no RTV order numbers available.';
         O_ret_code := 'FALSE';
         EXIT;
     END IF;

     O_rtv_order_no := L_rtv_tmp;

	 open C_EXISTS (O_rtv_order_no);
     fetch C_EXISTS into L_exists;
	  IF (C_EXISTS%notfound) THEN
	       O_ret_code := 'TRUE';
	 close C_EXISTS;
	  EXIT;

      end if;
      close C_EXISTS;
   end LOOP;


EXCEPTION
   when OTHERS then
      O_err_msg      := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                           SQLERRM,
                                           'RTV_ORDER_NO',
                                           to_char(SQLCODE));
      O_ret_code     := 'FALSE';
      O_rtv_order_no := NULL;

END NEXT_RTV_ORDER_NO;
--------------------------------------------------------
--  DDL for Procedure NEXT_SHIPMENT
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_SHIPMENT" (shipment_number IN OUT NUMBER,
                                           return_code     IN OUT VARCHAR2,
                                           error_message   IN OUT VARCHAR2) AUTHID CURRENT_USER IS
    L_dummy  VARCHAR2(1) := NULL;

    CURSOR c_get_shipment IS
        SELECT 'x'
          FROM shipment
         WHERE shipment.shipment = shipment_number;
BEGIN

    LOOP
        SELECT shipment_sequence.NEXTVAL
          INTO shipment_number
          FROM sys.dual;

        OPEN  c_get_shipment;
        FETCH c_get_shipment INTO L_dummy;
        IF c_get_shipment%NOTFOUND THEN
           EXIT;
        END IF;
        CLOSE c_get_shipment;

    END LOOP;

    return_code := 'TRUE';

EXCEPTION
    WHEN OTHERS THEN
        error_message := SQLERRM || ' from NEXT_SHIPMENT proc.';
        return_code := 'FALSE';
END NEXT_SHIPMENT;
--------------------------------------------------------
--  DDL for Procedure NEXT_SKULIST_NUMBER
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_SKULIST_NUMBER" (O_list_number   IN OUT skulist_head.skulist%TYPE,
                                                 O_return_code   IN OUT VARCHAR2,
                                                 O_error_message IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_list_sequence          skulist_head.skulist%TYPE;
   L_wrap_sequence_number   skulist_head.skulist%TYPE;
   L_check_digit            NUMBER(1);
   L_first_time             VARCHAR2(3) := 'Yes';
   L_dummy                  VARCHAR2(1);

   cursor C_LIST_EXISTS(list_number_param NUMBER) is
      select 'x'
         from skulist_head
         where skulist_head.skulist = list_number_param;

   cursor C_LIST_SEQUENCE is
     select list_sequence.NEXTVAL
       from sys.dual;

BEGIN
    LOOP
        open C_LIST_SEQUENCE;
        fetch C_LIST_SEQUENCE into L_list_sequence;
        close C_LIST_SEQUENCE;

        if (L_first_time = 'Yes') then
            L_wrap_sequence_number := L_list_sequence;
            L_first_time := 'No';
        elsif (L_list_sequence = L_wrap_sequence_number) then
            O_error_message := 'Fatal error - no available SKU list numbers';
            O_return_code := 'FALSE';
            exit;
        end if;

        O_list_number := L_list_sequence;
        CHKDIG_ADD(O_list_number, L_check_digit);

        if (L_check_digit >= 0) then
            open  c_list_exists(O_list_number);
            fetch c_list_exists into L_dummy;
            if (c_list_exists%notfound) then
                O_return_code := 'TRUE';
                close c_list_exists;
                exit;
            end if;
            close c_list_exists;
        end if;
    END LOOP;
EXCEPTION
    when OTHERS then
        O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                              SQLERRM,
                                              'NEXT_SKULIST_NO',
                                              to_char(SQLCODE));
        O_return_code := 'FALSE';
END NEXT_SKULIST_NUMBER;
--------------------------------------------------------
--  DDL for Procedure NEXT_STAKE_SCHEDULE_ID
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_STAKE_SCHEDULE_ID" (O_schedule_id IN OUT NUMBER,
                                                   O_return_code   IN OUT VARCHAR2,
                                                   O_error_message IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_schedule_id            NUMBER(8)   := 0;
   L_sched_number           NUMBER(8)   := 0;
   L_wrap_sequence_number   NUMBER(8)   := 0;
   L_first_time             VARCHAR2(3) := 'Yes';
   L_dummy                  VARCHAR2(1) := NULL;

   cursor C_EXIST_SCHEDULE(cc_number_param NUMBER) IS
      select 'x'
        from stake_schedule
       where schedule_id = cc_number_param;

BEGIN
    O_return_code := 'TRUE';
    O_error_message := NULL;

    LOOP
        select stake_schedule_sequence.NEXTVAL
           into L_schedule_id
           from sys.dual;

        if (L_first_time = 'Yes') then
           L_wrap_sequence_number := L_schedule_id;
           L_first_time := 'No';
        elsif (L_schedule_id = L_wrap_sequence_number) then
           O_error_message := 'There are no available Stock Count Schedule numbers.';
           O_return_code := 'FALSE';
           EXIT;
        end if;

        L_sched_number := L_schedule_id;

        open  C_EXIST_SCHEDULE(L_sched_number);
        fetch C_EXIST_SCHEDULE into L_dummy;
        if(C_EXIST_SCHEDULE%NOTFOUND) then
           O_return_code := 'TRUE';
           close C_EXIST_SCHEDULE;
	     O_schedule_id := L_schedule_id;
           EXIT;
        end if;
        close C_EXIST_SCHEDULE;

   END LOOP;

EXCEPTION
    when OTHERS then
        O_error_message := SQLERRM || ' from NEXT_STAKE_SCHEDULE_ID proc.';
        O_return_code := 'FALSE';
--------------------------------------------------------------------------------------
END NEXT_STAKE_SCHEDULE_ID;
--------------------------------------------------------
--  DDL for Procedure NEXT_TRANSFER_NUMBER
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_TRANSFER_NUMBER" 
                            (tsf_no        IN OUT NUMBER,
                             return_code   IN OUT VARCHAR2,
                             error_message IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_transfer_number_sequence    TSFHEAD.TSF_NO%TYPE;
   wrap_sequence_number          TSFHEAD.TSF_NO%TYPE;
   first_time                    VARCHAR2(3) := 'Yes';
   dummy                         VARCHAR2(1);

   CURSOR c_transfer_exists(transfer_number_param NUMBER) IS
      SELECT 'x'
         FROM tsfhead
         WHERE tsfhead.tsf_no = transfer_number_param
   UNION ALL
      SELECT 'x'
        FROM alloc_header
       WHERE alloc_header.alloc_no = transfer_number_param;

BEGIN
    LOOP
        SELECT transfer_number_sequence.NEXTVAL
          INTO L_transfer_number_sequence
          FROM sys.dual;

        IF (first_time = 'Yes') THEN
            wrap_sequence_number := L_transfer_number_sequence;
            first_time := 'No';
        ELSIF (L_transfer_number_sequence = wrap_sequence_number) THEN
            error_message := 'Fatal error - no available transfer numbers';
            return_code := 'FALSE';
            EXIT;
        END IF;

        tsf_no := L_transfer_number_sequence;

         OPEN  c_transfer_exists(tsf_no);
         FETCH c_transfer_exists into dummy;
         IF (c_transfer_exists%notfound) THEN
             return_code := 'TRUE';
             CLOSE c_transfer_exists;
             EXIT;
         END IF;
         CLOSE c_transfer_exists;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        error_message := SQLERRM || ' from NEXT_TRANSFER_NO proc.';
        return_code := 'FALSE';
END NEXT_TRANSFER_NUMBER;
--------------------------------------------------------
--  DDL for Procedure NEXT_UPC_A
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NEXT_UPC_A" (O_error_message      OUT VARCHAR2,
                      O_return_code        OUT VARCHAR2,
                      IO_out_upc        IN OUT VARCHAR2) AUTHID CURRENT_USER is

   L_first_time      VARCHAR2(3) := 'Yes';
   L_wrap_seq_number NUMBER(13);
   L_check_digit     NUMBER(1);
   L_dummy           VARCHAR2(1);
   L_num_upc         NUMBER(13)  := 0;

   cursor C_UPC_EXISTS(in_item VARCHAR2) is
      select 'x'
         from  item_master
         where item = in_item;

BEGIN
   LOOP
      SELECT UPC_A_SEQUENCE.NEXTVAL
        INTO L_num_upc
        FROM sys.dual;

      L_num_upc := (40000000000) + L_num_upc;

      if (L_first_time = 'Yes') then
         L_wrap_seq_number := L_num_upc;
         L_first_time := 'No';
      elsif (L_num_upc = L_wrap_seq_number) then
         O_error_message := 'Fatal error - no available upc_a_sequence numbers';
         O_return_code := 'FALSE';
         return;
      end if;

      /*
        Num_upc is a number and will be passed to chkdig_add_upc_a as a
        number.
      */
      CHKDIG_ADD_UPC_A(L_num_upc, L_check_digit);

      /*
         Once the check digit is added, the UPC is coverted back to a
         character field.
      */
      IO_out_upc := to_char(L_num_upc);

      open  C_UPC_EXISTS(IO_out_upc);
      fetch C_UPC_EXISTS into L_dummy;
      if (C_UPC_EXISTS%NOTFOUND) then
         O_return_code := 'TRUE';
         close C_UPC_EXISTS;
         return;
      end if;
      close C_UPC_EXISTS;
   END LOOP;
EXCEPTION
   when OTHERS then
      O_error_message := SQLERRM || ' from NEXT_UPC_A proc.';
      O_return_code := 'FALSE';
END NEXT_UPC_A;
--------------------------------------------------------
--  DDL for Procedure NOTIFY_COST_EVENT
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NOTIFY_COST_EVENT" (context raw,
                                              reginfo sys.aq$_reg_info,
                                              descr sys.aq$_descriptor,
                                              payload raw,
                                              payloadl number) AUTHID CURRENT_USER
AS
   L_dequeue_options dbms_aq.dequeue_options_t;
   L_message_properties dbms_aq.message_properties_t;
   L_message_handle RAW(16);
   L_message cost_event_msg;
   L_error_message   RTK_ERRORS.RTK_TEXT%TYPE;
   L_program         VARCHAR2(61) := 'NOTIFY_COST_EVENT';
   PROGRAM_ERROR     EXCEPTION;

BEGIN

   if DATES_SQL.RESET_GLOBALS(L_error_message) = FALSE then
      raise PROGRAM_ERROR;
   end if;

   logger.log('In NOTIFY_COST_EVENT, after reset_globals with vdate: '||GET_VDATE());

   L_dequeue_options.msgid := descr.msg_id;
   L_dequeue_options.consumer_name := descr.consumer_name;
   L_dequeue_options.visibility := DBMS_AQ.IMMEDIATE;
   L_dequeue_options.wait := 300;

   DBMS_AQ.DEQUEUE(QUEUE_NAME => descr.queue_name,
                   DEQUEUE_OPTIONS => L_dequeue_options,
                   MESSAGE_PROPERTIES => L_message_properties,
                   PAYLOAD => L_message,
                   MSGID => L_message_handle);

   FUTURE_COST_THREAD_SQL.PROCESS_COST_EVENTS(L_message.cost_event_process_id);

EXCEPTION
   when PROGRAM_ERROR then
      L_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            TO_CHAR(SQLCODE));

END;
--------------------------------------------------------
--  DDL for Procedure NOTIFY_COST_EVENT_THREAD
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NOTIFY_COST_EVENT_THREAD" (context raw,
                                                     reginfo sys.aq$_reg_info,
                                                     descr sys.aq$_descriptor,
                                                     payload raw,
                                                     payloadl number) AUTHID CURRENT_USER
AS
   L_dequeue_options dbms_aq.dequeue_options_t;
   L_message_properties dbms_aq.message_properties_t;
   L_message_handle RAW(16);
   L_message cost_event_thread_msg;
   L_error_message   RTK_ERRORS.RTK_TEXT%TYPE;
   L_program         VARCHAR2(61) := 'NOTIFY_COST_EVENT_THREAD';
   PROGRAM_ERROR     EXCEPTION;

BEGIN

   if DATES_SQL.RESET_GLOBALS(L_error_message) = FALSE then
      raise PROGRAM_ERROR;
   end if;

   logger.log('In NOTIFY_COST_EVENT_THREAD, after reset_globals with vdate: '||GET_VDATE());

   L_dequeue_options.msgid := descr.msg_id;
   L_dequeue_options.consumer_name := descr.consumer_name;
   L_dequeue_options.visibility := DBMS_AQ.IMMEDIATE;
   L_dequeue_options.wait := 300;

   DBMS_AQ.DEQUEUE(QUEUE_NAME => descr.queue_name,
                   DEQUEUE_OPTIONS => L_dequeue_options,
                   MESSAGE_PROPERTIES => L_message_properties,
                   PAYLOAD => L_message,
                   MSGID => L_message_handle);

   FUTURE_COST_SQL.PROCESS_COST_EVENTS(L_message.cost_event_process_id,L_message.thread_id);

EXCEPTION
   when PROGRAM_ERROR then
      L_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            TO_CHAR(SQLCODE));

END;
--------------------------------------------------------
--  DDL for Procedure NOTIFY_NEW_ITEM_LOC
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NOTIFY_NEW_ITEM_LOC" (context  raw,
                                                 reginfo  sys.aq$_reg_info,
                                                 descr    sys.aq$_descriptor,
                                                 payload  raw,
                                                 payloadl number) AUTHID CURRENT_USER as
   L_program               VARCHAR2(61) := 'NOTIFY_NEW_ITEM_LOC';
   L_error_message         RTK_ERRORS.RTK_TEXT%TYPE;

BEGIN

   RMS_ASYNC_PROCESS_SQL.NOTIFY_NEW_ITEM_LOC(context,
                                             reginfo,
                                             descr,
                                             payload,
                                             payloadl);
EXCEPTION
   when OTHERS then
      L_error_message := SQL_LIB.CREATE_MSG('PROCEDURE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            TO_CHAR(SQLCODE));
      raise PROGRAM_ERROR;
END;
--------------------------------------------------------
--  DDL for Procedure NOTIFY_TAX_EVENT
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NOTIFY_TAX_EVENT" (context raw,
                                             reginfo sys.aq$_reg_info,
                                             descr sys.aq$_descriptor,
                                             payload raw,
                                             payloadl number)
AUTHID CURRENT_USER AS
   L_vdate PERIOD.VDATE%TYPE  := GET_VDATE;
   L_dequeue_options dbms_aq.dequeue_options_t;
   L_message_properties dbms_aq.message_properties_t;
   L_message_handle RAW(16);
   L_message tax_event_msg;

   L_order_no ordhead.order_no%TYPE;
   O_error_message RTK_ERRORS.RTK_TEXT%TYPE;
   L_l10n_obj L10N_OBJ := L10N_OBJ();

   cursor C_GET_ORDER_NO is
      select order_no
        from tax_calc_event
       where tax_event_id = L_message.tax_event_id;

BEGIN

   L_dequeue_options.msgid := descr.msg_id;
   L_dequeue_options.consumer_name := descr.consumer_name;
   L_dequeue_options.visibility := DBMS_AQ.IMMEDIATE;
   L_dequeue_options.wait := 300;

   DBMS_AQ.DEQUEUE(QUEUE_NAME => descr.queue_name,
                   DEQUEUE_OPTIONS => L_dequeue_options,
                   MESSAGE_PROPERTIES => L_message_properties,
                   PAYLOAD => L_message,
                   MSGID => L_message_handle);

   open C_GET_ORDER_NO;
   fetch C_GET_ORDER_NO into L_order_no;
   close C_GET_ORDER_NO;

   L_l10n_obj.procedure_key := 'LOAD_ORDER_TAX_OBJECT';
   L_l10n_obj.doc_type := 'PO';
   L_l10n_obj.doc_id := L_order_no;

   if L10N_SQL.EXEC_FUNCTION(O_error_message,
                             L_l10n_obj) = FALSE then
      UPDATE tax_calc_event
         SET tax_event_result = 'E',
             tax_event_error = O_error_message,
             last_update_datetime = L_vdate,
             last_update_id = USER
       WHERE tax_event_id = L_message.tax_event_id;
   else
      UPDATE tax_calc_event
         SET tax_event_result = 'C',
             last_update_datetime = L_vdate,
             last_update_id = USER
       WHERE tax_event_id = L_message.tax_event_id;
   end if;

EXCEPTION
   WHEN OTHERS THEN
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                            SQLERRM,
                                            'NOTIFY_TAX_EVENT',
                                            TO_CHAR(SQLCODE));

      UPDATE tax_calc_event
         SET tax_event_result = 'E',
             tax_event_error = O_error_message,
             last_update_datetime = L_vdate,
             last_update_id = USER
       WHERE tax_event_id = L_message.tax_event_id;
END;
--------------------------------------------------------
--  DDL for Procedure NOTIFY_UPD_ITEM_LOC
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."NOTIFY_UPD_ITEM_LOC" (context  raw,
                                                 reginfo  sys.aq$_reg_info,
                                                 descr    sys.aq$_descriptor,
                                                 payload  raw,
                                                 payloadl number) AUTHID CURRENT_USER as
   L_program               VARCHAR2(61) := 'NOTIFY_UPD_ITEM_LOC';
   L_error_message         RTK_ERRORS.RTK_TEXT%TYPE;

BEGIN

   RMS_ASYNC_PROCESS_SQL.NOTIFY_UPDATE_ITEM_LOC(context,
                                                reginfo,
                                                descr,
                                                payload,
                                                payloadl);
EXCEPTION
   when OTHERS then
      L_error_message := SQL_LIB.CREATE_MSG('PROCEDURE_ERROR',
                                            SQLERRM,
                                            L_program,
                                            TO_CHAR(SQLCODE));
      raise PROGRAM_ERROR;
END;
--------------------------------------------------------
--  DDL for Procedure PRCCHGTYP
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."PRCCHGTYP" (I_item          IN     ITEM_MASTER.ITEM%TYPE,
                                        I_location      IN     PRICE_HIST.LOC%TYPE,
                                        I_loc_type      IN     PRICE_HIST.LOC_TYPE%TYPE,
                                        I_new_retail    IN     PRICE_HIST.UNIT_RETAIL%TYPE,
                                        I_old_retail    IN     PRICE_HIST.UNIT_RETAIL%TYPE,
                                        O_mark_type     IN OUT NUMBER,
                                        O_mark_amt      IN OUT NUMBER,
                                        O_mark_type_2   IN OUT NUMBER,
                                        O_mark_amt_2    IN OUT NUMBER,
                                        O_return_code   IN OUT VARCHAR2,
                                        O_error_message IN OUT VARCHAR2) AUTHID CURRENT_USER IS

   L_boh_retail    price_hist.unit_retail%TYPE := 0;
   L_fdoh_date     DATE;
   L_half_no       period.half_no%TYPE :=0;
   L_day           NUMBER(2);
   L_month         NUMBER(2);
   L_year          NUMBER(4);
   L_cal           VARCHAR2(1);
   ABORTING        EXCEPTION;

   cursor C_ORIGINAL_RETAIL is
      select unit_retail
        from price_hist
       where tran_type = 0
         and item = I_item
         and loc = I_location
         and loc_type = I_loc_type;

   cursor C_BOH_RETAIL is
      select unit_retail
        from price_hist
       where item = I_item
         and loc = I_location
         and loc_type = I_loc_type
         and tran_type = 4
         and action_date = (select max(action_date)
                              from price_hist
                             where item = I_item
                               and loc = I_location
                               and loc_type = I_loc_type
                               and action_date <= L_fdoh_date);

   cursor C_CALENDAR is
      select 'x'
        from system_options
       where calendar_454_ind = 'C';

   cursor C_HALF is
      select half_no
        from period;

BEGIN

   O_mark_type   := 0;
   O_mark_amt    := 0;
   O_mark_type_2 := 0;
   O_mark_amt_2  := 0;

   open C_HALF;
   fetch C_HALF into L_half_no;
   if C_HALF%NOTFOUND then
      close C_HALF;
      RAISE NO_DATA_FOUND;
   end if;
   close c_half;

   open C_CALENDAR;
   fetch C_CALENDAR into L_cal;
   if C_CALENDAR%FOUND then
      HALF_TO_CAL_FDOH(L_half_no,
                       L_day,
                       L_month,
                       L_year,
                       O_return_code,
                       O_error_message);
      if (O_return_code = 'FALSE') then
         close C_CALENDAR;
         O_error_message := 'Date conversion error from PRCCHGTYP '||SQLERRM;
         raise ABORTING;
      else
         L_fdoh_date := TO_DATE(TO_CHAR(L_day,'09')||TO_CHAR(L_month,'09')||
	    TO_CHAR(L_year,'0999'),'DDMMYYYY');
      end if;
      close c_calendar;
   else
      HALF_TO_454_FDOH(L_half_no,
                       L_day,
                       L_month,
                       L_year,
                       O_return_code,
                       O_error_message);
      if (O_return_code = 'FALSE') then
         close C_CALENDAR;
         O_error_message := 'Date conversion error from PRCCHGTYP '||SQLERRM;
         raise ABORTING;
      else
         L_fdoh_date := TO_DATE(TO_CHAR(L_day,'09')||TO_CHAR(L_month,'09')||
	    TO_CHAR(L_year,'0999'),'DDMMYYYY');
      end if;
      close C_CALENDAR;
   end if;

   open C_BOH_RETAIL;
   fetch C_BOH_RETAIL into L_boh_retail;
   if C_BOH_RETAIL%NOTFOUND then
      close C_BOH_RETAIL;
      open C_ORIGINAL_RETAIL;
      fetch C_ORIGINAL_RETAIL into L_boh_retail;
      if C_ORIGINAL_RETAIL%NOTFOUND then
         close C_ORIGINAL_RETAIL;
         RAISE NO_DATA_FOUND;
      end if;
      close C_ORIGINAL_RETAIL;
   else
     close C_BOH_RETAIL;
   end if;

   if (DETERMINE_MARK (L_boh_retail,
                       I_old_retail,
                       I_new_retail,
                       O_mark_type,
                       O_mark_amt,
                       O_mark_type_2,
                       O_mark_amt_2,
                       O_error_message)) = 'FALSE' then
      O_return_code := 'FALSE';
   else
      O_return_code := 'TRUE';
   end if;

EXCEPTION
   WHEN NO_DATA_FOUND then
      O_error_message := 'No record found from cursor in function PRCCHGTYP for item: '||I_item||' and location: '||TO_CHAR(I_location)||' and location type: '||I_loc_type;
      O_return_code := 'FALSE';
   WHEN OTHERS then
      O_error_message := SQLERRM || ' from function PRCCHGTYP';
      O_return_code := 'FALSE';
END PRCCHGTYP;
--------------------------------------------------------
--  DDL for Procedure PURGE_TABLE_WITH_BACKUP
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."PURGE_TABLE_WITH_BACKUP" (
    p_table_name      IN VARCHAR2,
    p_keep_criteria  IN VARCHAR2,
    p_username        IN VARCHAR2
) AS
    -- Local variables
    v_backup_table_name VARCHAR2(128);
    v_sql               CLOB;
    v_record_count      NUMBER := 0;
    v_record_purge      NUMBER := 0;
    v_index_count       NUMBER := 0;
    v_session_info      VARCHAR2(200);
    v_temp_table        VARCHAR2(50);
    v_records_after     NUMBER;
    v_backup_id         NUMBER;
    -- Cursor to get all constraints
    CURSOR c_constraints IS
    SELECT constraint_name, constraint_type, status
      FROM all_constraints
     WHERE owner = UPPER(p_username)
       AND table_name = UPPER(p_table_name)
       AND constraint_type IN ('P', 'U', 'R', 'C')
       AND status = 'ENABLED'
     ORDER BY DECODE(constraint_type, 'R', 1, 'C', 2, 'U', 3, 'P', 4);
    -- Cursor to get all indexes
    CURSOR c_indexes IS
    SELECT index_name
      FROM all_indexes
     WHERE table_owner = UPPER(p_username)
       AND table_name = UPPER(p_table_name)
       AND index_type NOT IN ('LOB', 'CLUSTER');
    -- Exception handling variables
    v_error_code        NUMBER;
    v_error_message     VARCHAR2(4000);
    v_step              VARCHAR2(100);
    -- Custom exceptions
    invalid_table_name  EXCEPTION;
    invalid_criteria    EXCEPTION;
    no_records_found    EXCEPTION;
BEGIN
    -- Initialize session info
    SELECT 'SID: ' || SYS_CONTEXT('USERENV', 'SID') ||
       ', Module: ' || SYS_CONTEXT('USERENV', 'MODULE') ||
       ', IP: ' || SYS_CONTEXT('USERENV', 'IP_ADDRESS')
    INTO v_session_info
    FROM DUAL;
    -- Log procedure start
    DBMS_OUTPUT.PUT_LINE('=== Purge Procedure Started ===');
    DBMS_OUTPUT.PUT_LINE('Table: '        || p_table_name);
    DBMS_OUTPUT.PUT_LINE('Criteria: '     || p_keep_criteria);
    DBMS_OUTPUT.PUT_LINE('User: '         || p_username);
    DBMS_OUTPUT.PUT_LINE('Time: '         || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
    -- Validate input parameters
    v_step := 'VALIDATION';
    IF p_table_name IS NULL OR LENGTH(TRIM(p_table_name)) = 0 THEN
        RAISE invalid_table_name;
    END IF;
    IF p_keep_criteria IS NULL OR LENGTH(TRIM(p_keep_criteria)) = 0 THEN
        RAISE invalid_criteria;
    END IF;
    -- Check if table exists
    SELECT COUNT(*)
      INTO v_record_count
      FROM ALL_TABLES
     WHERE table_name = UPPER(p_table_name);
    IF v_record_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Table ' || p_table_name || ' does not exist');
    END IF;
    -- Step 1: Count records to be kept & purged
    v_step := 'COUNT_RECORDS';
    v_sql := 'SELECT COUNT(1) FROM ' || p_username || '.' || p_table_name || ' WHERE ' || p_keep_criteria;
    DBMS_OUTPUT.PUT_LINE('Step 1: Keep records Kept: ' || v_sql);
 EXECUTE IMMEDIATE v_sql INTO v_record_count;

    v_sql := 'SELECT COUNT(1) FROM ' || p_username || '.' || p_table_name || '  WHERE NOT (' || p_keep_criteria || ')';
    DBMS_OUTPUT.PUT_LINE('Step 1: Keep records Purged: ' || v_sql);

     EXECUTE IMMEDIATE v_sql INTO v_record_purge;

    IF v_record_purge = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No records found matching the purge criteria');
        RAISE no_records_found;
    END IF;
    DBMS_OUTPUT.PUT_LINE('Records to be kept: ' || v_record_count);
    DBMS_OUTPUT.PUT_LINE('Records to be purged: ' || v_record_purge);
    -- STEP 2: Disable all constraints
    DBMS_OUTPUT.PUT_LINE('Step 2: Disabling constraints...');
    v_step := 'DIS_CONSTRAINTS';
    FOR rec IN c_constraints LOOP
        BEGIN
             -- Backup constraint info
            INSERT INTO simple_constraint_backup (schema_name, table_name, constraint_name, constraint_type, enable_ddl)
            VALUES (
                 UPPER(p_username),
                 UPPER(p_table_name),
                 rec.constraint_name,
                 rec.constraint_type,
                 'ALTER TABLE ' || p_username || '.' || p_table_name || ' ENABLE CONSTRAINT ' || rec.constraint_name
            );
            -- Disable constraint
            v_sql := 'ALTER TABLE ' || p_username || '.' || p_table_name || ' DISABLE CONSTRAINT ' || rec.constraint_name;
            EXECUTE IMMEDIATE v_sql;
            DBMS_OUTPUT.PUT_LINE('  Disabled: ' || rec.constraint_name);
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('  Warning - Failed to disable: ' || rec.constraint_name);
        END;
    END LOOP;
    -- Step 3: Create backup table with timestamp and sequence
    DBMS_OUTPUT.PUT_LINE('Step 3: Create backup table...');
    v_step := 'TABLE_BACKUP';
    v_step := 'CREATE_BACKUP';
    v_backup_table_name := p_table_name || TO_CHAR(SYSDATE, 'MISS');
    -- Ensure backup table name doesn't exceed 128 characters
    IF LENGTH(v_backup_table_name) > 128 THEN
        v_backup_table_name := SUBSTR(v_backup_table_name, 1, 128);
    END IF;
    v_sql := 'CREATE TABLE ' || v_backup_table_name ||
             ' AS SELECT * FROM ' || p_username || '.' || p_table_name ;
    EXECUTE IMMEDIATE v_sql;
    DBMS_OUTPUT.PUT_LINE('Backup table created: ' || v_backup_table_name);
    -- STEP 4: Create temp table directly with non-purging data
    DBMS_OUTPUT.PUT_LINE('Step 4: Creating temp table with non-purging data...');
    v_step := 'CREATE_TEMPTBALE';
    v_temp_table := 'T_' || p_table_name;
    v_sql := 'CREATE TABLE ' || v_temp_table ||
        ' AS SELECT * FROM ' || p_username || '.' || p_table_name ||
        ' WHERE ' || p_keep_criteria ;
    EXECUTE IMMEDIATE v_sql;
    -- Get temp table count (records that will be kept)
    v_sql := 'SELECT COUNT(1) FROM ' || v_temp_table;
    EXECUTE IMMEDIATE v_sql INTO v_records_after;
    DBMS_OUTPUT.PUT_LINE('  Temp table created directly: ' || v_temp_table);
    DBMS_OUTPUT.PUT_LINE('  Records to preserve: ' || v_records_after);
    -- STEP 5: Truncate main table
    DBMS_OUTPUT.PUT_LINE('Step 5: Truncating main table...');
    v_step := 'TRUN_TABLE';
    v_sql := 'TRUNCATE TABLE ' || p_username || '.' || p_table_name;
    EXECUTE IMMEDIATE v_sql;
    DBMS_OUTPUT.PUT_LINE('  Main table truncated');
    -- STEP 6: Insert data back from temp table
    DBMS_OUTPUT.PUT_LINE('Step 6: Restoring data...');
    v_step := 'INSERT_TABLE';
    v_sql := 'INSERT INTO ' || p_username || '.' || p_table_name ||
            ' SELECT * FROM ' || v_temp_table;
    EXECUTE IMMEDIATE v_sql;
    DBMS_OUTPUT.PUT_LINE('  Data restored: ' || SQL%ROWCOUNT || ' records');
    COMMIT;
    -- STEP 7: Drop temp table
    DBMS_OUTPUT.PUT_LINE('Step 7: Dropping temp table...');
    v_step := 'DROP_TEMP_TABLE';
    v_sql := 'DROP TABLE ' || v_temp_table;
    EXECUTE IMMEDIATE v_sql;
    DBMS_OUTPUT.PUT_LINE('  Temp table dropped');
    -- STEP 8: Enable constraints
    DBMS_OUTPUT.PUT_LINE('Step 8: Enabling constraints...');
    v_step := 'ENB_CONSTRAINTS';
    FOR rec IN (
            SELECT enable_ddl, constraint_name
              FROM simple_constraint_backup
             WHERE schema_name = UPPER(p_username)
               AND table_name = UPPER(p_table_name)
               AND backup_time >= SYSDATE - 1/24  -- Last hour
             ORDER BY backup_id DESC
    ) LOOP
        BEGIN
            EXECUTE IMMEDIATE rec.enable_ddl;
            DBMS_OUTPUT.PUT_LINE('  Enabled: ' || rec.constraint_name);
            EXCEPTION
                WHEN OTHERS THEN
                    DBMS_OUTPUT.PUT_LINE('  Warning - Failed to enable: ' || rec.constraint_name);
        END;
    END LOOP;
    -- Step 9: Rebuild all indexes on the table
    DBMS_OUTPUT.PUT_LINE('Step 9: Rebuilding Indexes...');
    v_step := 'REBUILD_INDEXES';
    FOR idx IN (
        SELECT index_name, index_type, uniqueness
          FROM ALL_INDEXES
         WHERE table_name = UPPER(p_table_name)
           AND index_type NOT IN ('LOB', 'FUNCTION-BASED DOMAIN')
         ORDER BY index_name
    ) LOOP
        BEGIN
            -- Handle different index types
            IF idx.index_type = 'FUNCTION-BASED NORMAL' THEN
                v_sql := 'ALTER INDEX ' || idx.index_name || ' REBUILD ONLINE';
            ELSE
                v_sql := 'ALTER INDEX ' || idx.index_name || ' REBUILD';
            END IF;
            EXECUTE IMMEDIATE v_sql;
            v_index_count := v_index_count + 1;
            DBMS_OUTPUT.PUT_LINE('Rebuilt index: ' || idx.index_name || ' (' || idx.index_type || ')');
            EXCEPTION
                WHEN OTHERS THEN
                    -- Log index rebuild error but continue
            INSERT INTO error_log (
                procedure_name,
                table_name,
                username,
                error_code,
                error_message,
                sql_statement,
                session_info,
                additional_info,
                error_timestamp  -- Added explicit timestamp
            ) VALUES (
                'PURGE_TABLE_WITH_BACKUP',
                p_table_name,
                p_username,
                v_error_code,
                v_error_message,
                v_sql,
                v_session_info,
                'Additional info here',
                CURRENT_TIMESTAMP  -- Explicit timestamp value
            );
            COMMIT; -- Commit error log immediately */
            DBMS_OUTPUT.PUT_LINE('Warning: Failed to rebuild index ' || idx.index_name || ': ' || SQLERRM);
        END;
    END LOOP;
    -- Step 10: Update table statistics
    DBMS_OUTPUT.PUT_LINE('Step 10: Updating Table Stats...');
    v_step := 'UPDATE_STATISTICS';
    DBMS_STATS.GATHER_TABLE_STATS(
        ownname => upper(p_username),
        tabname => upper(p_table_name),
        estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
        cascade => TRUE
    );
    -- Commit all changes
    COMMIT;
    -- Final success message
    DBMS_OUTPUT.PUT_LINE('=== Purge Procedure Completed Successfully ===' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE('Backup Table: ' || v_backup_table_name);
    DBMS_OUTPUT.PUT_LINE('Records Kept: ' || v_record_count);
    DBMS_OUTPUT.PUT_LINE('Records Purged: ' || v_record_purge);
    DBMS_OUTPUT.PUT_LINE('Indexes Rebuilt: ' || v_index_count);
    DBMS_OUTPUT.PUT_LINE('Statistics Updated: YES');
    EXCEPTION
        -- Handle custom exceptions
        WHEN invalid_table_name THEN
            v_error_code := -20002;
            v_error_message := 'Invalid table name provided';
            INSERT INTO error_log (
                procedure_name, table_name, username, error_code, error_message,
                sql_statement, session_info, additional_info
            ) VALUES (
                     'PURGE_TABLE_WITH_BACKUP', p_table_name, p_username,
                     v_error_code, v_error_message, v_sql, v_session_info,
                     'Validation failed at step: ' || v_step
                 );
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('Error: ' || v_error_message);
            RAISE_APPLICATION_ERROR(v_error_code, v_error_message);
        WHEN invalid_criteria THEN
            v_error_code := -20003;
            v_error_message := 'Invalid purge criteria provided';
            INSERT INTO error_log (
            procedure_name, table_name, username, error_code, error_message,
            sql_statement, session_info, additional_info
            ) VALUES (
                         'PURGE_TABLE_WITH_BACKUP', p_table_name, p_username,
                         v_error_code, v_error_message, v_sql, v_session_info,
                         'Validation failed at step: ' || v_step
                     );
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('Error: ' || v_error_message);
            RAISE_APPLICATION_ERROR(v_error_code, v_error_message);
        WHEN no_records_found THEN
            v_error_code := -20004;
            v_error_message := 'No records found matching the purge criteria';
            INSERT INTO error_log (
                procedure_name, table_name, username, error_code, error_message,
                sql_statement, session_info, additional_info
            ) VALUES (
                         'PURGE_TABLE_WITH_BACKUP', p_table_name, p_username,
                         v_error_code, v_error_message, v_sql, v_session_info,
                         'No records to purge at step: ' || v_step
                     );
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('Warning: ' || v_error_message);
            -- Don't raise error for this case, just log it
            -- Handle all other exceptions
        WHEN OTHERS THEN
            v_error_code := SQLCODE;
            v_error_message := SQLERRM;
            INSERT INTO error_log (
                procedure_name, table_name, username, error_code, error_message,
                sql_statement, session_info, additional_info
            ) VALUES (
                     'PURGE_TABLE_WITH_BACKUP', p_table_name, p_username,
                     v_error_code, v_error_message, v_sql, v_session_info,
                     'Unexpected error at step: ' || v_step || ', Records to purge: ' || v_record_count
                 );
            COMMIT; -- Ensure error is logged even if main transaction fails
            DBMS_OUTPUT.PUT_LINE('Error at step ' || v_step || ': ' || v_error_message);
            ROLLBACK; -- Rollback main transaction
            RAISE; -- Re-raise the exception
END;
--------------------------------------------------------
--  DDL for Procedure RAF_ADJUST_DB_SEQ
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."RAF_ADJUST_DB_SEQ" (in_table_name in varchar2,
                                              in_id_column in varchar2,
                                              in_seq_name in varchar2) as
  l_max_num number;
  l_seq_count number;
  l_sql varchar2(500 char);
  l_new_next_val number;
  l_seq_min_val number;
  l_seq_max_val number;
  l_seq_incr number;
  l_seq_cache number;

begin
  sys.dbms_output.put_line('*******************************************');
  sys.dbms_output.put_line('Starting RAF sequence adjustment for sequence '||in_seq_name||'...');
  l_sql := 'select max('||in_id_column||') from '||in_table_name;
  SYS.DBMS_OUTPUT.PUT_LINE('Executing '||l_sql);
  execute immediate l_sql into l_max_num;

  if l_max_num is not null and l_max_num > 0 then
      sys.dbms_output.put_line('Max value of '||in_table_name||'.'||in_id_column||' is '||l_max_num);
      sys.dbms_output.put_line('Modifying sequence '||in_seq_name||' starting value to max value + increment');
      select count(*) into l_seq_count from all_sequences where sequence_name = in_seq_name AND SEQUENCE_OWNER=USER;
      if l_seq_count > 0 then

        -- Get information about sequence...
        select min_value into l_seq_min_val from all_sequences where sequence_name = upper(in_seq_name) and sequence_owner=user;
        select max_value into l_seq_max_val from all_sequences where sequence_name = upper(in_seq_name) and sequence_owner=user;
        select increment_by into l_seq_incr from all_sequences where sequence_name = upper(in_seq_name) and sequence_owner=user;
        select cache_size into l_seq_cache from all_sequences where sequence_name = upper(in_seq_name) and sequence_owner=user;

        -- Drop the sequence...
        l_sql:='DROP SEQUENCE '||in_seq_name;
        SYS.DBMS_OUTPUT.PUT_LINE('executing '||l_sql);
        execute immediate l_sql;

        -- Recreate the sequence...
        l_sql := 'CREATE SEQUENCE '||in_seq_name||' MINVALUE '||l_seq_min_val||' MAXVALUE '||l_seq_max_val||' INCREMENT BY '||(l_seq_incr)||' START WITH '||(l_max_num+l_seq_incr)||' CACHE '||l_seq_cache||' NOORDER  NOCYCLE';
        SYS.DBMS_OUTPUT.PUT_LINE('executing '||l_sql);
        execute immediate l_sql;

        -- Report result...
        select last_number into l_new_next_val from all_sequences where sequence_name = upper(in_seq_name) and sequence_owner=user;
        SYS.DBMS_OUTPUT.PUT_LINE('Next value for '||in_seq_name||' is '||l_new_next_val);

      else
        SYS.DBMS_OUTPUT.put_line('Sequence NOT found :'||in_seq_name);
      end if;
  else
      sys.dbms_output.put_line('Max value of '||in_table_name||'.'||in_id_column||' is zero or null.  No adjustments made.');
  end if;
  sys.dbms_output.put_line('RAF sequence adjustment completed successfully.');
end;
--------------------------------------------------------
--  DDL for Procedure REGION_VAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."REGION_VAL" (in_region       IN     NUMBER,
                                        out_region_name IN OUT VARCHAR2,
                                        return_code     IN OUT VARCHAR2,
                                        error_message   IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   cursor C_REGION_EXISTS is
      SELECT region_name
        FROM v_region_tl
       WHERE region = in_region;
BEGIN
   open  c_region_exists;
   fetch c_region_exists into out_region_name;
   if c_region_exists%NOTFOUND then
      return_code := 'FALSE';
      error_message := 'Invalid Region Number entered.';
   else
      return_code := 'TRUE';
   end if;
   close c_region_exists;
EXCEPTION
    when OTHERS then
        return_code := 'NULL';
        error_message := SQLERRM || ' from REGION_VAL proc.';
END REGION_VAL;
--------------------------------------------------------
--  DDL for Procedure RPM_CURRENCY_CONVERT
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."RPM_CURRENCY_CONVERT" (O_error_message        IN OUT  VARCHAR2,
                                                  I_currency_value       IN      NUMBER,
                                                  I_currency             IN      CURRENCY_RATES.CURRENCY_CODE%TYPE,
                                                  I_currency_out         IN      CURRENCY_RATES.CURRENCY_CODE%TYPE,
                                                  O_currency_value       IN OUT  NUMBER,
                                                  I_cost_retail_ind      IN      VARCHAR2,
                                                  I_effective_date       IN      CURRENCY_RATES.EFFECTIVE_DATE%TYPE,
                                                  I_exchange_type        IN      CURRENCY_RATES.EXCHANGE_TYPE%TYPE) AUTHID CURRENT_USER AS
BEGIN


   if CURRENCY_SQL.CONVERT(O_error_message,
                           I_currency_value,
                           I_currency,
                           I_currency_out,
                           O_currency_value,
                           I_cost_retail_ind,
                           I_effective_date,
                           I_exchange_type) = FALSE then
      O_currency_value := NULL;
   end if;

EXCEPTION
   when OTHERS then
      O_currency_value := NULL;
      O_error_message := SQL_LIB.CREATE_MSG('PACKAGE_ERROR',
                                             SQLERRM,
                                             'RPM_CURRENCY_CONVERT',
                                             to_char(SQLCODE));

END RPM_CURRENCY_CONVERT;
--------------------------------------------------------
--  DDL for Procedure SAME_MONTH
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."SAME_MONTH" (in_date1      IN     VARCHAR2,
                                        in_date2      IN     VARCHAR2,
                                        return_code   IN OUT VARCHAR2,
                                        error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS

   /* User defined exceptions */
   ABORTING EXCEPTION;

   /* Local variables */
   cal_454_ind     VARCHAR2(1);
   work_day        NUMBER(2);
   work_month      NUMBER(2);
   work_year       NUMBER(4);
   out_dd_454      NUMBER(1);
   out_wk_454      NUMBER(1);
   out_mm_454      NUMBER(2);
   out_yyyy_454    NUMBER(4);
   date_1_month    NUMBER(2);
   date_1_year     NUMBER(4);

BEGIN
   return_code := 'TRUE';
   error_message := NULL;

   SELECT DECODE(system_options.calendar_454_ind, 'C', 1, 0)
     INTO cal_454_ind
     FROM system_options;

   work_day   := TO_NUMBER(TO_CHAR(TO_DATE(in_date1, 'MMDDYY'), 'DD'));
   work_month := TO_NUMBER(TO_CHAR(TO_DATE(in_date1, 'MMDDYY'), 'MM'));
   work_year  := TO_NUMBER(TO_CHAR(TO_DATE(in_date1, 'MMDDYY'), 'YYYY'));

   IF (cal_454_ind = 1) THEN
      date_1_month := work_month;
      date_1_year  := work_year;
   ELSE
      CAL_TO_454(work_day, work_month, work_year,
                 out_dd_454, out_wk_454, out_mm_454, out_yyyy_454,
                 return_code, error_message);
      IF (return_code = 'FALSE') THEN
         /* Override the returned error with the following. */
         error_message := 'Date conversion error.' || ' from SAME_MONTH proc.';
         raise ABORTING;
      END IF;
      date_1_month := out_mm_454;
      date_1_year  := out_yyyy_454;
   END IF;

   work_day   := TO_NUMBER(TO_CHAR(TO_DATE(in_date2, 'MMDDYY'), 'DD'));
   work_month := TO_NUMBER(TO_CHAR(TO_DATE(in_date2, 'MMDDYY'), 'MM'));
   work_year  := TO_NUMBER(TO_CHAR(TO_DATE(in_date2, 'MMDDYY'), 'YYYY'));
   IF (cal_454_ind = 1) THEN
      out_mm_454   := work_month;
      out_yyyy_454 := work_year;
   ELSE
      CAL_TO_454(work_day, work_month, work_year,
                 out_dd_454, out_wk_454, out_mm_454, out_yyyy_454,
                 return_code,
                 error_message);
      IF (return_code = 'FALSE') THEN
         /* Override the returned error with the following. */
         error_message := 'Date conversion error.' || ' from SAME_MONTH proc.';
         raise ABORTING;
      END IF;
   END IF;

   IF (date_1_month != out_mm_454)   OR
      (date_1_year  != out_yyyy_454) THEN
      return_code := 'FALSE';
   END IF;

EXCEPTION
   WHEN ABORTING THEN
      NULL;
   WHEN OTHERS THEN
      error_message := SQLERRM || ' from SAME_MONTH proc.';
      return_code := 'FALSE';
END SAME_MONTH;
--------------------------------------------------------
--  DDL for Procedure SCHEDULE_COST_EVENT
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."SCHEDULE_COST_EVENT" (I_cost_event_process_id  IN      COST_EVENT.COST_EVENT_PROCESS_ID%TYPE,
                                                 O_return_code               OUT  NUMBER,
                                                 O_error_message          IN OUT  RTK_ERRORS.RTK_TEXT%TYPE) AUTHID CURRENT_USER AS

    job_name VARCHAR2(255);

BEGIN
   -- assign cost event id to job name
   job_name := 'cost_event_' || I_cost_event_process_id;

   -- create job
   DBMS_SCHEDULER.CREATE_JOB(
      job_name          =>  job_name,
      program_name      =>  'FUTURE_COST_PROG',
      start_date        =>  SYSDATE,
      enabled           =>  FALSE,
      auto_drop         =>  TRUE);

   -- pass cost event id to job
   DBMS_SCHEDULER.SET_JOB_ARGUMENT_VALUE (
      job_name                => job_name,
      argument_position       => 1,
      argument_value          => I_cost_event_process_id);

   -- run the job
   DBMS_SCHEDULER.ENABLE (job_name);
EXCEPTION
   WHEN OTHERS THEN
      O_error_message := SQLERRM || ' from SCHEDULE_COST_EVENT';
      O_return_code := FUTURE_COST_EVENT_SQL.FAILURE;
END;
--------------------------------------------------------
--  DDL for Procedure SCHEDULE_COST_EVENT_THREAD
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."SCHEDULE_COST_EVENT_THREAD" (I_cost_event_process_id  IN     COST_EVENT.COST_EVENT_PROCESS_ID%TYPE,
                                                        I_thread_no              IN     COST_EVENT_THREAD.THREAD_ID%TYPE,
                                                        O_return_code               OUT NUMBER,
                                                        O_error_message          IN OUT RTK_ERRORS.RTK_TEXT%TYPE) AUTHID CURRENT_USER AS

    job_name VARCHAR2(255);

BEGIN
   -- assign cost event id to job name
   job_name := 'cost_event_' || I_cost_event_process_id || '_thread_' || I_thread_no;

   -- create job
   DBMS_SCHEDULER.CREATE_JOB(
      job_name          =>  job_name,
      program_name      =>  'FUTURE_COST_THREAD',
      start_date        =>  SYSDATE,
      enabled           =>  FALSE,
      auto_drop         =>  TRUE);

   -- pass cost event id to job
   DBMS_SCHEDULER.SET_JOB_ARGUMENT_VALUE (
      job_name                => job_name,
      argument_position       => 1,
      argument_value          => I_cost_event_process_id);

   -- pass thread number to job
   DBMS_SCHEDULER.SET_JOB_ARGUMENT_VALUE (
      job_name                => job_name,
      argument_position       => 2,
      argument_value          => I_thread_no);

   -- run the job
   DBMS_SCHEDULER.ENABLE (job_name);
EXCEPTION
   WHEN OTHERS THEN
      O_error_message := SQLERRM || ' from SCHEDULE_COST_EVENT_THREAD';
      O_return_code := FUTURE_COST_EVENT_SQL.FAILURE;
END;
--------------------------------------------------------
--  DDL for Procedure STORE_VAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."STORE_VAL" (in_store       IN     NUMBER,
                                       out_store_name IN OUT VARCHAR2,
                                       return_code    IN OUT VARCHAR2,
                                       error_message  IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   cursor C_STORE_EXISTS is
      SELECT store_name
        FROM v_store_tl
       WHERE store = in_store;
BEGIN
   open  c_store_exists;
   fetch c_store_exists into out_store_name;
   if (c_store_exists%NOTFOUND) then
      return_code := 'FALSE';
      error_message := 'Invalid Store Number entered.';
   else
      return_code := 'TRUE';
   end if;
   close c_store_exists;
EXCEPTION
    when OTHERS then
        return_code := 'NULL';
        error_message := SQLERRM || ' from STORE_VAL proc.';
END STORE_VAL;
--------------------------------------------------------
--  DDL for Procedure SUPPLIER_VAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."SUPPLIER_VAL" (in_supplier       IN     NUMBER,
                                          out_supplier_name IN OUT VARCHAR2,
                                          return_code       IN OUT VARCHAR2,
                                          error_message     IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   cursor C_SUPPLIER_EXISTS is
      select sup_name
        from v_sups_tl
       where supplier = in_supplier;
BEGIN
   open  c_supplier_exists;
   fetch c_supplier_exists into out_supplier_name;
   if (c_supplier_exists%NOTFOUND) then
      return_code := 'FALSE';
      error_message := 'Invalid Supplier.';
   else
      return_code := 'TRUE';
   end if;
   close c_supplier_exists;
EXCEPTION
    when OTHERS then
        return_code := 'NULL';
        error_message := SQLERRM || ' from SUPPLIER_VAL proc.';
END SUPPLIER_VAL;
--------------------------------------------------------
--  DDL for Procedure TRANSFER_ZONE_VAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."TRANSFER_ZONE_VAL" 
                            (in_transfer_zone       IN     NUMBER,
                             out_transfer_zone_name IN OUT VARCHAR2,
                             return_code            IN OUT VARCHAR2,
                             error_message          IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   cursor C_TRANSFER_ZONE_EXISTS is
      SELECT description
        FROM  v_tsfzone_tl
       WHERE  transfer_zone = in_transfer_zone;
BEGIN
   open  c_transfer_zone_exists;
   fetch c_transfer_zone_exists into out_transfer_zone_name;
   if c_transfer_zone_exists%NOTFOUND then
      return_code := 'FALSE';
      error_message := 'Invalid Transfer Zone Number entered.';
   else
         return_code := 'TRUE';
   end if;
   close c_transfer_zone_exists;
EXCEPTION
    when OTHERS then
        return_code := 'NULL';
        error_message := SQLERRM || ' from TRANSFER_ZONE_VAL proc.';
END TRANSFER_ZONE_VAL;
--------------------------------------------------------
--  DDL for Procedure UPC_E_EXPAND
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."UPC_E_EXPAND" (O_error_message  OUT VARCHAR2,
                       O_return_code    OUT VARCHAR2,
                       O_upc_a          OUT VARCHAR2,
                       I_upc_e          IN  VARCHAR2) AUTHID CURRENT_USER is

   L_char_value         VARCHAR2(8)  := NULL;
   L_actual_char        VARCHAR2(12) := 0;

BEGIN
   L_char_value := I_upc_e;

   if (to_number(substr(L_char_value, 7, 1)) between 0 and 2) then
      L_actual_char := '0'                         ||
                        substr(L_char_value, 2, 2) ||
                        substr(L_char_value, 7, 1) ||
                        '0000'                     ||
                        substr(L_char_value, 4, 3) ||
                        substr(L_char_value, 8, 1);
   elsif (to_number(substr(L_char_value, 7, 1)) = 3) then
      L_actual_char := '0'                        ||
                       substr(L_char_value, 2, 3) ||
                       '00000'                    ||
                       substr(L_char_value, 5, 2) ||
                       substr(L_char_value, 8, 1);
   elsif (to_number(substr(L_char_value, 7, 1)) = 4) then
      L_actual_char := '0'                        ||
                       substr(L_char_value, 2, 4) ||
                       '00000'                    ||
                       substr(L_char_value, 6, 1) ||
                       substr(L_char_value, 8, 1);
   else
      L_actual_char := '0'                        ||
                       substr(L_char_value, 2, 5) ||
                       '0000'                     ||
                       substr(L_char_value, 7, 1) ||
                       substr(L_char_value, 8, 1);
   end if;

   O_upc_a := L_actual_char;

   CHKDIG_VERIFY_UCC(O_error_message, O_return_code, O_upc_a);

EXCEPTION
   when OTHERS then
      O_return_code := 'NULL';
      O_error_message := SQLERRM || ' from UPC_E_EXPAND proc.';
END UPC_E_EXPAND;
--------------------------------------------------------
--  DDL for Procedure VALIDATE_CAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."VALIDATE_CAL" (in_dd         IN     NUMBER,
                                          in_mm         IN     NUMBER,
                                          in_yyyy       IN     NUMBER,
                                          return_code   IN OUT VARCHAR2,
                                          error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   dummy_date date;
BEGIN
   return_code := 'TRUE';
   dummy_date := to_date(to_char(in_dd, '09') || to_char(in_mm, '09') ||
                         to_char(in_yyyy, '0999'), 'DDMMYYYY');
EXCEPTION
    WHEN OTHERS THEN
        error_message := SQLERRM || ' from VALIDATE_CAL proc.';
        return_code := 'FALSE';
END VALIDATE_CAL;
--------------------------------------------------------
--  DDL for Procedure WH_VAL
--------------------------------------------------------
set define off;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "RMS19DEV"."WH_VAL" (in_wh         IN     NUMBER,
                                    out_wh_name   IN OUT VARCHAR2,
                                    return_code   IN OUT VARCHAR2,
                                    error_message IN OUT VARCHAR2) AUTHID CURRENT_USER AS
   cursor C_WH_EXISTS is
      SELECT wh_name
        FROM v_wh_tl
       WHERE wh = in_wh;
BEGIN
   open  c_wh_exists;
   fetch c_wh_exists into out_wh_name;

   if c_wh_exists%NOTFOUND then
      return_code := 'FALSE';
      error_message := 'Invalid Warehouse Number entered.';
   else
      return_code := 'TRUE';
   end if;

   close c_wh_exists;
EXCEPTION
   when OTHERS then
      return_code := 'NULL';
      error_message := SQLERRM || ' from WH_VAL.';
END WH_VAL;
