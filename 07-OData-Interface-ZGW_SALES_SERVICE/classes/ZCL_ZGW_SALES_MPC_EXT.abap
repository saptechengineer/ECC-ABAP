*&---------------------------------------------------------------------*
*& Class: ZCL_ZGW_SALES_MPC_EXT
*& Description: Model Provider Class Extension for Sales OData Service
*& Legacy ECC Pattern: Gateway service model with complex entity relationships
*&---------------------------------------------------------------------*

CLASS zcl_zgw_sales_mpc_ext DEFINITION
  PUBLIC
  INHERITING FROM zcl_zgw_sales_mpc
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    " Type definitions for OData entities
    TYPES: BEGIN OF ts_salesorder,
             salesorderid TYPE string,
             salesordernumber TYPE vbeln_va,
             customername TYPE string,
             customerid TYPE kunnr,
             salesorganization TYPE vkorg,
             distributionchannel TYPE vtweg,
             division TYPE spart,
             salesordertype TYPE auart,
             creationdate TYPE erdat,
             creationtime TYPE erzet,
             validfrom TYPE dats,
             validto TYPE dats,
             netamount TYPE netwr,
             currency TYPE waers,
             overallstatus TYPE gbstk,
             deliverystatus TYPE lfstk,
             billingstatus TYPE fkstv,
             referencedocument TYPE vgbel,
             purchaseordernumber TYPE bstkd,
             purchaseorderdate TYPE bstdk,
             requesteddeliverydate TYPE dats,
             shippingcondition TYPE vsbed,
             paymentterms TYPE zterm,
             incoterms1 TYPE inco1,
             incoterms2 TYPE inco2,
             totalweight TYPE brgew,
             weightunit TYPE gewei,
             totalvolume TYPE volum,
             volumeunit TYPE voleh,
             lastchangeddate TYPE aedat,
             lastchangedtime TYPE aezet,
             lastchangedby TYPE aenam,
             salesorganizationtext TYPE vtext,
             distributionchanneltext TYPE vtext,
             divisiontext TYPE vtext,
             salesordertypetext TYPE bezei,
             overallstatustext TYPE string,
             deliverystatustext TYPE string,
             billingstatustext TYPE string,
           END OF ts_salesorder.

    TYPES: tt_salesorder TYPE TABLE OF ts_salesorder.

    TYPES: BEGIN OF ts_salesorderitem,
             salesorderid TYPE string,
             itemnumber TYPE posnr_va,
             itemcategory TYPE pstyv,
             material TYPE matnr,
             materialtype TYPE mtart,
             materialdescription TYPE arktx,
             plant TYPE werks_d,
             storagelocation TYPE lgort_d,
             quantity TYPE kwmeng,
             salesunit TYPE vrkme,
             netamount TYPE netwr,
             currency TYPE waers,
             unitprice TYPE netpr,
             conditionunit TYPE kpein,
             materialgroup TYPE matkl,
             itemweight TYPE ntgew,
             weightunit TYPE gewei,
             itemvolume TYPE volum,
             volumeunit TYPE voleh,
             deliverydate TYPE edatu,
             shippingpoint TYPE vstel,
             route TYPE route,
             itemstatus TYPE absta,
             deliverystatus TYPE lfsta,
             reasonforrejection TYPE abgru,
             batch TYPE charg_d,
             serialnumber TYPE gernr,
             configurationkey TYPE cukey,
             highlevelitem TYPE uevon,
             businessarea TYPE gsber,
             profitcenter TYPE prctr,
             costcenter TYPE kostl,
             wbselement TYPE ps_posid,
             ordernumber TYPE aufnr,
             itemtext TYPE string,
             itemcategorytext TYPE bezei20,
             materialtext TYPE maktx,
             itemstatustext TYPE string,
             deliverystatustext TYPE string,
           END OF ts_salesorderitem.

    TYPES: tt_salesorderitem TYPE TABLE OF ts_salesorderitem.

    TYPES: BEGIN OF ts_customer,
             customerid TYPE kunnr,
             customername TYPE name1_gp,
             customername2 TYPE name2_gp,
             searchterm TYPE sort1,
             accountgroup TYPE ktokd,
             customergroup TYPE kdgrp,
             street TYPE stras_gp,
             city TYPE ort01_gp,
             postalcode TYPE pstlz_gp,
             country TYPE land1_gp,
             region TYPE regio,
             telephonenumber TYPE telf1,
             faxnumber TYPE telfx,
             emailaddress TYPE ad_smtpadr,
             website TYPE http_url,
             currency TYPE waers,
             paymentterms TYPE zterm,
             creditlimit TYPE klimk,
             taxnumber TYPE stcd1,
             vatnumber TYPE stceg,
             industrysector TYPE brsch,
             riskcategory TYPE ctlpc,
             pricegroup TYPE konda,
             customerstatus TYPE cassd,
             creationdate TYPE erdat,
             createdby TYPE ernam,
             lastchangedate TYPE aedat,
             lastchangedby TYPE aenam,
             deletionflag TYPE loevm,
             blockingflag TYPE sperr,
             accountgrouptext TYPE txt30,
             customergrouptext TYPE ktext,
             countrytext TYPE landx,
             industrytext TYPE brtxt,
           END OF ts_customer.

    TYPES: tt_customer TYPE TABLE OF ts_customer.

    " Redefined methods from base class
    METHODS: define_model REDEFINITION.

  PRIVATE SECTION.
    METHODS: define_salesorder_entity
               IMPORTING io_model TYPE REF TO /iwbep/cl_mgw_med_model,

             define_salesorderitem_entity
               IMPORTING io_model TYPE REF TO /iwbep/cl_mgw_med_model,

             define_customer_entity
               IMPORTING io_model TYPE REF TO /iwbep/cl_mgw_med_model,

             define_associations
               IMPORTING io_model TYPE REF TO /iwbep/cl_mgw_med_model,

             define_entity_sets
               IMPORTING io_model TYPE REF TO /iwbep/cl_mgw_med_model,

             define_function_imports
               IMPORTING io_model TYPE REF TO /iwbep/cl_mgw_med_model.

