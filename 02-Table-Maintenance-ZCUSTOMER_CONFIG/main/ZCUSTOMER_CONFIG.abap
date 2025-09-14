*&---------------------------------------------------------------------*
*& Table Maintenance: ZCUSTOMER_CONFIG
*& Description: Customer Configuration Master Data with SM30
*& Legacy ECC Pattern: Complex validation, custom events, authorization
*&---------------------------------------------------------------------*

" Table Definition: ZCUSTOMER_CONFIG
" Delivery Class: C (Customizing table, cross-client)
" Table Maintenance: Allowed with SM30
" Data Browser/Table View Maintenance: Display/Maintenance Allowed

" Table Structure Definition
" This represents the DDIC table structure that would be created in SE11

" Fields:
" CLIENT (MANDT) - Client
" CONFIG_ID (CHAR20) - Configuration ID (Key)
" CUSTOMER_TYPE (CHAR10) - Customer Type
" REGION (CHAR10) - Geographic Region
" PRICE_GROUP (CHAR5) - Pricing Group
" DISCOUNT_PERCENT (DEC3.2) - Discount Percentage
" CREDIT_LIMIT (CURR15.2) - Credit Limit
" CURRENCY (CUKY5) - Currency Key
" PAYMENT_TERMS (CHAR4) - Payment Terms
" SALES_ORG (CHAR4) - Sales Organization
" DISTR_CHANNEL (CHAR2) - Distribution Channel
" DIVISION (CHAR2) - Division
" ACTIVE_FLAG (CHAR1) - Active Flag
" VALID_FROM (DATS) - Valid From Date
" VALID_TO (DATS) - Valid To Date
" CREATED_BY (CHAR12) - Created By
" CREATED_ON (DATS) - Created On
" CHANGED_BY (CHAR12) - Changed By
" CHANGED_ON (DATS) - Changed On
" CHANGED_TIME (TIMS) - Changed Time

" Table Maintenance Generator Settings:
" Authorization Group: &NC&
" Function Group: ZFG_CUSTOMER_CONFIG
" Maintenance Type: Two-step (Overview and Detail screen)
" Screen Numbers: Overview: 0100, Detail: 0200

" Include Programs for Table Maintenance:
" - LZFG_CUSTOMER_CONFIGT00 (Dialog modules)
" - LZFG_CUSTOMER_CONFIGI01 (PAI modules)
" - LZFG_CUSTOMER_CONFIGO01 (PBO modules)
" - LZFG_CUSTOMER_CONFIGF01 (Form routines)

*&---------------------------------------------------------------------*
*& This file represents the main table structure and maintenance
*& configuration. The actual table maintenance code is generated
*& automatically by Table Maintenance Generator but can be enhanced
*& with custom validation and processing logic.
*&---------------------------------------------------------------------*