*&---------------------------------------------------------------------*
*& Business Object: ZBO_PURCHASE_ORDER
*& Description: Custom Business Object for Purchase Order Workflow Integration
*& Legacy ECC Pattern: BOR (Business Object Repository) integration
*&---------------------------------------------------------------------*

BUSINESS_OBJECT ZBO_PURCHASE_ORDER.

*---------------------------------------------------------------------*
* OBJECT DEFINITION
*---------------------------------------------------------------------*
OBJECT_DEFINITION.
  OBJECT_TYPE = 'ZBO_PURCHASE_ORDER'.
  OBJECT_NAME = 'Purchase Order Business Object'.
  OBJECT_CATEGORY = 'BO'.
  SUPER_TYPE = 'SYSTEM'.

  " Key fields
  KEY_FIELD: po_number TYPE ebeln.

*---------------------------------------------------------------------*
* ATTRIBUTES
*---------------------------------------------------------------------*
ATTRIBUTES.
  " Purchase Order Header Attributes
  ATTRIBUTE po_amount TYPE netwr READ-ONLY.
  ATTRIBUTE po_currency TYPE waers READ-ONLY.
  ATTRIBUTE po_status TYPE char2 READ-ONLY.
  ATTRIBUTE vendor_id TYPE lifnr READ-ONLY.
  ATTRIBUTE requestor TYPE uname READ-ONLY.
  ATTRIBUTE creation_date TYPE erdat READ-ONLY.
  ATTRIBUTE company_code TYPE bukrs READ-ONLY.
  ATTRIBUTE purchasing_org TYPE ekorg READ-ONLY.

  " Workflow-specific attributes
  ATTRIBUTE approval_required TYPE abap_bool READ-ONLY.
  ATTRIBUTE approval_level TYPE i READ-ONLY.
  ATTRIBUTE current_approver TYPE uname READ-ONLY.
  ATTRIBUTE approval_deadline TYPE dats READ-ONLY.

*---------------------------------------------------------------------*
* METHODS
*---------------------------------------------------------------------*
METHODS.

  " Core business methods
  METHOD get_po_details
    IMPORTING po_number TYPE ebeln
    EXPORTING po_header TYPE ekko
              po_items TYPE TABLE OF ekpo
    EXCEPTIONS po_not_found.

  METHOD check_approval_requirements
    IMPORTING po_number TYPE ebeln
    EXPORTING approval_required TYPE abap_bool
              approval_level TYPE i
              approver_id TYPE uname
    EXCEPTIONS invalid_po.

  METHOD update_approval_status
    IMPORTING po_number TYPE ebeln
              approval_status TYPE char1
              approver_id TYPE uname
              approval_comments TYPE string
    EXCEPTIONS update_failed.

  METHOD calculate_total_value
    IMPORTING po_number TYPE ebeln
    EXPORTING total_amount TYPE netwr
              currency TYPE waers
    EXCEPTIONS calculation_error.

  " Workflow integration methods
  METHOD trigger_approval_workflow
    IMPORTING po_number TYPE ebeln
    EXPORTING workflow_id TYPE string
    EXCEPTIONS workflow_start_failed.

  METHOD notify_stakeholders
    IMPORTING po_number TYPE ebeln
              notification_type TYPE string
              recipient_list TYPE TABLE OF uname
    EXCEPTIONS notification_failed.

  METHOD validate_po_data
    IMPORTING po_number TYPE ebeln
    EXPORTING validation_result TYPE abap_bool
              validation_messages TYPE TABLE OF bapiret2
    EXCEPTIONS validation_error.

