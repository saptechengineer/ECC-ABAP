*&---------------------------------------------------------------------*
*& Class: ZCL_ZGW_SALES_DPC_EXT
*& Description: Data Provider Class Extension for Sales OData Service
*& Legacy ECC Pattern: Gateway service with complex CRUD operations
*&---------------------------------------------------------------------*

CLASS zcl_zgw_sales_dpc_ext DEFINITION
  PUBLIC
  INHERITING FROM zcl_zgw_sales_dpc
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    " Redefined methods from base class
    METHODS: salesorderset_get_entityset REDEFINITION,
             salesorderset_get_entity REDEFINITION,
             salesorderset_create_entity REDEFINITION,
             salesorderset_update_entity REDEFINITION,
             salesorderset_delete_entity REDEFINITION,

             salesorderitemset_get_entityset REDEFINITION,
             salesorderitemset_get_entity REDEFINITION,
             salesorderitemset_create_entity REDEFINITION,
             salesorderitemset_update_entity REDEFINITION,

             customerset_get_entityset REDEFINITION,
             customerset_get_entity REDEFINITION,

             " Custom methods for deep operations
             handle_deep_insert
               IMPORTING ir_deep_entity TYPE REF TO data
               RETURNING VALUE(er_entity) TYPE REF TO data
               RAISING zcx_gateway_error,

             validate_business_data
               IMPORTING ir_entity TYPE REF TO data
                        iv_entity_set_name TYPE string
               RAISING zcx_gateway_error.

  PRIVATE SECTION.
    DATA: mo_sales_handler TYPE REF TO lcl_sales_data_handler,
          mo_customer_handler TYPE REF TO lcl_customer_data_handler,
          mo_bapi_wrapper TYPE REF TO lcl_sales_bapi_wrapper,
          mo_change_doc_handler TYPE REF TO lcl_change_document_handler.

    METHODS: initialize_handlers
               RAISING zcx_gateway_error,

             map_odata_to_bapi
               IMPORTING ir_odata_entity TYPE REF TO data
               EXPORTING er_bapi_structure TYPE REF TO data
               RAISING zcx_gateway_error,

             map_bapi_to_odata
               IMPORTING ir_bapi_structure TYPE REF TO data
               EXPORTING er_odata_entity TYPE REF TO data
               RAISING zcx_gateway_error,

             handle_odata_error
               IMPORTING io_exception TYPE REF TO cx_root
               RAISING /iwbep/cx_mgw_tech_exception.

ENDCLASS.

