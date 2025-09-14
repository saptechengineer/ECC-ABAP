*&---------------------------------------------------------------------*
*& Form Interface: ZFI_INVOICE_FORM_INTERFACE
*& Description: Adobe Forms interface definition for invoice forms
*& Legacy ECC Pattern: Complex form interface with multiple data sources
*&---------------------------------------------------------------------*

FORM_INTERFACE ZFI_INVOICE_FORM_INTERFACE.

*&---------------------------------------------------------------------*
*& IMPORT PARAMETERS
*&---------------------------------------------------------------------*
IMPORT_PARAMETERS.

  " Document parameters (standard)
  /1BCDWB/DOCPARAMS TYPE SFPDOCPARAMS.

  " Header information
  INVOICE_HEADER TYPE ZFI_INVOICE_HEADER.
  CUSTOMER_DATA TYPE ZFI_CUSTOMER_DATA.
  COMPANY_DATA TYPE ZFI_COMPANY_DATA.

  " Line item data
  INVOICE_ITEMS TYPE ZFI_INVOICE_ITEMS_TAB.

  " Financial calculations
  SUBTOTAL TYPE NETWR.
  TAX_AMOUNT TYPE MWSBP.
  TOTAL_AMOUNT TYPE NETWR.
  DISCOUNT_AMOUNT TYPE NETWR OPTIONAL.
  FREIGHT_AMOUNT TYPE NETWR OPTIONAL.

  " Additional business data
  PAYMENT_TERMS TYPE ZTERM OPTIONAL.
  INCOTERMS TYPE INCO1 OPTIONAL.
  DELIVERY_TERMS TYPE VSBED OPTIONAL.

  " Form control parameters
  FORM_VARIANT TYPE CHAR10 DEFAULT 'STANDARD'.
  PRINT_IMMEDIATELY TYPE CHAR1 DEFAULT 'X'.
  NUMBER_OF_COPIES TYPE I DEFAULT 1.

*&---------------------------------------------------------------------*
*& EXPORT PARAMETERS
*&---------------------------------------------------------------------*
EXPORT_PARAMETERS.

  " Standard form output
  /1BCDWB/FORMOUTPUT TYPE SFPJOBOUTPUT.

  " Processing results
  FORM_STATUS TYPE CHAR1.
  ERROR_MESSAGE TYPE STRING.
  PDF_SIZE TYPE I.

*&---------------------------------------------------------------------*
*& EXCEPTIONS
*&---------------------------------------------------------------------*
EXCEPTIONS.
  FORM_PROCESSING_ERROR.
  INVALID_INPUT_DATA.
  CUSTOMER_DATA_MISSING.
  COMPANY_DATA_MISSING.
  NO_INVOICE_ITEMS.
  ADS_ERROR.
  PDF_GENERATION_FAILED.

