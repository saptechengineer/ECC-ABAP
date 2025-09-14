*&---------------------------------------------------------------------*
*& Program: ZFI_INVOICE_PRINT_PROGRAM
*& Description: Print program for Adobe Forms invoice generation
*& Legacy ECC Pattern: Complex form printing with Adobe Forms integration
*&---------------------------------------------------------------------*

REPORT zfi_invoice_print_program
  MESSAGE-ID zfi_form_msg
  LINE-COUNT 65
  LINE-SIZE 200.

" Include: Type definitions and data declarations
INCLUDE zfi_invoice_print_top.

" Include: Selection screen
INCLUDE zfi_invoice_print_sel.

" Include: Class definitions for form processing
INCLUDE zfi_invoice_print_classes.

*&---------------------------------------------------------------------*
*& MAIN PROCESSING
*&---------------------------------------------------------------------*
START-OF-SELECTION.

  DATA: lo_form_processor TYPE REF TO lcl_adobe_form_processor,
        lo_data_provider  TYPE REF TO lcl_invoice_data_provider,
        lo_output_handler TYPE REF TO lcl_output_handler.

  TRY.
      " Initialize components
      CREATE OBJECT: lo_form_processor,
                     lo_data_provider,
                     lo_output_handler.

      " Process invoice selection
      PERFORM process_invoice_selection
        USING p_bukrs    " Company Code
              p_vbeln    " Sales Order
              p_fkdat    " Billing Date
              p_kunag.   " Customer

      " Get invoice data
      DATA(lt_invoice_data) = lo_data_provider->get_invoice_data(
        company_code = p_bukrs
        customer = p_kunag
        billing_date_from = p_fkdat
        billing_date_to = p_fkdat_to
        sales_order = p_vbeln
      ).

      " Check if data found
      IF lines( lt_invoice_data ) = 0.
        MESSAGE i001(zfi_form_msg) WITH 'No invoice data found for selection'.
        RETURN.
      ENDIF.

      " Process each invoice
      LOOP AT lt_invoice_data INTO DATA(ls_invoice_data).

        " Build form context
        DATA(ls_form_context) = lo_form_processor->build_form_context(
          invoice_data = ls_invoice_data
          form_variant = p_formvar
          language = sy-langu
        ).

        " Generate Adobe Form
        lo_form_processor->generate_adobe_form(
          EXPORTING
            form_name = 'ZSF_INVOICE_FORM'
            form_context = ls_form_context
            output_format = p_format  " PDF, PRINT, EMAIL
            copies = p_copies
          IMPORTING
            pdf_data = DATA(lv_pdf_data)
            form_output = DATA(ls_form_output)
        ).

        " Handle output based on selection
        CASE p_output.
          WHEN 'PRINT'.
            lo_output_handler->print_form(
              pdf_data = lv_pdf_data
              printer = p_printer
              copies = p_copies
            ).

          WHEN 'EMAIL'.
            lo_output_handler->email_form(
              pdf_data = lv_pdf_data
              recipient = ls_invoice_data-customer_email
              invoice_number = ls_invoice_data-invoice_number
              subject_template = 'INVOICE_EMAIL_TEMPLATE'
            ).

          WHEN 'ARCHIVE'.
            lo_output_handler->archive_form(
              pdf_data = lv_pdf_data
              invoice_number = ls_invoice_data-invoice_number
              company_code = ls_invoice_data-company_code
            ).

          WHEN 'PREVIEW'.
            lo_output_handler->preview_form(
              pdf_data = lv_pdf_data
            ).

        ENDCASE.

        " Log processing
        PERFORM log_form_processing
          USING ls_invoice_data-invoice_number
                p_output
                'SUCCESS'.

      ENDLOOP.

      " Display processing summary
      MESSAGE s002(zfi_form_msg) WITH lines( lt_invoice_data ) 'invoices processed successfully'.

  CATCH zcx_adobe_form_error INTO DATA(lo_form_error).
    MESSAGE e003(zfi_form_msg) WITH lo_form_error->get_text( ).
    PERFORM log_form_processing
      USING 'ERROR'
            p_output
            lo_form_error->get_text( ).

  CATCH zcx_data_provider_error INTO DATA(lo_data_error).
    MESSAGE e004(zfi_form_msg) WITH lo_data_error->get_text( ).

  CATCH cx_root INTO DATA(lo_root_error).
    MESSAGE e005(zfi_form_msg) WITH lo_root_error->get_text( ).

  ENDTRY.

END-OF-SELECTION.
  " Generate processing log report
  PERFORM generate_processing_log.