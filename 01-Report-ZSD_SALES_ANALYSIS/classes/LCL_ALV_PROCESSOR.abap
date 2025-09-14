*&---------------------------------------------------------------------*
*&  Local Class: LCL_ALV_PROCESSOR
*&  Description: ALV display and processing functionality
*&---------------------------------------------------------------------*

CLASS lcl_alv_processor DEFINITION.

  PUBLIC SECTION.
    " Public methods
    METHODS: display_alv_grid
               IMPORTING it_sales_data TYPE tt_sales_data
               RAISING zcx_sales_analysis_error,
             display_list_output
               IMPORTING it_sales_data TYPE tt_sales_data,
             export_to_excel
               IMPORTING it_sales_data TYPE tt_sales_data
               RAISING zcx_sales_analysis_error,
             handle_user_command
               FOR EVENT user_command OF cl_gui_alv_grid
               IMPORTING e_ucomm,
             handle_double_click
               FOR EVENT double_click OF cl_gui_alv_grid
               IMPORTING e_row e_column.

  PRIVATE SECTION.
    " Private attributes
    DATA: mo_alv_grid     TYPE REF TO cl_gui_alv_grid,
          mo_container    TYPE REF TO cl_gui_docking_container,
          mt_fieldcat     TYPE lvc_t_fcat,
          ms_layout       TYPE lvc_s_layo,
          ms_variant      TYPE disvariant,
          mt_sales_data   TYPE tt_sales_data.

    " Private methods
    METHODS: build_field_catalog
               RETURNING VALUE(rt_fieldcat) TYPE lvc_t_fcat,
             set_alv_layout
               RETURNING VALUE(rs_layout) TYPE lvc_s_layo,
             create_alv_container
               RAISING zcx_sales_analysis_error,
             set_alv_handlers,
             build_toolbar,
             refresh_alv_display.

ENDCLASS.

