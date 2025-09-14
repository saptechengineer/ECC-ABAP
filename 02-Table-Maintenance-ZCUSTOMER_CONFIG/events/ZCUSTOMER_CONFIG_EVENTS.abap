*&---------------------------------------------------------------------*
*&  Include: ZCUSTOMER_CONFIG_EVENTS
*&  Description: Event handling for Customer Configuration table maintenance
*&  Events: 01 (Before Save), 02 (After Save), 03 (Before Delete), 04 (After Delete)
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  EVENT_01_BEFORE_SAVE
*&---------------------------------------------------------------------*
FORM event_01_before_save.

  DATA: lv_error_flag TYPE c,
        lt_messages  TYPE TABLE OF bapiret2.

  " Complex business validation before save
  LOOP AT total.

    " Skip if record is marked for deletion
    IF <vim_total_struc>-action = 'D'.
      CONTINUE.
    ENDIF.

    CLEAR: lv_error_flag.

    " Advanced validation: Check business rules
    PERFORM validate_business_rules
      USING total
      CHANGING lv_error_flag
               lt_messages.

    IF lv_error_flag = 'X'.
      " Display error messages
      LOOP AT lt_messages INTO DATA(ls_message).
        MESSAGE ID ls_message-id
                TYPE ls_message-type
                NUMBER ls_message-number
                WITH ls_message-message_v1
                     ls_message-message_v2
                     ls_message-message_v3
                     ls_message-message_v4.
      ENDLOOP.
    ENDIF.

    " Workflow trigger for high-value configurations
    IF total-credit_limit > 100000.
      PERFORM trigger_approval_workflow
        USING total-config_id
              total-credit_limit.
    ENDIF.

    " Audit logging
    PERFORM log_configuration_change
      USING total-config_id
            'CREATE/UPDATE'
            sy-uname
            sy-datum
            sy-uzeit.

  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  EVENT_02_AFTER_SAVE
*&---------------------------------------------------------------------*
FORM event_02_after_save.

  " Post-processing after successful save
  LOOP AT total.

    " Skip deleted records
    IF <vim_total_struc>-action = 'D'.
      CONTINUE.
    ENDIF.

    " Send notification emails for critical configurations
    IF total-customer_type = 'VIP' OR total-credit_limit > 50000.
      PERFORM send_configuration_notification
        USING total-config_id
              total-customer_type
              total-credit_limit.
    ENDIF.

    " Integration with external systems
    PERFORM synchronize_with_crm_system
      USING total.

    " Update dependent configurations
    PERFORM update_dependent_configurations
      USING total-config_id
            total-customer_type.

    " Performance metrics logging
    PERFORM log_performance_metrics
      USING 'CONFIG_SAVE'
            sy-datum
            sy-uzeit.

  ENDLOOP.

  MESSAGE s001(zcfg_msg) WITH sy-dbcnt 'configuration(s) saved successfully'.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  EVENT_03_BEFORE_DELETE
*&---------------------------------------------------------------------*
FORM event_03_before_delete.

  DATA: lv_count TYPE i,
        lv_answer TYPE c.

  " Check dependencies before deletion
  LOOP AT total.

    IF <vim_total_struc>-action = 'D'.

      " Check if configuration is used in active orders
      SELECT COUNT(*) FROM vbak
        INTO lv_count
        WHERE zcfg_config_id = total-config_id
          AND audat >= total-valid_from
          AND ( audat <= total-valid_to OR total-valid_to = '00000000' ).

      IF lv_count > 0.
        MESSAGE e013(zcfg_msg) WITH 'Configuration' total-config_id 'is used in' lv_count 'active orders'.
      ENDIF.

      " Confirmation for critical configurations
      IF total-customer_type = 'VIP'.
        CALL FUNCTION 'POPUP_TO_CONFIRM'
          EXPORTING
            titlebar       = 'Delete VIP Configuration'
            text_question  = |Are you sure you want to delete VIP configuration { total-config_id }?|
            default_button = '2'
          IMPORTING
            answer         = lv_answer.

        IF lv_answer <> '1'.
          MESSAGE e014(zcfg_msg) WITH 'Deletion cancelled by user'.
        ENDIF.
      ENDIF.

      " Audit trail for deletions
      PERFORM log_configuration_change
        USING total-config_id
              'DELETE'
              sy-uname
              sy-datum
              sy-uzeit.

    ENDIF.

  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  EVENT_04_AFTER_DELETE
*&---------------------------------------------------------------------*
FORM event_04_after_delete.

  " Post-processing after deletion
  LOOP AT total.

    IF <vim_total_struc>-action = 'D'.

      " Archive deleted configuration
      PERFORM archive_deleted_configuration
        USING total.

      " Clean up related cache entries
      PERFORM clear_configuration_cache
        USING total-config_id.

      " Notification for deleted VIP configurations
      IF total-customer_type = 'VIP'.
        PERFORM send_deletion_notification
          USING total-config_id
                sy-uname.
      ENDIF.

    ENDIF.

  ENDLOOP.

  MESSAGE s002(zcfg_msg) WITH 'Configuration deleted successfully'.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  VALIDATE_BUSINESS_RULES
*&---------------------------------------------------------------------*
FORM validate_business_rules
  USING    ps_config TYPE zcustomer_config
  CHANGING pv_error  TYPE c
           pt_messages TYPE TABLE.

  DATA: ls_message TYPE bapiret2.

  " Business Rule 1: VIP customers must have minimum credit limit
  IF ps_config-customer_type = 'VIP' AND ps_config-credit_limit < 10000.
    ls_message = VALUE #( id = 'ZCFG_MSG' number = '015'
                         type = 'E'
                         message_v1 = 'VIP customers must have minimum credit limit of 10,000' ).
    APPEND ls_message TO pt_messages.
    pv_error = 'X'.
  ENDIF.

  " Business Rule 2: Prospect customers cannot have credit limit
  IF ps_config-customer_type = 'PROSPECT' AND ps_config-credit_limit > 0.
    ls_message = VALUE #( id = 'ZCFG_MSG' number = '016'
                         type = 'E'
                         message_v1 = 'Prospect customers cannot have credit limit' ).
    APPEND ls_message TO pt_messages.
    pv_error = 'X'.
  ENDIF.

  " Business Rule 3: Regional discount limits
  IF ps_config-region = 'ASIA' AND ps_config-discount_percent > 15.
    ls_message = VALUE #( id = 'ZCFG_MSG' number = '017'
                         type = 'W'
                         message_v1 = 'High discount for ASIA region - approval required' ).
    APPEND ls_message TO pt_messages.
  ENDIF.

  " Business Rule 4: Currency-Region consistency
  CASE ps_config-region.
    WHEN 'AMERICAS'.
      IF ps_config-currency NOT IN ('USD','CAD','MXN').
        ls_message = VALUE #( id = 'ZCFG_MSG' number = '018'
                             type = 'W'
                             message_v1 = 'Unusual currency for Americas region' ).
        APPEND ls_message TO pt_messages.
      ENDIF.
    WHEN 'EUROPE'.
      IF ps_config-currency NOT IN ('EUR','GBP','CHF').
        ls_message = VALUE #( id = 'ZCFG_MSG' number = '019'
                             type = 'W'
                             message_v1 = 'Unusual currency for Europe region' ).
        APPEND ls_message TO pt_messages.
      ENDIF.
  ENDCASE.

ENDFORM.