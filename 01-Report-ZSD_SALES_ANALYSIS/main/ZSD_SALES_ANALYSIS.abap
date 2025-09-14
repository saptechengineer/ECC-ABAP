*&---------------------------------------------------------------------*
*& Report  ZSD_SALES_ANALYSIS
*& Description: Sales Performance Analysis Report with ALV Grid
*& Legacy ECC Pattern: Manual ALV, Performance Issues, Complex Logic
*& Technical Components: Main Program with Includes, Classes, DDIC
*&---------------------------------------------------------------------*

REPORT zsd_sales_analysis
  MESSAGE-ID zsd_msg                    " Custom message class
  LINE-COUNT 65
  LINE-SIZE 200.

" Include: Type Definitions and Global Data
INCLUDE zsd_sales_analysis_top.         " Data declarations

" Include: Selection Screen
INCLUDE zsd_sales_analysis_sel.         " Selection screen

" Include: Class Definitions
INCLUDE zsd_sales_analysis_class.       " Local class definitions

" Include: Event Blocks
INCLUDE zsd_sales_analysis_events.      " Event handling

" Include: Form Routines
INCLUDE zsd_sales_analysis_forms.       " Subroutines

*&---------------------------------------------------------------------*
*& MAIN PROCESSING
*&---------------------------------------------------------------------*
START-OF-SELECTION.
  " Create instance of sales analysis class
  DATA: lo_sales_analysis TYPE REF TO lcl_sales_analysis_processor.

  TRY.
      CREATE OBJECT lo_sales_analysis.

      " Execute main processing
      lo_sales_analysis->execute_analysis( ).

  CATCH zcx_sales_analysis_error INTO DATA(lo_exception).
    MESSAGE lo_exception->get_text( ) TYPE 'E'.

  CATCH cx_root INTO DATA(lo_root_exception).
    MESSAGE 'Unexpected error occurred during processing' TYPE 'E'.

  ENDTRY.

END-OF-SELECTION.
  " Display results
  IF lo_sales_analysis IS BOUND.
    lo_sales_analysis->display_results( ).
  ENDIF.