CLASS zcl_zgw_sales_dpc_ext IMPLEMENTATION.

  METHOD salesorderset_get_entityset.

    DATA: lt_sales_orders TYPE zcl_zgw_sales_mpc=>tt_salesorder,
          lo_entity_filter TYPE REF TO /iwbep/if_mgw_req_entity_c,
          lv_top TYPE i,
          lv_skip TYPE i,
          lv_search_string TYPE string.

    TRY.
        " Initialize handlers
        initialize_handlers( ).

        " Get query options
        lo_entity_filter = io_tech_request_context->get_entity_container( ).

        " Handle $top and $skip for paging
        lv_top = io_tech_request_context->get_top( ).
        lv_skip = io_tech_request_context->get_skip( ).

        " Get filter conditions
        DATA(lt_filter_conditions) = io_tech_request_context->get_filter( )->get_filter_select_options( ).

        " Get search string
        lv_search_string = io_tech_request_context->get_search_string( ).

        " Build selection criteria
        DATA(ls_selection_criteria) = mo_sales_handler->build_selection_criteria(
          filter_conditions = lt_filter_conditions
          search_string = lv_search_string
          top = lv_top
          skip = lv_skip
        ).

        " Fetch sales orders data
        lt_sales_orders = mo_sales_handler->get_sales_orders(
          selection_criteria = ls_selection_criteria
        ).

        " Handle expansions ($expand)
        DATA(lt_expand) = io_tech_request_context->get_expand( ).
        IF lt_expand IS NOT INITIAL.
          LOOP AT lt_expand INTO DATA(ls_expand).
            CASE ls_expand-tech_name.
              WHEN 'SalesOrderItemSet'.
                " Load items for each sales order
                mo_sales_handler->load_sales_order_items(
                  CHANGING ct_sales_orders = lt_sales_orders
                ).
              WHEN 'CustomerSet'.
                " Load customer data for each sales order
                mo_customer_handler->load_customer_data(
                  CHANGING ct_sales_orders = lt_sales_orders
                ).
            ENDCASE.
          ENDLOOP.
        ENDIF.

        " Return data
        et_entityset = lt_sales_orders.

      CATCH zcx_sales_data_error INTO DATA(lo_sales_error).
        handle_odata_error( lo_sales_error ).

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD salesorderset_get_entity.

    DATA: ls_sales_order TYPE zcl_zgw_sales_mpc=>ts_salesorder,
          lv_sales_order_id TYPE vbeln_va.

    TRY.
        " Initialize handlers
        initialize_handlers( ).

        " Get key from request
        io_tech_request_context->get_converted_keys(
          IMPORTING
            et_key_tab = DATA(lt_keys)
        ).

        READ TABLE lt_keys INTO DATA(ls_key) WITH KEY name = 'SalesOrderId'.
        IF sy-subrc = 0.
          lv_sales_order_id = ls_key-value.
        ELSE.
          RAISE EXCEPTION TYPE /iwbep/cx_mgw_tech_exception
            EXPORTING
              textid = /iwbep/cx_mgw_tech_exception=>internal_error
              message = 'Sales Order ID not provided'.
        ENDIF.

        " Get sales order details
        ls_sales_order = mo_sales_handler->get_sales_order_details(
          sales_order_id = lv_sales_order_id
        ).

        " Handle expansions
        DATA(lt_expand) = io_tech_request_context->get_expand( ).
        IF lt_expand IS NOT INITIAL.
          mo_sales_handler->load_expanded_data(
            EXPORTING
              expand_list = lt_expand
              sales_order_id = lv_sales_order_id
            CHANGING
              cs_sales_order = ls_sales_order
          ).
        ENDIF.

        " Return entity
        er_entity = ls_sales_order.

      CATCH zcx_sales_data_error INTO DATA(lo_sales_error).
        handle_odata_error( lo_sales_error ).

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD salesorderset_create_entity.

    DATA: ls_sales_order TYPE zcl_zgw_sales_mpc=>ts_salesorder,
          ls_bapi_header TYPE bapisdhead1,
          lt_bapi_items TYPE TABLE OF bapisditem,
          lt_return TYPE TABLE OF bapiret2.

    TRY.
        " Initialize handlers
        initialize_handlers( ).

        " Get entity data from request
        io_data_provider->read_entry_data(
          IMPORTING
            es_data = ls_sales_order
        ).

        " Validate business data
        validate_business_data(
          ir_entity = REF #( ls_sales_order )
          iv_entity_set_name = 'SalesOrderSet'
        ).

        " Handle deep insert (with items)
        DATA(lr_deep_entity) = handle_deep_insert( REF #( ls_sales_order ) ).

        " Map OData structure to BAPI structure
        map_odata_to_bapi(
          EXPORTING
            ir_odata_entity = lr_deep_entity
          IMPORTING
            er_bapi_structure = DATA(lr_bapi_data)
        ).

        " Create sales order via BAPI
        FIELD-SYMBOLS: <ls_bapi_data> TYPE any.
        ASSIGN lr_bapi_data->* TO <ls_bapi_data>.

        mo_bapi_wrapper->create_sales_order(
          EXPORTING
            is_header_data = <ls_bapi_data>
          IMPORTING
            ev_sales_order = DATA(lv_new_sales_order)
            et_return = lt_return
        ).

        " Check for errors
        LOOP AT lt_return INTO DATA(ls_return) WHERE type = 'E' OR type = 'A'.
          RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
            EXPORTING
              textid = /iwbep/cx_mgw_busi_exception=>business_error
              message = ls_return-message.
        ENDLOOP.

        " Get created entity
        ls_sales_order = mo_sales_handler->get_sales_order_details(
          sales_order_id = lv_new_sales_order
        ).

        " Log change document
        mo_change_doc_handler->log_sales_order_creation(
          sales_order_id = lv_new_sales_order
          user_id = sy-uname
        ).

        " Return created entity
        er_entity = ls_sales_order.

      CATCH zcx_sales_data_error INTO DATA(lo_sales_error).
        handle_odata_error( lo_sales_error ).

      CATCH /iwbep/cx_mgw_busi_exception.
        RAISE.

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD salesorderset_update_entity.

    DATA: ls_sales_order TYPE zcl_zgw_sales_mpc=>ts_salesorder,
          lv_sales_order_id TYPE vbeln_va,
          lt_return TYPE TABLE OF bapiret2.

    TRY.
        " Initialize handlers
        initialize_handlers( ).

        " Get key
        io_tech_request_context->get_converted_keys(
          IMPORTING
            et_key_tab = DATA(lt_keys)
        ).

        READ TABLE lt_keys INTO DATA(ls_key) WITH KEY name = 'SalesOrderId'.
        lv_sales_order_id = ls_key-value.

        " Get updated entity data
        io_data_provider->read_entry_data(
          IMPORTING
            es_data = ls_sales_order
        ).

        " Validate business data
        validate_business_data(
          ir_entity = REF #( ls_sales_order )
          iv_entity_set_name = 'SalesOrderSet'
        ).

        " Map to BAPI structure and update
        map_odata_to_bapi(
          EXPORTING
            ir_odata_entity = REF #( ls_sales_order )
          IMPORTING
            er_bapi_structure = DATA(lr_bapi_data)
        ).

        " Update via BAPI
        FIELD-SYMBOLS: <ls_bapi_data> TYPE any.
        ASSIGN lr_bapi_data->* TO <ls_bapi_data>.

        mo_bapi_wrapper->update_sales_order(
          EXPORTING
            iv_sales_order = lv_sales_order_id
            is_header_data = <ls_bapi_data>
          IMPORTING
            et_return = lt_return
        ).

        " Check for errors
        LOOP AT lt_return INTO DATA(ls_return) WHERE type = 'E' OR type = 'A'.
          RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
            EXPORTING
              textid = /iwbep/cx_mgw_busi_exception=>business_error
              message = ls_return-message.
        ENDLOOP.

        " Get updated entity
        ls_sales_order = mo_sales_handler->get_sales_order_details(
          sales_order_id = lv_sales_order_id
        ).

        " Log change document
        mo_change_doc_handler->log_sales_order_change(
          sales_order_id = lv_sales_order_id
          change_type = 'UPDATE'
          user_id = sy-uname
        ).

        " Return updated entity
        er_entity = ls_sales_order.

      CATCH zcx_sales_data_error INTO DATA(lo_sales_error).
        handle_odata_error( lo_sales_error ).

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD salesorderset_delete_entity.

    DATA: lv_sales_order_id TYPE vbeln_va,
          lt_return TYPE TABLE OF bapiret2.

    TRY.
        " Initialize handlers
        initialize_handlers( ).

        " Get key
        io_tech_request_context->get_converted_keys(
          IMPORTING
            et_key_tab = DATA(lt_keys)
        ).

        READ TABLE lt_keys INTO DATA(ls_key) WITH KEY name = 'SalesOrderId'.
        lv_sales_order_id = ls_key-value.

        " Check if sales order can be deleted
        mo_sales_handler->validate_delete_authorization(
          sales_order_id = lv_sales_order_id
        ).

        " Delete via BAPI
        mo_bapi_wrapper->delete_sales_order(
          EXPORTING
            iv_sales_order = lv_sales_order_id
          IMPORTING
            et_return = lt_return
        ).

        " Check for errors
        LOOP AT lt_return INTO DATA(ls_return) WHERE type = 'E' OR type = 'A'.
          RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
            EXPORTING
              textid = /iwbep/cx_mgw_busi_exception=>business_error
              message = ls_return-message.
        ENDLOOP.

        " Log change document
        mo_change_doc_handler->log_sales_order_deletion(
          sales_order_id = lv_sales_order_id
          user_id = sy-uname
        ).

      CATCH zcx_sales_data_error INTO DATA(lo_sales_error).
        handle_odata_error( lo_sales_error ).

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD salesorderitemset_get_entityset.

    DATA: lt_sales_order_items TYPE zcl_zgw_sales_mpc=>tt_salesorderitem,
          lv_sales_order_id TYPE vbeln_va.

    TRY.
        " Initialize handlers
        initialize_handlers( ).

        " Get filter for sales order ID
        DATA(lt_filter_conditions) = io_tech_request_context->get_filter( )->get_filter_select_options( ).

        READ TABLE lt_filter_conditions INTO DATA(ls_filter) WITH KEY property = 'SalesOrderId'.
        IF sy-subrc = 0 AND lines( ls_filter-select_options ) > 0.
          READ TABLE ls_filter-select_options INTO DATA(ls_option) INDEX 1.
          lv_sales_order_id = ls_option-low.
        ENDIF.

        " Get sales order items
        IF lv_sales_order_id IS NOT INITIAL.
          lt_sales_order_items = mo_sales_handler->get_sales_order_items(
            sales_order_id = lv_sales_order_id
          ).
        ELSE.
          " Get all items (with pagination)
          DATA(lv_top) = io_tech_request_context->get_top( ).
          DATA(lv_skip) = io_tech_request_context->get_skip( ).

          lt_sales_order_items = mo_sales_handler->get_all_sales_order_items(
            top = lv_top
            skip = lv_skip
          ).
        ENDIF.

        " Return data
        et_entityset = lt_sales_order_items.

      CATCH zcx_sales_data_error INTO DATA(lo_sales_error).
        handle_odata_error( lo_sales_error ).

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD salesorderitemset_get_entity.

    DATA: ls_sales_order_item TYPE zcl_zgw_sales_mpc=>ts_salesorderitem,
          lv_sales_order_id TYPE vbeln_va,
          lv_item_number TYPE posnr_va.

    TRY.
        " Get keys
        io_tech_request_context->get_converted_keys(
          IMPORTING
            et_key_tab = DATA(lt_keys)
        ).

        READ TABLE lt_keys INTO DATA(ls_key) WITH KEY name = 'SalesOrderId'.
        lv_sales_order_id = ls_key-value.

        READ TABLE lt_keys INTO ls_key WITH KEY name = 'ItemNumber'.
        lv_item_number = ls_key-value.

        " Get item details
        ls_sales_order_item = mo_sales_handler->get_sales_order_item_details(
          sales_order_id = lv_sales_order_id
          item_number = lv_item_number
        ).

        " Return entity
        er_entity = ls_sales_order_item.

      CATCH zcx_sales_data_error INTO DATA(lo_sales_error).
        handle_odata_error( lo_sales_error ).

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD salesorderitemset_create_entity.

    DATA: ls_sales_order_item TYPE zcl_zgw_sales_mpc=>ts_salesorderitem,
          lt_return TYPE TABLE OF bapiret2.

    TRY.
        " Get entity data
        io_data_provider->read_entry_data(
          IMPORTING
            es_data = ls_sales_order_item
        ).

        " Validate item data
        validate_business_data(
          ir_entity = REF #( ls_sales_order_item )
          iv_entity_set_name = 'SalesOrderItemSet'
        ).

        " Create item via BAPI
        mo_bapi_wrapper->create_sales_order_item(
          EXPORTING
            is_item_data = ls_sales_order_item
          IMPORTING
            et_return = lt_return
        ).

        " Check for errors
        LOOP AT lt_return INTO DATA(ls_return) WHERE type = 'E' OR type = 'A'.
          RAISE EXCEPTION TYPE /iwbep/cx_mgw_busi_exception
            EXPORTING
              textid = /iwbep/cx_mgw_busi_exception=>business_error
              message = ls_return-message.
        ENDLOOP.

        " Return created entity
        er_entity = ls_sales_order_item.

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD salesorderitemset_update_entity.

    DATA: ls_sales_order_item TYPE zcl_zgw_sales_mpc=>ts_salesorderitem,
          lv_sales_order_id TYPE vbeln_va,
          lv_item_number TYPE posnr_va.

    TRY.
        " Get keys and data
        io_tech_request_context->get_converted_keys(
          IMPORTING
            et_key_tab = DATA(lt_keys)
        ).

        READ TABLE lt_keys INTO DATA(ls_key) WITH KEY name = 'SalesOrderId'.
        lv_sales_order_id = ls_key-value.

        READ TABLE lt_keys INTO ls_key WITH KEY name = 'ItemNumber'.
        lv_item_number = ls_key-value.

        io_data_provider->read_entry_data(
          IMPORTING
            es_data = ls_sales_order_item
        ).

        " Update item
        mo_bapi_wrapper->update_sales_order_item(
          EXPORTING
            iv_sales_order = lv_sales_order_id
            iv_item_number = lv_item_number
            is_item_data = ls_sales_order_item
        ).

        " Return updated entity
        er_entity = ls_sales_order_item.

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD customerset_get_entityset.

    DATA: lt_customers TYPE zcl_zgw_sales_mpc=>tt_customer.

    TRY.
        " Initialize handlers
        initialize_handlers( ).

        " Get customers
        lt_customers = mo_customer_handler->get_customers(
          filter_conditions = io_tech_request_context->get_filter( )->get_filter_select_options( )
          top = io_tech_request_context->get_top( )
          skip = io_tech_request_context->get_skip( )
        ).

        " Return data
        et_entityset = lt_customers.

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD customerset_get_entity.

    DATA: ls_customer TYPE zcl_zgw_sales_mpc=>ts_customer,
          lv_customer_id TYPE kunnr.

    TRY.
        " Get key
        io_tech_request_context->get_converted_keys(
          IMPORTING
            et_key_tab = DATA(lt_keys)
        ).

        READ TABLE lt_keys INTO DATA(ls_key) WITH KEY name = 'CustomerId'.
        lv_customer_id = ls_key-value.

        " Get customer details
        ls_customer = mo_customer_handler->get_customer_details(
          customer_id = lv_customer_id
        ).

        " Return entity
        er_entity = ls_customer.

      CATCH cx_root INTO DATA(lo_root_error).
        handle_odata_error( lo_root_error ).

    ENDTRY.

  ENDMETHOD.

  METHOD handle_deep_insert.

    " Handle deep insert operations (create with related entities)
    FIELD-SYMBOLS: <ls_entity> TYPE any,
                   <lt_items> TYPE ANY TABLE.

    ASSIGN ir_deep_entity->* TO <ls_entity>.

    " Check for navigation properties
    DATA(lo_struct_descr) = cl_abap_typedescr=>describe_by_data( <ls_entity> ).

    er_entity = ir_deep_entity.

  ENDMETHOD.

  METHOD validate_business_data.

    FIELD-SYMBOLS: <ls_entity> TYPE any.
    ASSIGN ir_entity->* TO <ls_entity>.

    CASE iv_entity_set_name.
      WHEN 'SalesOrderSet'.
        " Validate sales order specific fields
        mo_sales_handler->validate_sales_order_data( <ls_entity> ).

      WHEN 'SalesOrderItemSet'.
        " Validate sales order item specific fields
        mo_sales_handler->validate_sales_order_item_data( <ls_entity> ).

    ENDCASE.

  ENDMETHOD.

  METHOD initialize_handlers.

    IF mo_sales_handler IS INITIAL.
      CREATE OBJECT: mo_sales_handler,
                     mo_customer_handler,
                     mo_bapi_wrapper,
                     mo_change_doc_handler.
    ENDIF.

  ENDMETHOD.

  METHOD map_odata_to_bapi.

    " Mapping logic between OData structure and BAPI structure
    " This would contain complex field mapping logic
    er_bapi_structure = ir_odata_entity.

  ENDMETHOD.

  METHOD map_bapi_to_odata.

    " Mapping logic between BAPI structure and OData structure
    er_odata_entity = ir_bapi_structure.

  ENDMETHOD.

  METHOD handle_odata_error.

    DATA: lv_error_text TYPE string.

    lv_error_text = io_exception->get_text( ).

    RAISE EXCEPTION TYPE /iwbep/cx_mgw_tech_exception
      EXPORTING
        textid = /iwbep/cx_mgw_tech_exception=>internal_error
        message = lv_error_text
        previous = io_exception.

  ENDMETHOD.

ENDCLASS.