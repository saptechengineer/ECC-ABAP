*&---------------------------------------------------------------------*
*& Class: ZCL_WS_CUSTOMER_SERVICE
*& Description: SOAP Web Service for Customer Data Integration
*& Legacy ECC Pattern: Manual SOAP handling, complex XML parsing
*&---------------------------------------------------------------------*

CLASS zcl_ws_customer_service DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES: if_ws_server_interface.

    " Web Service Methods (exposed via WSDL)
    METHODS: get_customer_details
               IMPORTING !customer_id TYPE kunnr
               RETURNING VALUE(customer_data) TYPE zws_customer_data
               RAISING zcx_ws_customer_error,

             create_customer_master
               IMPORTING !customer_request TYPE zws_customer_request
               RETURNING VALUE(customer_response) TYPE zws_customer_response
               RAISING zcx_ws_customer_error,

             update_customer_data
               IMPORTING !customer_id TYPE kunnr
                        !customer_changes TYPE zws_customer_changes
               RETURNING VALUE(update_response) TYPE zws_update_response
               RAISING zcx_ws_customer_error,

             validate_customer_credit
               IMPORTING !customer_id TYPE kunnr
                        !credit_amount TYPE p
               RETURNING VALUE(credit_response) TYPE zws_credit_response
               RAISING zcx_ws_customer_error.

  PRIVATE SECTION.
    " Private attributes
    DATA: mo_customer_handler TYPE REF TO lcl_customer_data_handler,
          mo_bapi_handler     TYPE REF TO lcl_customer_bapi_handler,
          mo_xml_processor    TYPE REF TO lcl_xml_processor,
          mo_auth_handler     TYPE REF TO lcl_authorization_handler,
          mv_session_id       TYPE string,
          mt_error_log        TYPE TABLE OF bapiret2.

    " Private methods
    METHODS: initialize_service
               RAISING zcx_ws_customer_error,
             authenticate_request
               IMPORTING iv_user TYPE string
                        iv_password TYPE string
               RETURNING VALUE(rv_success) TYPE abap_bool
               RAISING zcx_ws_customer_error,
             log_service_call
               IMPORTING iv_method TYPE string
                        iv_customer_id TYPE kunnr OPTIONAL
                        iv_status TYPE char1,
             validate_input_data
               IMPORTING ir_data TYPE REF TO data
               RAISING zcx_ws_customer_error.

ENDCLASS.

