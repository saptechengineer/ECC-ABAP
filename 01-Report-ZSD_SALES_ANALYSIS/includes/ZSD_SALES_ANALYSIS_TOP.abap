*&---------------------------------------------------------------------*
*&  Include           ZSD_SALES_ANALYSIS_TOP
*&  Description:      Type definitions and global data declarations
*&---------------------------------------------------------------------*

" Standard Tables
TABLES: vbak,    " Sales Document: Header Data
        vbap,    " Sales Document: Item Data
        kna1,    " Customer Master (General Section)
        mara,    " General Material Data
        t001w,   " Plants/Branches
        tvko.    " Sales Organization

" Type Definitions using DDIC structures
TYPES: BEGIN OF ty_sales_data,
         client       TYPE sy-mandt,
         vbeln        TYPE vbak-vbeln,
         audat        TYPE vbak-audat,
         erdat        TYPE vbak-erdat,
         erzet        TYPE vbak-erzet,
         kunnr        TYPE vbak-kunnr,
         name1        TYPE kna1-name1,
         vkorg        TYPE vbak-vkorg,
         vtweg        TYPE vbak-vtweg,
         spart        TYPE vbak-spart,
         posnr        TYPE vbap-posnr,
         matnr        TYPE vbap-matnr,
         maktx        TYPE makt-maktx,
         werks        TYPE vbap-werks,
         kwmeng       TYPE vbap-kwmeng,
         netwr        TYPE vbap-netwr,
         waerk        TYPE vbak-waerk,
         status       TYPE zsd_sales_status,     " Custom domain
         region       TYPE zsd_sales_region,     " Custom domain
         profit_margin TYPE zsd_profit_margin,   " Custom data element
         sales_trend   TYPE zsd_sales_trend,     " Custom domain
         risk_category TYPE zsd_risk_category,   " Custom domain
         last_updated  TYPE timestampl,
       END OF ty_sales_data.

" Internal table types
TYPES: tt_sales_data TYPE TABLE OF ty_sales_data,
       ty_sales_range TYPE RANGE OF vbak-vbeln.

" Structure for aggregated data
TYPES: BEGIN OF ty_summary_data,
         region        TYPE zsd_sales_region,
         total_orders  TYPE i,
         total_value   TYPE p DECIMALS 2,
         avg_margin    TYPE p DECIMALS 2,
         high_risk_cnt TYPE i,
       END OF ty_summary_data.

TYPES: tt_summary_data TYPE TABLE OF ty_summary_data.

" ALV-specific types
TYPES: tt_fieldcat TYPE slis_t_fieldcat_alv,
       ty_layout   TYPE slis_layout_alv,
       tt_events   TYPE slis_t_event.

" Global Data Objects
DATA: gt_sales_data   TYPE tt_sales_data,
      gs_sales_data   TYPE ty_sales_data,
      gt_summary_data TYPE tt_summary_data,
      gt_fieldcat     TYPE tt_fieldcat,
      gs_layout       TYPE ty_layout,
      gt_events       TYPE tt_events,
      gs_variant      TYPE disvariant.

" Global Variables
DATA: gv_processed_records TYPE i,
      gv_total_value      TYPE p DECIMALS 2,
      gv_processing_time  TYPE i.

" Constants
CONSTANTS: c_x              TYPE c LENGTH 1 VALUE 'X',
           c_separator      TYPE c LENGTH 1 VALUE '|',
           c_high_value_threshold TYPE p DECIMALS 2 VALUE '10000.00',
           c_medium_value_threshold TYPE p DECIMALS 2 VALUE '5000.00',
           c_default_margin TYPE p DECIMALS 2 VALUE '0.15',
           c_max_records    TYPE i VALUE 50000.

" Performance monitoring
DATA: gv_start_time TYPE timestampl,
      gv_end_time   TYPE timestampl.

" Authorization check data
DATA: gv_sales_org_auth TYPE vbak-vkorg.

" Error handling
DATA: go_error_handler TYPE REF TO zcx_sales_analysis_error.