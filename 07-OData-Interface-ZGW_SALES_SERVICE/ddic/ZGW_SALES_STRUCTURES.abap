*&---------------------------------------------------------------------*
*& DDIC Structures: ZGW_SALES_STRUCTURES
*& Description: Data structures for OData Sales service
*& Legacy ECC Pattern: Gateway service data type definitions
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Structure: ZGW_SALES_ORDER
*& Description: Sales order data structure for OData service
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_sales_order,
         client              TYPE mandt,
         sales_order_id      TYPE string,
         sales_order_number  TYPE vbeln_va,
         customer_name       TYPE string,
         customer_id         TYPE kunnr,
         sales_organization  TYPE vkorg,
         distribution_channel TYPE vtweg,
         division           TYPE spart,
         sales_order_type    TYPE auart,
         creation_date       TYPE erdat,
         creation_time       TYPE erzet,
         valid_from         TYPE dats,
         valid_to           TYPE dats,
         net_amount         TYPE netwr,
         currency           TYPE waers,
         overall_status     TYPE gbstk,
         delivery_status    TYPE lfstk,
         billing_status     TYPE fkstv,
         reference_document TYPE vgbel,
         purchase_order_number TYPE bstkd,
         purchase_order_date TYPE bstdk,
         requested_delivery_date TYPE dats,
         shipping_condition  TYPE vsbed,
         payment_terms      TYPE zterm,
         incoterms1         TYPE inco1,
         incoterms2         TYPE inco2,
         total_weight       TYPE brgew,
         weight_unit        TYPE gewei,
         total_volume       TYPE volum,
         volume_unit        TYPE voleh,
         last_changed_date  TYPE aedat,
         last_changed_time  TYPE aezet,
         last_changed_by    TYPE aenam,
         " Text fields for OData response
         sales_organization_text TYPE vtext,
         distribution_channel_text TYPE vtext,
         division_text      TYPE vtext,
         sales_order_type_text TYPE bezei,
         overall_status_text TYPE string,
         delivery_status_text TYPE string,
         billing_status_text TYPE string,
       END OF zgw_sales_order.

*&---------------------------------------------------------------------*
*& Structure: ZGW_SALES_ORDER_ITEM
*& Description: Sales order item data structure for OData service
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_sales_order_item,
         client             TYPE mandt,
         sales_order_id     TYPE string,
         item_number        TYPE posnr_va,
         item_category      TYPE pstyv,
         material           TYPE matnr,
         material_type      TYPE mtart,
         material_description TYPE arktx,
         plant              TYPE werks_d,
         storage_location   TYPE lgort_d,
         quantity           TYPE kwmeng,
         sales_unit         TYPE vrkme,
         net_amount         TYPE netwr,
         currency           TYPE waers,
         unit_price         TYPE netpr,
         condition_unit     TYPE kpein,
         material_group     TYPE matkl,
         item_weight        TYPE ntgew,
         weight_unit        TYPE gewei,
         item_volume        TYPE volum,
         volume_unit        TYPE voleh,
         delivery_date      TYPE edatu,
         shipping_point     TYPE vstel,
         route              TYPE route,
         item_status        TYPE absta,
         delivery_status    TYPE lfsta,
         reason_for_rejection TYPE abgru,
         batch              TYPE charg_d,
         serial_number      TYPE gernr,
         configuration_key  TYPE cukey,
         higher_level_item  TYPE uevon,
         business_area      TYPE gsber,
         profit_center      TYPE prctr,
         cost_center        TYPE kostl,
         wbs_element        TYPE ps_posid,
         order_number       TYPE aufnr,
         item_text          TYPE string,
         " Text fields
         item_category_text TYPE bezei20,
         material_text      TYPE maktx,
         item_status_text   TYPE string,
         delivery_status_text TYPE string,
       END OF zgw_sales_order_item.

