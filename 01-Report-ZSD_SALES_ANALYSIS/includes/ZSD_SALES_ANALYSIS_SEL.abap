*&---------------------------------------------------------------------*
*&  Include           ZSD_SALES_ANALYSIS_SEL
*&  Description:      Selection screen definition
*&---------------------------------------------------------------------*

" Selection Screen Block 1: Main Selection Criteria
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
  SELECT-OPTIONS: s_vkorg FOR vbak-vkorg OBLIGATORY
                    DEFAULT '1000' MEMORY ID vko,
                  s_vtweg FOR vbak-vtweg
                    DEFAULT '10' MEMORY ID vtw,
                  s_spart FOR vbak-spart
                    DEFAULT '00' MEMORY ID spa,
                  s_audat FOR vbak-audat OBLIGATORY
                    DEFAULT sy-datum,
                  s_kunnr FOR vbak-kunnr MEMORY ID kun,
                  s_matnr FOR vbap-matnr,
                  s_werks FOR vbap-werks MEMORY ID wrk.
SELECTION-SCREEN END OF BLOCK b1.

" Selection Screen Block 2: Additional Filters
SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE text-002.
  SELECT-OPTIONS: s_netwr FOR vbap-netwr,
                  s_waerk FOR vbak-waerk DEFAULT 'USD',
                  s_status FOR gs_sales_data-status,
                  s_region FOR gs_sales_data-region.
SELECTION-SCREEN END OF BLOCK b2.

" Selection Screen Block 3: Processing Options
SELECTION-SCREEN BEGIN OF BLOCK b3 WITH FRAME TITLE text-003.
  PARAMETERS: p_layout  TYPE slis_vari DEFAULT '/DEFAULT',
              p_summ    AS CHECKBOX DEFAULT c_x,
              p_detail  AS CHECKBOX DEFAULT c_x,
              p_perf    AS CHECKBOX,
              p_export  AS CHECKBOX,
              p_max     TYPE i DEFAULT 10000.

  " Radio buttons for output format
  SELECTION-SCREEN BEGIN OF LINE.
    SELECTION-SCREEN COMMENT 1(20) text-010.
    PARAMETERS: p_alv  RADIOBUTTON GROUP rg1 DEFAULT c_x,
                p_list RADIOBUTTON GROUP rg1,
                p_excel RADIOBUTTON GROUP rg1.
  SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN END OF BLOCK b3.

" Selection Screen Block 4: Authorization and Debugging
SELECTION-SCREEN BEGIN OF BLOCK b4 WITH FRAME TITLE text-004.
  PARAMETERS: p_auth   AS CHECKBOX DEFAULT c_x,
              p_debug  AS CHECKBOX,
              p_trace  AS CHECKBOX,
              p_log    AS CHECKBOX DEFAULT c_x.
SELECTION-SCREEN END OF BLOCK b4.