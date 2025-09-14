*&---------------------------------------------------------------------*
*& Class: ZCL_WF_PURCHASE_TASK
*& Description: Workflow task handler for purchase approval process
*& Legacy ECC Pattern: Complex workflow task with business object integration
*&---------------------------------------------------------------------*

CLASS zcl_wf_purchase_task DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES: if_workflow.

    " Workflow methods
    METHODS: initialize_approval_process
               FOR WORKFLOW
               IMPORTING po_number TYPE ebeln
                        requestor TYPE uname
                        company_code TYPE bukrs
               EXPORTING approval_level TYPE i
                        po_amount TYPE netwr
                        po_currency TYPE waers
               EXCEPTIONS process_error,

             handle_escalation
               FOR WORKFLOW
               IMPORTING po_number TYPE ebeln
                        approval_level TYPE i
               EXCEPTIONS escalation_failed,

             finalize_approval
               FOR WORKFLOW
               IMPORTING po_number TYPE ebeln
                        approval_decision TYPE char1
                        approval_reason TYPE string
               EXCEPTIONS finalization_failed,

             determine_approver
               IMPORTING po_amount TYPE netwr
                        company_code TYPE bukrs
               RETURNING VALUE(approver_id) TYPE uname
               EXCEPTIONS no_approver_found.

  PRIVATE SECTION.
    DATA: mo_bo_handler TYPE REF TO lcl_business_object_handler,
          mo_mail_handler TYPE REF TO lcl_notification_handler,
          mt_approval_history TYPE TABLE OF zwf_approval_log,
          mv_workflow_id TYPE string.

    METHODS: validate_purchase_order
               IMPORTING po_number TYPE ebeln
               RETURNING VALUE(is_valid) TYPE abap_bool,

             get_po_financial_data
               IMPORTING po_number TYPE ebeln
               EXPORTING po_amount TYPE netwr
                        po_currency TYPE waers
                        purchasing_org TYPE ekorg,

             log_approval_step
               IMPORTING po_number TYPE ebeln
                        step_name TYPE string
                        status TYPE char1
                        user_id TYPE uname OPTIONAL,

             send_approval_notification
               IMPORTING po_number TYPE ebeln
                        approver_id TYPE uname
                        po_amount TYPE netwr.

ENDCLASS.

