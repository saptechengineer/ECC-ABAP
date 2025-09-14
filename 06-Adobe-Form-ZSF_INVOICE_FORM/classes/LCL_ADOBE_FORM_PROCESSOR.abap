*&---------------------------------------------------------------------*
*& Class: LCL_ADOBE_FORM_PROCESSOR
*& Description: Adobe Forms processor for invoice generation
*& Legacy ECC Pattern: Complex Adobe Forms integration with ADS
*&---------------------------------------------------------------------*

CLASS lcl_adobe_form_processor DEFINITION.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_form_context,
             " Header information
             invoice_header TYPE zfi_invoice_header,
             customer_data  TYPE zfi_customer_data,
             company_data   TYPE zfi_company_data,

             " Line items
             invoice_items  TYPE TABLE OF zfi_invoice_item,

             " Calculations
             subtotal       TYPE netwr,
             tax_amount     TYPE mwsbp,
             total_amount   TYPE netwr,

             " Form control
             form_language  TYPE langu,
             form_variant   TYPE char10,
             print_date     TYPE dats,
             print_time     TYPE uzeit,
           END OF ty_form_context.

    METHODS: build_form_context
               IMPORTING invoice_data TYPE zfi_invoice_data
                        form_variant TYPE char10
                        language TYPE langu
               RETURNING VALUE(form_context) TYPE ty_form_context
               RAISING zcx_adobe_form_error,

             generate_adobe_form
               IMPORTING form_name TYPE tdsfname
                        form_context TYPE ty_form_context
                        output_format TYPE char10
                        copies TYPE i DEFAULT 1
               EXPORTING pdf_data TYPE xstring
                        form_output TYPE sfpjoboutput
               RAISING zcx_adobe_form_error,

             validate_form_data
               IMPORTING form_context TYPE ty_form_context
               RAISING zcx_adobe_form_error.

  PRIVATE SECTION.
    DATA: mo_form_interface TYPE REF TO zfi_invoice_form_interface,
          mv_form_name TYPE tdsfname,
          ms_output_params TYPE sfpoutputparams.

    METHODS: initialize_form_processing
               IMPORTING form_name TYPE tdsfname
                        output_format TYPE char10
               RAISING zcx_adobe_form_error,

             set_form_output_parameters
               IMPORTING output_format TYPE char10
                        copies TYPE i,

             call_adobe_document_services
               IMPORTING form_context TYPE ty_form_context
               EXPORTING pdf_data TYPE xstring
                        form_output TYPE sfpjoboutput
               RAISING zcx_adobe_form_error,

             enhance_form_context
               CHANGING form_context TYPE ty_form_context.

ENDCLASS.