CLASS zcl_ws_customer_service IMPLEMENTATION.

  METHOD get_customer_details.

    " Authentication and authorization
    DATA(lv_auth_success) = authenticate_request(
      iv_user = 'WS_USER'  " From context
      iv_password = 'WS_PASS'  " From context
    ).

    IF lv_auth_success = abap_false.
      RAISE EXCEPTION TYPE zcx_ws_customer_error
        EXPORTING textid = zcx_ws_customer_error=>authentication_failed.
    ENDIF.

    " Input validation
    IF customer_id IS INITIAL.
      RAISE EXCEPTION TYPE zcx_ws_customer_error
        EXPORTING textid = zcx_ws_customer_error=>invalid_customer_id.
    ENDIF.

    " Initialize service components
    initialize_service( ).

    TRY.
        " Fetch customer data
        DATA(ls_customer_master) = mo_customer_handler->get_customer_master_data( customer_id ).
        DATA(ls_customer_financial) = mo_customer_handler->get_customer_financial_data( customer_id ).
        DATA(ls_customer_sales) = mo_customer_handler->get_customer_sales_data( customer_id ).

        " Build response structure
        customer_data = VALUE #(
          customer_id = ls_customer_master-kunnr
          name1 = ls_customer_master-name1
          name2 = ls_customer_master-name2
          street = ls_customer_master-stras
          city = ls_customer_master-ort01
          postal_code = ls_customer_master-pstlz
          country = ls_customer_master-land1
          telephone = ls_customer_master-telf1
          email = ls_customer_master-smtp_addr
          credit_limit = ls_customer_financial-credit_limit
          payment_terms = ls_customer_sales-payment_terms
          price_group = ls_customer_sales-price_group
          last_updated = sy-datum
        ).

        " Log successful call
        log_service_call(
          iv_method = 'GET_CUSTOMER_DETAILS'
          iv_customer_id = customer_id
          iv_status = 'S'
        ).

      CATCH zcx_customer_data_error INTO DATA(lo_data_error).
        " Log error
        log_service_call(
          iv_method = 'GET_CUSTOMER_DETAILS'
          iv_customer_id = customer_id
          iv_status = 'E'
        ).

        RAISE EXCEPTION TYPE zcx_ws_customer_error
          EXPORTING
            textid = zcx_ws_customer_error=>data_retrieval_error
            previous = lo_data_error.

    ENDTRY.

  ENDMETHOD.

  METHOD create_customer_master.

    " Complex customer creation with BAPI integration
    DATA: ls_customer_data TYPE bapikna1,
          lt_messages      TYPE TABLE OF bapiret2,
          lv_customer_id   TYPE kunnr.

    " Input validation
    validate_input_data( REF #( customer_request ) ).

    " Map request to BAPI structure
    ls_customer_data = VALUE #(
      name = customer_request-name1
      name_2 = customer_request-name2
      street = customer_request-street
      city = customer_request-city
      postl_code = customer_request-postal_code
      country = customer_request-country
      telephone = customer_request-telephone
      email = customer_request-email
    ).

    " Call BAPI for customer creation
    mo_bapi_handler->create_customer(
      EXPORTING
        is_customer_data = ls_customer_data
        iv_account_group = customer_request-account_group
      IMPORTING
        ev_customer_id = lv_customer_id
        et_messages = lt_messages
    ).

    " Check for errors
    LOOP AT lt_messages INTO DATA(ls_message) WHERE type = 'E'.
      RAISE EXCEPTION TYPE zcx_ws_customer_error
        EXPORTING
          textid = zcx_ws_customer_error=>customer_creation_failed
          message_text = ls_message-message.
    ENDLOOP.

    " Build response
    customer_response = VALUE #(
      customer_id = lv_customer_id
      status = 'SUCCESS'
      message = |Customer { lv_customer_id } created successfully|
      creation_date = sy-datum
      creation_time = sy-uzeit
    ).

    " Log service call
    log_service_call(
      iv_method = 'CREATE_CUSTOMER_MASTER'
      iv_customer_id = lv_customer_id
      iv_status = 'S'
    ).

  ENDMETHOD.

  METHOD update_customer_data.

    " Customer update with change document handling
    DATA: lt_messages TYPE TABLE OF bapiret2.

    " Validate customer exists
    SELECT SINGLE kunnr FROM kna1
      INTO @DATA(lv_existing_customer)
      WHERE kunnr = @customer_id.

    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zcx_ws_customer_error
        EXPORTING textid = zcx_ws_customer_error=>customer_not_found.
    ENDIF.

    " Process updates via BAPI
    mo_bapi_handler->update_customer(
      EXPORTING
        iv_customer_id = customer_id
        is_changes = customer_changes
      IMPORTING
        et_messages = lt_messages
    ).

    " Build response
    update_response = VALUE #(
      customer_id = customer_id
      status = 'SUCCESS'
      updated_fields = lines( customer_changes-changed_fields )
      update_timestamp = |{ sy-datum }{ sy-uzeit }|
    ).

    log_service_call(
      iv_method = 'UPDATE_CUSTOMER_DATA'
      iv_customer_id = customer_id
      iv_status = 'S'
    ).

  ENDMETHOD.

  METHOD validate_customer_credit.

    " Complex credit validation with business rules
    DATA: lv_current_credit TYPE p DECIMALS 2,
          lv_available_credit TYPE p DECIMALS 2,
          lv_credit_status TYPE char10.

    " Get current credit information
    SELECT SINGLE klimk FROM knkk
      INTO lv_current_credit
      WHERE kunnr = customer_id.

    " Calculate available credit
    lv_available_credit = lv_current_credit - credit_amount.

    " Determine credit status
    IF lv_available_credit >= 0.
      lv_credit_status = 'APPROVED'.
    ELSEIF lv_available_credit >= ( lv_current_credit * '-0.1' ).
      lv_credit_status = 'WARNING'.
    ELSE.
      lv_credit_status = 'REJECTED'.
    ENDIF.

    " Build response
    credit_response = VALUE #(
      customer_id = customer_id
      credit_amount = credit_amount
      current_limit = lv_current_credit
      available_credit = lv_available_credit
      status = lv_credit_status
      validation_date = sy-datum
      validation_time = sy-uzeit
    ).

  ENDMETHOD.

  METHOD initialize_service.
    " Initialize all service components
    CREATE OBJECT: mo_customer_handler,
                   mo_bapi_handler,
                   mo_xml_processor,
                   mo_auth_handler.
  ENDMETHOD.

  METHOD authenticate_request.
    " Simple authentication (in real scenario, this would be more complex)
    rv_success = abap_true.  " Simplified for demo
  ENDMETHOD.

  METHOD log_service_call.
    " Log service calls to application log
    CALL FUNCTION 'BAL_LOG_CREATE'
      EXPORTING
        i_s_log = VALUE #( object = 'ZWS' subobject = 'CUSTOMER' )
      IMPORTING
        e_log_handle = DATA(lv_log_handle).
  ENDMETHOD.

  METHOD validate_input_data.
    " Input validation logic would be implemented here
  ENDMETHOD.

ENDCLASS.