*&---------------------------------------------------------------------*
*& Structure: ZGW_CUSTOMER
*& Description: Customer data structure for OData service
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_customer,
         client             TYPE mandt,
         customer_id        TYPE kunnr,
         customer_name      TYPE name1_gp,
         customer_name2     TYPE name2_gp,
         search_term        TYPE sort1,
         account_group      TYPE ktokd,
         customer_group     TYPE kdgrp,
         street             TYPE stras_gp,
         city               TYPE ort01_gp,
         postal_code        TYPE pstlz_gp,
         country            TYPE land1_gp,
         region             TYPE regio,
         telephone_number   TYPE telf1,
         fax_number         TYPE telfx,
         email_address      TYPE ad_smtpadr,
         website            TYPE http_url,
         currency           TYPE waers,
         payment_terms      TYPE zterm,
         credit_limit       TYPE klimk,
         tax_number         TYPE stcd1,
         vat_number         TYPE stceg,
         industry_sector    TYPE brsch,
         risk_category      TYPE ctlpc,
         price_group        TYPE konda,
         customer_status    TYPE cassd,
         creation_date      TYPE erdat,
         created_by         TYPE ernam,
         last_change_date   TYPE aedat,
         last_changed_by    TYPE aenam,
         deletion_flag      TYPE loevm,
         blocking_flag      TYPE sperr,
         " Text fields
         account_group_text TYPE txt30,
         customer_group_text TYPE ktext,
         country_text       TYPE landx,
         industry_text      TYPE brtxt,
       END OF zgw_customer.

*&---------------------------------------------------------------------*
*& Table Types
*&---------------------------------------------------------------------*
TYPES: zgw_sales_orders_tab TYPE TABLE OF zgw_sales_order,
       zgw_sales_order_items_tab TYPE TABLE OF zgw_sales_order_item,
       zgw_customers_tab TYPE TABLE OF zgw_customer.

*&---------------------------------------------------------------------*
*& Structure: ZGW_ODATA_FILTER
*& Description: Filter criteria structure for OData queries
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_odata_filter,
         property       TYPE string,
         operator       TYPE string,
         value_low      TYPE string,
         value_high     TYPE string OPTIONAL,
         logical_op     TYPE string OPTIONAL,  " AND, OR
       END OF zgw_odata_filter.

TYPES: zgw_odata_filters_tab TYPE TABLE OF zgw_odata_filter.

*&---------------------------------------------------------------------*
*& Structure: ZGW_SELECTION_CRITERIA
*& Description: Selection criteria for data retrieval
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_selection_criteria,
         sales_org_range    TYPE RANGE OF vkorg,
         customer_range     TYPE RANGE OF kunnr,
         material_range     TYPE RANGE OF matnr,
         date_from          TYPE dats,
         date_to            TYPE dats,
         order_type_range   TYPE RANGE OF auart,
         status_range       TYPE RANGE OF gbstk,
         top_records        TYPE i,
         skip_records       TYPE i,
         search_string      TYPE string,
         expand_options     TYPE TABLE OF string,
         select_options     TYPE TABLE OF string,
       END OF zgw_selection_criteria.

*&---------------------------------------------------------------------*
*& Structure: ZGW_DEEP_ENTITY
*& Description: Deep entity structure for create operations
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_deep_sales_order,
         header            TYPE zgw_sales_order,
         items             TYPE zgw_sales_order_items_tab,
         customer          TYPE zgw_customer,
       END OF zgw_deep_sales_order.

*&---------------------------------------------------------------------*
*& Structure: ZGW_BATCH_REQUEST
*& Description: Batch request structure for OData operations
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_batch_request,
         request_id        TYPE string,
         operation_type    TYPE string,  " CREATE, UPDATE, DELETE
         entity_set        TYPE string,
         entity_key        TYPE string,
         entity_data       TYPE string,  " JSON payload
         content_id        TYPE string,
         change_set_id     TYPE string,
       END OF zgw_batch_request.