CLASS lcl_adobe_form_processor IMPLEMENTATION.

  METHOD build_form_context.

    DATA: lo_customer_handler TYPE REF TO lcl_customer_data_handler,
          lo_company_handler TYPE REF TO lcl_company_data_handler.

    CREATE OBJECT: lo_customer_handler,
                   lo_company_handler.

    " Build header information
    form_context-invoice_header = VALUE #(
      invoice_number = invoice_data-invoice_number
      invoice_date = invoice_data-invoice_date
      due_date = invoice_data-due_date
      reference_number = invoice_data-reference_number
      sales_order = invoice_data-sales_order
      delivery_number = invoice_data-delivery_number
      currency = invoice_data-currency
      payment_terms = invoice_data-payment_terms
    ).

    " Get customer data
    form_context-customer_data = lo_customer_handler->get_customer_for_form(
      customer_id = invoice_data-customer_id
      language = language
    ).

    " Get company data
    form_context-company_data = lo_company_handler->get_company_for_form(
      company_code = invoice_data-company_code
      language = language
    ).

    " Get invoice line items
    form_context-invoice_items = lo_customer_handler->get_invoice_items(
      invoice_number = invoice_data-invoice_number
    ).

    " Calculate totals
    LOOP AT form_context-invoice_items INTO DATA(ls_item).
      form_context-subtotal = form_context-subtotal + ls_item-net_amount.
      form_context-tax_amount = form_context-tax_amount + ls_item-tax_amount.
    ENDLOOP.

    form_context-total_amount = form_context-subtotal + form_context-tax_amount.

    " Set form control information
    form_context-form_language = language.
    form_context-form_variant = form_variant.
    form_context-print_date = sy-datum.
    form_context-print_time = sy-uzeit.

    " Enhance with additional business logic
    enhance_form_context( CHANGING form_context = form_context ).

    " Validate form data
    validate_form_data( form_context ).

  ENDMETHOD.

  METHOD generate_adobe_form.

    " Initialize Adobe Forms processing
    initialize_form_processing(
      form_name = form_name
      output_format = output_format
    ).

    " Set output parameters
    set_form_output_parameters(
      output_format = output_format
      copies = copies
    ).

    TRY.
        " Open form processing job
        CALL FUNCTION 'FP_JOB_OPEN'
          CHANGING
            ie_outputparams = ms_output_params
          EXCEPTIONS
            cancel          = 1
            usage_error     = 2
            system_error    = 3
            internal_error  = 4
            OTHERS          = 5.

        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE zcx_adobe_form_error
            EXPORTING textid = zcx_adobe_form_error=>form_job_open_failed.
        ENDIF.

        " Call Adobe Document Services
        call_adobe_document_services(
          EXPORTING form_context = form_context
          IMPORTING pdf_data = pdf_data
                   form_output = form_output
        ).

        " Close form processing job
        CALL FUNCTION 'FP_JOB_CLOSE'
          IMPORTING
            e_result = form_output
          EXCEPTIONS
            usage_error    = 1
            system_error   = 2
            internal_error = 3
            OTHERS         = 4.

        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE zcx_adobe_form_error
            EXPORTING textid = zcx_adobe_form_error=>form_job_close_failed.
        ENDIF.

      CATCH cx_root INTO DATA(lo_error).
        " Close job in case of error
        CALL FUNCTION 'FP_JOB_CLOSE'.

        RAISE EXCEPTION TYPE zcx_adobe_form_error
          EXPORTING
            textid = zcx_adobe_form_error=>form_generation_failed
            previous = lo_error.

    ENDTRY.

  ENDMETHOD.

  METHOD validate_form_data.

    " Validate required header fields
    IF form_context-invoice_header-invoice_number IS INITIAL.
      RAISE EXCEPTION TYPE zcx_adobe_form_error
        EXPORTING textid = zcx_adobe_form_error=>missing_invoice_number.
    ENDIF.

    IF form_context-customer_data IS INITIAL.
      RAISE EXCEPTION TYPE zcx_adobe_form_error
        EXPORTING textid = zcx_adobe_form_error=>missing_customer_data.
    ENDIF.

    IF form_context-company_data IS INITIAL.
      RAISE EXCEPTION TYPE zcx_adobe_form_error
        EXPORTING textid = zcx_adobe_form_error=>missing_company_data.
    ENDIF.

    " Validate line items
    IF lines( form_context-invoice_items ) = 0.
      RAISE EXCEPTION TYPE zcx_adobe_form_error
        EXPORTING textid = zcx_adobe_form_error=>no_invoice_items.
    ENDIF.

    " Validate calculations
    IF form_context-total_amount <= 0.
      RAISE EXCEPTION TYPE zcx_adobe_form_error
        EXPORTING textid = zcx_adobe_form_error=>invalid_total_amount.
    ENDIF.

  ENDMETHOD.

  METHOD initialize_form_processing.

    mv_form_name = form_name.

    " Get form interface
    CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
      EXPORTING
        i_name     = mv_form_name
      IMPORTING
        e_funcname = DATA(lv_function_name)
      EXCEPTIONS
        no_name    = 1
        OTHERS     = 2.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_adobe_form_error
        EXPORTING textid = zcx_adobe_form_error=>form_not_found.
    ENDIF.

  ENDMETHOD.

  METHOD set_form_output_parameters.

    " Set output parameters based on format
    CASE output_format.
      WHEN 'PDF'.
        ms_output_params = VALUE #(
          dest = 'PDF1'
          nodialog = 'X'
          getpdf = 'X'
          copies = copies
        ).

      WHEN 'PRINT'.
        ms_output_params = VALUE #(
          dest = sy-pdest
          copies = copies
          nodialog = ' '
        ).

      WHEN 'PREVIEW'.
        ms_output_params = VALUE #(
          preview = 'X'
          nodialog = ' '
        ).

    ENDCASE.

  ENDMETHOD.

  METHOD call_adobe_document_services.

    " Get form function module name
    CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
      EXPORTING
        i_name     = mv_form_name
      IMPORTING
        e_funcname = DATA(lv_fm_name).

    " Call generated form function module
    CALL FUNCTION lv_fm_name
      EXPORTING
        /1bcdwb/docparams  = VALUE sfpdocparams( langu = form_context-form_language )
        invoice_header     = form_context-invoice_header
        customer_data      = form_context-customer_data
        company_data       = form_context-company_data
        invoice_items      = form_context-invoice_items
        subtotal          = form_context-subtotal
        tax_amount        = form_context-tax_amount
        total_amount      = form_context-total_amount
      IMPORTING
        /1bcdwb/formoutput = form_output
      EXCEPTIONS
        usage_error        = 1
        system_error       = 2
        internal_error     = 3
        OTHERS            = 4.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_adobe_form_error
        EXPORTING textid = zcx_adobe_form_error=>ads_call_failed.
    ENDIF.

    " Extract PDF data
    pdf_data = form_output-pdf.

  ENDMETHOD.

  METHOD enhance_form_context.

    " Add business-specific enhancements
    DATA: lo_enhancement TYPE REF TO lcl_form_enhancement.

    CREATE OBJECT lo_enhancement.

    " Apply discount calculations
    lo_enhancement->calculate_discounts(
      CHANGING form_context = form_context
    ).

    " Add promotional messages
    lo_enhancement->add_promotional_content(
      CHANGING form_context = form_context
    ).

    " Format address data
    lo_enhancement->format_addresses(
      CHANGING form_context = form_context
    ).

  ENDMETHOD.

ENDCLASS.