ENDCLASS.

CLASS zcl_zgw_sales_mpc_ext IMPLEMENTATION.

  METHOD define_model.

    " Call parent method
    super->define_model( ).

    " Get model reference
    DATA(lo_model) = model.

    " Define entities
    define_salesorder_entity( lo_model ).
    define_salesorderitem_entity( lo_model ).
    define_customer_entity( lo_model ).

    " Define associations between entities
    define_associations( lo_model ).

    " Define entity sets
    define_entity_sets( lo_model ).

    " Define function imports
    define_function_imports( lo_model ).

  ENDMETHOD.

  METHOD define_salesorder_entity.

    " Define SalesOrder entity type
    DATA(lo_entity) = io_model->create_entity_type_by_annotation(
      iv_entity_type_name = 'SalesOrder'
      iv_exposure_namespace = gc_service_namespace
    ).

    " Define properties with detailed annotations
    lo_entity->create_property(
      iv_property_name = 'SalesOrderId'
      iv_abap_field_name = 'SALESORDERID'
    )->set_is_key( ).

    lo_entity->create_property(
      iv_property_name = 'SalesOrderNumber'
      iv_abap_field_name = 'SALESORDERNUMBER'
    )->set_label_text( 'Sales Order Number' ).

    lo_entity->create_property(
      iv_property_name = 'CustomerName'
      iv_abap_field_name = 'CUSTOMERNAME'
    )->set_label_text( 'Customer Name' ).

    lo_entity->create_property(
      iv_property_name = 'CustomerId'
      iv_abap_field_name = 'CUSTOMERID'
    )->set_label_text( 'Customer ID' ).

    lo_entity->create_property(
      iv_property_name = 'SalesOrganization'
      iv_abap_field_name = 'SALESORGANIZATION'
    )->set_label_text( 'Sales Organization' ).

    lo_entity->create_property(
      iv_property_name = 'DistributionChannel'
      iv_abap_field_name = 'DISTRIBUTIONCHANNEL'
    )->set_label_text( 'Distribution Channel' ).

    lo_entity->create_property(
      iv_property_name = 'Division'
      iv_abap_field_name = 'DIVISION'
    )->set_label_text( 'Division' ).

    lo_entity->create_property(
      iv_property_name = 'SalesOrderType'
      iv_abap_field_name = 'SALESORDERTYPE'
    )->set_label_text( 'Sales Order Type' ).

    lo_entity->create_property(
      iv_property_name = 'CreationDate'
      iv_abap_field_name = 'CREATIONDATE'
    )->set_label_text( 'Creation Date' )
    ->set_type_edm_date_time( ).

    lo_entity->create_property(
      iv_property_name = 'NetAmount'
      iv_abap_field_name = 'NETAMOUNT'
    )->set_label_text( 'Net Amount' )
    ->set_type_edm_decimal( )
    ->set_precision( 15 )
    ->set_scale( 2 ).

    lo_entity->create_property(
      iv_property_name = 'Currency'
      iv_abap_field_name = 'CURRENCY'
    )->set_label_text( 'Currency' )
    ->set_is_currency( ).

    lo_entity->create_property(
      iv_property_name = 'OverallStatus'
      iv_abap_field_name = 'OVERALLSTATUS'
    )->set_label_text( 'Overall Status' ).

    lo_entity->create_property(
      iv_property_name = 'DeliveryStatus'
      iv_abap_field_name = 'DELIVERYSTATUS'
    )->set_label_text( 'Delivery Status' ).

    lo_entity->create_property(
      iv_property_name = 'BillingStatus'
      iv_abap_field_name = 'BILLINGSTATUS'
    )->set_label_text( 'Billing Status' ).

    " Additional properties for complex business scenarios
    lo_entity->create_property(
      iv_property_name = 'PurchaseOrderNumber'
      iv_abap_field_name = 'PURCHASEORDERNUMBER'
    )->set_label_text( 'Purchase Order Number' ).

    lo_entity->create_property(
      iv_property_name = 'RequestedDeliveryDate'
      iv_abap_field_name = 'REQUESTEDDELIVERYDATE'
    )->set_label_text( 'Requested Delivery Date' )
    ->set_type_edm_date_time( ).

    lo_entity->create_property(
      iv_property_name = 'PaymentTerms'
      iv_abap_field_name = 'PAYMENTTERMS'
    )->set_label_text( 'Payment Terms' ).

    lo_entity->create_property(
      iv_property_name = 'TotalWeight'
      iv_abap_field_name = 'TOTALWEIGHT'
    )->set_label_text( 'Total Weight' )
    ->set_type_edm_decimal( )
    ->set_precision( 13 )
    ->set_scale( 3 ).

    " Text fields for descriptions
    lo_entity->create_property(
      iv_property_name = 'SalesOrganizationText'
      iv_abap_field_name = 'SALESORGANIZATIONTEXT'
    )->set_label_text( 'Sales Organization Text' ).

    lo_entity->create_property(
      iv_property_name = 'OverallStatusText'
      iv_abap_field_name = 'OVERALLSTATUSTEXT'
    )->set_label_text( 'Overall Status Text' ).

  ENDMETHOD.

  METHOD define_salesorderitem_entity.

    " Define SalesOrderItem entity type
    DATA(lo_entity) = io_model->create_entity_type_by_annotation(
      iv_entity_type_name = 'SalesOrderItem'
      iv_exposure_namespace = gc_service_namespace
    ).

    " Define composite key
    lo_entity->create_property(
      iv_property_name = 'SalesOrderId'
      iv_abap_field_name = 'SALESORDERID'
    )->set_is_key( ).

    lo_entity->create_property(
      iv_property_name = 'ItemNumber'
      iv_abap_field_name = 'ITEMNUMBER'
    )->set_is_key( ).

    " Define other properties
    lo_entity->create_property(
      iv_property_name = 'ItemCategory'
      iv_abap_field_name = 'ITEMCATEGORY'
    )->set_label_text( 'Item Category' ).

    lo_entity->create_property(
      iv_property_name = 'Material'
      iv_abap_field_name = 'MATERIAL'
    )->set_label_text( 'Material Number' ).

    lo_entity->create_property(
      iv_property_name = 'MaterialDescription'
      iv_abap_field_name = 'MATERIALDESCRIPTION'
    )->set_label_text( 'Material Description' ).

    lo_entity->create_property(
      iv_property_name = 'Plant'
      iv_abap_field_name = 'PLANT'
    )->set_label_text( 'Plant' ).

    lo_entity->create_property(
      iv_property_name = 'Quantity'
      iv_abap_field_name = 'QUANTITY'
    )->set_label_text( 'Quantity' )
    ->set_type_edm_decimal( )
    ->set_precision( 13 )
    ->set_scale( 3 ).

    lo_entity->create_property(
      iv_property_name = 'SalesUnit'
      iv_abap_field_name = 'SALESUNIT'
    )->set_label_text( 'Sales Unit' )
    ->set_is_unit( ).

    lo_entity->create_property(
      iv_property_name = 'NetAmount'
      iv_abap_field_name = 'NETAMOUNT'
    )->set_label_text( 'Net Amount' )
    ->set_type_edm_decimal( )
    ->set_precision( 15 )
    ->set_scale( 2 ).

    lo_entity->create_property(
      iv_property_name = 'Currency'
      iv_abap_field_name = 'CURRENCY'
    )->set_label_text( 'Currency' )
    ->set_is_currency( ).

    lo_entity->create_property(
      iv_property_name = 'DeliveryDate'
      iv_abap_field_name = 'DELIVERYDATE'
    )->set_label_text( 'Delivery Date' )
    ->set_type_edm_date_time( ).

    " Additional complex properties
    lo_entity->create_property(
      iv_property_name = 'MaterialGroup'
      iv_abap_field_name = 'MATERIALGROUP'
    )->set_label_text( 'Material Group' ).

    lo_entity->create_property(
      iv_property_name = 'ItemStatus'
      iv_abap_field_name = 'ITEMSTATUS'
    )->set_label_text( 'Item Status' ).

    lo_entity->create_property(
      iv_property_name = 'ProfitCenter'
      iv_abap_field_name = 'PROFITCENTER'
    )->set_label_text( 'Profit Center' ).

  ENDMETHOD.

  METHOD define_customer_entity.

    " Define Customer entity type
    DATA(lo_entity) = io_model->create_entity_type_by_annotation(
      iv_entity_type_name = 'Customer'
      iv_exposure_namespace = gc_service_namespace
    ).

    " Define key
    lo_entity->create_property(
      iv_property_name = 'CustomerId'
      iv_abap_field_name = 'CUSTOMERID'
    )->set_is_key( ).

    " Define properties
    lo_entity->create_property(
      iv_property_name = 'CustomerName'
      iv_abap_field_name = 'CUSTOMERNAME'
    )->set_label_text( 'Customer Name' ).

    lo_entity->create_property(
      iv_property_name = 'AccountGroup'
      iv_abap_field_name = 'ACCOUNTGROUP'
    )->set_label_text( 'Account Group' ).

    lo_entity->create_property(
      iv_property_name = 'Street'
      iv_abap_field_name = 'STREET'
    )->set_label_text( 'Street' ).

    lo_entity->create_property(
      iv_property_name = 'City'
      iv_abap_field_name = 'CITY'
    )->set_label_text( 'City' ).

    lo_entity->create_property(
      iv_property_name = 'PostalCode'
      iv_abap_field_name = 'POSTALCODE'
    )->set_label_text( 'Postal Code' ).

    lo_entity->create_property(
      iv_property_name = 'Country'
      iv_abap_field_name = 'COUNTRY'
    )->set_label_text( 'Country' ).

    lo_entity->create_property(
      iv_property_name = 'TelephoneNumber'
      iv_abap_field_name = 'TELEPHONENUMBER'
    )->set_label_text( 'Telephone' ).

    lo_entity->create_property(
      iv_property_name = 'EmailAddress'
      iv_abap_field_name = 'EMAILADDRESS'
    )->set_label_text( 'Email Address' ).

    lo_entity->create_property(
      iv_property_name = 'CreditLimit'
      iv_abap_field_name = 'CREDITLIMIT'
    )->set_label_text( 'Credit Limit' )
    ->set_type_edm_decimal( )
    ->set_precision( 15 )
    ->set_scale( 2 ).

  ENDMETHOD.

  METHOD define_associations.

    " Association: SalesOrder to SalesOrderItems
    DATA(lo_association) = io_model->create_association(
      iv_association_name = 'SalesOrderToItems'
    ).

    lo_association->create_end(
      iv_entity_type_name = 'SalesOrder'
      iv_entity_set_name = 'SalesOrderSet'
      iv_multiplicity = /iwbep/if_mgw_med_model=>gcs_cardinalities-cardinality_1_1
    ).

    lo_association->create_end(
      iv_entity_type_name = 'SalesOrderItem'
      iv_entity_set_name = 'SalesOrderItemSet'
      iv_multiplicity = /iwbep/if_mgw_med_model=>gcs_cardinalities-cardinality_1_n
    ).

    " Association: SalesOrder to Customer
    lo_association = io_model->create_association(
      iv_association_name = 'SalesOrderToCustomer'
    ).

    lo_association->create_end(
      iv_entity_type_name = 'SalesOrder'
      iv_entity_set_name = 'SalesOrderSet'
      iv_multiplicity = /iwbep/if_mgw_med_model=>gcs_cardinalities-cardinality_1_n
    ).

    lo_association->create_end(
      iv_entity_type_name = 'Customer'
      iv_entity_set_name = 'CustomerSet'
      iv_multiplicity = /iwbep/if_mgw_med_model=>gcs_cardinalities-cardinality_1_1
    ).

  ENDMETHOD.

  METHOD define_entity_sets.

    " Define SalesOrderSet
    io_model->create_entity_set(
      iv_entity_set_name = 'SalesOrderSet'
      iv_entity_type_name = 'SalesOrder'
    )->set_creatable( abap_true )
    ->set_updatable( abap_true )
    ->set_deletable( abap_true )
    ->set_searchable( abap_true )
    ->set_countable( abap_true )
    ->set_pageable( abap_true ).

    " Define SalesOrderItemSet
    io_model->create_entity_set(
      iv_entity_set_name = 'SalesOrderItemSet'
      iv_entity_type_name = 'SalesOrderItem'
    )->set_creatable( abap_true )
    ->set_updatable( abap_true )
    ->set_deletable( abap_true )
    ->set_searchable( abap_true )
    ->set_countable( abap_true )
    ->set_pageable( abap_true ).

    " Define CustomerSet
    io_model->create_entity_set(
      iv_entity_set_name = 'CustomerSet'
      iv_entity_type_name = 'Customer'
    )->set_creatable( abap_false )
    ->set_updatable( abap_false )
    ->set_deletable( abap_false )
    ->set_searchable( abap_true )
    ->set_countable( abap_true )
    ->set_pageable( abap_true ).

  ENDMETHOD.

  METHOD define_function_imports.

    " Function Import: GetSalesOrdersByCustomer
    DATA(lo_function_import) = io_model->create_function_import(
      iv_function_import_name = 'GetSalesOrdersByCustomer'
    ).

    lo_function_import->create_parameter(
      iv_parameter_name = 'CustomerId'
      iv_abap_field_name = 'CUSTOMER_ID'
    )->set_param_type( /iwbep/if_mgw_med_model=>gcs_function_types-import ).

    lo_function_import->create_return_type_entity_set(
      iv_entity_set_name = 'SalesOrderSet'
    ).

    " Function Import: CalculateOrderTotal
    lo_function_import = io_model->create_function_import(
      iv_function_import_name = 'CalculateOrderTotal'
    ).

    lo_function_import->create_parameter(
      iv_parameter_name = 'SalesOrderId'
      iv_abap_field_name = 'SALES_ORDER_ID'
    )->set_param_type( /iwbep/if_mgw_med_model=>gcs_function_types-import ).

    lo_function_import->create_return_type_primitive( 'Edm.Decimal' ).

    " Function Import: ValidateOrder
    lo_function_import = io_model->create_function_import(
      iv_function_import_name = 'ValidateOrder'
    ).

    lo_function_import->create_parameter(
      iv_parameter_name = 'SalesOrderId'
      iv_abap_field_name = 'SALES_ORDER_ID'
    )->set_param_type( /iwbep/if_mgw_med_model=>gcs_function_types-import ).

    lo_function_import->create_return_type_primitive( 'Edm.Boolean' ).

  ENDMETHOD.

ENDCLASS.