TYPES: zgw_batch_requests_tab TYPE TABLE OF zgw_batch_request.

*&---------------------------------------------------------------------*
*& Structure: ZGW_ERROR_DETAILS
*& Description: Error details structure for OData error responses
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_error_details,
         error_code        TYPE string,
         error_message     TYPE string,
         error_severity    TYPE string,
         error_target      TYPE string,
         error_details     TYPE string,
         inner_error       TYPE string,
       END OF zgw_error_details.

*&---------------------------------------------------------------------*
*& Structure: ZGW_QUERY_OPTIONS
*& Description: OData query options structure
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_query_options,
         filter_string     TYPE string,
         orderby_string    TYPE string,
         select_string     TYPE string,
         expand_string     TYPE string,
         top_value         TYPE i,
         skip_value        TYPE i,
         inlinecount       TYPE abap_bool,
         search_string     TYPE string,
         custom_params     TYPE tihttpnvp,
       END OF zgw_query_options.

*&---------------------------------------------------------------------*
*& Structure: ZGW_NAVIGATION_PROPERTY
*& Description: Navigation property definition
*&---------------------------------------------------------------------*
TYPES: BEGIN OF zgw_navigation_property,
         source_entity     TYPE string,
         target_entity     TYPE string,
         association_name  TYPE string,
         multiplicity      TYPE string,
         foreign_key       TYPE string,
       END OF zgw_navigation_property.

TYPES: zgw_navigation_properties_tab TYPE TABLE OF zgw_navigation_property.

*&---------------------------------------------------------------------*
*& Domains and Data Elements
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Domain: ZGW_ENTITY_OPERATION
*& Description: Domain for OData entity operations
*&---------------------------------------------------------------------*
DOMAIN ZGW_ENTITY_OPERATION.
  DATA_TYPE = CHAR.
  LENGTH = 10.
  DESCRIPTION = 'OData Entity Operation'.

  FIXED_VALUES:
    'CREATE' - 'Create Entity',
    'READ' - 'Read Entity',
    'UPDATE' - 'Update Entity',
    'DELETE' - 'Delete Entity',
    'QUERY' - 'Query EntitySet',
    'FUNCTION' - 'Function Import'.

*&---------------------------------------------------------------------*
*& Domain: ZGW_HTTP_STATUS
*& Description: Domain for HTTP status codes
*&---------------------------------------------------------------------*
DOMAIN ZGW_HTTP_STATUS.
  DATA_TYPE = NUMC.
  LENGTH = 3.
  DESCRIPTION = 'HTTP Status Code'.

  FIXED_VALUES:
    '200' - 'OK',
    '201' - 'Created',
    '204' - 'No Content',
    '400' - 'Bad Request',
    '401' - 'Unauthorized',
    '403' - 'Forbidden',
    '404' - 'Not Found',
    '500' - 'Internal Server Error'.

*&---------------------------------------------------------------------*
*& Data Element: ZGW_SALES_ORDER_ID
*& Description: Sales order identifier for OData
*&---------------------------------------------------------------------*
DATA_ELEMENT ZGW_SALES_ORDER_ID.
  DOMAIN = STRING.
  SHORT_DESCRIPTION = 'Sales Order ID'.
  MEDIUM_DESCRIPTION = 'Sales Order Identifier'.
  LONG_DESCRIPTION = 'Unique identifier for sales order in OData service'.
  HEADING = 'Sales Order ID'.

*&---------------------------------------------------------------------*
*& Data Element: ZGW_ENTITY_SET_NAME
*& Description: OData entity set name
*&---------------------------------------------------------------------*
DATA_ELEMENT ZGW_ENTITY_SET_NAME.
  DOMAIN = CHAR30.
  SHORT_DESCRIPTION = 'Entity Set'.
  MEDIUM_DESCRIPTION = 'OData Entity Set Name'.
  LONG_DESCRIPTION = 'Name of the OData entity set'.
  HEADING = 'Entity Set'.