*&---------------------------------------------------------------------*
*&  Include LZFG_CUSTOMER_CONFIGT00
*&  Description: Dialog modules for Customer Configuration table maintenance
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
MODULE user_command_0100 INPUT.

  " Handle user commands on overview screen
  CASE sy-ucomm.
    WHEN 'BACK' OR 'EXIT' OR 'CANC'.
      LEAVE TO SCREEN 0.

    WHEN 'SAVE'.
      PERFORM save_data_with_validation.

    WHEN 'DELE'.
      PERFORM delete_selected_entries.

    WHEN 'NEWL'.
      PERFORM create_new_entry.

    WHEN 'COPY'.
      PERFORM copy_selected_entry.

    WHEN 'REFRESH'.
      PERFORM refresh_table_data.

    WHEN 'EXPORT'.
      PERFORM export_configuration_data.

  ENDCASE.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0200  INPUT
*&---------------------------------------------------------------------*
MODULE user_command_0200 INPUT.

  " Handle user commands on detail screen
  CASE sy-ucomm.
    WHEN 'BACK'.
      LEAVE TO SCREEN 0.

    WHEN 'SAVE'.
      PERFORM validate_and_save_detail.

    WHEN 'CANC'.
      PERFORM cancel_detail_changes.

    WHEN 'TEST'.
      PERFORM test_configuration_settings.

  ENDCASE.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  VALIDATE_CONFIG_ID  INPUT
*&---------------------------------------------------------------------*
MODULE validate_config_id INPUT.

  DATA: lv_config_exists TYPE c.

  " Validate Configuration ID format and uniqueness
  IF zcustomer_config-config_id IS INITIAL.
    MESSAGE e001(zcfg_msg) WITH 'Configuration ID is mandatory'.
  ENDIF.

  " Check for alphanumeric format
  IF zcustomer_config-config_id CN '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
    MESSAGE e002(zcfg_msg) WITH 'Configuration ID must be alphanumeric'.
  ENDIF.

  " Check for duplicates (only for new entries)
  IF sy-tcode = 'SM30' AND vim_total_struc-action = neuer_eintrag.
    SELECT SINGLE @abap_true FROM zcustomer_config
      INTO @lv_config_exists
      WHERE config_id = @zcustomer_config-config_id.

    IF lv_config_exists = abap_true.
      MESSAGE e003(zcfg_msg) WITH 'Configuration ID already exists' zcustomer_config-config_id.
    ENDIF.
  ENDIF.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  VALIDATE_CUSTOMER_TYPE  INPUT
*&---------------------------------------------------------------------*
MODULE validate_customer_type INPUT.

  " Validate against domain values
  IF zcustomer_config-customer_type IS NOT INITIAL.
    " Check if customer type exists in domain ZCF_CUSTOMER_TYPE
    CALL FUNCTION 'DOMAIN_VALUE_GET'
      EXPORTING
        i_domname         = 'ZCF_CUSTOMER_TYPE'
        i_domvalue_l      = zcustomer_config-customer_type
      EXCEPTIONS
        not_found         = 1
        others           = 2.

    IF sy-subrc <> 0.
      MESSAGE e004(zcfg_msg) WITH 'Invalid customer type' zcustomer_config-customer_type.
    ENDIF.
  ENDIF.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  VALIDATE_DATES  INPUT
*&---------------------------------------------------------------------*
MODULE validate_dates INPUT.

  " Validate date consistency
  IF zcustomer_config-valid_from IS NOT INITIAL AND
     zcustomer_config-valid_to IS NOT INITIAL.

    IF zcustomer_config-valid_from >= zcustomer_config-valid_to.
      MESSAGE e005(zcfg_msg) WITH 'Valid From date must be before Valid To date'.
    ENDIF.
  ENDIF.

  " Validate that valid_from is not in the past for new entries
  IF sy-tcode = 'SM30' AND vim_total_struc-action = neuer_eintrag.
    IF zcustomer_config-valid_from < sy-datum.
      MESSAGE w006(zcfg_msg) WITH 'Valid From date is in the past'.
    ENDIF.
  ENDIF.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  VALIDATE_FINANCIAL_DATA  INPUT