*---------------------------------------------------------------------*
* METHOD IMPLEMENTATIONS
*---------------------------------------------------------------------*
METHOD_IMPLEMENTATIONS.

  METHOD get_po_details.

    " Get purchase order header
    SELECT SINGLE * FROM ekko
      INTO po_header
      WHERE ebeln = po_number.

    IF sy-subrc <> 0.
      RAISE po_not_found.
    ENDIF.

    " Get purchase order items
    SELECT * FROM ekpo
      INTO TABLE po_items
      WHERE ebeln = po_number.

  ENDMETHOD.

  METHOD check_approval_requirements.

    DATA: lv_po_amount TYPE netwr,
          lv_company_code TYPE bukrs.

    " Get PO total value
    SELECT SINGLE netwr, bukrs FROM ekko
      INTO (lv_po_amount, lv_company_code)
      WHERE ebeln = po_number.

    IF sy-subrc <> 0.
      RAISE invalid_po.
    ENDIF.

    " Determine approval requirements based on amount
    IF lv_po_amount < 1000.
      approval_required = abap_false.
      approval_level = 0.
    ELSEIF lv_po_amount < 10000.
      approval_required = abap_true.
      approval_level = 1.
    ELSEIF lv_po_amount < 50000.
      approval_required = abap_true.
      approval_level = 2.
    ELSE.
      approval_required = abap_true.
      approval_level = 3.
    ENDIF.

    " Determine approver based on level and company code
    IF approval_required = abap_true.
      SELECT SINGLE approver_id FROM zwf_approver_matrix
        INTO approver_id
        WHERE company_code = lv_company_code
          AND approval_level = approval_level
          AND active_flag = 'X'.
    ENDIF.

  ENDMETHOD.

  METHOD update_approval_status.

    DATA: ls_approval_log TYPE zwf_approval_log.

    " Update PO approval status
    UPDATE ekko SET
      approval_status = approval_status,
      last_changed_by = sy-uname,
      last_changed_on = sy-datum
    WHERE ebeln = po_number.

    IF sy-subrc <> 0.
      RAISE update_failed.
    ENDIF.

    " Log approval action
    ls_approval_log = VALUE #(
      po_number = po_number
      approval_date = sy-datum
      approval_time = sy-uzeit
      approver_id = approver_id
      approval_status = approval_status
      approval_comments = approval_comments
    ).

    INSERT zwf_approval_log FROM ls_approval_log.
    COMMIT WORK.

  ENDMETHOD.

  METHOD calculate_total_value.

    " Calculate total PO value including all items
    SELECT SINGLE h~waers, SUM( i~netwr ) AS total_net
      FROM ekko AS h
      INNER JOIN ekpo AS i ON h~ebeln = i~ebeln
      INTO (currency, total_amount)
      WHERE h~ebeln = po_number
      GROUP BY h~waers.

    IF sy-subrc <> 0.
      RAISE calculation_error.
    ENDIF.

  ENDMETHOD.

  METHOD trigger_approval_workflow.

    DATA: lv_workflow_template TYPE string VALUE 'ZWS90000001',
          lo_workflow_api TYPE REF TO if_workflow_api.

    " Create workflow API instance
    CREATE OBJECT lo_workflow_api TYPE cl_workflow_api.

    " Start workflow instance
    CALL METHOD lo_workflow_api->start_workflow
      EXPORTING
        workflow_template = lv_workflow_template
        key_field = po_number
      IMPORTING
        workflow_id = workflow_id
      EXCEPTIONS
        workflow_not_found = 1
        start_failed = 2.

    IF sy-subrc <> 0.
      RAISE workflow_start_failed.
    ENDIF.

  ENDMETHOD.

  METHOD notify_stakeholders.

    DATA: lo_mail_handler TYPE REF TO lcl_notification_handler,
          lv_recipient TYPE uname.

    CREATE OBJECT lo_mail_handler.

    " Send notifications to all recipients
    LOOP AT recipient_list INTO lv_recipient.
      TRY.
          lo_mail_handler->send_po_notification(
            po_number = po_number
            recipient = lv_recipient
            notification_type = notification_type
          ).
        CATCH cx_root.
          " Log error but continue with other recipients
          CONTINUE.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD validate_po_data.

    DATA: ls_message TYPE bapiret2.

    validation_result = abap_true.
    CLEAR validation_messages.

    " Validate PO header exists
    SELECT SINGLE ebeln FROM ekko
      INTO @DATA(lv_po)
      WHERE ebeln = @po_number.

    IF sy-subrc <> 0.
      validation_result = abap_false.
      ls_message = VALUE #(
        type = 'E'
        id = 'ZWF_MSG'
        number = '001'
        message_v1 = 'Purchase Order not found'
        message_v2 = po_number
      ).
      APPEND ls_message TO validation_messages.
    ENDIF.

    " Validate PO items exist
    SELECT COUNT(*) FROM ekpo
      INTO @DATA(lv_item_count)
      WHERE ebeln = @po_number.

    IF lv_item_count = 0.
      validation_result = abap_false.
      ls_message = VALUE #(
        type = 'E'
        id = 'ZWF_MSG'
        number = '002'
        message_v1 = 'No items found for PO'
        message_v2 = po_number
      ).
      APPEND ls_message TO validation_messages.
    ENDIF.

    " Additional business validations...

  ENDMETHOD.

END_BUSINESS_OBJECT.