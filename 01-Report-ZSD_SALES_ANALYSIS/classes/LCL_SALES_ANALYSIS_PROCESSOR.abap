*&---------------------------------------------------------------------*
*&  Local Class: LCL_SALES_ANALYSIS_PROCESSOR
*&  Description: Main business logic processor for sales analysis
*&---------------------------------------------------------------------*

CLASS lcl_sales_analysis_processor DEFINITION.

  PUBLIC SECTION.
    " Public methods
    METHODS: execute_analysis
               RAISING zcx_sales_analysis_error,
             display_results
               RAISING zcx_sales_analysis_error,
             get_processed_count
               RETURNING VALUE(rv_count) TYPE i.

  PRIVATE SECTION.
    " Private attributes
    DATA: mt_sales_data      TYPE tt_sales_data,
          mt_summary_data    TYPE tt_summary_data,
          mo_alv_processor   TYPE REF TO lcl_alv_processor,
          mo_data_validator  TYPE REF TO lcl_data_validator,
          mo_auth_checker    TYPE REF TO lcl_authorization_checker,
          mv_processing_time TYPE i,
          mv_record_count    TYPE i.

    " Private methods
    METHODS: fetch_sales_data
               RAISING zcx_sales_analysis_error,
             process_business_logic
               RAISING zcx_sales_analysis_error,
             calculate_derived_fields
               CHANGING cs_sales_data TYPE ty_sales_data
               RAISING zcx_sales_analysis_error,
             determine_sales_status
               IMPORTING iv_net_value TYPE p
               RETURNING VALUE(rv_status) TYPE zsd_sales_status,
             determine_region
               IMPORTING iv_sales_org TYPE vbak-vkorg
               RETURNING VALUE(rv_region) TYPE zsd_sales_region,
             calculate_profit_margin
               IMPORTING iv_net_value TYPE p
               RETURNING VALUE(rv_margin) TYPE zsd_profit_margin,
             determine_sales_trend
               IMPORTING iv_document_date TYPE vbak-audat
               RETURNING VALUE(rv_trend) TYPE zsd_sales_trend,
             assess_risk_category
               IMPORTING is_sales_data TYPE ty_sales_data
               RETURNING VALUE(rv_risk) TYPE zsd_risk_category,
             create_summary_data
               RAISING zcx_sales_analysis_error,
             log_processing_metrics
               RAISING zcx_sales_analysis_error.

ENDCLASS.

