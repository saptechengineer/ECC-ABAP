*&---------------------------------------------------------------------*
*& DDIC Structures: ZFI_FORM_STRUCTURES
*& Description: Data structures for Adobe Forms invoice processing
*& Legacy ECC Pattern: Complex nested structures for form data binding
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Structure: ZFI_INVOICE_HEADER
*& Description: Invoice header information
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zfi_invoice_header,
         invoice_number    TYPE vbeln_vf,
         invoice_date      TYPE fkdat,
         due_date         TYPE netdt,
         baseline_date    TYPE zfbdt,
         reference_number TYPE xblnr,
         sales_order      TYPE vbeln_va,
         delivery_number  TYPE vbeln_vl,
         billing_type     TYPE fkart,
         currency         TYPE waers,
         exchange_rate    TYPE ukurs,
         payment_terms    TYPE zterm,
         payment_method   TYPE zlsch,
         billing_status   TYPE fksta,
         accounting_doc   TYPE belnr_d,
         fiscal_year      TYPE gjahr,
         posting_date     TYPE budat,
         created_by       TYPE ernam,
         created_on       TYPE erdat,
         created_at       TYPE erzet,
         changed_by       TYPE aenam,
         changed_on       TYPE aedat,
         changed_at       TYPE aezet,
       END OF zfi_invoice_header.

*&---------------------------------------------------------------------*
*& Structure: ZFI_CUSTOMER_DATA
*& Description: Customer master data for forms
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zfi_customer_data,
         customer_id       TYPE kunnr,
         customer_name     TYPE name1_gp,
         customer_name2    TYPE name2_gp,
         search_term      TYPE sort1,
         street           TYPE stras_gp,
         street2          TYPE strs2,
         city             TYPE ort01_gp,
         district         TYPE ort02_gp,
         postal_code      TYPE pstlz_gp,
         po_box          TYPE pfach,
         po_box_postal   TYPE pstl2,
         country         TYPE land1_gp,
         region          TYPE regio,
         time_zone       TYPE tzone,
         language        TYPE spras,
         telephone       TYPE telf1,
         mobile_phone    TYPE telf2,
         fax             TYPE telfx,
         email           TYPE ad_smtpadr,
         website         TYPE http_url,
         vat_number      TYPE stceg,
         tax_number      TYPE stcd1,
         industry_code   TYPE brsch,
         customer_group  TYPE kdgrp,
         account_group   TYPE ktokd,
         payment_terms   TYPE zterm,
         payment_methods TYPE dzterm,
         credit_limit    TYPE klimk,
         risk_category   TYPE ctlpc,
         price_group     TYPE konda,
         delivery_plant  TYPE werks_d,
         shipping_cond   TYPE vsbed,
         incoterms1      TYPE inco1,
         incoterms2      TYPE inco2,
       END OF zfi_customer_data.

*&---------------------------------------------------------------------*
*& Structure: ZFI_COMPANY_DATA
*& Description: Company code information for forms
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zfi_company_data,
         company_code      TYPE bukrs,
         company_name      TYPE butxt,
         company_name2     TYPE butxt,
         street           TYPE stras,
         street2          TYPE str_suppl1,
         street3          TYPE str_suppl2,
         city             TYPE ort01,
         postal_code      TYPE pstlz,
         country          TYPE land1,
         region           TYPE regio,
         telephone        TYPE telf1,
         fax              TYPE telfx,
         email            TYPE ad_smtpadr,
         website          TYPE http_url,
         tax_number       TYPE stceg,
         vat_reg_number   TYPE j_1kftbus,
         commercial_reg   TYPE hr_regno,
         court_register   TYPE hr_ort,
         legal_form       TYPE legalform,
         currency         TYPE waers,
         country_currency TYPE waers,
         language         TYPE spras,
         chart_accounts   TYPE ktopl,
         fiscal_variant   TYPE periv,
         credit_control   TYPE kkber,
         " Bank information
         bank_country     TYPE banks,
         bank_key         TYPE bankl,
         bank_account     TYPE bankn,
         account_holder   TYPE koinh,
         iban            TYPE iban,
         swift_code      TYPE swift,
         bank_name       TYPE banka,
         " Additional information
         managing_director TYPE ad_name1,
         contact_person   TYPE ad_name1,
         registration_num TYPE stcd1,
         establishment    TYPE j_1kbranch,
         logo_data       TYPE xstring,
         signature_data  TYPE xstring,
       END OF zfi_company_data.

