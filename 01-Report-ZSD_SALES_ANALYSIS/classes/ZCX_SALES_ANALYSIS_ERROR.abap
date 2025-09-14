*&---------------------------------------------------------------------*
*&  Exception Class: ZCX_SALES_ANALYSIS_ERROR
*&  Description: Custom exception class for sales analysis errors
*&---------------------------------------------------------------------*

CLASS zcx_sales_analysis_error DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES: if_t100_message.

    " Exception constants
    CONSTANTS: BEGIN OF no_data_found,
                 msgclass TYPE symsgid VALUE 'ZSD_MSG',
                 msgno    TYPE symsgno VALUE '001',
                 attr1    TYPE scx_attrname VALUE '',
                 attr2    TYPE scx_attrname VALUE '',
                 attr3    TYPE scx_attrname VALUE '',
                 attr4    TYPE scx_attrname VALUE '',
               END OF no_data_found.

    CONSTANTS: BEGIN OF authorization_failed,
                 msgclass TYPE symsgid VALUE 'ZSD_MSG',
                 msgno    TYPE symsgno VALUE '002',
                 attr1    TYPE scx_attrname VALUE 'SALES_ORG',
                 attr2    TYPE scx_attrname VALUE '',
                 attr3    TYPE scx_attrname VALUE '',
                 attr4    TYPE scx_attrname VALUE '',
               END OF authorization_failed.

    CONSTANTS: BEGIN OF alv_display_error,
                 msgclass TYPE symsgid VALUE 'ZSD_MSG',
                 msgno    TYPE symsgno VALUE '003',
                 attr1    TYPE scx_attrname VALUE '',
                 attr2    TYPE scx_attrname VALUE '',
                 attr3    TYPE scx_attrname VALUE '',
                 attr4    TYPE scx_attrname VALUE '',
               END OF alv_display_error.

    CONSTANTS: BEGIN OF container_creation_error,
                 msgclass TYPE symsgid VALUE 'ZSD_MSG',
                 msgno    TYPE symsgno VALUE '004',
                 attr1    TYPE scx_attrname VALUE '',
                 attr2    TYPE scx_attrname VALUE '',
                 attr3    TYPE scx_attrname VALUE '',
                 attr4    TYPE scx_attrname VALUE '',
               END OF container_creation_error.

    CONSTANTS: BEGIN OF excel_export_error,
                 msgclass TYPE symsgid VALUE 'ZSD_MSG',
                 msgno    TYPE symsgno VALUE '005',
                 attr1    TYPE scx_attrname VALUE '',
                 attr2    TYPE scx_attrname VALUE '',
                 attr3    TYPE scx_attrname VALUE '',
                 attr4    TYPE scx_attrname VALUE '',
               END OF excel_export_error.

    CONSTANTS: BEGIN OF invalid_selection_criteria,
                 msgclass TYPE symsgid VALUE 'ZSD_MSG',
                 msgno    TYPE symsgno VALUE '006',
                 attr1    TYPE scx_attrname VALUE 'FIELD_NAME',
                 attr2    TYPE scx_attrname VALUE 'FIELD_VALUE',
                 attr3    TYPE scx_attrname VALUE '',
                 attr4    TYPE scx_attrname VALUE '',
               END OF invalid_selection_criteria.

    " Attributes
    DATA: sales_org   TYPE vbak-vkorg,
          field_name  TYPE string,
          field_value TYPE string.

    " Constructor
    METHODS: constructor
      IMPORTING
        textid    LIKE if_t100_message=>t100key OPTIONAL
        previous  LIKE previous OPTIONAL
        sales_org TYPE vbak-vkorg OPTIONAL
        field_name TYPE string OPTIONAL
        field_value TYPE string OPTIONAL.

ENDCLASS.

CLASS zcx_sales_analysis_error IMPLEMENTATION.

  METHOD constructor ##ADT_SUPPRESS_GENERATION.

    super->constructor( previous = previous ).

    me->sales_org = sales_org.
    me->field_name = field_name.
    me->field_value = field_value.

    CLEAR me->textid.
    IF textid IS INITIAL.
      if_t100_message~t100key = if_t100_message=>default_textid.
    ELSE.
      if_t100_message~t100key = textid.
    ENDIF.

  ENDMETHOD.

ENDCLASS.