*&---------------------------------------------------------------------*
*& FORM CONTEXT STRUCTURE DEFINITIONS
*&---------------------------------------------------------------------*
FORM_CONTEXT.

  " Root node
  ROOT_NODE: INVOICE_FORM_DATA.

    " Header section
    HEADER_SECTION: INVOICE_HEADER_DATA.
      FIELDS: INVOICE_NUMBER TYPE VBELN_VF,
              INVOICE_DATE TYPE FKDAT,
              DUE_DATE TYPE NETDT,
              REFERENCE_NUMBER TYPE XBLNR,
              SALES_ORDER TYPE VBELN_VA,
              DELIVERY_NUMBER TYPE VBELN_VL,
              CURRENCY_CODE TYPE WAERS,
              EXCHANGE_RATE TYPE UKURS OPTIONAL,
              PAYMENT_METHOD TYPE ZLSCH OPTIONAL.

    " Customer section
    CUSTOMER_SECTION: CUSTOMER_INFORMATION.
      FIELDS: CUSTOMER_ID TYPE KUNNR,
              CUSTOMER_NAME TYPE NAME1_GP,
              CUSTOMER_NAME2 TYPE NAME2_GP,
              STREET TYPE STRAS_GP,
              CITY TYPE ORT01_GP,
              POSTAL_CODE TYPE PSTLZ_GP,
              COUNTRY TYPE LAND1_GP,
              REGION TYPE REGIO,
              TELEPHONE TYPE TELF1,
              FAX TYPE TELFX,
              EMAIL TYPE AD_SMTPADR,
              VAT_NUMBER TYPE STCEG,
              CUSTOMER_GROUP TYPE KDGRP.

    " Company section
    COMPANY_SECTION: COMPANY_INFORMATION.
      FIELDS: COMPANY_CODE TYPE BUKRS,
              COMPANY_NAME TYPE BUTXT,
              STREET TYPE STRAS,
              CITY TYPE ORT01,
              POSTAL_CODE TYPE PSTLZ,
              COUNTRY TYPE LAND1,
              TELEPHONE TYPE TELF1,
              FAX TYPE TELFX,
              EMAIL TYPE AD_SMTPADR,
              TAX_NUMBER TYPE STCEG,
              COMMERCIAL_REGISTER TYPE HR_REGNO,
              BANK_ACCOUNT TYPE BANKN,
              BANK_CODE TYPE BANKL,
              IBAN TYPE IBAN,
              SWIFT_CODE TYPE SWIFT.

    " Items section (table)
    ITEMS_SECTION: INVOICE_ITEMS_TABLE.
      FIELDS: ITEM_NUMBER TYPE POSNR_VF,
              MATERIAL_NUMBER TYPE MATNR,
              MATERIAL_DESCRIPTION TYPE ARKTX,
              QUANTITY TYPE FKIMG,
              UNIT_OF_MEASURE TYPE VRKME,
              UNIT_PRICE TYPE NETWR,
              NET_AMOUNT TYPE NETWR,
              TAX_CODE TYPE MWSKZ,
              TAX_RATE TYPE MSATZ,
              TAX_AMOUNT TYPE MWSBP,
              DISCOUNT_PERCENT TYPE KBETR OPTIONAL,
              DISCOUNT_AMOUNT TYPE KWERT OPTIONAL,
              PLANT TYPE WERKS_D OPTIONAL,
              STORAGE_LOCATION TYPE LGORT_D OPTIONAL,
              BATCH_NUMBER TYPE CHARG_D OPTIONAL,
              SERIAL_NUMBER TYPE GERNR OPTIONAL.

    " Totals section
    TOTALS_SECTION: CALCULATION_TOTALS.
      FIELDS: GROSS_AMOUNT TYPE NETWR,
              DISCOUNT_TOTAL TYPE KWERT,
              NET_AMOUNT TYPE NETWR,
              TAX_TOTAL TYPE MWSBP,
              FREIGHT_AMOUNT TYPE NETWR,
              TOTAL_AMOUNT TYPE NETWR,
              AMOUNT_IN_WORDS TYPE STRING.

    " Payment section
    PAYMENT_SECTION: PAYMENT_INFORMATION.
      FIELDS: PAYMENT_TERMS_CODE TYPE ZTERM,
              PAYMENT_TERMS_TEXT TYPE ZTERM_TXT,
              CASH_DISCOUNT_DAYS1 TYPE ZTAGG,
              CASH_DISCOUNT_DAYS2 TYPE ZTAG2,
              NET_PAYMENT_DAYS TYPE ZTAGN,
              CASH_DISCOUNT_PERCENT1 TYPE KSKTO,
              CASH_DISCOUNT_PERCENT2 TYPE KSKA2,
              BASELINE_DATE TYPE ZFBDT,
              BANK_DETAILS TYPE ZFI_BANK_DETAILS_TAB.

    " Additional information
    ADDITIONAL_SECTION: ADDITIONAL_INFORMATION.
      FIELDS: DELIVERY_DATE TYPE LFDAT,
              DELIVERY_NOTE TYPE LICHA,
              INCOTERMS_CODE TYPE INCO1,
              INCOTERMS_TEXT TYPE INCO2,
              SHIPPING_POINT TYPE VSTEL,
              ROUTE TYPE ROUTE,
              TRANSPORTATION_ZONE TYPE LZONE,
              SPECIAL_INSTRUCTIONS TYPE STRING OPTIONAL,
              PROMOTIONAL_MESSAGE TYPE STRING OPTIONAL,
              QR_CODE_DATA TYPE STRING OPTIONAL.

    " Form control
    CONTROL_SECTION: FORM_CONTROL_DATA.
      FIELDS: FORM_LANGUAGE TYPE LANGU,
              FORM_VARIANT TYPE CHAR10,
              PRINT_DATE TYPE DATS,
              PRINT_TIME TYPE UZEIT,
              PRINT_USER TYPE UNAME,
              PAGE_COUNT TYPE I,
              COPY_INDICATOR TYPE CHAR1,
              DRAFT_INDICATOR TYPE CHAR1 OPTIONAL.