*&---------------------------------------------------------------------*
*& Structure: ZFI_INVOICE_ITEM
*& Description: Invoice line item information
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zfi_invoice_item,
         invoice_number    TYPE vbeln_vf,
         item_number      TYPE posnr_vf,
         item_category    TYPE pstyv,
         material_number  TYPE matnr,
         material_type    TYPE mtart,
         material_group   TYPE matkl,
         description      TYPE arktx,
         long_description TYPE tdline,
         quantity         TYPE fkimg,
         base_unit       TYPE meins,
         sales_unit      TYPE vrkme,
         numerator       TYPE umrez,
         denominator     TYPE umren,
         unit_price      TYPE netwr,
         condition_unit  TYPE kpein,
         currency        TYPE waers,
         net_amount      TYPE netwr,
         gross_amount    TYPE netwr,
         tax_code        TYPE mwskz,
         tax_rate        TYPE msatz,
         tax_amount      TYPE mwsbp,
         discount_percent TYPE kbetr,
         discount_amount TYPE kwert,
         surcharge_percent TYPE aufschlag,
         surcharge_amount TYPE kwert,
         " Reference information
         sales_order     TYPE vbeln_va,
         sales_item      TYPE posnr_va,
         delivery_number TYPE vbeln_vl,
         delivery_item   TYPE posnr_vl,
         purchase_order  TYPE bstkd,
         po_item         TYPE posex,
         " Plant/Storage information
         plant           TYPE werks_d,
         storage_location TYPE lgort_d,
         batch_number    TYPE charg_d,
         serial_number   TYPE gernr,
         production_date TYPE hsdat,
         expiry_date     TYPE vfdat,
         " Additional fields
         cost_center     TYPE kostl,
         profit_center   TYPE prctr,
         wbs_element     TYPE ps_posid,
         order_number    TYPE aufnr,
         gl_account      TYPE hkont,
         business_area   TYPE gsber,
         segment         TYPE fb_segment,
       END OF zfi_invoice_item.

*&---------------------------------------------------------------------*
*& Table Types
*&---------------------------------------------------------------------*
TYPES: zfi_invoice_items_tab TYPE TABLE OF zfi_invoice_item,
       zfi_customers_tab TYPE TABLE OF zfi_customer_data,
       zfi_companies_tab TYPE TABLE OF zfi_company_data.

*&---------------------------------------------------------------------*
*& Structure: ZFI_BANK_DETAILS
*& Description: Bank account details for payment information
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zfi_bank_details,
         bank_country     TYPE banks,
         bank_key         TYPE bankl,
         bank_account     TYPE bankn,
         account_holder   TYPE koinh,
         iban            TYPE iban,
         swift_code      TYPE swift,
         bank_name       TYPE banka,
         bank_branch     TYPE brnch,
         bank_address    TYPE ad_addrnum,
         account_type    TYPE bkont,
         currency        TYPE waers,
         primary_account TYPE char1,
       END OF zfi_bank_details.

TYPES: zfi_bank_details_tab TYPE TABLE OF zfi_bank_details.

*&---------------------------------------------------------------------*
*& Structure: ZFI_FORM_CONTROL
*& Description: Form processing control parameters
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zfi_form_control,
         form_name        TYPE tdsfname,
         form_language    TYPE langu,
         form_variant     TYPE char10,
         output_device    TYPE rspopname,
         output_format    TYPE char10,
         number_of_copies TYPE i,
         print_immediately TYPE char1,
         archive_document TYPE char1,
         email_document   TYPE char1,
         email_address    TYPE ad_smtpadr,
         pdf_password     TYPE char20,
         watermark_text   TYPE string,
         draft_mode       TYPE char1,
         test_mode        TYPE char1,
         background_job   TYPE char1,
         job_name         TYPE btcjob,
         user_exit_active TYPE char1,
       END OF zfi_form_control.

*&---------------------------------------------------------------------*
*& Structure: ZFI_PROCESSING_LOG
*& Description: Form processing audit log
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zfi_processing_log,
         log_id          TYPE char32,
         invoice_number  TYPE vbeln_vf,
         form_name       TYPE tdsfname,
         processing_date TYPE dats,
         processing_time TYPE tims,
         user_id         TYPE uname,
         processing_mode TYPE char10,
         output_format   TYPE char10,
         status          TYPE char1,
         error_message   TYPE string,
         pdf_size        TYPE i,
         processing_duration TYPE i,
         email_sent      TYPE char1,
         archived        TYPE char1,
         print_status    TYPE char1,
       END OF zfi_processing_log.

TYPES: zfi_processing_logs_tab TYPE TABLE OF zfi_processing_log.

*&---------------------------------------------------------------------*
*& Domain: ZFI_FORM_STATUS
*& Description: Domain for form processing status
*&---------------------------------------------------------------------*
DOMAIN ZFI_FORM_STATUS.
  DATA_TYPE = CHAR.
  LENGTH = 1.
  DESCRIPTION = 'Form Processing Status'.

  FIXED_VALUES:
    'S' - 'Success',
    'E' - 'Error',
    'W' - 'Warning',
    'P' - 'In Progress',
    'C' - 'Cancelled'.

*&---------------------------------------------------------------------*
*& Domain: ZFI_OUTPUT_FORMAT
*& Description: Domain for form output format
*&---------------------------------------------------------------------*
DOMAIN ZFI_OUTPUT_FORMAT.
  DATA_TYPE = CHAR.
  LENGTH = 10.
  DESCRIPTION = 'Form Output Format'.

  FIXED_VALUES:
    'PDF' - 'PDF Document',
    'PRINT' - 'Print Output',
    'EMAIL' - 'Email Delivery',
    'ARCHIVE' - 'Archive Only',
    'PREVIEW' - 'Preview Only'.