CLASS zcl_wf_purchase_task IMPLEMENTATION.

  METHOD initialize_approval_process.

    " Validate purchase order exists
    IF validate_purchase_order( po_number ) = abap_false.
      RAISE process_error.
    ENDIF.

    " Get purchase order financial data
    get_po_financial_data(
      EXPORTING po_number = po_number
      IMPORTING po_amount = po_amount
               po_currency = po_currency
               purchasing_org = DATA(lv_purchasing_org)
    ).

    " Determine initial approval level based on amount
    IF po_amount < 5000.
      approval_level = 1.  " Automatic approval
    ELSEIF po_amount < 10000.
      approval_level = 2.  " Manager approval
    ELSEIF po_amount < 50000.
      approval_level = 3.  " Director approval
    ELSE.
      approval_level = 4.  " Board approval
    ENDIF.

    " Log initialization
    log_approval_step(
      po_number = po_number
      step_name = 'INITIALIZE'
      status = 'S'
      user_id = requestor
    ).

    " Create business object instance
    CREATE OBJECT mo_bo_handler.
    mo_bo_handler->create_workflow_instance(
      po_number = po_number
      workflow_type = 'PURCHASE_APPROVAL'
    ).

  ENDMETHOD.

  METHOD handle_escalation.

    DATA: lv_escalation_approver TYPE uname,
          lv_escalation_reason TYPE string.

    " Determine escalation approver
    SELECT SINGLE approver_id FROM zwf_escalation_matrix
      INTO lv_escalation_approver
      WHERE approval_level = approval_level + 1
        AND active_flag = 'X'.

    IF sy-subrc <> 0.
      lv_escalation_reason = |No escalation approver found for level { approval_level + 1 }|.
      log_approval_step(
        po_number = po_number
        step_name = 'ESCALATION_FAILED'
        status = 'E'
      ).
      RAISE escalation_failed.
    ENDIF.

    " Update approval level
    approval_level = approval_level + 1.

    " Send escalation notification
    CREATE OBJECT mo_mail_handler.
    mo_mail_handler->send_escalation_notification(
      po_number = po_number
      escalated_to = lv_escalation_approver
      reason = 'Deadline exceeded - automatic escalation'
    ).

    " Log escalation
    log_approval_step(
      po_number = po_number
      step_name = 'ESCALATED'
      status = 'W'
      user_id = lv_escalation_approver
    ).

  ENDMETHOD.

  METHOD finalize_approval.

    DATA: ls_approval_result TYPE zwf_approval_result,
          lv_po_status TYPE char2.

    " Process approval decision
    CASE approval_decision.
      WHEN 'A'.  " Approved
        lv_po_status = '04'.  " Released
        ls_approval_result-status = 'APPROVED'.

        " Update PO status
        CALL FUNCTION 'BAPI_PO_CHANGE'
          EXPORTING
            purchaseorder = po_number
          IMPORTING
            return        = DATA(lt_return).

      WHEN 'R'.  " Rejected
        lv_po_status = '99'.  " Blocked
        ls_approval_result-status = 'REJECTED'.

      WHEN OTHERS.
        RAISE finalization_failed.
    ENDCASE.

    " Update approval history
    ls_approval_result = VALUE #(
      po_number = po_number
      approval_date = sy-datum
      approval_time = sy-uzeit
      approver_id = sy-uname
      approval_reason = approval_reason
      final_status = ls_approval_result-status
    ).

    " Insert into approval log
    INSERT zwf_approval_result FROM ls_approval_result.
    COMMIT WORK.

    " Send final notification
    mo_mail_handler->send_final_notification(
      po_number = po_number
      final_status = ls_approval_result-status
      approver = sy-uname
    ).

    " Log finalization
    log_approval_step(
      po_number = po_number
      step_name = 'FINALIZED'
      status = 'S'
      user_id = sy-uname
    ).

  ENDMETHOD.

  METHOD determine_approver.

    " Complex approver determination logic
    DATA: lt_approvers TYPE TABLE OF zwf_approver_matrix,
          ls_approver TYPE zwf_approver_matrix.

    " Get potential approvers based on amount and company code
    SELECT * FROM zwf_approver_matrix
      INTO TABLE lt_approvers
      WHERE company_code = company_code
        AND min_amount <= po_amount
        AND max_amount >= po_amount
        AND active_flag = 'X'
      ORDER BY approval_priority.

    " Apply business rules for approver selection
    LOOP AT lt_approvers INTO ls_approver.
      " Check availability
      CALL FUNCTION 'Z_CHECK_APPROVER_AVAILABILITY'
        EXPORTING
          approver_id = ls_approver-approver_id
        IMPORTING
          available = DATA(lv_available).

      IF lv_available = abap_true.
        approver_id = ls_approver-approver_id.
        EXIT.
      ENDIF.
    ENDLOOP.

    IF approver_id IS INITIAL.
      RAISE no_approver_found.
    ENDIF.

  ENDMETHOD.

  METHOD validate_purchase_order.

    SELECT SINGLE ebeln FROM ekko
      INTO @DATA(lv_po_number)
      WHERE ebeln = @po_number
        AND loekz = @space.  " Not deleted

    is_valid = COND #( WHEN sy-subrc = 0 THEN abap_true ELSE abap_false ).

  ENDMETHOD.

  METHOD get_po_financial_data.

    " Get header data
    SELECT SINGLE netwr, waers, ekorg
      FROM ekko
      INTO (po_amount, po_currency, purchasing_org)
      WHERE ebeln = po_number.

  ENDMETHOD.

  METHOD log_approval_step.

    DATA: ls_log_entry TYPE zwf_approval_log.

    ls_log_entry = VALUE #(
      po_number = po_number
      workflow_id = mv_workflow_id
      step_name = step_name
      step_status = status
      step_date = sy-datum
      step_time = sy-uzeit
      step_user = COND #( WHEN user_id IS NOT INITIAL THEN user_id ELSE sy-uname )
    ).

    INSERT zwf_approval_log FROM ls_log_entry.
    COMMIT WORK.

  ENDMETHOD.

  METHOD send_approval_notification.

    CREATE OBJECT mo_mail_handler.
    mo_mail_handler->send_approval_request(
      po_number = po_number
      approver_id = approver_id
      po_amount = po_amount
    ).

  ENDMETHOD.

ENDCLASS.