END_FORM_CONTEXT.

*&---------------------------------------------------------------------*
*& GLOBAL FORM FIELDS (Calculated Fields)
*&---------------------------------------------------------------------*
GLOBAL_FIELDS.

  " Calculated fields available throughout the form
  CALCULATED_FIELD: TOTAL_ITEMS TYPE I
    FORMULA = COUNT(INVOICE_ITEMS).

  CALCULATED_FIELD: AVERAGE_ITEM_VALUE TYPE P DECIMALS 2
    FORMULA = TOTAL_AMOUNT / TOTAL_ITEMS.

  CALCULATED_FIELD: FORM_TITLE TYPE STRING
    FORMULA = CONCAT('INVOICE ', INVOICE_NUMBER).

  CALCULATED_FIELD: DUE_DAYS TYPE I
    FORMULA = DUE_DATE - SYSTEM_DATE.

  CALCULATED_FIELD: OVERDUE_FLAG TYPE CHAR1
    FORMULA = IF(DUE_DAYS < 0, 'X', '').

  CALCULATED_FIELD: DISCOUNT_APPLICABLE TYPE CHAR1
    FORMULA = IF(CASH_DISCOUNT_PERCENT1 > 0, 'X', '').

  " Formatted fields for display
  FORMATTED_FIELD: FORMATTED_TOTAL TYPE STRING
    FORMULA = FORMAT_CURRENCY(TOTAL_AMOUNT, CURRENCY_CODE).

  FORMATTED_FIELD: FORMATTED_DUE_DATE TYPE STRING
    FORMULA = FORMAT_DATE(DUE_DATE, FORM_LANGUAGE).

  FORMATTED_FIELD: BARCODE_DATA TYPE STRING
    FORMULA = CONCAT(COMPANY_CODE, INVOICE_NUMBER, TOTAL_AMOUNT).

END_GLOBAL_FIELDS.

*&---------------------------------------------------------------------*
*& FORM VALIDATION RULES
*&---------------------------------------------------------------------*
VALIDATION_RULES.

  " Required field validations
  VALIDATION_RULE: INVOICE_NUMBER_REQUIRED
    CONDITION = INVOICE_NUMBER IS NOT INITIAL
    ERROR_MESSAGE = 'Invoice number is mandatory'.

  VALIDATION_RULE: CUSTOMER_DATA_REQUIRED
    CONDITION = CUSTOMER_ID IS NOT INITIAL
    ERROR_MESSAGE = 'Customer information is required'.

  VALIDATION_RULE: ITEMS_REQUIRED
    CONDITION = TOTAL_ITEMS > 0
    ERROR_MESSAGE = 'At least one invoice item is required'.

  VALIDATION_RULE: AMOUNT_POSITIVE
    CONDITION = TOTAL_AMOUNT > 0
    ERROR_MESSAGE = 'Invoice total must be positive'.

  " Business validations
  VALIDATION_RULE: CURRENCY_CONSISTENCY
    CONDITION = ALL_AMOUNTS_SAME_CURRENCY
    ERROR_MESSAGE = 'All amounts must be in same currency'.

  VALIDATION_RULE: TAX_CALCULATION_CORRECT
    CONDITION = TAX_TOTAL = CALCULATED_TAX_TOTAL
    ERROR_MESSAGE = 'Tax calculation mismatch detected'.

END_VALIDATION_RULES.