CLASS lcl_alv_processor IMPLEMENTATION.

  METHOD display_alv_grid.

    mt_sales_data = it_sales_data.

    " Build ALV components
    mt_fieldcat = build_field_catalog( ).
    ms_layout = set_alv_layout( ).

    " Set variant
    ms_variant-report = sy-repid.
    ms_variant-variant = p_layout.

    " Create container and ALV grid
    create_alv_container( ).

    " Create ALV Grid instance
    CREATE OBJECT mo_alv_grid
      EXPORTING
        i_parent = mo_container.

    " Set event handlers
    set_alv_handlers( ).

    " Display ALV
    CALL METHOD mo_alv_grid->set_table_for_first_display
      EXPORTING
        is_layout            = ms_layout
        is_variant           = ms_variant
        i_save               = 'A'
        i_default            = space
      CHANGING
        it_outtab            = mt_sales_data
        it_fieldcatalog      = mt_fieldcat
      EXCEPTIONS
        invalid_parameter_combination = 1
        program_error                 = 2
        too_many_lines               = 3
        OTHERS                       = 4.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_sales_analysis_error
        EXPORTING
          textid = zcx_sales_analysis_error=>alv_display_error.
    ENDIF.

    " Build custom toolbar
    build_toolbar( ).

  ENDMETHOD.

  METHOD build_field_catalog.

    DATA: ls_fcat TYPE lvc_s_fcat.

    " Sales Document Number
    ls_fcat = VALUE #( fieldname = 'VBELN'
                      coltext = 'Sales Document'
                      outputlen = 10
                      key = abap_true
                      hotspot = abap_true ).
    APPEND ls_fcat TO rt_fieldcat.

    " Document Date
    ls_fcat = VALUE #( fieldname = 'AUDAT'
                      coltext = 'Document Date'
                      outputlen = 10 ).
    APPEND ls_fcat TO rt_fieldcat.

    " Customer Number
    ls_fcat = VALUE #( fieldname = 'KUNNR'
                      coltext = 'Customer'
                      outputlen = 10
                      hotspot = abap_true ).
    APPEND ls_fcat TO rt_fieldcat.

    " Customer Name
    ls_fcat = VALUE #( fieldname = 'NAME1'
                      coltext = 'Customer Name'
                      outputlen = 35 ).
    APPEND ls_fcat TO rt_fieldcat.

    " Material Number
    ls_fcat = VALUE #( fieldname = 'MATNR'
                      coltext = 'Material'
                      outputlen = 18
                      hotspot = abap_true ).
    APPEND ls_fcat TO rt_fieldcat.

    " Material Description
    ls_fcat = VALUE #( fieldname = 'MAKTX'
                      coltext = 'Material Description'
                      outputlen = 40 ).
    APPEND ls_fcat TO rt_fieldcat.

    " Order Quantity
    ls_fcat = VALUE #( fieldname = 'KWMENG'
                      coltext = 'Quantity'
                      outputlen = 15
                      do_sum = abap_true ).
    APPEND ls_fcat TO rt_fieldcat.

    " Net Value
    ls_fcat = VALUE #( fieldname = 'NETWR'
                      coltext = 'Net Value'
                      outputlen = 15
                      do_sum = abap_true
                      datatype = 'CURR'
                      cfieldname = 'WAERK' ).
    APPEND ls_fcat TO rt_fieldcat.

    " Currency
    ls_fcat = VALUE #( fieldname = 'WAERK'
                      coltext = 'Currency'
                      outputlen = 5 ).
    APPEND ls_fcat TO rt_fieldcat.

    " Sales Status
    ls_fcat = VALUE #( fieldname = 'STATUS'
                      coltext = 'Sales Status'
                      outputlen = 12
                      emphasize = 'C110' ).
    APPEND ls_fcat TO rt_fieldcat.

    " Region
    ls_fcat = VALUE #( fieldname = 'REGION'
                      coltext = 'Region'
                      outputlen = 10 ).
    APPEND ls_fcat TO rt_fieldcat.

    " Profit Margin
    ls_fcat = VALUE #( fieldname = 'PROFIT_MARGIN'
                      coltext = 'Profit Margin'
                      outputlen = 15
                      do_sum = abap_true
                      datatype = 'CURR'
                      cfieldname = 'WAERK' ).
    APPEND ls_fcat TO rt_fieldcat.

    " Sales Trend
    ls_fcat = VALUE #( fieldname = 'SALES_TREND'
                      coltext = 'Sales Trend'
                      outputlen = 15 ).
    APPEND ls_fcat TO rt_fieldcat.

    " Risk Category
    ls_fcat = VALUE #( fieldname = 'RISK_CATEGORY'
                      coltext = 'Risk Category'
                      outputlen = 12
                      emphasize = COND #( WHEN ls_fcat-fieldname = 'HIGH' THEN 'C500'
                                         WHEN ls_fcat-fieldname = 'MEDIUM' THEN 'C300'
                                         ELSE 'C100' ) ).
    APPEND ls_fcat TO rt_fieldcat.

    " Last Updated
    ls_fcat = VALUE #( fieldname = 'LAST_UPDATED'
                      coltext = 'Last Updated'
                      outputlen = 20 ).
    APPEND ls_fcat TO rt_fieldcat.

  ENDMETHOD.

  METHOD set_alv_layout.

    rs_layout = VALUE #( zebra = abap_true
                        cwidth_opt = abap_true
                        sel_mode = 'A'
                        ctab_fname = 'COLOR'
                        stylefname = 'STYLE'
                        grid_title = 'Sales Performance Analysis'
                        smalltitle = abap_true ).

  ENDMETHOD.

  METHOD create_alv_container.

    " Create docking container
    CREATE OBJECT mo_container
      EXPORTING
        side      = cl_gui_docking_container=>dock_at_bottom
        extension = 2000
      EXCEPTIONS
        cntl_error = 1
        OTHERS     = 2.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_sales_analysis_error
        EXPORTING
          textid = zcx_sales_analysis_error=>container_creation_error.
    ENDIF.

  ENDMETHOD.

  METHOD set_alv_handlers.

    " Set event handlers
    SET HANDLER handle_user_command FOR mo_alv_grid.
    SET HANDLER handle_double_click FOR mo_alv_grid.

  ENDMETHOD.

  METHOD build_toolbar.

    DATA: lt_toolbar TYPE ttb_button,
          ls_button  TYPE stb_button.

    " Refresh button
    ls_button = VALUE #( function = 'REFRESH'
                        icon = icon_refresh
                        text = 'Refresh'
                        quickinfo = 'Refresh Data' ).
    APPEND ls_button TO lt_toolbar.

    " Export to Excel button
    ls_button = VALUE #( function = 'EXCEL'
                        icon = icon_xxl
                        text = 'Excel'
                        quickinfo = 'Export to Excel' ).
    APPEND ls_button TO lt_toolbar.

    " Summary button
    ls_button = VALUE #( function = 'SUMMARY'
                        icon = icon_sum
                        text = 'Summary'
                        quickinfo = 'Show Summary' ).
    APPEND ls_button TO lt_toolbar.

    " Set toolbar
    CALL METHOD mo_alv_grid->set_toolbar_interactive.

  ENDMETHOD.

  METHOD handle_user_command.

    CASE e_ucomm.
      WHEN 'REFRESH'.
        refresh_alv_display( ).
        MESSAGE 'Data refreshed successfully' TYPE 'S'.

      WHEN 'EXCEL'.
        export_to_excel( mt_sales_data ).

      WHEN 'SUMMARY'.
        " Display summary popup
        MESSAGE 'Summary functionality would be implemented here' TYPE 'I'.

      WHEN '&IC1' OR 'PICK'.
        " Handle hotspot clicks in double_click event

    ENDCASE.

  ENDMETHOD.

  METHOD handle_double_click.

    DATA: ls_sales_data TYPE ty_sales_data.

    " Read selected row data
    READ TABLE mt_sales_data INTO ls_sales_data INDEX e_row-index.
    IF sy-subrc = 0.
      CASE e_column-fieldname.
        WHEN 'VBELN'.
          " Navigate to Sales Document
          SET PARAMETER ID 'VF' FIELD ls_sales_data-vbeln.
          CALL TRANSACTION 'VA03' AND SKIP FIRST SCREEN.

        WHEN 'KUNNR'.
          " Navigate to Customer Master
          SET PARAMETER ID 'KUN' FIELD ls_sales_data-kunnr.
          CALL TRANSACTION 'XD03' AND SKIP FIRST SCREEN.

        WHEN 'MATNR'.
          " Navigate to Material Master
          SET PARAMETER ID 'MAT' FIELD ls_sales_data-matnr.
          CALL TRANSACTION 'MM03' AND SKIP FIRST SCREEN.

      ENDCASE.
    ENDIF.

  ENDMETHOD.

  METHOD refresh_alv_display.

    " Refresh ALV data
    CALL METHOD mo_alv_grid->refresh_table_display
      EXCEPTIONS
        finished = 1
        OTHERS   = 2.

  ENDMETHOD.

  METHOD display_list_output.

    " Simple list output for comparison
    LOOP AT it_sales_data INTO DATA(ls_sales).
      WRITE: / ls_sales-vbeln, ls_sales-audat, ls_sales-kunnr,
             ls_sales-name1, ls_sales-netwr, ls_sales-waerk,
             ls_sales-status, ls_sales-region.
    ENDLOOP.

  ENDMETHOD.

  METHOD export_to_excel.

    " Excel export functionality using SALV
    DATA: lo_salv TYPE REF TO cl_salv_table.

    TRY.
        CALL METHOD cl_salv_table=>factory
          IMPORTING
            r_salv_table = lo_salv
          CHANGING
            t_table      = mt_sales_data.

        " Get functions and enable Excel export
        DATA(lo_functions) = lo_salv->get_functions( ).
        lo_functions->set_all( ).

        " Display with export option
        lo_salv->display( ).

      CATCH cx_salv_msg INTO DATA(lx_salv).
        RAISE EXCEPTION TYPE zcx_sales_analysis_error
          EXPORTING
            textid   = zcx_sales_analysis_error=>excel_export_error
            previous = lx_salv.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.