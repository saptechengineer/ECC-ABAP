*&---------------------------------------------------------------------*
*& Program: ZFI_INVOICE_UPLOAD
*& Description: File Interface for Invoice Upload with BAPI Integration
*& Legacy ECC Pattern: Complex file processing, BAPI calls, error handling
*&---------------------------------------------------------------------*

REPORT zfi_invoice_upload
  MESSAGE-ID zfi_msg
  LINE-COUNT 65
  LINE-SIZE 200.

" Include: Type definitions and data declarations
INCLUDE zfi_invoice_upload_top.

" Include: Selection screen
INCLUDE zfi_invoice_upload_sel.

" Include: Class definitions for file processing
INCLUDE zfi_invoice_upload_class.

" Include: Form routines
INCLUDE zfi_invoice_upload_forms.

*&---------------------------------------------------------------------*
*& MAIN PROCESSING
*&---------------------------------------------------------------------*
START-OF-SELECTION.

  DATA: lo_file_processor TYPE REF TO lcl_file_processor,
        lo_bapi_wrapper   TYPE REF TO lcl_bapi_wrapper,
        lo_error_handler  TYPE REF TO lcl_error_handler.

  TRY.
      " Initialize components
      CREATE OBJECT: lo_file_processor,
                     lo_bapi_wrapper,
                     lo_error_handler.

      " Set file processing parameters
      lo_file_processor->set_file_path( p_file ).
      lo_file_processor->set_delimiter( p_delim ).
      lo_file_processor->set_encoding( p_encod ).

      " Process file upload
      lo_file_processor->read_and_validate_file( ).

      " Get processed data
      DATA(lt_invoice_data) = lo_file_processor->get_invoice_data( ).

      " Process invoices via BAPI
      lo_bapi_wrapper->process_invoice_documents(
        EXPORTING
          it_invoice_data = lt_invoice_data
          iv_test_mode    = p_test
          iv_commit_work  = p_commit
        IMPORTING
          et_results      = DATA(lt_results)
          et_messages     = DATA(lt_messages)
      ).

      " Display results
      PERFORM display_processing_results
        USING lt_results
              lt_messages.

  CATCH zcx_file_processing_error INTO DATA(lo_file_error).
    lo_error_handler->handle_file_error( lo_file_error ).

  CATCH zcx_bapi_processing_error INTO DATA(lo_bapi_error).
    lo_error_handler->handle_bapi_error( lo_bapi_error ).

  CATCH cx_root INTO DATA(lo_root_error).
    lo_error_handler->handle_general_error( lo_root_error ).

  ENDTRY.

END-OF-SELECTION.
  " Generate processing log
  PERFORM generate_processing_log.