CLASS lcl_sales_analysis_processor IMPLEMENTATION.

  METHOD execute_analysis.

    " Performance monitoring
    GET TIME STAMP FIELD gv_start_time.

    " Authorization check
    IF p_auth = c_x.
      CREATE OBJECT mo_auth_checker.
      mo_auth_checker->check_sales_org_authorization( s_vkorg[] ).
    ENDIF.

    " Data validation
    CREATE OBJECT mo_data_validator.
    mo_data_validator->validate_selection_criteria( ).

    " Fetch and process data
    fetch_sales_data( ).
    process_business_logic( ).

    " Create summary if requested
    IF p_summ = c_x.
      create_summary_data( ).
    ENDIF.

    " Performance logging
    GET TIME STAMP FIELD gv_end_time.
    mv_processing_time = cl_abap_tstmp=>subtract(
      tstmp1 = gv_end_time
      tstmp2 = gv_start_time ).

    IF p_perf = c_x.
      log_processing_metrics( ).
    ENDIF.

  ENDMETHOD.

  METHOD fetch_sales_data.

    DATA: lv_max_records TYPE i.

    " Set maximum records limit
    lv_max_records = COND #( WHEN p_max > 0 THEN p_max
                            ELSE c_max_records ).

    " Enhanced SQL with proper joins and performance optimization
    SELECT vbak~mandt,
           vbak~vbeln,
           vbak~audat,
           vbak~erdat,
           vbak~erzet,
           vbak~kunnr,
           kna1~name1,
           vbak~vkorg,
           vbak~vtweg,
           vbak~spart,
           vbap~posnr,
           vbap~matnr,
           makt~maktx,
           vbap~werks,
           vbap~kwmeng,
           vbap~netwr,
           vbak~waerk,
           @space AS status,
           @space AS region,
           @space AS profit_margin,
           @space AS sales_trend,
           @space AS risk_category,
           @sy-datum AS last_updated
      FROM vbak
      INNER JOIN vbap ON vbak~mandt = vbap~mandt
                    AND vbak~vbeln = vbap~vbeln
      LEFT OUTER JOIN kna1 ON vbak~mandt = kna1~mandt
                         AND vbak~kunnr = kna1~kunnr
      LEFT OUTER JOIN makt ON vbap~mandt = makt~mandt
                         AND vbap~matnr = makt~matnr
                         AND makt~spras = @sy-langu
      INTO CORRESPONDING FIELDS OF TABLE @mt_sales_data
      UP TO @lv_max_records ROWS
      WHERE vbak~mandt = @sy-mandt
        AND vbak~vkorg IN @s_vkorg
        AND vbak~vtweg IN @s_vtweg
        AND vbak~spart IN @s_spart
        AND vbak~audat IN @s_audat
        AND vbak~kunnr IN @s_kunnr
        AND vbap~matnr IN @s_matnr
        AND vbap~werks IN @s_werks
        AND vbap~netwr IN @s_netwr
        AND vbak~waerk IN @s_waerk.

    mv_record_count = lines( mt_sales_data ).

    IF mv_record_count = 0.
      MESSAGE i001(zsd_msg) WITH 'No data found for given selection criteria'.
      RAISE EXCEPTION TYPE zcx_sales_analysis_error
        EXPORTING
          textid = zcx_sales_analysis_error=>no_data_found.
    ENDIF.

    " Copy to global table for ALV display
    gt_sales_data = mt_sales_data.

  ENDMETHOD.

  METHOD process_business_logic.

    DATA: ls_sales_data TYPE ty_sales_data.

    " Process each record with enhanced business logic
    LOOP AT mt_sales_data INTO ls_sales_data.

      " Calculate all derived fields
      calculate_derived_fields( CHANGING cs_sales_data = ls_sales_data ).

      " Update the internal table
      MODIFY mt_sales_data FROM ls_sales_data.

      " Update global table for ALV
      MODIFY gt_sales_data FROM ls_sales_data.

    ENDLOOP.

    " Store processed count
    gv_processed_records = mv_record_count.
    gv_total_value = REDUCE p( INIT sum = 0
                              FOR wa IN mt_sales_data
                              NEXT sum = sum + wa-netwr ).

  ENDMETHOD.

  METHOD calculate_derived_fields.

    " Determine sales status
    cs_sales_data-status = determine_sales_status( cs_sales_data-netwr ).

    " Determine region
    cs_sales_data-region = determine_region( cs_sales_data-vkorg ).

    " Calculate profit margin
    cs_sales_data-profit_margin = calculate_profit_margin( cs_sales_data-netwr ).

    " Determine sales trend
    cs_sales_data-sales_trend = determine_sales_trend( cs_sales_data-audat ).

    " Assess risk category
    cs_sales_data-risk_category = assess_risk_category( cs_sales_data ).

    " Update timestamp
    GET TIME STAMP FIELD cs_sales_data-last_updated.

  ENDMETHOD.

  METHOD determine_sales_status.

    rv_status = COND #(
      WHEN iv_net_value >= c_high_value_threshold THEN 'HIGH'
      WHEN iv_net_value >= c_medium_value_threshold THEN 'MEDIUM'
      ELSE 'LOW' ).

  ENDMETHOD.

  METHOD determine_region.

    " Enhanced region mapping with fallback logic
    rv_region = SWITCH #( iv_sales_org
      WHEN '1000' THEN 'NORTH'
      WHEN '2000' THEN 'SOUTH'
      WHEN '3000' THEN 'EAST'
      WHEN '4000' THEN 'WEST'
      ELSE 'OTHER' ).

  ENDMETHOD.

  METHOD calculate_profit_margin.

    DATA: lv_margin_rate TYPE p DECIMALS 3.

    " Dynamic margin calculation based on value tiers
    lv_margin_rate = COND #(
      WHEN iv_net_value >= 50000 THEN '0.25'
      WHEN iv_net_value >= 20000 THEN '0.20'
      WHEN iv_net_value >= 10000 THEN '0.18'
      WHEN iv_net_value >= 5000  THEN '0.15'
      ELSE '0.12' ).

    rv_margin = iv_net_value * lv_margin_rate.

  ENDMETHOD.

  METHOD determine_sales_trend.

    DATA: lv_month TYPE i,
          lv_year  TYPE i.

    lv_month = iv_document_date+4(2).
    lv_year = iv_document_date(4).

    " Complex trend analysis based on seasonality
    rv_trend = COND #(
      WHEN lv_month BETWEEN 1 AND 3 THEN 'Q1-GROWING'
      WHEN lv_month BETWEEN 4 AND 6 THEN 'Q2-STABLE'
      WHEN lv_month BETWEEN 7 AND 9 THEN 'Q3-PEAK'
      WHEN lv_month BETWEEN 10 AND 12 THEN 'Q4-DECLINING'
      ELSE 'UNKNOWN' ).

  ENDMETHOD.

  METHOD assess_risk_category.

    DATA: lv_age_days TYPE i.

    " Calculate document age
    lv_age_days = cl_abap_conv_codepage=>create_in( )->convert( sy-datum - is_sales_data-audat ).

    " Multi-factor risk assessment
    rv_risk = COND #(
      WHEN is_sales_data-netwr > 100000 AND lv_age_days > 90 THEN 'HIGH'
      WHEN is_sales_data-netwr > 50000 AND lv_age_days > 60 THEN 'MEDIUM'
      WHEN lv_age_days > 180 THEN 'HIGH'
      WHEN is_sales_data-kwmeng = 0 THEN 'MEDIUM'
      ELSE 'LOW' ).

  ENDMETHOD.

  METHOD create_summary_data.

    " Aggregate data by region
    LOOP AT mt_sales_data INTO DATA(ls_sales) GROUP BY ls_sales-region INTO DATA(lv_region).
      APPEND VALUE #(
        region = lv_region
        total_orders = lines( GROUP lv_region )
        total_value = REDUCE p( INIT sum = 0
                               FOR member IN GROUP lv_region
                               NEXT sum = sum + member-netwr )
        avg_margin = REDUCE p( INIT sum = 0
                              FOR member IN GROUP lv_region
                              NEXT sum = sum + member-profit_margin ) / lines( GROUP lv_region )
        high_risk_cnt = REDUCE i( INIT cnt = 0
                                 FOR member IN GROUP lv_region
                                 NEXT cnt = COND #( WHEN member-risk_category = 'HIGH'
                                                   THEN cnt + 1
                                                   ELSE cnt ) )
      ) TO mt_summary_data.
    ENDLOOP.

  ENDMETHOD.

  METHOD display_results.

    " Create ALV processor
    CREATE OBJECT mo_alv_processor.

    " Display based on selection
    CASE c_x.
      WHEN p_alv.
        mo_alv_processor->display_alv_grid( mt_sales_data ).
      WHEN p_list.
        mo_alv_processor->display_list_output( mt_sales_data ).
      WHEN p_excel.
        mo_alv_processor->export_to_excel( mt_sales_data ).
    ENDCASE.

  ENDMETHOD.

  METHOD log_processing_metrics.

    DATA: lv_message TYPE string.

    lv_message = |Processing completed: { mv_record_count } records in { mv_processing_time } ms|.

    MESSAGE lv_message TYPE 'I'.

    IF p_log = c_x.
      " Write to application log
      CALL FUNCTION 'BAL_LOG_CREATE'
        EXPORTING
          i_s_log      = VALUE #( object = 'ZSD' subobject = 'ANALYSIS' )
        IMPORTING
          e_log_handle = DATA(lv_log_handle).

      MESSAGE i002(zsd_msg) WITH mv_record_count mv_processing_time.
    ENDIF.

  ENDMETHOD.

  METHOD get_processed_count.
    rv_count = mv_record_count.
  ENDMETHOD.

ENDCLASS.