*&---------------------------------------------------------------------*
*& Workflow Template: ZWS90000001
*& Description: Purchase Order Approval Workflow
*& Legacy ECC Pattern: Complex business workflow with multiple approval levels
*&---------------------------------------------------------------------*

WORKFLOW ZWS90000001.

*---------------------------------------------------------------------*
* WORKFLOW DEFINITION
*---------------------------------------------------------------------*
WORKFLOW_DEFINITION.
  " Workflow metadata
  WORKFLOW_TEMPLATE = 'ZWS90000001'.
  WORKFLOW_DESCRIPTION = 'Purchase Order Approval Process'.
  WORKFLOW_VERSION = '001'.
  WORKFLOW_CATEGORY = 'PURCHASE'.

  " Container elements definition
  CONTAINER_ELEMENT: po_number TYPE ebeln,
                     po_amount TYPE netwr,
                     po_currency TYPE waers,
                     requestor TYPE uname,
                     approval_level TYPE i,
                     approval_reason TYPE string,
                     company_code TYPE bukrs,
                     purchasing_org TYPE ekorg.

*---------------------------------------------------------------------*
* WORKFLOW STEPS
*---------------------------------------------------------------------*
WORKFLOW_STEPS.

  " Step 1: Initialize workflow
  STEP_1.
    STEP_TYPE = 'METHOD'.
    STEP_DESCRIPTION = 'Initialize Purchase Order Approval'.
    OBJECT_TYPE = 'ZCL_WF_PURCHASE_TASK'.
    METHOD = 'INITIALIZE_APPROVAL_PROCESS'.
    CONTAINER_IN: po_number, requestor, company_code.
    CONTAINER_OUT: approval_level, po_amount, po_currency.
    NEXT_STEP = 'STEP_2'.

  " Step 2: Determine approval path
  STEP_2.
    STEP_TYPE = 'CONDITION'.
    STEP_DESCRIPTION = 'Determine Approval Requirements'.
    CONDITION = '&po_amount& < 10000'.
    TRUE_NEXT_STEP = 'STEP_3_MANAGER'.
    FALSE_NEXT_STEP = 'STEP_4_DIRECTOR'.

  " Step 3: Manager approval (< 10k)
  STEP_3_MANAGER.
    STEP_TYPE = 'WORKITEM'.
    STEP_DESCRIPTION = 'Manager Approval Required'.
    TASK_ID = 'ZTS90000002'.
    AGENT_DETERMINATION = 'RULE'.
    AGENT_RULE = 'AC90000001'.  " Manager determination rule
    DEADLINE_DAYS = 3.
    ESCALATION_STEP = 'STEP_5_ESCALATION'.
    CONTAINER_IN: po_number, po_amount, requestor.
    CONTAINER_OUT: approval_decision, approval_reason.
    NEXT_STEP = 'STEP_6_FINAL'.

  " Step 4: Director approval (>= 10k)
  STEP_4_DIRECTOR.
    STEP_TYPE = 'WORKITEM'.
    STEP_DESCRIPTION = 'Director Approval Required'.
    TASK_ID = 'ZTS90000003'.
    AGENT_DETERMINATION = 'RULE'.
    AGENT_RULE = 'AC90000002'.  " Director determination rule
    DEADLINE_DAYS = 5.
    ESCALATION_STEP = 'STEP_5_ESCALATION'.
    CONTAINER_IN: po_number, po_amount, requestor.
    CONTAINER_OUT: approval_decision, approval_reason.
    NEXT_STEP = 'STEP_6_FINAL'.

  " Step 5: Escalation handling
  STEP_5_ESCALATION.
    STEP_TYPE = 'METHOD'.
    STEP_DESCRIPTION = 'Handle Approval Escalation'.
    OBJECT_TYPE = 'ZCL_WF_PURCHASE_TASK'.
    METHOD = 'HANDLE_ESCALATION'.
    CONTAINER_IN: po_number, approval_level.
    NEXT_STEP = 'STEP_4_DIRECTOR'.

  " Step 6: Final processing
  STEP_6_FINAL.
    STEP_TYPE = 'METHOD'.
    STEP_DESCRIPTION = 'Finalize Approval Process'.
    OBJECT_TYPE = 'ZCL_WF_PURCHASE_TASK'.
    METHOD = 'FINALIZE_APPROVAL'.
    CONTAINER_IN: po_number, approval_decision, approval_reason.
    NEXT_STEP = 'END'.

END_WORKFLOW.

*---------------------------------------------------------------------*
* WORKFLOW EVENTS
*---------------------------------------------------------------------*
WORKFLOW_EVENTS.
  " Event triggering workflow
  START_EVENT = 'ZPO_APPROVAL_REQUIRED'.

  " Terminating events
  TERMINATING_EVENTS: 'ZPO_CANCELLED',
                      'ZPO_EMERGENCY_APPROVED'.

END_WORKFLOW_EVENTS.

*---------------------------------------------------------------------*
* ERROR HANDLING
*---------------------------------------------------------------------*
ERROR_HANDLING.
  " Standard error handling
  ON_ERROR.
    CALL_METHOD: object = 'ZCL_WF_ERROR_HANDLER',
                 method = 'LOG_WORKFLOW_ERROR',
                 container_in: po_number, sy-msgv1, sy-msgv2.

    " Send notification to workflow administrator
    SEND_NOTIFICATION: recipient = 'WF_ADMIN',
                      subject = 'Workflow Error - Purchase Approval',
                      body = &sy-msgv1&.

    TERMINATE_WORKFLOW.