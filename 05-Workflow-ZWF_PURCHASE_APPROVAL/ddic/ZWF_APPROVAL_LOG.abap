*&---------------------------------------------------------------------*
*& Table: ZWF_APPROVAL_LOG
*& Description: Workflow approval log table for audit trail
*& Legacy ECC Pattern: Custom table for workflow tracking
*&---------------------------------------------------------------------*

@EndUserText.label : 'Workflow Approval Log'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #ALLOWED
define table zwf_approval_log {

  key client            : mandt not null;
  key po_number         : ebeln not null;
  key approval_sequence : numc4 not null;

  workflow_id          : char32;
  step_name           : char30;
  step_status         : char1;
  step_date           : dats;
  step_time           : tims;
  step_user           : uname;
  approval_level      : int1;
  approver_id         : uname;
  approval_status     : char1;
  approval_date       : dats;
  approval_time       : tims;
  approval_comments   : string;
  escalation_flag     : char1;
  escalation_reason   : char50;
  deadline_date       : dats;
  deadline_time       : tims;
  notification_sent   : char1;
  created_by          : uname;
  created_on          : dats;
  created_at          : tims;
  changed_by          : uname;
  changed_on          : dats;
  changed_at          : tims;

}

*&---------------------------------------------------------------------*
*& Domain: ZWF_APPROVAL_STATUS
*& Description: Domain for workflow approval status values
*&---------------------------------------------------------------------*
DOMAIN ZWF_APPROVAL_STATUS.
  DATA_TYPE = CHAR.
  LENGTH = 1.
  DESCRIPTION = 'Workflow Approval Status'.

  FIXED_VALUES:
    'P' - 'Pending',
    'A' - 'Approved',
    'R' - 'Rejected',
    'E' - 'Escalated',
    'C' - 'Cancelled',
    'T' - 'Timeout'.

*&---------------------------------------------------------------------*
*& Domain: ZWF_STEP_STATUS
*& Description: Domain for workflow step status values
*&---------------------------------------------------------------------*
DOMAIN ZWF_STEP_STATUS.
  DATA_TYPE = CHAR.
  LENGTH = 1.
  DESCRIPTION = 'Workflow Step Status'.

  FIXED_VALUES:
    'S' - 'Started',
    'C' - 'Completed',
    'E' - 'Error',
    'W' - 'Waiting',
    'X' - 'Cancelled'.

*&---------------------------------------------------------------------*
*& Data Element: ZWF_WORKFLOW_ID
*& Description: Data element for workflow instance ID
*&---------------------------------------------------------------------*
DATA_ELEMENT ZWF_WORKFLOW_ID.
  DOMAIN = CHAR32.
  SHORT_DESCRIPTION = 'Workflow ID'.
  MEDIUM_DESCRIPTION = 'Workflow Instance ID'.
  LONG_DESCRIPTION = 'Unique identifier for workflow instance'.
  HEADING = 'Workflow ID'.

*&---------------------------------------------------------------------*
*& Data Element: ZWF_STEP_NAME
*& Description: Data element for workflow step name
*&---------------------------------------------------------------------*
DATA_ELEMENT ZWF_STEP_NAME.
  DOMAIN = CHAR30.
  SHORT_DESCRIPTION = 'Step Name'.
  MEDIUM_DESCRIPTION = 'Workflow Step Name'.
  LONG_DESCRIPTION = 'Name of the workflow step or activity'.
  HEADING = 'Step Name'.