*&---------------------------------------------------------------------*
MODULE validate_financial_data INPUT.

  " Validate discount percentage
  IF zcustomer_config-discount_percent < 0 OR
     zcustomer_config-discount_percent > 100.
    MESSAGE e007(zcfg_msg) WITH 'Discount percentage must be between 0 and 100'.
  ENDIF.

  " Validate credit limit
  IF zcustomer_config-credit_limit < 0.
    MESSAGE e008(zcfg_msg) WITH 'Credit limit cannot be negative'.
  ENDIF.

  " Validate currency
  IF zcustomer_config-currency IS NOT INITIAL.
    SELECT SINGLE waers FROM tcurc
      INTO @DATA(lv_currency)
      WHERE waers = @zcustomer_config-currency.

    IF sy-subrc <> 0.
      MESSAGE e009(zcfg_msg) WITH 'Invalid currency' zcustomer_config-currency.
    ENDIF.
  ENDIF.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  VALIDATE_ORGANIZATIONAL_DATA  INPUT
*&---------------------------------------------------------------------*
MODULE validate_organizational_data INPUT.

  " Validate Sales Organization
  IF zcustomer_config-sales_org IS NOT INITIAL.
    SELECT SINGLE vkorg FROM tvko
      INTO @DATA(lv_sales_org)
      WHERE vkorg = @zcustomer_config-sales_org.

    IF sy-subrc <> 0.
      MESSAGE e010(zcfg_msg) WITH 'Invalid sales organization' zcustomer_config-sales_org.
    ENDIF.
  ENDIF.

  " Validate Distribution Channel
  IF zcustomer_config-distr_channel IS NOT INITIAL.
    SELECT SINGLE vtweg FROM tvtw
      INTO @DATA(lv_distr_channel)
      WHERE vtweg = @zcustomer_config-distr_channel.

    IF sy-subrc <> 0.
      MESSAGE e011(zcfg_msg) WITH 'Invalid distribution channel' zcustomer_config-distr_channel.
    ENDIF.
  ENDIF.

  " Validate Division
  IF zcustomer_config-division IS NOT INITIAL.
    SELECT SINGLE spart FROM tspa
      INTO @DATA(lv_division)
      WHERE spart = @zcustomer_config-division.

    IF sy-subrc <> 0.
      MESSAGE e012(zcfg_msg) WITH 'Invalid division' zcustomer_config-division.
    ENDIF.
  ENDIF.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  SET_DEFAULT_VALUES  OUTPUT
*&---------------------------------------------------------------------*
MODULE set_default_values OUTPUT.

  " Set default values for new entries
  IF vim_total_struc-action = neuer_eintrag.

    " Set default active flag
    IF zcustomer_config-active_flag IS INITIAL.
      zcustomer_config-active_flag = 'X'.
    ENDIF.

    " Set default valid from date
    IF zcustomer_config-valid_from IS INITIAL.
      zcustomer_config-valid_from = sy-datum.
    ENDIF.

    " Set default currency
    IF zcustomer_config-currency IS INITIAL.
      zcustomer_config-currency = 'USD'.
    ENDIF.

    " Set created by and date
    zcustomer_config-created_by = sy-uname.
    zcustomer_config-created_on = sy-datum.

  ENDIF.

  " Always update changed by information
  zcustomer_config-changed_by = sy-uname.
  zcustomer_config-changed_on = sy-datum.
  zcustomer_config-changed_time = sy-uzeit.

ENDMODULE.

*&---------------------------------------------------------------------*
*&      Module  SET_FIELD_PROPERTIES  OUTPUT
*&---------------------------------------------------------------------*
MODULE set_field_properties OUTPUT.

  " Dynamic field properties based on customer type
  CASE zcustomer_config-customer_type.
    WHEN 'VIP'.
      " VIP customers - special handling
      LOOP AT SCREEN.
        IF screen-name = 'ZCUSTOMER_CONFIG-DISCOUNT_PERCENT'.
          screen-intensified = '1'.
          MODIFY SCREEN.
        ENDIF.
      ENDLOOP.

    WHEN 'STANDARD'.
      " Standard customers - normal processing
      LOOP AT SCREEN.
        IF screen-name = 'ZCUSTOMER_CONFIG-CREDIT_LIMIT'.
          screen-input = '1'.
          MODIFY SCREEN.
        ENDIF.
      ENDLOOP.

    WHEN 'PROSPECT'.
      " Prospects - limited functionality
      LOOP AT SCREEN.
        IF screen-name CS 'CREDIT' OR screen-name CS 'DISCOUNT'.
          screen-input = '0'.
          MODIFY SCREEN.
        ENDIF.
      ENDLOOP.

  ENDCASE.

ENDMODULE.